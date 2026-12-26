(* Handles and typed constants of the idiomatic API.
   Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)

type window
type widget
type font
type texture
type document
type xml_node
type shader
type resource
type timer
type media_player
type target =
  | Window_target of window
  | Widget_target of widget

external window_to_packed : window -> int = "%identity"
let equal_window left right = window_to_packed left = window_to_packed right
let hash_window value = Hashtbl.hash (window_to_packed value)

external widget_to_packed : widget -> int = "%identity"
let equal_widget left right = widget_to_packed left = widget_to_packed right
let hash_widget value = Hashtbl.hash (widget_to_packed value)

external font_to_packed : font -> int = "%identity"
let equal_font left right = font_to_packed left = font_to_packed right
let hash_font value = Hashtbl.hash (font_to_packed value)

external texture_to_packed : texture -> int = "%identity"
let equal_texture left right = texture_to_packed left = texture_to_packed right
let hash_texture value = Hashtbl.hash (texture_to_packed value)

external document_to_packed : document -> int = "%identity"
let equal_document left right = document_to_packed left = document_to_packed right
let hash_document value = Hashtbl.hash (document_to_packed value)

external xml_node_to_packed : xml_node -> int = "%identity"
let equal_xml_node left right = xml_node_to_packed left = xml_node_to_packed right
let hash_xml_node value = Hashtbl.hash (xml_node_to_packed value)

external shader_to_packed : shader -> int = "%identity"
let equal_shader left right = shader_to_packed left = shader_to_packed right
let hash_shader value = Hashtbl.hash (shader_to_packed value)

external resource_to_packed : resource -> int = "%identity"
let equal_resource left right = resource_to_packed left = resource_to_packed right
let hash_resource value = Hashtbl.hash (resource_to_packed value)

external timer_to_packed : timer -> int = "%identity"
let equal_timer left right = timer_to_packed left = timer_to_packed right
let hash_timer value = Hashtbl.hash (timer_to_packed value)

external media_player_to_packed : media_player -> int = "%identity"
let equal_media_player left right = media_player_to_packed left = media_player_to_packed right
let hash_media_player value = Hashtbl.hash (media_player_to_packed value)

module Backend = struct
  type t =
    | Default
    | Vulkan
    | Null
    | Custom
    | Webgl
    | Metal
    | Unknown of int

  let of_int = function
    | 0 -> Default
    | 1 -> Vulkan
    | 2 -> Null
    | 3 -> Custom
    | 4 -> Webgl
    | 5 -> Metal
    | value -> Unknown value

  let to_int = function
    | Default -> 0
    | Vulkan -> 1
    | Null -> 2
    | Custom -> 3
    | Webgl -> 4
    | Metal -> 5
    | Unknown value -> value
end

module Error = struct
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

  let of_int = function
    | 112 -> No_error
    | 113 -> Error_invalid_id
    | 114 -> Error_invalid_enum
    | 115 -> Error_invalid_value
    | 116 -> Error_invalid_operation
    | 117 -> Error_backend
    | 118 -> Error_platform
    | 119 -> Error_out_of_memory
    | 120 -> Error_invalid_file_format
    | 121 -> Error_file_not_found
    | 122 -> Error_xml
    | 123 -> Error_wrong_thread
    | 124 -> Error_script
    | value -> Unknown value

  let to_int = function
    | No_error -> 112
    | Error_invalid_id -> 113
    | Error_invalid_enum -> 114
    | Error_invalid_value -> 115
    | Error_invalid_operation -> 116
    | Error_backend -> 117
    | Error_platform -> 118
    | Error_out_of_memory -> 119
    | Error_invalid_file_format -> 120
    | Error_file_not_found -> 121
    | Error_xml -> 122
    | Error_wrong_thread -> 123
    | Error_script -> 124
    | Unknown value -> value
end

module Severity = struct
  type t =
    | Weak_warning
    | Warning
    | Error
    | Fatal
    | Unknown of int

  let of_int = function
    | 128 -> Weak_warning
    | 129 -> Warning
    | 130 -> Error
    | 131 -> Fatal
    | value -> Unknown value

  let to_int = function
    | Weak_warning -> 128
    | Warning -> 129
    | Error -> 130
    | Fatal -> 131
    | Unknown value -> value
end

module App_event = struct
  type t =
    | Will_pause
    | Did_pause
    | Will_resume
    | Did_resume
    | Low_memory
    | Will_terminate
    | Unknown of int

  let of_int = function
    | 2944 -> Will_pause
    | 2945 -> Did_pause
    | 2946 -> Will_resume
    | 2947 -> Did_resume
    | 2948 -> Low_memory
    | 2949 -> Will_terminate
    | value -> Unknown value

  let to_int = function
    | Will_pause -> 2944
    | Did_pause -> 2945
    | Will_resume -> 2946
    | Did_resume -> 2947
    | Low_memory -> 2948
    | Will_terminate -> 2949
    | Unknown value -> value
end

module Window_flags = struct
  type t = int
  let default = 0
  let no_resize = 1
  let hidden = 2
  let borderless = 4
  let maximized = 8
  let custom_header = 16
  let transparent = 32
  let splash_screen = 64
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Picture_in_picture_corner = struct
  type t =
    | Bottom_right
    | Bottom_left
    | Top_right
    | Top_left
    | Unknown of int

  let of_int = function
    | 1920 -> Bottom_right
    | 1921 -> Bottom_left
    | 1922 -> Top_right
    | 1923 -> Top_left
    | value -> Unknown value

  let to_int = function
    | Bottom_right -> 1920
    | Bottom_left -> 1921
    | Top_right -> 1922
    | Top_left -> 1923
    | Unknown value -> value
end

module Backdrop = struct
  type t =
    | None
    | Transparent
    | Blur
    | Acrylic
    | Mica
    | Unknown of int

  let of_int = function
    | 1024 -> None
    | 1025 -> Transparent
    | 1026 -> Blur
    | 1027 -> Acrylic
    | 1028 -> Mica
    | value -> Unknown value

  let to_int = function
    | None -> 1024
    | Transparent -> 1025
    | Blur -> 1026
    | Acrylic -> 1027
    | Mica -> 1028
    | Unknown value -> value
end

module Window_system = struct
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

  let of_int = function
    | 144 -> None
    | 145 -> Win32
    | 146 -> X11
    | 147 -> Wayland
    | 148 -> Cocoa
    | 149 -> Emscripten
    | 150 -> Android
    | 151 -> Uikit
    | value -> Unknown value

  let to_int = function
    | None -> 144
    | Win32 -> 145
    | X11 -> 146
    | Wayland -> 147
    | Cocoa -> 148
    | Emscripten -> 149
    | Android -> 150
    | Uikit -> 151
    | Unknown value -> value
end

module Remember = struct
  type t =
    | Default
    | Always
    | Never
    | Unknown of int

  let of_int = function
    | 3344 -> Default
    | 3345 -> Always
    | 3346 -> Never
    | value -> Unknown value

  let to_int = function
    | Default -> 3344
    | Always -> 3345
    | Never -> 3346
    | Unknown value -> value
end

module Text_input_type = struct
  type t =
    | Text
    | Email
    | Number
    | Decimal
    | Phone
    | Url
    | Search
    | Unknown of int

  let of_int = function
    | 2912 -> Text
    | 2913 -> Email
    | 2914 -> Number
    | 2915 -> Decimal
    | 2916 -> Phone
    | 2917 -> Url
    | 2918 -> Search
    | value -> Unknown value

  let to_int = function
    | Text -> 2912
    | Email -> 2913
    | Number -> 2914
    | Decimal -> 2915
    | Phone -> 2916
    | Url -> 2917
    | Search -> 2918
    | Unknown value -> value
end

module Return_key = struct
  type t =
    | Default
    | Done
    | Go
    | Next
    | Search
    | Send
    | Unknown of int

  let of_int = function
    | 2928 -> Default
    | 2929 -> Done
    | 2930 -> Go
    | 2931 -> Next
    | 2932 -> Search
    | 2933 -> Send
    | value -> Unknown value

  let to_int = function
    | Default -> 2928
    | Done -> 2929
    | Go -> 2930
    | Next -> 2931
    | Search -> 2932
    | Send -> 2933
    | Unknown value -> value
