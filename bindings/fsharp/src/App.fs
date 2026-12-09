namespace Raven

open System
open Raven.Types

/// Entry points of an application built on the typed API: starting Raven,
/// running the non-Elmish frame loop, and scoping a window to a function.
module App =

    /// Initializes Raven with [desc], runs [body], then always shuts Raven
    /// down. Returns the exit code of [body], or 1 when initialization fails
    /// or [body] throws.
    let run (desc: Core.InitDesc) (body: unit -> int) : int =
        match Core.init desc with
        | Error error ->
            eprintfn "raven: Core.init: %s" (Error.toString error)
            1
        | Ok () ->
            try
                try body ()
                with error ->
                    eprintfn "raven: App.run: %s" error.Message
                    1
            finally
                Core.shutdown ()

    /// Runs frames until Raven stops, then returns the exit code. Blocks until
    /// the last window is closed or Core.quit is called. This is the plain
    /// loop; Host.run owns the Elmish loop.
    let runLoop () : int =
        while Core.waitFrame -1.0 do
            ()
        Core.getExitCode()

    /// Creates a hidden window, runs [body] with it, then destroys the window
    /// and returns the result of [body]. Raven must already be initialized;
    /// intended for tests that need a window outside a run loop.
    let withWindow (body: Window -> 'T) : 'T =
        match Window.create "app.withWindow" 320 200 WindowFlags.Hidden with
        | Error error ->
            raise (InvalidOperationException(
                $"Raven could not create a window for App.withWindow: {Error.toString error}"))
        | Ok window ->
            try body window
            finally Window.destroy window

/// Subject-last wrappers over the typed API, so calls can be piped:
/// [widget |> Pipeline.Widget.setEnabled false].
module Pipeline =

    module Widget =

        /// [widget |> Pipeline.Widget.setEnabled false]
        let setEnabled (enabled: bool) (widget: Widget) : unit =
            Raven.Widget.setEnabled widget enabled

        /// [widget |> Pipeline.Widget.setVisible Visibility.Hidden]
        let setVisible (visibility: Visibility) (widget: Widget) : unit =
            Raven.Widget.setVisibility widget visibility

        /// [widget |> Pipeline.Widget.setName "ok.button"]
        let setName (name: string) (widget: Widget) : unit =
            Raven.Widget.setName widget name
