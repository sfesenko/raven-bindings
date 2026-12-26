(* Handles and typed constants of the idiomatic API.
   Generated from the C headers by tools/bindgen (Raven 0.3). *)

(** A window handle. *)
type window

(** A widget handle: every kind of widget Raven creates. *)
type widget

(** A font handle. *)
type font

(** A texture handle. *)
type texture

(** An XML document handle. *)
type document

(** An XML node handle. *)
type xml_node

(** A shader handle. *)
type shader

(** A resource that is none of the typed handles above: a tray or a
    PDF document. *)
type resource

(** A timer handle. *)
type timer

(** A media player handle. *)
type media_player

(** A window or a widget, for the APIs that accept either ([Widget.find],
    the test functions and an XML node that became a window). *)
type target =
  | Window_target of window
  | Widget_target of widget

val equal_window : window -> window -> bool
val hash_window : window -> int

val equal_widget : widget -> widget -> bool
val hash_widget : widget -> int

val equal_font : font -> font -> bool
val hash_font : font -> int

val equal_texture : texture -> texture -> bool
val hash_texture : texture -> int

val equal_document : document -> document -> bool
val hash_document : document -> int

val equal_xml_node : xml_node -> xml_node -> bool
val hash_xml_node : xml_node -> int

val equal_shader : shader -> shader -> bool
val hash_shader : shader -> int

val equal_resource : resource -> resource -> bool
val hash_resource : resource -> int

val equal_timer : timer -> timer -> bool
val hash_timer : timer -> int

val equal_media_player : media_player -> media_player -> bool
val hash_media_player : media_player -> int