end

module Window_edge = struct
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

  let of_int = function
    | 208 -> Left
    | 209 -> Right
    | 210 -> Top
    | 211 -> Bottom
    | 212 -> Top_left
    | 213 -> Top_right
    | 214 -> Bottom_left
    | 215 -> Bottom_right
    | value -> Unknown value

  let to_int = function
    | Left -> 208
    | Right -> 209
    | Top -> 210
    | Bottom -> 211
    | Top_left -> 212
    | Top_right -> 213
    | Bottom_left -> 214
    | Bottom_right -> 215
    | Unknown value -> value
end

module Mouse_button = struct
  type t =
    | Left
    | Right
    | Middle
    | X1
    | X2
    | Unknown of int

  let of_int = function
    | 0 -> Left
    | 1 -> Right
    | 2 -> Middle
    | 3 -> X1
    | 4 -> X2
    | value -> Unknown value

  let to_int = function
    | Left -> 0
    | Right -> 1
    | Middle -> 2
    | X1 -> 3
    | X2 -> 4
    | Unknown value -> value
end

module Modifier = struct
  type t = int
  let shift = 1
  let ctrl = 2
  let alt = 4
  let super = 8
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Cursor = struct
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

  let of_int = function
    | 176 -> Arrow
    | 177 -> Ibeam
    | 178 -> Hand
    | 179 -> Crosshair
    | 180 -> Resize_h
    | 181 -> Resize_v
    | 182 -> Resize_nwse
    | 183 -> Resize_nesw
    | 184 -> Move
    | 185 -> Not_allowed
    | 186 -> None
    | value -> Unknown value

  let to_int = function
    | Arrow -> 176
    | Ibeam -> 177
    | Hand -> 178
    | Crosshair -> 179
    | Resize_h -> 180
    | Resize_v -> 181
    | Resize_nwse -> 182
    | Resize_nesw -> 183
    | Move -> 184
    | Not_allowed -> 185
    | None -> 186
    | Unknown value -> value
end

module Key = struct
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

  let of_int = function
    | 0 -> Unknown_
    | 32 -> Space
    | 39 -> Apostrophe
    | 44 -> Comma
    | 45 -> Minus
    | 46 -> Period
    | 47 -> Slash
    | 48 -> Value_0
    | 49 -> Value_1
    | 50 -> Value_2
    | 51 -> Value_3
    | 52 -> Value_4
    | 53 -> Value_5
    | 54 -> Value_6
    | 55 -> Value_7
    | 56 -> Value_8
    | 57 -> Value_9
    | 59 -> Semicolon
    | 61 -> Equal
    | 65 -> A
    | 66 -> B
    | 67 -> C
    | 68 -> D
    | 69 -> E
    | 70 -> F
    | 71 -> G
    | 72 -> H
    | 73 -> I
    | 74 -> J
    | 75 -> K
    | 76 -> L
    | 77 -> M
    | 78 -> N
    | 79 -> O
    | 80 -> P
    | 81 -> Q
    | 82 -> R
    | 83 -> S
    | 84 -> T
    | 85 -> U
    | 86 -> V
    | 87 -> W
    | 88 -> X
    | 89 -> Y
    | 90 -> Z
    | 91 -> Left_bracket
    | 92 -> Backslash
    | 93 -> Right_bracket
    | 96 -> Grave
    | 256 -> Escape
    | 257 -> Enter
    | 258 -> Tab
    | 259 -> Backspace
    | 260 -> Insert
    | 261 -> Delete
    | 262 -> Right
    | 263 -> Left
    | 264 -> Down
    | 265 -> Up
    | 266 -> Page_up
    | 267 -> Page_down
    | 268 -> Home
    | 269 -> End
    | 270 -> Caps_lock
    | 271 -> Print_screen
    | 272 -> Pause
    | 273 -> F1
    | 274 -> F2
    | 275 -> F3
    | 276 -> F4
    | 277 -> F5
    | 278 -> F6
    | 279 -> F7
    | 280 -> F8
    | 281 -> F9
    | 282 -> F10
    | 283 -> F11
    | 284 -> F12
    | 285 -> Kp_0
    | 286 -> Kp_1
    | 287 -> Kp_2
    | 288 -> Kp_3
    | 289 -> Kp_4
    | 290 -> Kp_5
    | 291 -> Kp_6
    | 292 -> Kp_7
    | 293 -> Kp_8
    | 294 -> Kp_9
    | 295 -> Kp_decimal
    | 296 -> Kp_divide
    | 297 -> Kp_multiply
    | 298 -> Kp_subtract
    | 299 -> Kp_add
    | 300 -> Kp_enter
    | 301 -> Left_shift
    | 302 -> Left_ctrl
    | 303 -> Left_alt
    | 304 -> Left_super
    | 305 -> Right_shift
    | 306 -> Right_ctrl
    | 307 -> Right_alt
    | 308 -> Right_super
    | 309 -> Menu
    | 310 -> Count
    | value -> Unknown value

  let to_int = function
    | Unknown_ -> 0
    | Space -> 32
    | Apostrophe -> 39
    | Comma -> 44
    | Minus -> 45
    | Period -> 46
    | Slash -> 47
    | Value_0 -> 48
    | Value_1 -> 49
    | Value_2 -> 50
    | Value_3 -> 51
    | Value_4 -> 52
    | Value_5 -> 53
    | Value_6 -> 54
    | Value_7 -> 55
    | Value_8 -> 56
    | Value_9 -> 57
    | Semicolon -> 59
    | Equal -> 61
    | A -> 65
    | B -> 66
    | C -> 67
    | D -> 68
    | E -> 69
    | F -> 70
    | G -> 71
    | H -> 72
    | I -> 73
    | J -> 74
    | K -> 75
    | L -> 76
    | M -> 77
    | N -> 78
    | O -> 79
    | P -> 80
    | Q -> 81
    | R -> 82
    | S -> 83
    | T -> 84
    | U -> 85
    | V -> 86
    | W -> 87
    | X -> 88
    | Y -> 89
    | Z -> 90
    | Left_bracket -> 91
    | Backslash -> 92
    | Right_bracket -> 93
    | Grave -> 96
    | Escape -> 256
    | Enter -> 257
    | Tab -> 258
    | Backspace -> 259
    | Insert -> 260
    | Delete -> 261
    | Right -> 262
    | Left -> 263
    | Down -> 264
    | Up -> 265
    | Page_up -> 266
    | Page_down -> 267
    | Home -> 268
    | End -> 269
    | Caps_lock -> 270
    | Print_screen -> 271
    | Pause -> 272
    | F1 -> 273
    | F2 -> 274
    | F3 -> 275
    | F4 -> 276
    | F5 -> 277
    | F6 -> 278
    | F7 -> 279
    | F8 -> 280
    | F9 -> 281
    | F10 -> 282
    | F11 -> 283
    | F12 -> 284
    | Kp_0 -> 285
    | Kp_1 -> 286
    | Kp_2 -> 287
    | Kp_3 -> 288
    | Kp_4 -> 289
    | Kp_5 -> 290
    | Kp_6 -> 291
    | Kp_7 -> 292
    | Kp_8 -> 293
    | Kp_9 -> 294
    | Kp_decimal -> 295
    | Kp_divide -> 296
    | Kp_multiply -> 297
    | Kp_subtract -> 298
    | Kp_add -> 299
    | Kp_enter -> 300
    | Left_shift -> 301
    | Left_ctrl -> 302
    | Left_alt -> 303
    | Left_super -> 304
    | Right_shift -> 305
    | Right_ctrl -> 306
    | Right_alt -> 307
    | Right_super -> 308
    | Menu -> 309
    | Count -> 310
    | Unknown value -> value
end

