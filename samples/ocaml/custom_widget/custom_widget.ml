let () =
  let test = Array.exists (( = ) "--test") Sys.argv in
  exit (Custom_widget_app.run ~test)