module Backend : sig
  type t =
    | Default
    | Vulkan
    | Null
    | Custom
    | Webgl
    | Metal
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Error : sig
  type t =
    | No_error
    | Error_invalid_id
    | Error_invalid_enum
    | Error_invalid_value
    | Error_invalid_operation
    | Error_backend
    | Error_platform
    | Error_out_of_memory
    | Error_invalid_file_format
    | Error_file_not_found
    | Error_xml
    | Error_wrong_thread
    | Error_script
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Severity : sig
  type t =
    | Weak_warning
    | Warning
    | Error
    | Fatal
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module App_event : sig
  type t =
    | Will_pause
    | Did_pause
    | Will_resume
    | Did_resume
    | Low_memory
    | Will_terminate
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RWindowFlags: a bitmask. Combine two values with [( + )]. *)
module Window_flags : sig
  type t
  val default : t
  val no_resize : t
  val hidden : t
  val borderless : t
  val maximized : t
  val custom_header : t
  val transparent : t
  val splash_screen : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Picture_in_picture_corner : sig
  type t =
    | Bottom_right
    | Bottom_left
    | Top_right
    | Top_left
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Backdrop : sig
  type t =
    | None
    | Transparent
    | Blur
    | Acrylic
    | Mica
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Window_system : sig
  type t =
    | None
    | Win32
    | X11
    | Wayland
    | Cocoa
    | Emscripten
    | Android
    | Uikit
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Remember : sig
  type t =
    | Default
    | Always
    | Never
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Text_input_type : sig
  type t =
    | Text
    | Email
    | Number
    | Decimal
    | Phone
    | Url
    | Search
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Return_key : sig
  type t =
    | Default
    | Done
    | Go
    | Next
    | Search
    | Send
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Window_edge : sig
  type t =
    | Left
    | Right
    | Top
    | Bottom
    | Top_left
    | Top_right
    | Bottom_left
    | Bottom_right
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Mouse_button : sig
  type t =
    | Left
    | Right
    | Middle
    | X1
    | X2
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RModifier: a bitmask. Combine two values with [( + )]. *)
module Modifier : sig
  type t
  val shift : t
  val ctrl : t
  val alt : t
  val super : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Cursor : sig
  type t =
    | Arrow
    | Ibeam
    | Hand
    | Crosshair
    | Resize_h
    | Resize_v
    | Resize_nwse
    | Resize_nesw
    | Move
    | Not_allowed
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Key : sig
  type t =
    | Unknown_
    | Space
    | Apostrophe
    | Comma
    | Minus
    | Period
    | Slash
    | Value_0
    | Value_1
    | Value_2
    | Value_3
    | Value_4
    | Value_5
    | Value_6
    | Value_7
    | Value_8
    | Value_9
    | Semicolon
    | Equal
    | A
    | B
    | C
    | D
    | E
    | F
    | G
    | H
    | I
    | J
    | K
    | L
    | M
    | N
    | O
    | P
    | Q
    | R
    | S
    | T
    | U
    | V
    | W
    | X
    | Y
    | Z
    | Left_bracket
    | Backslash
    | Right_bracket
    | Grave
    | Escape
    | Enter
    | Tab
    | Backspace
    | Insert
    | Delete
    | Right
    | Left
    | Down
    | Up
    | Page_up
    | Page_down
    | Home
    | End
    | Caps_lock
    | Print_screen
    | Pause
    | F1
    | F2
    | F3
    | F4
    | F5
    | F6
    | F7
    | F8
    | F9
    | F10
    | F11
    | F12
    | Kp_0
    | Kp_1
    | Kp_2
    | Kp_3
    | Kp_4
    | Kp_5
    | Kp_6
    | Kp_7
    | Kp_8
    | Kp_9
    | Kp_decimal
    | Kp_divide
    | Kp_multiply
    | Kp_subtract
    | Kp_add
    | Kp_enter
    | Left_shift
    | Left_ctrl
    | Left_alt
    | Left_super
    | Right_shift
    | Right_ctrl
    | Right_alt
    | Right_super
    | Menu
    | Count
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Event_type : sig
  type t =
    | None
    | Mouse_move
    | Mouse_down
    | Mouse_up
    | Mouse_wheel
    | Mouse_enter
    | Mouse_leave
    | Key_down
    | Key_up
    | Text
    | Focus_gained
    | Focus_lost
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Drop_phase : sig
  type t =
    | Enter
    | Move
    | Leave
    | Dropped
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Drag_operation : sig
  type t =
    | None
    | Copy
    | Move
    | Link
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Touch_mode : sig
  type t =
    | Auto
    | Scroll
    | Mouse
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Touch_phase : sig
  type t =
    | Down
    | Move
    | Up
    | Cancel
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Pen_phase : sig
  type t =
    | Down
    | Move
    | Up
    | Hover
    | Leave
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RPenButton: a bitmask. Combine two values with [( + )]. *)
module Pen_button : sig
  type t
  val barrel : t
  val barrel2 : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Gesture_phase : sig
  type t =
    | Begin
    | Update
    | End
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Gesture_kind : sig
  type t =
    | Pinch
    | Swipe
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Gesture_device : sig
  type t =
    | Touchscreen
    | Trackpad
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Look : sig
  type t =
    | Raven_dark
    | Raven_light
    | Raven_glass_dark
    | Raven_glass_light
    | Raven_high_contrast_dark
    | Raven_high_contrast_light
    | Windows_dark
    | Windows_light
    | Macos_dark
    | Macos_light
    | Gnome_dark
    | Gnome_light
    | Native_dark
    | Native_light
    | Macos_glass_dark
    | Macos_glass_light
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Theme : sig
  type t =
    | Dark
    | Light
    | Glass_dark
    | Glass_light
    | High_contrast_dark
    | High_contrast_light
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Material : sig
  type t =
    | Solid
    | Glass
    | Frosted_glass
    | Tinted_glass
    | Default
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Color_role : sig
  type t =
    | Window
    | Panel
    | Border
    | Text
    | Text_disabled
    | Text_placeholder
    | Accent
    | Accent_hovered
    | Accent_pressed
    | Accent_text
    | Control
    | Control_hovered
    | Control_pressed
    | Control_border
    | Input
    | Focus
    | Selection
    | Row_hovered
    | Track
    | Handle
    | Handle_hovered
    | Separator
    | Header
    | Header_hovered
    | Tab_active
    | Popup
    | Popup_border
    | Shadow
    | Tooltip
    | Tooltip_text
    | Switch
    | Success
    | Warning
    | Danger
    | Link
    | Code
    | Search_match
    | Search_current
    | Spelling
    | Diff_added
    | Diff_removed
    | Diff_added_word
    | Diff_removed_word
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Metric : sig
  type t =
    | Font_size
    | Corner_radius
    | Border_width
    | Control_height
    | Padding_x
    | Padding_y
    | Spacing
    | Scrollbar_size
    | Row_height
    | Indent
    | Splitter_size
    | Check_size
    | Slider_handle_size
    | Popup_radius
    | Glass_frost
    | Glass_refraction
    | Glass_saturation
    | Glass_rim
    | Glass_shadow
    | Blur_radius
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Font_style : sig
  type t =
    | Regular
    | Bold
    | Italic
    | Bold_italic
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Filter_type : sig
  type t =
    | Linear
    | Nearest
    | Mipmap
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Widget_type : sig
  type t =
    | Vbox
    | Hbox
    | Grid
    | Uniform_grid
    | Overlay
    | Border
    | Size_box
    | Spacer
    | Scroll_box
    | Splitter
    | Wrap_box
    | Canvas
    | Switcher
    | Tab_view
    | Expander
    | Label
    | Button
    | Checkbox
    | Slider
    | Progressbar
    | Image
    | Text_input
    | Spin_box
    | Combo_box
    | Separator
    | List_view
    | Tree_view
    | Menu_bar
    | Menu
    | Menu_item
    | Viewport
    | Custom
    | Text_editor
    | Header_bar
    | Dock_area
    | Island
    | File_browser
    | Background_blur
    | Color_picker
    | Timeline
    | Node_graph
    | Tile_view
    | Block_editor
    | Table
    | Date_picker
    | Time_picker
    | Toast
    | Breadcrumb
    | Rating
    | Pagination
    | Plot
    | Pdf_view
    | Chart
    | Map_view
    | Carousel
    | System_web_view
    | Diff_view
    | Mermaid_view
    | Tree_table
    | Rich_text_editor
    | Video_view
    | Lottie_view
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Rh_align : sig
  type t =
    | Fill
    | Left
    | Center
    | Right
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Rv_align : sig
  type t =
    | Fill
    | Top
    | Center
    | Bottom
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Visibility : sig
  type t =
    | Visible
    | Hidden
    | Collapsed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Transition : sig
  type t =
    | None
    | Fade
    | Pop
    | Zoom
    | Fly_up
    | Fly_down
    | Fly_left
    | Fly_right
    | Drop
    | Slide_left
    | Slide_right
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Orientation : sig
  type t =
    | Horizontal
    | Vertical
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Blur_style : sig
  type t =
    | Plain
    | Frosted
    | Glass
    | Native
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Direction : sig
  type t =
    | Inherit
    | Ltr
    | Rtl
    | Auto
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Text_align : sig
  type t =
    | Left
    | Center
    | Right
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Toast_kind : sig
  type t =
    | Info
    | Success
    | Warning
    | Error
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Toast_queue : sig
  type t =
    | Replace
    | Sequence
    | Stack
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Button_style : sig
  type t =
    | Default
    | Primary
    | Flat
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Checkbox_style : sig
  type t =
    | Check
    | Radio
    | Switch
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Stretch : sig
  type t =
    | Fill
    | Fit
    | Cover
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Plot_axis : sig
  type t =
    | X
    | Y
    | X2
    | Y2
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Pdf_fit : sig
  type t =
    | Width
    | Page
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Pdf_status : sig
  type t =
    | Empty
    | Loaded
    | Needs_password
    | Error
    | Unavailable
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Pdf_font : sig
  type t =
    | Sans
    | Mono
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RPdfPaint: a bitmask. Combine two values with [( + )]. *)
module Pdf_paint : sig
  type t
  val fill : t
  val stroke : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