module Event_type = struct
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

  let of_int = function
    | 192 -> None
    | 193 -> Mouse_move
    | 194 -> Mouse_down
    | 195 -> Mouse_up
    | 196 -> Mouse_wheel
    | 197 -> Mouse_enter
    | 198 -> Mouse_leave
    | 199 -> Key_down
    | 200 -> Key_up
    | 201 -> Text
    | 202 -> Focus_gained
    | 203 -> Focus_lost
    | value -> Unknown value

  let to_int = function
    | None -> 192
    | Mouse_move -> 193
    | Mouse_down -> 194
    | Mouse_up -> 195
    | Mouse_wheel -> 196
    | Mouse_enter -> 197
    | Mouse_leave -> 198
    | Key_down -> 199
    | Key_up -> 200
    | Text -> 201
    | Focus_gained -> 202
    | Focus_lost -> 203
    | Unknown value -> value
end

module Drop_phase = struct
  type t =
    | Enter
    | Move
    | Leave
    | Dropped
    | Unknown of int

  let of_int = function
    | 224 -> Enter
    | 225 -> Move
    | 226 -> Leave
    | 227 -> Dropped
    | value -> Unknown value

  let to_int = function
    | Enter -> 224
    | Move -> 225
    | Leave -> 226
    | Dropped -> 227
    | Unknown value -> value
end

module Drag_operation = struct
  type t =
    | None
    | Copy
    | Move
    | Link
    | Unknown of int

  let of_int = function
    | 0 -> None
    | 1 -> Copy
    | 2 -> Move
    | 4 -> Link
    | value -> Unknown value

  let to_int = function
    | None -> 0
    | Copy -> 1
    | Move -> 2
    | Link -> 4
    | Unknown value -> value
end

module Touch_mode = struct
  type t =
    | Auto
    | Scroll
    | Mouse
    | None
    | Unknown of int

  let of_int = function
    | 1152 -> Auto
    | 1153 -> Scroll
    | 1154 -> Mouse
    | 1155 -> None
    | value -> Unknown value

  let to_int = function
    | Auto -> 1152
    | Scroll -> 1153
    | Mouse -> 1154
    | None -> 1155
    | Unknown value -> value
end

module Touch_phase = struct
  type t =
    | Down
    | Move
    | Up
    | Cancel
    | Unknown of int

  let of_int = function
    | 1168 -> Down
    | 1169 -> Move
    | 1170 -> Up
    | 1171 -> Cancel
    | value -> Unknown value

  let to_int = function
    | Down -> 1168
    | Move -> 1169
    | Up -> 1170
    | Cancel -> 1171
    | Unknown value -> value
end

module Pen_phase = struct
  type t =
    | Down
    | Move
    | Up
    | Hover
    | Leave
    | Unknown of int

  let of_int = function
    | 1184 -> Down
    | 1185 -> Move
    | 1186 -> Up
    | 1187 -> Hover
    | 1188 -> Leave
    | value -> Unknown value

  let to_int = function
    | Down -> 1184
    | Move -> 1185
    | Up -> 1186
    | Hover -> 1187
    | Leave -> 1188
    | Unknown value -> value
end

module Pen_button = struct
  type t = int
  let barrel = 1
  let barrel2 = 2
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Gesture_phase = struct
  type t =
    | Begin
    | Update
    | End
    | Unknown of int

  let of_int = function
    | 1200 -> Begin
    | 1201 -> Update
    | 1202 -> End
    | value -> Unknown value

  let to_int = function
    | Begin -> 1200
    | Update -> 1201
    | End -> 1202
    | Unknown value -> value
end

module Gesture_kind = struct
  type t =
    | Pinch
    | Swipe
    | Unknown of int

  let of_int = function
    | 1216 -> Pinch
    | 1217 -> Swipe
    | value -> Unknown value

  let to_int = function
    | Pinch -> 1216
    | Swipe -> 1217
    | Unknown value -> value
end

module Gesture_device = struct
  type t =
    | Touchscreen
    | Trackpad
    | Unknown of int

  let of_int = function
    | 1232 -> Touchscreen
    | 1233 -> Trackpad
    | value -> Unknown value

  let to_int = function
    | Touchscreen -> 1232
    | Trackpad -> 1233
    | Unknown value -> value
end

module Look = struct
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

  let of_int = function
    | 224 -> Raven_dark
    | 225 -> Raven_light
    | 226 -> Raven_glass_dark
    | 227 -> Raven_glass_light
    | 228 -> Raven_high_contrast_dark
    | 229 -> Raven_high_contrast_light
    | 230 -> Windows_dark
    | 231 -> Windows_light
    | 232 -> Macos_dark
    | 233 -> Macos_light
    | 234 -> Gnome_dark
    | 235 -> Gnome_light
    | 236 -> Native_dark
    | 237 -> Native_light
    | 238 -> Macos_glass_dark
    | 239 -> Macos_glass_light
    | value -> Unknown value

  let to_int = function
    | Raven_dark -> 224
    | Raven_light -> 225
    | Raven_glass_dark -> 226
    | Raven_glass_light -> 227
    | Raven_high_contrast_dark -> 228
    | Raven_high_contrast_light -> 229
    | Windows_dark -> 230
    | Windows_light -> 231
    | Macos_dark -> 232
    | Macos_light -> 233
    | Gnome_dark -> 234
    | Gnome_light -> 235
    | Native_dark -> 236
    | Native_light -> 237
    | Macos_glass_dark -> 238
    | Macos_glass_light -> 239
    | Unknown value -> value
end

module Theme = struct
  type t =
    | Dark
    | Light
    | Glass_dark
    | Glass_light
    | High_contrast_dark
    | High_contrast_light
    | Unknown of int

  let of_int = function
    | 224 -> Dark
    | 225 -> Light
    | 226 -> Glass_dark
    | 227 -> Glass_light
    | 228 -> High_contrast_dark
    | 229 -> High_contrast_light
    | value -> Unknown value

  let to_int = function
    | Dark -> 224
    | Light -> 225
    | Glass_dark -> 226
    | Glass_light -> 227
    | High_contrast_dark -> 228
    | High_contrast_light -> 229
    | Unknown value -> value
end

module Material = struct
  type t =
    | Solid
    | Glass
    | Frosted_glass
    | Tinted_glass
    | Default
    | Unknown of int

  let of_int = function
    | 736 -> Solid
    | 737 -> Glass
    | 738 -> Frosted_glass
    | 739 -> Tinted_glass
    | 740 -> Default
    | value -> Unknown value

  let to_int = function
    | Solid -> 736
    | Glass -> 737
    | Frosted_glass -> 738
    | Tinted_glass -> 739
    | Default -> 740
    | Unknown value -> value
end

module Color_role = struct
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

  let of_int = function
    | 256 -> Window
    | 257 -> Panel
    | 258 -> Border
    | 259 -> Text
    | 260 -> Text_disabled
    | 261 -> Text_placeholder
    | 262 -> Accent
    | 263 -> Accent_hovered
    | 264 -> Accent_pressed
    | 265 -> Accent_text
    | 266 -> Control
    | 267 -> Control_hovered
    | 268 -> Control_pressed
    | 269 -> Control_border
    | 270 -> Input
    | 271 -> Focus
    | 272 -> Selection
    | 273 -> Row_hovered
    | 274 -> Track
    | 275 -> Handle
    | 276 -> Handle_hovered
    | 277 -> Separator
    | 278 -> Header
    | 279 -> Header_hovered
    | 280 -> Tab_active
    | 281 -> Popup
    | 282 -> Popup_border
    | 283 -> Shadow
    | 284 -> Tooltip
    | 285 -> Tooltip_text
    | 286 -> Switch
    | 287 -> Success
    | 288 -> Warning
    | 289 -> Danger
    | 290 -> Link
    | 291 -> Code
    | 292 -> Search_match
    | 293 -> Search_current
    | 294 -> Spelling
    | 295 -> Diff_added
    | 296 -> Diff_removed
    | 297 -> Diff_added_word
    | 298 -> Diff_removed_word
    | value -> Unknown value

  let to_int = function
    | Window -> 256
    | Panel -> 257
    | Border -> 258
    | Text -> 259
    | Text_disabled -> 260
    | Text_placeholder -> 261
    | Accent -> 262
    | Accent_hovered -> 263
    | Accent_pressed -> 264
    | Accent_text -> 265
    | Control -> 266
    | Control_hovered -> 267
    | Control_pressed -> 268
    | Control_border -> 269
    | Input -> 270
    | Focus -> 271
    | Selection -> 272
    | Row_hovered -> 273
    | Track -> 274
    | Handle -> 275
    | Handle_hovered -> 276
    | Separator -> 277
    | Header -> 278
    | Header_hovered -> 279
    | Tab_active -> 280
    | Popup -> 281
    | Popup_border -> 282
    | Shadow -> 283
    | Tooltip -> 284
    | Tooltip_text -> 285
    | Switch -> 286
    | Success -> 287
    | Warning -> 288
    | Danger -> 289
    | Link -> 290
    | Code -> 291
    | Search_match -> 292
    | Search_current -> 293
    | Spelling -> 294
    | Diff_added -> 295
    | Diff_removed -> 296
    | Diff_added_word -> 297
    | Diff_removed_word -> 298
    | Unknown value -> value
