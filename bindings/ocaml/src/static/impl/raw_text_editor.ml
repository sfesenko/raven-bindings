(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_text_editor_desc.Functions (Raven_static_text_editor_bindings)
  include Impl
end

include Raw

let rtext_editor_get_text editor =
  let result = Raw.rtext_editor_get_text editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_set_cursor editor ~line ~column =
  Raw.rtext_editor_set_cursor editor line column

let rtext_editor_get_cursor editor =
  let line_out = allocate int (0) in
  let column_out = allocate int (0) in
  Raw.rtext_editor_get_cursor editor line_out column_out;
  (!@line_out, !@column_out)

let rtext_editor_select editor ~from_line ~from_column ~to_line ~to_column =
  Raw.rtext_editor_select editor from_line from_column to_line to_column

let rtext_editor_get_selection editor =
  let from_line_out = allocate int (0) in
  let from_column_out = allocate int (0) in
  let to_line_out = allocate int (0) in
  let to_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_selection editor from_line_out from_column_out to_line_out to_column_out in
  (result, !@from_line_out, !@from_column_out, !@to_line_out, !@to_column_out)

let rtext_editor_get_selected_text editor =
  let result = Raw.rtext_editor_get_selected_text editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_add_cursor editor ~line ~column =
  Raw.rtext_editor_add_cursor editor line column

let rtext_editor_add_selection editor ~from_line ~from_column ~to_line ~to_column =
  Raw.rtext_editor_add_selection editor from_line from_column to_line to_column

let rtext_editor_get_cursor_at editor index =
  let line_out = allocate int (0) in
  let column_out = allocate int (0) in
  let anchor_line_out = allocate int (0) in
  let anchor_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_cursor_at editor index line_out column_out anchor_line_out anchor_column_out in
  (result, !@line_out, !@column_out, !@anchor_line_out, !@anchor_column_out)

let rtext_editor_set_font ~editor ~font size =
  Raw.rtext_editor_set_font editor font size

let rlanguage_get name =
  let desc_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_language_desc in
  let result = Raw.rlanguage_get name (addr desc_out) in
  (result, desc_out)

let rtext_editor_get_language editor =
  let result = Raw.rtext_editor_get_language editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_token editor ~line ~column =
  Raw.rtext_editor_get_token editor line column

let rtext_editor_add_completion_insert editor text ~detail ~insert =
  Raw.rtext_editor_add_completion_insert editor text detail insert

let rtext_editor_add_marker editor ~line ~from_column ~to_column ~kind message =
  Raw.rtext_editor_add_marker editor line from_column to_column kind message

let rtext_editor_get_search editor =
  let result = Raw.rtext_editor_get_search editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_search_error editor =
  let result = Raw.rtext_editor_get_search_error editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_match editor index =
  let line_out = allocate int (0) in
  let from_column_out = allocate int (0) in
  let to_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_match editor index line_out from_column_out to_column_out in
  (result, !@line_out, !@from_column_out, !@to_column_out)

let rtheme_set_token_color token ~r ~g ~b ~a =
  Raw.rtheme_set_token_color token r g b a

let rtheme_get_token_color token =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rtheme_get_token_color token r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rrich_text_editor_get_markdown editor =
  let result = Raw.rrich_text_editor_get_markdown editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_html editor =
  let result = Raw.rrich_text_editor_get_html editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_text editor =
  let result = Raw.rrich_text_editor_get_text editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_paragraph_text editor paragraph =
  let result = Raw.rrich_text_editor_get_paragraph_text editor paragraph in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_style_at editor ~paragraph ~offset =
  Raw.rrich_text_editor_get_style_at editor paragraph offset

let rrich_text_editor_set_selection editor ~anchor_paragraph ~anchor_offset ~caret_paragraph ~caret_offset =
  Raw.rrich_text_editor_set_selection editor anchor_paragraph anchor_offset caret_paragraph caret_offset

let rrich_text_editor_get_selection editor =
  let anchor_paragraph_out = allocate int (0) in
  let anchor_offset_out = allocate int (0) in
  let caret_paragraph_out = allocate int (0) in
  let caret_offset_out = allocate int (0) in
  Raw.rrich_text_editor_get_selection editor anchor_paragraph_out anchor_offset_out caret_paragraph_out caret_offset_out;
  (!@anchor_paragraph_out, !@anchor_offset_out, !@caret_paragraph_out, !@caret_offset_out)

let rrich_text_editor_get_selected_text editor =
  let result = Raw.rrich_text_editor_get_selected_text editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_set_font ~editor ~font size =
  Raw.rrich_text_editor_set_font editor font size
