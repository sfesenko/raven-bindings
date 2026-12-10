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

(* The typed handles of the idiomatic API and the raw ids have the same
   representation: these are the way from one world to the other. *)
module Handle = struct
  external window_to_rid : Types.window -> Raven_common.Types.rid = "%identity"
  external window_of_rid : Raven_common.Types.rid -> Types.window = "%identity"
  external widget_to_rid : Types.widget -> Raven_common.Types.rid = "%identity"
  external widget_of_rid : Raven_common.Types.rid -> Types.widget = "%identity"
  external font_to_rid : Types.font -> Raven_common.Types.rid = "%identity"
  external font_of_rid : Raven_common.Types.rid -> Types.font = "%identity"
  external texture_to_rid : Types.texture -> Raven_common.Types.rid = "%identity"
  external texture_of_rid : Raven_common.Types.rid -> Types.texture = "%identity"
  external document_to_rid : Types.document -> Raven_common.Types.rid = "%identity"
  external document_of_rid : Raven_common.Types.rid -> Types.document = "%identity"
  external xml_node_to_rid : Types.xml_node -> Raven_common.Types.rid = "%identity"
  external xml_node_of_rid : Raven_common.Types.rid -> Types.xml_node = "%identity"
  external shader_to_rid : Types.shader -> Raven_common.Types.rid = "%identity"
  external shader_of_rid : Raven_common.Types.rid -> Types.shader = "%identity"
  external resource_to_rid : Types.resource -> Raven_common.Types.rid = "%identity"
  external resource_of_rid : Raven_common.Types.rid -> Types.resource = "%identity"
  external timer_to_rid : Types.timer -> Raven_common.Types.rid = "%identity"
  external timer_of_rid : Raven_common.Types.rid -> Types.timer = "%identity"

  let target_to_rid = function
    | Types.Window_target window -> window_to_rid window
    | Types.Widget_target widget -> widget_to_rid widget
end

(* Ctypes helpers: texts, function pointers, structure allocation. *)
module Helpers = Raven_common.Helpers

(* The Ctypes types, constants and structure descriptions of the C API. *)
module Types = Raven_common.Types