end

module Metric = struct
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

  let of_int = function
    | 320 -> Font_size
    | 321 -> Corner_radius
    | 322 -> Border_width
    | 323 -> Control_height
    | 324 -> Padding_x
    | 325 -> Padding_y
    | 326 -> Spacing
    | 327 -> Scrollbar_size
    | 328 -> Row_height
    | 329 -> Indent
    | 330 -> Splitter_size
    | 331 -> Check_size
    | 332 -> Slider_handle_size
    | 333 -> Popup_radius
    | 334 -> Glass_frost
    | 335 -> Glass_refraction
    | 336 -> Glass_saturation
    | 337 -> Glass_rim
    | 338 -> Glass_shadow
    | 339 -> Blur_radius
    | value -> Unknown value

  let to_int = function
    | Font_size -> 320
    | Corner_radius -> 321
    | Border_width -> 322
    | Control_height -> 323
    | Padding_x -> 324
    | Padding_y -> 325
    | Spacing -> 326
    | Scrollbar_size -> 327
    | Row_height -> 328
    | Indent -> 329
    | Splitter_size -> 330
    | Check_size -> 331
    | Slider_handle_size -> 332
    | Popup_radius -> 333
    | Glass_frost -> 334
    | Glass_refraction -> 335
    | Glass_saturation -> 336
    | Glass_rim -> 337
    | Glass_shadow -> 338
    | Blur_radius -> 339
    | Unknown value -> value
end

module Font_style = struct
  type t =
    | Regular
    | Bold
    | Italic
    | Bold_italic
    | Unknown of int

  let of_int = function
    | 1056 -> Regular
    | 1057 -> Bold
    | 1058 -> Italic
    | 1059 -> Bold_italic
    | value -> Unknown value

  let to_int = function
    | Regular -> 1056
    | Bold -> 1057
    | Italic -> 1058
    | Bold_italic -> 1059
    | Unknown value -> value
end

module Filter_type = struct
  type t =
    | Linear
    | Nearest
    | Mipmap
    | Unknown of int

  let of_int = function
    | 704 -> Linear
    | 705 -> Nearest
    | 706 -> Mipmap
    | value -> Unknown value

  let to_int = function
    | Linear -> 704
    | Nearest -> 705
    | Mipmap -> 706
    | Unknown value -> value
end

module Widget_type = struct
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

  let of_int = function
    | 512 -> Vbox
    | 513 -> Hbox
    | 514 -> Grid
    | 515 -> Uniform_grid
    | 516 -> Overlay
    | 517 -> Border
    | 518 -> Size_box
    | 519 -> Spacer
    | 520 -> Scroll_box
    | 521 -> Splitter
    | 522 -> Wrap_box
    | 523 -> Canvas
    | 524 -> Switcher
    | 525 -> Tab_view
    | 526 -> Expander
    | 527 -> Label
    | 528 -> Button
    | 529 -> Checkbox
    | 530 -> Slider
    | 531 -> Progressbar
    | 532 -> Image
    | 533 -> Text_input
    | 534 -> Spin_box
    | 535 -> Combo_box
    | 536 -> Separator
    | 537 -> List_view
    | 538 -> Tree_view
    | 539 -> Menu_bar
    | 540 -> Menu
    | 541 -> Menu_item
    | 542 -> Viewport
    | 543 -> Custom
    | 544 -> Text_editor
    | 545 -> Header_bar
    | 546 -> Dock_area
    | 547 -> Island
    | 548 -> File_browser
    | 549 -> Background_blur
    | 550 -> Color_picker
    | 551 -> Timeline
    | 552 -> Node_graph
    | 553 -> Tile_view
    | 554 -> Block_editor
    | 555 -> Table
    | 556 -> Date_picker
    | 557 -> Time_picker
    | 558 -> Toast
    | 559 -> Breadcrumb
    | 560 -> Rating
    | 561 -> Pagination
    | 562 -> Plot
    | 563 -> Pdf_view
    | 564 -> Chart
    | 565 -> Map_view
    | 566 -> Carousel
    | 567 -> System_web_view
    | 568 -> Diff_view
    | 569 -> Mermaid_view
    | 570 -> Tree_table
    | 571 -> Rich_text_editor
    | 572 -> Video_view
    | 573 -> Lottie_view
    | value -> Unknown value

  let to_int = function
    | Vbox -> 512
    | Hbox -> 513
    | Grid -> 514
    | Uniform_grid -> 515
    | Overlay -> 516
    | Border -> 517
    | Size_box -> 518
    | Spacer -> 519
    | Scroll_box -> 520
    | Splitter -> 521
    | Wrap_box -> 522
    | Canvas -> 523
    | Switcher -> 524
    | Tab_view -> 525
    | Expander -> 526
    | Label -> 527
    | Button -> 528
    | Checkbox -> 529
    | Slider -> 530
    | Progressbar -> 531
    | Image -> 532
    | Text_input -> 533
    | Spin_box -> 534
    | Combo_box -> 535
    | Separator -> 536
    | List_view -> 537
    | Tree_view -> 538
    | Menu_bar -> 539
    | Menu -> 540
    | Menu_item -> 541
    | Viewport -> 542
    | Custom -> 543
    | Text_editor -> 544
    | Header_bar -> 545
    | Dock_area -> 546
    | Island -> 547
    | File_browser -> 548
    | Background_blur -> 549
    | Color_picker -> 550
    | Timeline -> 551
    | Node_graph -> 552
    | Tile_view -> 553
    | Block_editor -> 554
    | Table -> 555
    | Date_picker -> 556
    | Time_picker -> 557
    | Toast -> 558
    | Breadcrumb -> 559
    | Rating -> 560
    | Pagination -> 561
    | Plot -> 562
    | Pdf_view -> 563
    | Chart -> 564
    | Map_view -> 565
    | Carousel -> 566
    | System_web_view -> 567
    | Diff_view -> 568
    | Mermaid_view -> 569
    | Tree_table -> 570
    | Rich_text_editor -> 571
    | Video_view -> 572
    | Lottie_view -> 573
    | Unknown value -> value
end

module Rh_align = struct
  type t =
    | Fill
    | Left
    | Center
    | Right
    | Unknown of int

  let of_int = function
    | 576 -> Fill
    | 577 -> Left
    | 578 -> Center
    | 579 -> Right
    | value -> Unknown value

  let to_int = function
    | Fill -> 576
    | Left -> 577
    | Center -> 578
    | Right -> 579
    | Unknown value -> value
end

module Rv_align = struct
  type t =
    | Fill
    | Top
    | Center
    | Bottom
    | Unknown of int

  let of_int = function
    | 592 -> Fill
    | 593 -> Top
    | 594 -> Center
    | 595 -> Bottom
    | value -> Unknown value

  let to_int = function
    | Fill -> 592
    | Top -> 593
    | Center -> 594
    | Bottom -> 595
    | Unknown value -> value
end

module Visibility = struct
  type t =
    | Visible
    | Hidden
    | Collapsed
    | Unknown of int

  let of_int = function
    | 608 -> Visible
    | 609 -> Hidden
    | 610 -> Collapsed
    | value -> Unknown value

  let to_int = function
    | Visible -> 608
    | Hidden -> 609
    | Collapsed -> 610
    | Unknown value -> value
end

