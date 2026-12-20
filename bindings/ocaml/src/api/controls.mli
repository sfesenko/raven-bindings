(* The idiomatic Controls module: the generated wrappers. *)
include module type of Controls_generated

(** [tree_item_dispose item] is [tree_item_destroy item]. *)
val tree_item_dispose : Types.widget -> unit

(** [pdf_document_dispose document] is [pdf_document_delete document]. *)
val pdf_document_dispose : Types.resource -> unit