(** RPdfTextStyle: a bitmask. Combine two values with [( + )]. *)
module Pdf_text_style : sig
  type t
  val bold : t
  val italic : t
  val underline : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

(** RPdfPrintFlags: a bitmask. Combine two values with [( + )]. *)
module Pdf_print_flags : sig
  type t
  val pdf_print_no_dialog : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Map_tile_state : sig
  type t =
    | None
    | Pending
    | Loaded
    | Failed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Plot_scale : sig
  type t =
    | Linear
    | Log
    | Symlog
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Plot_line : sig
  type t =
    | Solid
    | Dashed
    | Dotted
    | Dash_dot
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Plot_marker : sig
  type t =
    | None
    | Circle
    | Square
    | Diamond
    | Triangle_up
    | Triangle_down
    | Cross
    | Plus
    | Asterisk
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Plot_legend : sig
  type t =
    | Hidden
    | Top_left
    | Top
    | Top_right
    | Right
    | Bottom_right
    | Bottom
    | Bottom_left
    | Left
    | Outside
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Chart_kind : sig
  type t =
    | Pie
    | Donut
    | Gauge
    | Heatmap
    | Sparkline
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module System_web_view_event : sig
  type t =
    | Navigated
    | Title
    | Loading
    | Loaded
    | Failed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Media_state : sig
  type t =
    | Empty
    | Loading
    | Paused
    | Playing
    | Ended
    | Error
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Media_event : sig
  type t =
    | State
    | Loaded
    | Time
    | Ended
    | Error
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Lottie_event : sig
  type t =
    | Complete
    | Loop
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Table_selection_mode : sig
  type t =
    | Single
    | Multiple
    | None
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Table_column_kind : sig
  type t =
    | Text
    | Check
    | Progress
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Date_selection_mode : sig
  type t =
    | Single
    | Range
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Syntax : sig
  type t =
    | None
    | Xml
    | C
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RLanguageFlags: a bitmask. Combine two values with [( + )]. *)
module Language_flags : sig
  type t
  val markup : t
  val style_sheet : t
  val nested_comments : t
  val char_literals : t
  val indent_on_colon : t
  val ignore_case : t
  val embeds : t
  val formatted_text : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Token : sig
  type t =
    | Text
    | Comment
    | String
    | Number
    | Keyword
    | Type
    | Function
    | Tag
    | Attribute
    | Punctuation
    | Directive
    | Heading
    | Strong
    | Emphasis
    | Link
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RSearchFlags: a bitmask. Combine two values with [( + )]. *)
module Search_flags : sig
  type t
  val match_case : t
  val whole_word : t
  val regex : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Marker_kind : sig
  type t =
    | Error
    | Warning
    | Info
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RRichTextStyle: a bitmask. Combine two values with [( + )]. *)
module Rich_text_style : sig
  type t
  val bold : t
  val italic : t
  val underline : t
  val strikethrough : t
  val code : t
  val link : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Rich_text_block : sig
  type t =
    | Paragraph
    | Heading_1
    | Heading_2
    | Heading_3
    | Bullet_list
    | Numbered_list
    | Quote
    | Code_block
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RHeaderButtons: a bitmask. Combine two values with [( + )]. *)
module Header_buttons : sig
  type t
  val no_buttons : t
  val close : t
  val minimize : t
  val maximize : t
  val all_buttons : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Taskbar_progress : sig
  type t =
    | None
    | Normal
    | Paused
    | Error
    | Indeterminate
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Dock_side : sig
  type t =
    | Left
    | Right
    | Top
    | Bottom
    | Tab
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Dock_float_mode : sig
  type t =
    | Window
    | In_window
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Visual_preset : sig
  type t =
    | Auto
    | Modern
    | Blueprint
    | Blender
    | Neon
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Timeline_item : sig
  type t =
    | None
    | Clip
    | Key
    | Marker
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Block_shape : sig
  type t =
    | Statement
    | Hat
    | Cap
    | C
    | Reporter
    | Boolean
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Block_place : sig
  type t =
    | Next
    | Body
    | Input
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Diff_view_mode : sig
  type t =
    | Unified
    | Split
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Diff_side : sig
  type t =
    | Left
    | Right
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Diff_row_kind : sig
  type t =
    | Same
    | Removed
    | Added
    | Changed
    | Fold
    | Hunk
    | File
    | Note
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RDiffFlags: a bitmask. Combine two values with [( + )]. *)
module Diff_flags : sig
  type t
  val trailing_space : t
  val space : t
  val case : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Mermaid_kind : sig
  type t =
    | None
    | Flowchart
    | Sequence
    | State
    | Pie
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Mermaid_fit : sig
  type t =
    | Width
    | None
    | Contain
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Notification_urgency : sig
  type t =
    | Low
    | Normal
    | Critical
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Notification_event : sig
  type t =
    | Activated
    | Action_invoked
    | Dismissed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RNotificationFeature: a bitmask. Combine two values with [( + )]. *)