module Transition = struct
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

  let of_int = function
    | 768 -> None
    | 769 -> Fade
    | 770 -> Pop
    | 771 -> Zoom
    | 772 -> Fly_up
    | 773 -> Fly_down
    | 774 -> Fly_left
    | 775 -> Fly_right
    | 776 -> Drop
    | 777 -> Slide_left
    | 778 -> Slide_right
    | value -> Unknown value

  let to_int = function
    | None -> 768
    | Fade -> 769
    | Pop -> 770
    | Zoom -> 771
    | Fly_up -> 772
    | Fly_down -> 773
    | Fly_left -> 774
    | Fly_right -> 775
    | Drop -> 776
    | Slide_left -> 777
    | Slide_right -> 778
    | Unknown value -> value
end

module Orientation = struct
  type t =
    | Horizontal
    | Vertical
    | Unknown of int

  let of_int = function
    | 624 -> Horizontal
    | 625 -> Vertical
    | value -> Unknown value

  let to_int = function
    | Horizontal -> 624
    | Vertical -> 625
    | Unknown value -> value
end

module Blur_style = struct
  type t =
    | Plain
    | Frosted
    | Glass
    | Native
    | Unknown of int

  let of_int = function
    | 1088 -> Plain
    | 1089 -> Frosted
    | 1090 -> Glass
    | 1091 -> Native
    | value -> Unknown value

  let to_int = function
    | Plain -> 1088
    | Frosted -> 1089
    | Glass -> 1090
    | Native -> 1091
    | Unknown value -> value
end

module Direction = struct
  type t =
    | Inherit
    | Ltr
    | Rtl
    | Auto
    | Unknown of int

  let of_int = function
    | 0 -> Inherit
    | 1824 -> Ltr
    | 1825 -> Rtl
    | 1826 -> Auto
    | value -> Unknown value

  let to_int = function
    | Inherit -> 0
    | Ltr -> 1824
    | Rtl -> 1825
    | Auto -> 1826
    | Unknown value -> value
end

module Text_align = struct
  type t =
    | Left
    | Center
    | Right
    | Unknown of int

  let of_int = function
    | 640 -> Left
    | 641 -> Center
    | 642 -> Right
    | value -> Unknown value

  let to_int = function
    | Left -> 640
    | Center -> 641
    | Right -> 642
    | Unknown value -> value
end

module Toast_kind = struct
  type t =
    | Info
    | Success
    | Warning
    | Error
    | Unknown of int

  let of_int = function
    | 1248 -> Info
    | 1249 -> Success
    | 1250 -> Warning
    | 1251 -> Error
    | value -> Unknown value

  let to_int = function
    | Info -> 1248
    | Success -> 1249
    | Warning -> 1250
    | Error -> 1251
    | Unknown value -> value
end

module Toast_queue = struct
  type t =
    | Replace
    | Sequence
    | Stack
    | Unknown of int

  let of_int = function
    | 1280 -> Replace
    | 1281 -> Sequence
    | 1282 -> Stack
    | value -> Unknown value

  let to_int = function
    | Replace -> 1280
    | Sequence -> 1281
    | Stack -> 1282
    | Unknown value -> value
end

module Button_style = struct
  type t =
    | Default
    | Primary
    | Flat
    | Unknown of int

  let of_int = function
    | 656 -> Default
    | 657 -> Primary
    | 658 -> Flat
    | value -> Unknown value

  let to_int = function
    | Default -> 656
    | Primary -> 657
    | Flat -> 658
    | Unknown value -> value
end

module Checkbox_style = struct
  type t =
    | Check
    | Radio
    | Switch
    | Unknown of int

  let of_int = function
    | 672 -> Check
    | 673 -> Radio
    | 674 -> Switch
    | value -> Unknown value

  let to_int = function
    | Check -> 672
    | Radio -> 673
    | Switch -> 674
    | Unknown value -> value
end

module Stretch = struct
  type t =
    | Fill
    | Fit
    | Cover
    | None
    | Unknown of int

  let of_int = function
    | 688 -> Fill
    | 689 -> Fit
    | 690 -> Cover
    | 691 -> None
    | value -> Unknown value

  let to_int = function
    | Fill -> 688
    | Fit -> 689
    | Cover -> 690
    | None -> 691
    | Unknown value -> value
end

module Plot_axis = struct
  type t =
    | X
    | Y
    | X2
    | Y2
    | Unknown of int

  let of_int = function
    | 1312 -> X
    | 1313 -> Y
    | 1314 -> X2
    | 1315 -> Y2
    | value -> Unknown value

  let to_int = function
    | X -> 1312
    | Y -> 1313
    | X2 -> 1314
    | Y2 -> 1315
    | Unknown value -> value
end

module Pdf_fit = struct
  type t =
    | Width
    | Page
    | None
    | Unknown of int

  let of_int = function
    | 1472 -> Width
    | 1473 -> Page
    | 1474 -> None
    | value -> Unknown value

  let to_int = function
    | Width -> 1472
    | Page -> 1473
    | None -> 1474
    | Unknown value -> value
end

module Pdf_status = struct
  type t =
    | Empty
    | Loaded
    | Needs_password
    | Error
    | Unavailable
    | Unknown of int

  let of_int = function
    | 1488 -> Empty
    | 1489 -> Loaded
    | 1490 -> Needs_password
    | 1491 -> Error
    | 1492 -> Unavailable
    | value -> Unknown value

  let to_int = function
    | Empty -> 1488
    | Loaded -> 1489
    | Needs_password -> 1490
    | Error -> 1491
    | Unavailable -> 1492
    | Unknown value -> value
end

module Pdf_font = struct
  type t =
    | Sans
    | Mono
    | Unknown of int

  let of_int = function
    | 0 -> Sans
    | 1 -> Mono
    | value -> Unknown value

  let to_int = function
    | Sans -> 0
    | Mono -> 1
    | Unknown value -> value
end

module Pdf_paint = struct
  type t = int
  let fill = 1
  let stroke = 2
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Pdf_text_style = struct
  type t = int
  let bold = 1
  let italic = 2
  let underline = 4
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Pdf_print_flags = struct
  type t = int
  let pdf_print_no_dialog = 1
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Map_tile_state = struct
  type t =
    | None
    | Pending
    | Loaded
    | Failed
    | Unknown of int

  let of_int = function
    | 1536 -> None
    | 1537 -> Pending
    | 1538 -> Loaded
    | 1539 -> Failed
    | value -> Unknown value

  let to_int = function
    | None -> 1536
    | Pending -> 1537
    | Loaded -> 1538
    | Failed -> 1539
    | Unknown value -> value
end

module Plot_scale = struct
  type t =
    | Linear
    | Log
    | Symlog
    | Unknown of int

  let of_int = function
    | 1328 -> Linear
    | 1329 -> Log
    | 1330 -> Symlog
    | value -> Unknown value

  let to_int = function
    | Linear -> 1328
    | Log -> 1329
    | Symlog -> 1330
    | Unknown value -> value
end

module Plot_line = struct
  type t =
    | Solid
    | Dashed
    | Dotted
    | Dash_dot
    | None
    | Unknown of int

  let of_int = function
    | 1344 -> Solid
    | 1345 -> Dashed
    | 1346 -> Dotted
    | 1347 -> Dash_dot
    | 1348 -> None
    | value -> Unknown value

  let to_int = function
    | Solid -> 1344
    | Dashed -> 1345
    | Dotted -> 1346
    | Dash_dot -> 1347
    | None -> 1348
    | Unknown value -> value
end

module Plot_marker = struct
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

  let of_int = function
    | 1360 -> None
    | 1361 -> Circle
    | 1362 -> Square
    | 1363 -> Diamond
    | 1364 -> Triangle_up
    | 1365 -> Triangle_down
    | 1366 -> Cross
    | 1367 -> Plus
    | 1368 -> Asterisk
    | value -> Unknown value

  let to_int = function
    | None -> 1360
    | Circle -> 1361
    | Square -> 1362
    | Diamond -> 1363
    | Triangle_up -> 1364
    | Triangle_down -> 1365
    | Cross -> 1366
    | Plus -> 1367
    | Asterisk -> 1368
    | Unknown value -> value
end

