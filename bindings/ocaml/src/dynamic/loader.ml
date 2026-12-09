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
        try Dl.dlopen ~filename:path ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL]
        with Dl.DL_error message -> open_first ((path ^ " (" ^ message ^ ")") :: tried) rest
  in
  open_first [] (candidates ())
