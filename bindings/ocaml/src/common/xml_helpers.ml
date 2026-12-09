(* XML helpers shared by the dynamic and static implementations. *)

open Types

module Make (C : sig
  val rwindow_create_from_xml : string -> Unsigned.size_t -> rid
  val rwidget_create_from_xml : string -> Unsigned.size_t -> rid
end) = struct
  let window_from_xml xml =
    C.rwindow_create_from_xml xml (Unsigned.Size_t.of_int (String.length xml))

  let widget_from_xml xml =
    C.rwidget_create_from_xml xml (Unsigned.Size_t.of_int (String.length xml))
end