module Plot_legend = struct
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

  let of_int = function
    | 1376 -> Hidden
    | 1377 -> Top_left
    | 1378 -> Top
    | 1379 -> Top_right
    | 1380 -> Right
    | 1381 -> Bottom_right
    | 1382 -> Bottom
    | 1383 -> Bottom_left
    | 1384 -> Left
    | 1385 -> Outside
    | value -> Unknown value

  let to_int = function
    | Hidden -> 1376
    | Top_left -> 1377
    | Top -> 1378
    | Top_right -> 1379
    | Right -> 1380
    | Bottom_right -> 1381
    | Bottom -> 1382
    | Bottom_left -> 1383
    | Left -> 1384
    | Outside -> 1385
    | Unknown value -> value
end

module Chart_kind = struct
  type t =
    | Pie
    | Donut
    | Gauge
    | Heatmap
    | Sparkline
    | Unknown of int

  let of_int = function
    | 1424 -> Pie
    | 1425 -> Donut
    | 1426 -> Gauge
    | 1427 -> Heatmap
    | 1428 -> Sparkline
    | value -> Unknown value

  let to_int = function
    | Pie -> 1424
    | Donut -> 1425
    | Gauge -> 1426
    | Heatmap -> 1427
    | Sparkline -> 1428
    | Unknown value -> value
end

module System_web_view_event = struct
  type t =
    | Navigated
    | Title
    | Loading
    | Loaded
    | Failed
    | Unknown of int

  let of_int = function
    | 2960 -> Navigated
    | 2961 -> Title
    | 2962 -> Loading
    | 2963 -> Loaded
    | 2964 -> Failed
    | value -> Unknown value

  let to_int = function
    | Navigated -> 2960
    | Title -> 2961
    | Loading -> 2962
    | Loaded -> 2963
    | Failed -> 2964
    | Unknown value -> value
end

module Media_state = struct
  type t =
    | Empty
    | Loading
    | Paused
    | Playing
    | Ended
    | Error
    | Unknown of int

  let of_int = function
    | 3280 -> Empty
    | 3281 -> Loading
    | 3282 -> Paused
    | 3283 -> Playing
    | 3284 -> Ended
    | 3285 -> Error
    | value -> Unknown value

  let to_int = function
    | Empty -> 3280
    | Loading -> 3281
    | Paused -> 3282
    | Playing -> 3283
    | Ended -> 3284
    | Error -> 3285
    | Unknown value -> value
end

module Media_event = struct
  type t =
    | State
    | Loaded
    | Time
    | Ended
    | Error
    | Unknown of int

  let of_int = function
    | 3288 -> State
    | 3289 -> Loaded
    | 3290 -> Time
    | 3291 -> Ended
    | 3292 -> Error
    | value -> Unknown value

  let to_int = function
    | State -> 3288
    | Loaded -> 3289
    | Time -> 3290
    | Ended -> 3291
    | Error -> 3292
    | Unknown value -> value
end

module Lottie_event = struct
  type t =
    | Complete
    | Loop
    | Unknown of int

  let of_int = function
    | 3712 -> Complete
    | 3713 -> Loop
    | value -> Unknown value

  let to_int = function
    | Complete -> 3712
    | Loop -> 3713
    | Unknown value -> value
end

module Table_selection_mode = struct
  type t =
    | Single
    | Multiple
    | None
    | Unknown of int

  let of_int = function
    | 3008 -> Single
    | 3009 -> Multiple
    | 3010 -> None
    | value -> Unknown value

  let to_int = function
    | Single -> 3008
    | Multiple -> 3009
    | None -> 3010
    | Unknown value -> value
end

module Table_column_kind = struct
  type t =
    | Text
    | Check
    | Progress
    | Unknown of int

  let of_int = function
    | 3024 -> Text
    | 3025 -> Check
    | 3026 -> Progress
    | value -> Unknown value

  let to_int = function
    | Text -> 3024
    | Check -> 3025
    | Progress -> 3026
    | Unknown value -> value
end

module Date_selection_mode = struct
  type t =
    | Single
    | Range
    | Unknown of int

  let of_int = function
    | 3328 -> Single
    | 3329 -> Range
    | value -> Unknown value

  let to_int = function
    | Single -> 3328
    | Range -> 3329
    | Unknown value -> value
end

module Syntax = struct
  type t =
    | None
    | Xml
    | C
    | Unknown of int

  let of_int = function
    | 832 -> None
    | 833 -> Xml
    | 834 -> C
    | value -> Unknown value

  let to_int = function
    | None -> 832
    | Xml -> 833
    | C -> 834
    | Unknown value -> value
end

module Language_flags = struct
  type t = int
  let markup = 1
  let style_sheet = 2
  let nested_comments = 4
  let char_literals = 8
  let indent_on_colon = 16
  let ignore_case = 32
  let embeds = 64
  let formatted_text = 128
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Token = struct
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

  let of_int = function
    | 928 -> Text
    | 929 -> Comment
    | 930 -> String
    | 931 -> Number
    | 932 -> Keyword
    | 933 -> Type
    | 934 -> Function
    | 935 -> Tag
    | 936 -> Attribute
    | 937 -> Punctuation
    | 938 -> Directive
    | 939 -> Heading
    | 940 -> Strong
    | 941 -> Emphasis
    | 942 -> Link
    | value -> Unknown value

  let to_int = function
    | Text -> 928
    | Comment -> 929
    | String -> 930
    | Number -> 931
    | Keyword -> 932
    | Type -> 933
    | Function -> 934
    | Tag -> 935
    | Attribute -> 936
    | Punctuation -> 937
    | Directive -> 938
    | Heading -> 939
    | Strong -> 940
    | Emphasis -> 941
    | Link -> 942
    | Unknown value -> value
end

module Search_flags = struct
  type t = int
  let match_case = 1
  let whole_word = 2
  let regex = 4
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Marker_kind = struct
  type t =
    | Error
    | Warning
    | Info
    | Unknown of int

  let of_int = function
    | 848 -> Error
    | 849 -> Warning
    | 850 -> Info
    | value -> Unknown value

  let to_int = function
    | Error -> 848
    | Warning -> 849
    | Info -> 850
    | Unknown value -> value
end

module Rich_text_style = struct
  type t = int
  let bold = 1
  let italic = 2
  let underline = 4
  let strikethrough = 8
  let code = 16
  let link = 32
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Rich_text_block = struct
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

  let of_int = function
    | 3264 -> Paragraph
    | 3265 -> Heading_1
    | 3266 -> Heading_2
    | 3267 -> Heading_3
    | 3268 -> Bullet_list
    | 3269 -> Numbered_list
    | 3270 -> Quote
    | 3271 -> Code_block
    | value -> Unknown value

  let to_int = function
    | Paragraph -> 3264
    | Heading_1 -> 3265
    | Heading_2 -> 3266
    | Heading_3 -> 3267
    | Bullet_list -> 3268
    | Numbered_list -> 3269
    | Quote -> 3270
    | Code_block -> 3271
    | Unknown value -> value
end

module Header_buttons = struct
  type t = int
  let no_buttons = 0
  let close = 1
  let minimize = 2
  let maximize = 4
  let all_buttons = 7
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Taskbar_progress = struct
  type t =
    | None
    | Normal
    | Paused
    | Error
    | Indeterminate
    | Unknown of int

  let of_int = function
    | 1952 -> None
    | 1953 -> Normal
    | 1954 -> Paused
    | 1955 -> Error
    | 1956 -> Indeterminate
    | value -> Unknown value

  let to_int = function
    | None -> 1952
    | Normal -> 1953
    | Paused -> 1954
    | Error -> 1955
    | Indeterminate -> 1956
    | Unknown value -> value
end

module Dock_side = struct
  type t =
    | Left
    | Right
    | Top
    | Bottom
    | Tab
    | Unknown of int

  let of_int = function
    | 864 -> Left
    | 865 -> Right
    | 866 -> Top
    | 867 -> Bottom
    | 868 -> Tab
    | value -> Unknown value

  let to_int = function
    | Left -> 864
    | Right -> 865
    | Top -> 866
    | Bottom -> 867
    | Tab -> 868
    | Unknown value -> value
end

module Dock_float_mode = struct
  type t =
    | Window
    | In_window
    | Unknown of int

  let of_int = function
    | 0 -> Window
    | 1 -> In_window
    | value -> Unknown value

  let to_int = function
    | Window -> 0
    | In_window -> 1
    | Unknown value -> value