module Notification_feature : sig
  type t
  val actions : t
  val replace : t
  val close : t
  val icon : t
  val activated : t
  val dismissed : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

(** RFileDialogFlags: a bitmask. Combine two values with [( + )]. *)
module File_dialog_flags : sig
  type t
  val multiple : t
  val raven : t
  val show_hidden : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module File_browser_mode : sig
  type t =
    | Open
    | Save
    | Folder
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Message_buttons : sig
  type t =
    | Ok
    | Ok_cancel
    | Yes_no
    | Yes_no_cancel
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Message_result : sig
  type t =
    | Cancel
    | Ok
    | Yes
    | No
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Permission : sig
  type t =
    | Camera
    | Notifications
    | Photos
    | Microphone
    | Location
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Permission_status : sig
  type t =
    | Unsupported
    | Not_asked
    | Granted
    | Limited
    | Denied
    | Blocked
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Device_result : sig
  type t =
    | Done
    | Cancelled
    | Denied
    | Unsupported
    | Busy
    | Failed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Haptic : sig
  type t =
    | Light
    | Medium
    | Heavy
    | Selection
    | Success
    | Warning
    | Error
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Device_request : sig
  type t =
    | Open_files
    | Save_file
    | Select_folder
    | Take_photo
    | Pick_photos
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Motion : sig
  type t =
    | Snappy
    | Smooth
    | Bouncy
    | Wobbly
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Effect : sig
  type t =
    | Aurora
    | Shimmer
    | Neon
    | Ripple
    | Plasma
    | Grain
    | Spotlight
    | Mesh
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

