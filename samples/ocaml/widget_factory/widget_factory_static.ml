let () =
  Factory.run (Array.exists (( = ) "--test") Sys.argv) (Array.exists (( = ) "--bench") Sys.argv)