end

module Visual_preset = struct
  type t =
    | Auto
    | Modern
    | Blueprint
    | Blender
    | Neon
    | Unknown of int

  let of_int = function
    | 1296 -> Auto
    | 1297 -> Modern
    | 1298 -> Blueprint
    | 1299 -> Blender
    | 1300 -> Neon
    | value -> Unknown value

  let to_int = function
    | Auto -> 1296
    | Modern -> 1297
    | Blueprint -> 1298
    | Blender -> 1299
    | Neon -> 1300
    | Unknown value -> value
end

module Timeline_item = struct
  type t =
    | None
    | Clip
    | Key
    | Marker
    | Unknown of int

  let of_int = function
    | 1120 -> None
    | 1121 -> Clip
    | 1122 -> Key
    | 1123 -> Marker
    | value -> Unknown value

  let to_int = function
    | None -> 1120
    | Clip -> 1121
    | Key -> 1122
    | Marker -> 1123
    | Unknown value -> value
end

module Block_shape = struct
  type t =
    | Statement
    | Hat
    | Cap
    | C
    | Reporter
    | Boolean
    | Unknown of int

  let of_int = function
    | 1792 -> Statement
    | 1793 -> Hat
    | 1794 -> Cap
    | 1795 -> C
    | 1796 -> Reporter
    | 1797 -> Boolean
    | value -> Unknown value

  let to_int = function
    | Statement -> 1792
    | Hat -> 1793
    | Cap -> 1794
    | C -> 1795
    | Reporter -> 1796
    | Boolean -> 1797
    | Unknown value -> value
end

module Block_place = struct
  type t =
    | Next
    | Body
    | Input
    | Unknown of int

  let of_int = function
    | 1808 -> Next
    | 1809 -> Body
    | 1810 -> Input
    | value -> Unknown value

  let to_int = function
    | Next -> 1808
    | Body -> 1809
    | Input -> 1810
    | Unknown value -> value
end

module Diff_view_mode = struct
  type t =
    | Unified
    | Split
    | Unknown of int

  let of_int = function
    | 3152 -> Unified
    | 3153 -> Split
    | value -> Unknown value

  let to_int = function
    | Unified -> 3152
    | Split -> 3153
    | Unknown value -> value
end

module Diff_side = struct
  type t =
    | Left
    | Right
    | Unknown of int

  let of_int = function
    | 3156 -> Left
    | 3157 -> Right
    | value -> Unknown value

  let to_int = function
    | Left -> 3156
    | Right -> 3157
    | Unknown value -> value
end

module Diff_row_kind = struct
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

  let of_int = function
    | 3160 -> Same
    | 3161 -> Removed
    | 3162 -> Added
    | 3163 -> Changed
    | 3164 -> Fold
    | 3165 -> Hunk
    | 3166 -> File
    | 3167 -> Note
    | value -> Unknown value

  let to_int = function
    | Same -> 3160
    | Removed -> 3161
    | Added -> 3162
    | Changed -> 3163
    | Fold -> 3164
    | Hunk -> 3165
    | File -> 3166
    | Note -> 3167
    | Unknown value -> value
end

module Diff_flags = struct
  type t = int
  let trailing_space = 1
  let space = 2
  let case = 4
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Mermaid_kind = struct
  type t =
    | None
    | Flowchart
    | Sequence
    | State
    | Pie
    | Unknown of int

  let of_int = function
    | 3312 -> None
    | 3313 -> Flowchart
    | 3314 -> Sequence
    | 3315 -> State
    | 3316 -> Pie
    | value -> Unknown value

  let to_int = function
    | None -> 3312
    | Flowchart -> 3313
    | Sequence -> 3314
    | State -> 3315
    | Pie -> 3316
    | Unknown value -> value
end

module Mermaid_fit = struct
  type t =
    | Width
    | None
    | Contain
    | Unknown of int

  let of_int = function
    | 3320 -> Width
    | 3321 -> None
    | 3322 -> Contain
    | value -> Unknown value

  let to_int = function
    | Width -> 3320
    | None -> 3321
    | Contain -> 3322
    | Unknown value -> value
end

module Notification_urgency = struct
  type t =
    | Low
    | Normal
    | Critical
    | Unknown of int

  let of_int = function
    | 1264 -> Low
    | 1265 -> Normal
    | 1266 -> Critical
    | value -> Unknown value

  let to_int = function
    | Low -> 1264
    | Normal -> 1265
    | Critical -> 1266
    | Unknown value -> value
end

module Notification_event = struct
  type t =
    | Activated
    | Action_invoked
    | Dismissed
    | Unknown of int

  let of_int = function
    | 3104 -> Activated
    | 3105 -> Action_invoked
    | 3106 -> Dismissed
    | value -> Unknown value

  let to_int = function
    | Activated -> 3104
    | Action_invoked -> 3105
    | Dismissed -> 3106
    | Unknown value -> value
end

module Notification_feature = struct
  type t = int
  let actions = 1
  let replace = 2
  let close = 4
  let icon = 8
  let activated = 16
  let dismissed = 32
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module File_dialog_flags = struct
  type t = int
  let multiple = 1
  let raven = 2
  let show_hidden = 4
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module File_browser_mode = struct
  type t =
    | Open
    | Save
    | Folder
    | Unknown of int

  let of_int = function
    | 896 -> Open
    | 897 -> Save
    | 898 -> Folder
    | value -> Unknown value

  let to_int = function
    | Open -> 896
    | Save -> 897
    | Folder -> 898
    | Unknown value -> value
end

module Message_buttons = struct
  type t =
    | Ok
    | Ok_cancel
    | Yes_no
    | Yes_no_cancel
    | Unknown of int

  let of_int = function
    | 912 -> Ok
    | 913 -> Ok_cancel
    | 914 -> Yes_no
    | 915 -> Yes_no_cancel
    | value -> Unknown value

  let to_int = function
    | Ok -> 912
    | Ok_cancel -> 913
    | Yes_no -> 914
    | Yes_no_cancel -> 915
    | Unknown value -> value
end

module Message_result = struct
  type t =
    | Cancel
    | Ok
    | Yes
    | No
    | Unknown of int

  let of_int = function
    | 0 -> Cancel
    | 1 -> Ok
    | 2 -> Yes
    | 3 -> No
    | value -> Unknown value

  let to_int = function
    | Cancel -> 0
    | Ok -> 1
    | Yes -> 2
    | No -> 3
    | Unknown value -> value
end

module Permission = struct
  type t =
    | Camera
    | Notifications
    | Photos
    | Microphone
    | Location
    | Unknown of int

  let of_int = function
    | 3072 -> Camera
    | 3073 -> Notifications
    | 3074 -> Photos
    | 3075 -> Microphone
    | 3076 -> Location
    | value -> Unknown value

  let to_int = function
    | Camera -> 3072
    | Notifications -> 3073
    | Photos -> 3074
    | Microphone -> 3075
    | Location -> 3076
    | Unknown value -> value
end

module Permission_status = struct
  type t =
    | Unsupported
    | Not_asked
    | Granted
    | Limited
    | Denied
    | Blocked
    | Unknown of int

  let of_int = function
    | 3088 -> Unsupported
    | 3089 -> Not_asked
    | 3090 -> Granted
    | 3091 -> Limited
    | 3092 -> Denied
    | 3093 -> Blocked
    | value -> Unknown value

  let to_int = function
    | Unsupported -> 3088
    | Not_asked -> 3089
    | Granted -> 3090
    | Limited -> 3091
    | Denied -> 3092
    | Blocked -> 3093
    | Unknown value -> value
end

module Device_result = struct
  type t =
    | Done
    | Cancelled
    | Denied
    | Unsupported
    | Busy
    | Failed
    | Unknown of int

  let of_int = function
    | 3104 -> Done
    | 3105 -> Cancelled
    | 3106 -> Denied
    | 3107 -> Unsupported
    | 3108 -> Busy
    | 3109 -> Failed
    | value -> Unknown value

  let to_int = function
    | Done -> 3104
    | Cancelled -> 3105
    | Denied -> 3106
    | Unsupported -> 3107
    | Busy -> 3108
    | Failed -> 3109
    | Unknown value -> value
