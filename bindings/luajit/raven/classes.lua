-- The declarative widget classes. Runtime behaviour lives in raven.runtime.
---@class Raven.Widget
---@field id number
---@field type string
---@field name string
---@field parent Raven.Widget|nil
---@field window Raven.Window|nil
---@field visibility "visible"|"hidden"|"collapsed"
---@field enabled boolean
---@field tooltip string
---@field focused boolean
---@field hovered boolean
---@field action string
---@field rect { x: number, y: number, width: number, height: number }
---@field desired_size { width: number, height: number }
---@field padding number|number[]
---@field fill number
---@field halign "fill"|"left"|"center"|"right"
---@field valign "fill"|"top"|"center"|"bottom"

---@class Raven.Window: Raven.Widget
---@field title string
---@field size { width: number, height: number }
---@field position { x: number, y: number }
---@field scale number
---@field theme string
---@field opacity number
---@field topmost boolean
---@field backdrop string
---@field content Raven.Widget|nil
---@field active boolean

---@class Raven.Label: Raven.Widget
---@field text string
---@field text_size number
---@field text_align "left"|"center"|"right"
---@field wrap boolean
---@field markdown boolean
---@field selectable boolean
---@field plain_text string
---@field selected_text string

---@class Raven.Button: Raven.Widget
---@field text string
---@field style "default"|"primary"|"flat"

---@class Raven.TextInput: Raven.Widget
---@field text string
---@field placeholder string
---@field password boolean
---@field read_only boolean
---@field max_length number

---@class Raven.Checkbox: Raven.Widget
---@field text string
---@field checked boolean
---@field style "check"|"radio"|"switch"

---@class Raven.Slider: Raven.Widget
---@field value number
---@field range { min: number, max: number, step: number }
---@field orientation "horizontal"|"vertical"

---@class Raven.ProgressBar: Raven.Widget
---@field value number

---@class Raven.ComboBox: Raven.Widget
---@field items string[]
---@field selected number|nil

---@class Raven.ListView: Raven.Widget
---@field items string[]
---@field selected number|nil

