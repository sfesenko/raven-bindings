(* The raw C API: every public C function under its C name. *)
(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)

module Core = Raw_core
module Window = Raw_window
module Touch = Raw_touch
module Style = Raw_style
module Resources = Raw_resources
module Widget = Raw_widget
module Layout = Raw_layout
module Controls = Raw_controls
module Text_editor = Raw_text_editor
module Shell = Raw_shell
module Tools = Raw_tools
module Dialogs = Raw_dialogs
module Device = Raw_device
module Viewport = Raw_viewport
module Draw = Raw_draw
module Shader = Raw_shader
module Xml = Raw_xml
module Script = Raw_script
module Locale = Raw_locale
module Accessibility = Raw_accessibility
module Host = Raw_host
module Testing = Raw_testing

(* The typed handles of the idiomatic API and the raw ids: these are
   the way from one world to the other. [*_of_rid] stamps the current
   session epoch; [*_to_rid] decodes a current handle and gives
   [r_invalid_id] for a stale one instead of resurrecting it. *)
module Handle = struct
  let window_to_rid = Internal.window_to_rid
  let window_of_rid = Internal.window_of_rid
  let widget_to_rid = Internal.widget_to_rid
  let widget_of_rid = Internal.widget_of_rid
  let font_to_rid = Internal.font_to_rid
  let font_of_rid = Internal.font_of_rid
  let texture_to_rid = Internal.texture_to_rid
  let texture_of_rid = Internal.texture_of_rid
  let document_to_rid = Internal.document_to_rid
  let document_of_rid = Internal.document_of_rid
  let xml_node_to_rid = Internal.xml_node_to_rid
  let xml_node_of_rid = Internal.xml_node_of_rid
  let shader_to_rid = Internal.shader_to_rid
  let shader_of_rid = Internal.shader_of_rid
  let resource_to_rid = Internal.resource_to_rid
  let resource_of_rid = Internal.resource_of_rid
  let timer_to_rid = Internal.timer_to_rid
  let timer_of_rid = Internal.timer_of_rid
  let media_player_to_rid = Internal.media_player_to_rid
  let media_player_of_rid = Internal.media_player_of_rid

  let target_to_rid = function
    | Types.Window_target window -> window_to_rid window
    | Types.Widget_target widget -> widget_to_rid widget
end

(* Ctypes helpers: texts, function pointers, structure allocation. *)
module Helpers = Raven_common.Helpers

(* The Ctypes types, constants and structure descriptions of the C API. *)
module Types = Raven_common.Types
