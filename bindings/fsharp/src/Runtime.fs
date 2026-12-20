namespace Raven

#nowarn "9" "51" "760"

/// Loading the shared library, reading the texts of Raven and keeping the
/// callbacks alive. Internal: the public API is Raven.*.
module internal Runtime =
    open System
    open System.IO
    open System.Reflection
    open System.Runtime.InteropServices

    /// Runs a callback body; an exception is reported instead of unwinding
    /// into Raven's C frames.
    let protect (what: string) (body: unit -> unit) =
        try body ()
        with error ->
            Console.Error.WriteLine(sprintf "raven: %s: %s" what error.Message)

    /// Runs a value-returning callback body; on exception reports it and
    /// returns [fallback] instead of unwinding into Raven's C frames. Use
    /// this for raw delegates that return int/nativeint (close, keyboard,
    /// drop, widget-event...); [protect] only fits unit-returning ones.
    let protectRet (fallback: 'T) (what: string) (body: unit -> 'T) : 'T =
        try body ()
        with error ->
            Console.Error.WriteLine(sprintf "raven: %s: %s" what error.Message)
            fallback

    /// The text at an address of Raven; "" for a null address.
    let text (pointer: nativeint) : string =
        if pointer = 0n then "" else Marshal.PtrToStringUTF8 pointer

    /// The text at an address of Raven, or None for a null address.
    let textOption (pointer: nativeint) : string option =
        if pointer = 0n then None else Some (Marshal.PtrToStringUTF8 pointer)

    /// [withUtf8 text body] gives [body] a UTF-8 copy of [text] that lives
    /// while [body] runs.
    let withUtf8 (text: string) (body: nativeint -> 'a) : 'a =
        if isNull text then body 0n
        else
            let pointer = Marshal.StringToCoTaskMemUTF8 text
            try body pointer finally Marshal.FreeCoTaskMem pointer

    /// [withPinned bytes body] pins [bytes] and gives [body] its address and
    /// length while it runs. An empty array is a null pointer and a zero length.
    let withPinned (bytes: byte[]) (body: nativeint -> unativeint -> 'a) : 'a =
        if isNull bytes || bytes.Length = 0 then body 0n 0un
        else
            let handle = GCHandle.Alloc(bytes, GCHandleType.Pinned)
            try body (handle.AddrOfPinnedObject()) (unativeint bytes.Length)
            finally handle.Free ()

    let mutable private nextSessionEpoch = 0u
    let mutable private sessionEpoch = 0u

    /// Starts a new session and returns the epoch stamped into every typed
    /// handle created from now on. Epoch 0 means "not in a session".
    let beginSession () =
        if nextSessionEpoch = UInt32.MaxValue then nextSessionEpoch <- 1u
        else nextSessionEpoch <- nextSessionEpoch + 1u
        sessionEpoch <- nextSessionEpoch

    /// Ends the current session: every handle stamped with its epoch becomes
    /// invalid immediately, before the next init starts another epoch.
    let endSession () = sessionEpoch <- 0u

    let currentSessionEpoch () = sessionEpoch

    let isSessionEpoch (epoch: uint32) =
        epoch <> 0u && epoch = sessionEpoch

    let private libraryNames () =
        if OperatingSystem.IsWindows() then [ "raven.dll" ]
        elif OperatingSystem.IsMacOS() then [ "libraven.dylib" ]
        else [ "libraven.so"; "libraven.so.0" ]

    let private candidates () =
        let explicit =
            [ match Environment.GetEnvironmentVariable "RAVEN_LIBRARY" with
              | null | "" -> ()
              | path -> yield path ]
        let directory =
            match Environment.GetEnvironmentVariable "RAVEN_LIB_DIR" with
            | null | "" -> []
            | path -> [ path ]
        let beside =
            libraryNames ()
            |> List.collect (fun name ->
                [ Path.Combine(AppContext.BaseDirectory, name); name ])
        explicit
        @ (directory |> List.collect (fun path -> libraryNames () |> List.map (fun name -> Path.Combine(path, name))))
        @ beside

    let private resolve (libraryName: string) (_assembly: Assembly)
            (_searchPath: Nullable<DllImportSearchPath>) : nativeint =
        if libraryName = "raven" then
            let rec first = function
                | [] -> 0n
                | path :: rest ->
                    try NativeLibrary.Load path
                    with _ -> first rest
            first (candidates ())
        else
            0n

    let mutable private cleanups : (unit -> unit) list = []

    /// Registers a function that releases what the binding retains for
    /// Raven (delegates, subscriptions); Core.shutdown runs it.
    let addCleanup (cleanup: unit -> unit) = cleanups <- cleanup :: cleanups

    /// Runs the cleanup functions registered with addCleanup. Repeatable:
    /// every registered function runs on each Core.shutdown; the list is
    /// kept so init/shutdown cycles keep working (addCleanup registers once).
    let runCleanups () =
        for cleanup in cleanups do cleanup ()

    let mutable private installed = false

    /// Installs the DllImport resolver of this assembly, once.
    let installResolver () =
        if not installed then
            try
                NativeLibrary.SetDllImportResolver(
                    Assembly.GetExecutingAssembly(),
                    DllImportResolver(resolve))
                installed <- true
            with :? InvalidOperationException ->
                // Another resolver was installed first; the default probing
                // still finds the library beside the program.
                // Mark installed so we do not retry on every call.
                installed <- true
