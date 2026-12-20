(* The idiomatic Controls module: the generated wrappers. *)
include Controls_generated

(** Alias of [tree_item_destroy], returning [unit]. *)
let tree_item_dispose item = tree_item_destroy item

(** Alias of [pdf_document_delete], returning [unit]. *)
let pdf_document_dispose document = pdf_document_delete document
