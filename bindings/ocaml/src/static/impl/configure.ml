open Configurator.V1

let () =
  let configurator = create "raven-ocaml-static" in
  match Pkg_config.get configurator with
  | None ->
      failwith "raven-static: pkg-config was not found (set PKG_CONFIG or install pkgconf)"
  | Some pkg_config ->
      begin match Pkg_config.query pkg_config ~package:"raven" with
      | None ->
          failwith
            "raven-static: pkg-config cannot find raven; install Raven and set \
             PKG_CONFIG_PATH to <prefix>/lib/pkgconfig"
      | Some conf ->
          Flags.write_sexp "c_flags.sexp" conf.cflags;
          Flags.write_sexp "c_library_flags.sexp" conf.libs
      end