(** RShaderFlags: a bitmask. Combine two values with [( + )]. *)
module Shader_flags : sig
  type t
  val backdrop : t
  val animated : t
  val ( + ) : t -> t -> t
  val of_int : int -> t
  val to_int : t -> int
end

module Xml_value_type : sig
  type t =
    | Text
    | Bool
    | Number
    | Choice
    | Color
    | Action
    | File
    | Numbers
    | List
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Clock : sig
  type t =
    | Auto
    | Value_12_hour
    | Value_24_hour
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Color_filter : sig
  type t =
    | None
    | Protanopia
    | Deuteranopia
    | Tritanopia
    | Grayscale
    | Invert
    | Simulate_protanopia
    | Simulate_deuteranopia
    | Simulate_tritanopia
    | Simulate_achromatopsia
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Accessible_role : sig
  type t =
    | Auto
    | None
    | Window
    | Group
    | Text
    | Heading
    | Link
    | Button
    | Toggle_button
    | Checkbox
    | Radio_button
    | Slider
    | Progress_bar
    | Spin_button
    | Text_field
    | Document
    | Combo_box
    | List
    | List_item
    | Tree
    | Tree_item
    | Table
    | Menu_bar
    | Menu
    | Menu_item
    | Tab_list
    | Tab
    | Tab_panel
    | Toolbar
    | Status_bar
    | Dialog
    | Alert
    | Image
    | Canvas
    | Separator
    | Scroll_bar
    | Pane
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Host_service : sig
  type t =
    | Open_files
    | Save_file
    | Select_folder
    | Take_photo
    | Pick_photos
    | Share
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end

module Golden_status : sig
  type t =
    | Match
    | Updated
    | Mismatch
    | Size_mismatch
    | Missing
    | Failed
    | Unknown of int
  val of_int : int -> t
  val to_int : t -> int
end