return {
	Widget = {
		properties = {
			id = { get = { special = "id" } },
			type = { get = { special = "type" } },
			parent = { get = { special = "parent" } },
			window = { get = { special = "window" } },
			name = { get = { fn = "Rwidget_get_name" }, set = { fn = "Rwidget_set_name" }, kind = "string" },
			visibility = {
				get = { fn = "Rwidget_get_visibility" },
				set = { fn = "Rwidget_set_visibility" },
				kind = "enum:RVisibility",
			},
			enabled = {
				get = { fn = "Rwidget_is_enabled" },
				set = { fn = "Rwidget_set_enabled" },
				kind = "bool",
			},
			tooltip = {
				get = { fn = "Rwidget_get_tooltip" },
				set = { fn = "Rwidget_set_tooltip" },
				kind = "string",
			},
			focused = { get = { fn = "Rwidget_is_focused" }, kind = "bool" },
			hovered = { get = { fn = "Rwidget_is_hovered" }, kind = "bool" },
			rect = { get = { special = "rect" } },
			desired_size = { get = { special = "desired_size" } },
			action = {
				get = { fn = "Rwidget_get_action" },
				set = { fn = "Rwidget_set_action" },
				kind = "string",
			},
			padding = { set = { special = "padding" } },
			fill = { set = { fn = "Rslot_set_fill" }, kind = "number" },
			halign = { set = { fn = "Rslot_set_halign" }, kind = "enum:RHAlign" },
			valign = { set = { fn = "Rslot_set_valign" }, kind = "enum:RVAlign" },
		},
		methods = {
			find = { special = "find" },
			children = { special = "children" },
			is_valid = { special = "is_valid", check = false },
			focus = { fn = "Rwidget_focus" },
			destroy = { fn = "Rwidget_destroy" },
			set_size = { fn = "Rwidget_set_size", args = { "number", "number" } },
			set_min_size = { fn = "Rwidget_set_min_size", args = { "number", "number" } },
			set_max_size = { fn = "Rwidget_set_max_size", args = { "number", "number" } },
			set_grid = { special = "set_grid" },
			set_anchors = {
				fn = "Rslot_set_anchors",
				args = { "number", "number", "number", "number" },
			},
		},
	},
	Window = {
		base = "Widget",
		kind = "window",
		type_name = "window",
		properties = {
			name = { unsupported = true },
			visibility = { unsupported = true },
			enabled = { unsupported = true },
			tooltip = { unsupported = true },
			focused = { unsupported = true },
			hovered = { unsupported = true },
			rect = { unsupported = true },
			desired_size = { unsupported = true },
			action = { unsupported = true },
			padding = { unsupported = true },
			fill = { unsupported = true },
			halign = { unsupported = true },
			valign = { unsupported = true },
			title = {
				get = { fn = "Rwindow_get_title" },
				set = { fn = "Rwindow_set_title" },
				kind = "string",
			},
			size = { get = { special = "window_size" }, set = { special = "window_size" } },
			position = {
				get = { special = "window_position" },
				set = { special = "window_position" },
			},
			scale = { get = { fn = "Rwindow_get_scale" }, kind = "number" },
			theme = { get = { special = "window_theme" }, set = { special = "window_theme" } },
			opacity = {
				get = { special = "window_opacity" },
				set = { special = "window_opacity" },
			},
			topmost = { set = { special = "window_topmost" } },
			backdrop = {
				get = { special = "window_backdrop" },
				set = { special = "window_backdrop" },
			},
			content = {
				get = { special = "window_content" },
				set = { special = "window_content" },
			},
			active = { get = { fn = "Rwindow_is_active" }, kind = "bool" },
		},
		methods = {
			children = { unsupported = true },
			focus = { fn = "Rwindow_focus" },
			destroy = { fn = "Rwindow_destroy" },
			set_size = { fn = "Rwindow_set_size", args = { "number", "number" } },
			set_min_size = { fn = "Rwindow_set_min_size", args = { "number", "number" } },
			set_max_size = { unsupported = true },
			set_grid = { unsupported = true },
			set_anchors = { unsupported = true },
			close = { fn = "Rwindow_close" },
			close_popups = { fn = "Rwindow_close_popups" },
			center = { fn = "Rwindow_center" },
			maximize = { fn = "Rwindow_maximize" },
			minimize = { fn = "Rwindow_minimize" },
			restore = { fn = "Rwindow_restore" },
			show = { fn = "Rwindow_show" },
			hide = { fn = "Rwindow_hide" },
			request_redraw = { fn = "Rwindow_request_redraw" },
			set_continuous_redraw = {
				fn = "Rwindow_set_continuous_redraw",
				args = { "bool" },
			},
		},
		events = {
			close = {
				fn = "Rwindow_set_close_callback",
				ctype = "RWindowCloseCallback",
				args = {},
				method = "on_close",
				returns = "close",
			},
			resize = {
				fn = "Rwindow_set_resize_callback",
				ctype = "RWindowResizeCallback",
				args = { "number", "number" },
				method = "on_resize",
			},
		},
	},
	Label = {
		base = "Widget",
		widget_type = "R_WIDGET_LABEL",
		type_name = "label",
		properties = {
			text = {
				get = { fn = "Rlabel_get_text" },
				set = { fn = "Rlabel_set_text" },
				kind = "string",
			},
			text_size = { set = { fn = "Rlabel_set_text_size" }, kind = "number" },
			text_align = { set = { fn = "Rlabel_set_text_align" }, kind = "enum:RTextAlign" },
			wrap = { set = { fn = "Rlabel_set_wrap" }, kind = "bool" },
			markdown = {
				get = { fn = "Rlabel_get_markdown" },
				set = { fn = "Rlabel_set_markdown" },
				kind = "bool",
			},
			selectable = {
				get = { fn = "Rlabel_get_selectable" },
				set = { fn = "Rlabel_set_selectable" },
				kind = "bool",
			},
			code_copy = {
				get = { fn = "Rlabel_get_code_copy" },
				set = { fn = "Rlabel_set_code_copy" },
				kind = "bool",
			},
			plain_text = { get = { fn = "Rlabel_get_plain_text" }, kind = "string" },
			selected_text = { get = { fn = "Rlabel_get_selected_text" }, kind = "string" },
		},
		methods = {
			select_all = { fn = "Rlabel_select_all" },
			clear_selection = { fn = "Rlabel_clear_selection" },
		},
	},
	Button = {
		base = "Widget",
		widget_type = "R_WIDGET_BUTTON",
		type_name = "button",
		properties = {
			text = { set = { fn = "Rbutton_set_text" }, kind = "string" },
			style = { set = { fn = "Rbutton_set_style" }, kind = "enum:RButtonStyle" },
		},
		events = {
			click = {
				fn = "Rbutton_set_clicked_callback",
				ctype = "RButtonClickedCallback",
				args = {},
				method = "on_click",
			},
		},
	},
	TextInput = {
		base = "Widget",
		widget_type = "R_WIDGET_TEXT_INPUT",
		type_name = "text_input",
		properties = {
			text = {
				get = { fn = "Rtext_input_get_text" },
				set = { fn = "Rtext_input_set_text" },
				kind = "string",
			},
			placeholder = { set = { fn = "Rtext_input_set_placeholder" }, kind = "string" },
			password = {
				get = { fn = "Rtext_input_is_password" },
				set = { fn = "Rtext_input_set_password" },
				kind = "bool",
			},
			read_only = {
				get = { fn = "Rtext_input_is_read_only" },
				set = { fn = "Rtext_input_set_read_only" },
				kind = "bool",
			},
			max_length = { set = { fn = "Rtext_input_set_max_length" }, kind = "int" },
		},
		methods = {
			select_all = { fn = "Rtext_input_select_all" },
		},
		events = {
			change = {
				fn = "Rtext_input_set_changed_callback",
				ctype = "RTextChangedCallback",
				args = { "string" },
				method = "on_change",
			},
			submit = {
				fn = "Rtext_input_set_committed_callback",
				ctype = "RTextChangedCallback",
				args = { "string" },
				method = "on_submit",
			},
		},
	},
	Checkbox = {
		base = "Widget",
		widget_type = "R_WIDGET_CHECKBOX",
		type_name = "checkbox",
		properties = {
			text = {
				get = { fn = "Rcheckbox_get_text" },
				set = { fn = "Rcheckbox_set_text" },
				kind = "string",
			},
			checked = {
				get = { fn = "Rcheckbox_is_checked" },
				set = { fn = "Rcheckbox_set_checked" },
				kind = "bool",
			},
			style = { set = { fn = "Rcheckbox_set_style" }, kind = "enum:RCheckboxStyle" },
		},
		events = {
			change = {
				fn = "Rcheckbox_set_changed_callback",
				ctype = "RCheckboxChangedCallback",
				args = { "bool" },
				method = "on_change",
			},
		},
	},
	Slider = {
		base = "Widget",
		widget_type = "R_WIDGET_SLIDER",
		type_name = "slider",
		properties = {
			value = {
				get = { fn = "Rslider_get_value" },
				set = { fn = "Rslider_set_value" },
				kind = "number",
			},
			range = { get = { special = "slider_range" }, set = { special = "slider_range" } },
			orientation = {
				set = { fn = "Rslider_set_orientation" },
				kind = "enum:ROrientation",
			},
		},
		events = {
			change = {
				fn = "Rslider_set_changed_callback",
				ctype = "RSliderChangedCallback",
				args = { "number" },
				method = "on_change",
			},
		},
	},
	ProgressBar = {
		base = "Widget",
		widget_type = "R_WIDGET_PROGRESSBAR",
		type_name = "progress_bar",
		properties = {
			value = {
				get = { fn = "Rprogress_bar_get_value" },
				set = { fn = "Rprogress_bar_set_value" },
				kind = "number",
			},
		},
	},
	ComboBox = {
		base = "Widget",
		widget_type = "R_WIDGET_COMBO_BOX",
		type_name = "combo_box",
		properties = {
			items = { get = { special = "combo_items" }, set = { special = "combo_items" } },
			selected = {
				get = { special = "combo_selected" },
				set = { special = "combo_selected" },
			},
			open = {
				get = { fn = "Rcombo_box_is_open" },
				set = { fn = "Rcombo_box_set_open" },
				kind = "bool",
			},
		},
		methods = {
			add_item = { special = "combo_add_item" },
			clear_items = { special = "combo_clear_items" },
			item = { special = "combo_item" },
		},
		events = {
			change = {
				fn = "Rcombo_box_set_changed_callback",
				ctype = "RComboBoxChangedCallback",
				args = { "index" },
				method = "on_change",
			},
		},
	},
	ListView = {
		base = "Widget",
		widget_type = "R_WIDGET_LIST_VIEW",
		type_name = "list_view",
		properties = {
			items = { get = { special = "list_items" }, set = { special = "list_items" } },
			selected = {
				get = { special = "list_selected" },
				set = { special = "list_selected" },
			},
		},
		methods = {
			add_item = { special = "list_add_item" },
			remove_item = { special = "list_remove_item" },
			clear_items = { special = "list_clear_items" },
			scroll_to_item = { special = "list_scroll_to_item" },
			item = { special = "list_item" },
		},
		events = {
			change = {
				fn = "Rlist_view_set_selection_changed_callback",
				ctype = "RListEventCallback",
				args = { "index" },
				method = "on_change",
			},
			activate = {
				fn = "Rlist_view_set_activated_callback",
				ctype = "RListEventCallback",
				args = { "index" },
				method = "on_activate",
			},
			item_color = {
				fn = "Rlist_view_set_item_color_callback",
				ctype = "RListItemColorCallback",
				args = { "index" },
				method = "on_item_color",
				returns = "color",
				color_outputs = { "r", "g", "b", "a" },
			},
		},
	},
	MediaPlayer = {
		kind = "media_player",
		type_name = "media_player",
		properties = {
			id = { get = { special = "id" } },
			source = { get = { fn = "Rmedia_player_get_source" }, kind = "string" },
			state = { get = { fn = "Rmedia_player_get_state" }, kind = "enum:RMediaState" },
			position = { get = { fn = "Rmedia_player_get_position" }, kind = "number" },
			duration = { get = { fn = "Rmedia_player_get_duration" }, kind = "number" },
			video_size = {
				get = {
					fn = "Rmedia_player_get_video_size",
					out = { "int", "int" },
					names = { "width", "height" },
					out_kinds = { "int", "int" },
					out_result = "has_video",
				},
				kind = "table",
			},
			has_audio = { get = { fn = "Rmedia_player_has_audio" }, kind = "bool" },
			error = { get = { fn = "Rmedia_player_get_error" }, kind = "string" },
			volume = {
				get = { fn = "Rmedia_player_get_volume" },
				set = { fn = "Rmedia_player_set_volume" },
				kind = "number",
			},
			muted = {
				get = { fn = "Rmedia_player_is_muted" },
				set = { fn = "Rmedia_player_set_muted" },
				kind = "bool",
			},
			loop = {
				get = { fn = "Rmedia_player_get_loop" },
				set = { fn = "Rmedia_player_set_loop" },
				kind = "bool",
			},
			rate = {
				get = { fn = "Rmedia_player_get_rate" },
				set = { fn = "Rmedia_player_set_rate" },
				kind = "number",
			},
			frame_count = { get = { fn = "Rmedia_player_get_frame_count" }, kind = "int" },
		},
		methods = {
			is_valid = { special = "is_valid", check = false },
			load_file = { fn = "Rmedia_player_load_file", args = { "string" }, returns = "bool" },
			load_url = { fn = "Rmedia_player_load_url", args = { "string" }, returns = "bool" },
			play = { fn = "Rmedia_player_play" },
			pause = { fn = "Rmedia_player_pause" },
			stop = { fn = "Rmedia_player_stop" },
			close = { fn = "Rmedia_player_close" },
			seek = { fn = "Rmedia_player_seek", args = { "number" } },
			destroy = { fn = "Rmedia_player_destroy" },
		},
	},
	TreeItem = {
		kind = "tree_item",
		type_name = "tree_item",
		properties = {
			id = { get = { special = "id" } },
			text = {
				get = { fn = "Rtree_item_get_text" },
				set = { fn = "Rtree_item_set_text" },
				kind = "string",
			},
		},
		methods = {
			is_valid = { special = "is_valid", check = false },
			destroy = { fn = "Rtree_item_destroy" },
		},
	},
}
