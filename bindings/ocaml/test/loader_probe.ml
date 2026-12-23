(* Loads the dynamic implementation and prints the native version. Used by
   loader_failure_test.sh with fake libraries to test loader diagnostics. *)
let () =
  print_endline (Raven.Core.get_version ())
