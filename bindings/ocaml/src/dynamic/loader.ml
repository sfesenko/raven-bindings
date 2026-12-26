(* Loads the Raven shared library once for the dynamic implementation. *)

let candidates () =
  let explicit = match Sys.getenv_opt "RAVEN_LIBRARY" with
    | Some path when path <> "" -> [path]
    | _ -> []
  in
  explicit @ ["raven.dll"; "libraven.dll"; "libraven.so";
              "libraven.so.0"; "libraven.dylib"]

let library =
  let rec open_first tried = function
    | [] ->
        failwith ("Raven library not found (set RAVEN_LIBRARY); tried:\n  "
                  ^ String.concat "\n  " (List.rev tried))
    | path :: rest ->
        try
          (path, Dl.dlopen ~filename:path ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL])
        with Dl.DL_error message -> open_first ((path ^ " (" ^ message ^ ")") :: tried) rest
  in
  let loaded_path, handle = open_first [] (candidates ()) in
  let version_address =
    try Dl.dlsym ~handle ~symbol:"Rget_version"
    with Dl.DL_error message ->
      failwith
        (Printf.sprintf
           "Raven library ABI mismatch: Rget_version() is missing in %s (%s); set RAVEN_LIBRARY to a matching libraven build"
           loaded_path message)
  in
  let expected =
    Printf.sprintf "%d.%d.%d"
      Raven_common.Types.raven_version_major
      Raven_common.Types.raven_version_minor
      Raven_common.Types.raven_version_patch
  in
  Raven_common.Helpers.validate_version
    ~expected ~api:Raven_common.Types.raven_api_version
    (Raven_common.Helpers.version_at version_address);
  handle
