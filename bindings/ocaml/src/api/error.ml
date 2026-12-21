type severity = Types.Severity.t

type t = {
  code : Types.Error.t;
  severity : severity;
  detail : string;
}

let get_last () =
  match Raw_core.rerror_get_last () with
  | code, detail, severity when code <> Types.Error.to_int Types.Error.No_error ->
      Some {
        code = Types.Error.of_int code;
        severity = Types.Severity.of_int severity;
        detail = Option.value ~default:"" detail;
      }
  | _ -> None

let invalid_value detail = {
  code = Types.Error.Error_invalid_value;
  severity = Types.Severity.Error;
  detail;
}

let invalid_handle detail = {
  code = Types.Error.Error_invalid_id;
  severity = Types.Severity.Error;
  detail;
}

let last_or what =
  match get_last () with
  | Some error -> error
  | None -> {
      code = Types.Error.Error_invalid_operation;
      severity = Types.Severity.Error;
      detail = what ^ " failed";
    }

let to_string error =
  let severity =
    match error.severity with
    | Types.Severity.Unknown value -> Printf.sprintf "S%d" value
    | known ->
        let value = Types.Severity.to_int known in
        let text = Raw_core.rseverity_to_string value in
        if text = "" || text = "RVN_SEVERITY_UNKNOWN" then
          Printf.sprintf "S%d" value
        else text
  in
  let code =
    match error.code with
    | Types.Error.Unknown value -> Printf.sprintf "E%d" value
    | known ->
        let value = Types.Error.to_int known in
        let text = Raw_core.rerror_to_string value in
        if text = "" || text = "RVN_ERROR_UNKNOWN" then
          Printf.sprintf "E%d" value
        else text
  in
  if error.detail = "" then severity ^ ": " ^ code
  else severity ^ ": " ^ code ^ " (" ^ error.detail ^ ")"

let set_callback handler =
  Raw_core.error_set_callback
    (Option.map
       (fun handler code severity detail ->
          handler {
            code = Types.Error.of_int code;
            severity = Types.Severity.of_int severity;
            detail;
          })
       handler)