end

module Haptic = struct
  type t =
    | Light
    | Medium
    | Heavy
    | Selection
    | Success
    | Warning
    | Error
    | Unknown of int

  let of_int = function
    | 3120 -> Light
    | 3121 -> Medium
    | 3122 -> Heavy
    | 3123 -> Selection
    | 3124 -> Success
    | 3125 -> Warning
    | 3126 -> Error
    | value -> Unknown value

  let to_int = function
    | Light -> 3120
    | Medium -> 3121
    | Heavy -> 3122
    | Selection -> 3123
    | Success -> 3124
    | Warning -> 3125
    | Error -> 3126
    | Unknown value -> value
end

module Device_request = struct
  type t =
    | Open_files
    | Save_file
    | Select_folder
    | Take_photo
    | Pick_photos
    | Unknown of int

  let of_int = function
    | 3152 -> Open_files
    | 3153 -> Save_file
    | 3154 -> Select_folder
    | 3155 -> Take_photo
    | 3156 -> Pick_photos
    | value -> Unknown value

  let to_int = function
    | Open_files -> 3152
    | Save_file -> 3153
    | Select_folder -> 3154
    | Take_photo -> 3155
    | Pick_photos -> 3156
    | Unknown value -> value
end

module Motion = struct
  type t =
    | Snappy
    | Smooth
    | Bouncy
    | Wobbly
    | Unknown of int

  let of_int = function
    | 800 -> Snappy
    | 801 -> Smooth
    | 802 -> Bouncy
    | 803 -> Wobbly
    | value -> Unknown value

  let to_int = function
    | Snappy -> 800
    | Smooth -> 801
    | Bouncy -> 802
    | Wobbly -> 803
    | Unknown value -> value
end

module Effect = struct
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

  let of_int = function
    | 2880 -> Aurora
    | 2881 -> Shimmer
    | 2882 -> Neon
    | 2883 -> Ripple
    | 2884 -> Plasma
    | 2885 -> Grain
    | 2886 -> Spotlight
    | 2887 -> Mesh
    | value -> Unknown value

  let to_int = function
    | Aurora -> 2880
    | Shimmer -> 2881
    | Neon -> 2882
    | Ripple -> 2883
    | Plasma -> 2884
    | Grain -> 2885
    | Spotlight -> 2886
    | Mesh -> 2887
    | Unknown value -> value
end

module Shader_flags = struct
  type t = int
  let backdrop = 1
  let animated = 2
  let ( + ) = ( lor )
  let of_int value = value
  let to_int value = value
end

module Xml_value_type = struct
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

  let of_int = function
    | 960 -> Text
    | 961 -> Bool
    | 962 -> Number
    | 963 -> Choice
    | 964 -> Color
    | 965 -> Action
    | 966 -> File
    | 967 -> Numbers
    | 968 -> List
    | value -> Unknown value

  let to_int = function
    | Text -> 960
    | Bool -> 961
    | Number -> 962
    | Choice -> 963
    | Color -> 964
    | Action -> 965
    | File -> 966
    | Numbers -> 967
    | List -> 968
    | Unknown value -> value
end

module Clock = struct
  type t =
    | Auto
    | Value_12_hour
    | Value_24_hour
    | Unknown of int

  let of_int = function
    | 3120 -> Auto
    | 3121 -> Value_12_hour
    | 3122 -> Value_24_hour
    | value -> Unknown value

  let to_int = function
    | Auto -> 3120
    | Value_12_hour -> 3121
    | Value_24_hour -> 3122
    | Unknown value -> value
end

module Color_filter = struct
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

  let of_int = function
    | 1856 -> None
    | 1857 -> Protanopia
    | 1858 -> Deuteranopia
    | 1859 -> Tritanopia
    | 1860 -> Grayscale
    | 1861 -> Invert
    | 1862 -> Simulate_protanopia
    | 1863 -> Simulate_deuteranopia
    | 1864 -> Simulate_tritanopia
    | 1865 -> Simulate_achromatopsia
    | value -> Unknown value

  let to_int = function
    | None -> 1856
    | Protanopia -> 1857
    | Deuteranopia -> 1858
    | Tritanopia -> 1859
    | Grayscale -> 1860
    | Invert -> 1861
    | Simulate_protanopia -> 1862
    | Simulate_deuteranopia -> 1863
    | Simulate_tritanopia -> 1864
    | Simulate_achromatopsia -> 1865
    | Unknown value -> value
end

module Accessible_role = struct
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

  let of_int = function
    | 0 -> Auto
    | 1888 -> None
    | 1889 -> Window
    | 1890 -> Group
    | 1891 -> Text
    | 1892 -> Heading
    | 1893 -> Link
    | 1894 -> Button
    | 1895 -> Toggle_button
    | 1896 -> Checkbox
    | 1897 -> Radio_button
    | 1898 -> Slider
    | 1899 -> Progress_bar
    | 1900 -> Spin_button
    | 1901 -> Text_field
    | 1902 -> Document
    | 1903 -> Combo_box
    | 1904 -> List
    | 1905 -> List_item
    | 1906 -> Tree
    | 1907 -> Tree_item
    | 1908 -> Table
    | 1909 -> Menu_bar
    | 1910 -> Menu
    | 1911 -> Menu_item
    | 1912 -> Tab_list
    | 1913 -> Tab
    | 1914 -> Tab_panel
    | 1915 -> Toolbar
    | 1916 -> Status_bar
    | 1917 -> Dialog
    | 1918 -> Alert
    | 1919 -> Image
    | 1920 -> Canvas
    | 1921 -> Separator
    | 1922 -> Scroll_bar
    | 1923 -> Pane
    | value -> Unknown value

  let to_int = function
    | Auto -> 0
    | None -> 1888
    | Window -> 1889
    | Group -> 1890
    | Text -> 1891
    | Heading -> 1892
    | Link -> 1893
    | Button -> 1894
    | Toggle_button -> 1895
    | Checkbox -> 1896
    | Radio_button -> 1897
    | Slider -> 1898
    | Progress_bar -> 1899
    | Spin_button -> 1900
    | Text_field -> 1901
    | Document -> 1902
    | Combo_box -> 1903
    | List -> 1904
    | List_item -> 1905
    | Tree -> 1906
    | Tree_item -> 1907
    | Table -> 1908
    | Menu_bar -> 1909
    | Menu -> 1910
    | Menu_item -> 1911
    | Tab_list -> 1912
    | Tab -> 1913
    | Tab_panel -> 1914
    | Toolbar -> 1915
    | Status_bar -> 1916
    | Dialog -> 1917
    | Alert -> 1918
    | Image -> 1919
    | Canvas -> 1920
    | Separator -> 1921
    | Scroll_bar -> 1922
    | Pane -> 1923
    | Unknown value -> value
end

module Host_service = struct
  type t =
    | Open_files
    | Save_file
    | Select_folder
    | Take_photo
    | Pick_photos
    | Share
    | Unknown of int

  let of_int = function
    | 3136 -> Open_files
    | 3137 -> Save_file
    | 3138 -> Select_folder
    | 3139 -> Take_photo
    | 3140 -> Pick_photos
    | 3141 -> Share
    | value -> Unknown value

  let to_int = function
    | Open_files -> 3136
    | Save_file -> 3137
    | Select_folder -> 3138
    | Take_photo -> 3139
    | Pick_photos -> 3140
    | Share -> 3141
    | Unknown value -> value
end

module Golden_status = struct
  type t =
    | Match
    | Updated
    | Mismatch
    | Size_mismatch
    | Missing
    | Failed
    | Unknown of int

  let of_int = function
    | 2976 -> Match
    | 2977 -> Updated
    | 2978 -> Mismatch
    | 2979 -> Size_mismatch
    | 2980 -> Missing
    | 2981 -> Failed
    | value -> Unknown value

  let to_int = function
    | Match -> 2976
    | Updated -> 2977
    | Mismatch -> 2978
    | Size_mismatch -> 2979
    | Missing -> 2980
    | Failed -> 2981
    | Unknown value -> value
end
