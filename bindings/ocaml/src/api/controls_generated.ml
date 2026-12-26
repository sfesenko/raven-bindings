(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let label_create text =
  let rid = Raw_controls.rlabel_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rlabel_create")

let label_set_text label text =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_text (Internal.widget_raw_rid label) (text)

let label_get_text label =
  if not ((Internal.is_valid_widget label)) then ""
  else
    Raw_controls.rlabel_get_text (Internal.widget_raw_rid label)

let label_set_font ~label ~font =
  if not ((Internal.is_valid_widget label) && ((match font with None -> true | Some value -> Internal.is_valid_font value))) then ()
  else
    Raw_controls.rlabel_set_font ~label:(Internal.widget_raw_rid label) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_raw_rid value))

let label_set_text_size label size =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_text_size (Internal.widget_raw_rid label) (size)

let label_set_text_align label align =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_text_align (Internal.widget_raw_rid label) (Types.Text_align.to_int align)

let label_set_wrap label wrap =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_wrap (Internal.widget_raw_rid label) (wrap)

let label_set_color label ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_color (Internal.widget_raw_rid label) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let label_set_markdown label enabled =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_markdown (Internal.widget_raw_rid label) (enabled)

let label_get_markdown label =
  if not ((Internal.is_valid_widget label)) then false
  else
    Raw_controls.rlabel_get_markdown (Internal.widget_raw_rid label)

let label_set_mermaid label enabled =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_mermaid (Internal.widget_raw_rid label) (enabled)

let label_get_mermaid label =
  if not ((Internal.is_valid_widget label)) then false
  else
    Raw_controls.rlabel_get_mermaid (Internal.widget_raw_rid label)

let label_set_code_copy label enabled =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_code_copy (Internal.widget_raw_rid label) (enabled)

let label_get_code_copy label =
  if not ((Internal.is_valid_widget label)) then false
  else
    Raw_controls.rlabel_get_code_copy (Internal.widget_raw_rid label)

let label_get_plain_text label =
  if not ((Internal.is_valid_widget label)) then ""
  else
    Raw_controls.rlabel_get_plain_text (Internal.widget_raw_rid label)

let label_set_selectable label selectable =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_set_selectable (Internal.widget_raw_rid label) (selectable)

let label_get_selectable label =
  if not ((Internal.is_valid_widget label)) then false
  else
    Raw_controls.rlabel_get_selectable (Internal.widget_raw_rid label)

let label_get_selected_text label =
  if not ((Internal.is_valid_widget label)) then ""
  else
    Raw_controls.rlabel_get_selected_text (Internal.widget_raw_rid label)

let label_select_all label =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_select_all (Internal.widget_raw_rid label)

let label_clear_selection label =
  if not ((Internal.is_valid_widget label)) then ()
  else
    Raw_controls.rlabel_clear_selection (Internal.widget_raw_rid label)

let button_create text =
  let rid = Raw_controls.rbutton_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rbutton_create")

let button_set_text button text =
  if not ((Internal.is_valid_widget button)) then ()
  else
    Raw_controls.rbutton_set_text (Internal.widget_raw_rid button) (text)

let button_set_style button style =
  if not ((Internal.is_valid_widget button)) then ()
  else
    Raw_controls.rbutton_set_style (Internal.widget_raw_rid button) (Types.Button_style.to_int style)

let checkbox_create text =
  let rid = Raw_controls.rcheckbox_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rcheckbox_create")

let checkbox_set_text checkbox text =
  if not ((Internal.is_valid_widget checkbox)) then ()
  else
    Raw_controls.rcheckbox_set_text (Internal.widget_raw_rid checkbox) (text)

let checkbox_get_text checkbox =
  if not ((Internal.is_valid_widget checkbox)) then ""
  else
    Raw_controls.rcheckbox_get_text (Internal.widget_raw_rid checkbox)

let checkbox_set_checked checkbox checked =
  if not ((Internal.is_valid_widget checkbox)) then ()
  else
    Raw_controls.rcheckbox_set_checked (Internal.widget_raw_rid checkbox) (checked)

let checkbox_is_checked checkbox =
  if not ((Internal.is_valid_widget checkbox)) then false
  else
    Raw_controls.rcheckbox_is_checked (Internal.widget_raw_rid checkbox)

let checkbox_set_style checkbox style =
  if not ((Internal.is_valid_widget checkbox)) then ()
  else
    Raw_controls.rcheckbox_set_style (Internal.widget_raw_rid checkbox) (Types.Checkbox_style.to_int style)

let slider_set_range slider ~minimum ~maximum =
  if not ((Internal.is_valid_widget slider)) then ()
  else
    Raw_controls.rslider_set_range (Internal.widget_raw_rid slider) ~minimum:(minimum) ~maximum:(maximum)

let slider_set_value slider value =
  if not ((Internal.is_valid_widget slider)) then ()
  else
    Raw_controls.rslider_set_value (Internal.widget_raw_rid slider) (value)

let slider_get_value slider =
  if not ((Internal.is_valid_widget slider)) then 0.0
  else
    Raw_controls.rslider_get_value (Internal.widget_raw_rid slider)

let slider_get_range slider =
  if not ((Internal.is_valid_widget slider)) then (0.0, 0.0, 0.0)
  else
    Raw_controls.rslider_get_range (Internal.widget_raw_rid slider)

let slider_set_step slider step =
  if not ((Internal.is_valid_widget slider)) then ()
  else
    Raw_controls.rslider_set_step (Internal.widget_raw_rid slider) (step)

let slider_set_orientation slider orientation =
  if not ((Internal.is_valid_widget slider)) then ()
  else
    Raw_controls.rslider_set_orientation (Internal.widget_raw_rid slider) (Types.Orientation.to_int orientation)

let progress_bar_set_value progress_bar value =
  if not ((Internal.is_valid_widget progress_bar)) then ()
  else
    Raw_controls.rprogress_bar_set_value (Internal.widget_raw_rid progress_bar) (value)

let progress_bar_get_value progress_bar =
  if not ((Internal.is_valid_widget progress_bar)) then 0.0
  else
    Raw_controls.rprogress_bar_get_value (Internal.widget_raw_rid progress_bar)

let image_set_texture ~image ~texture =
  if not ((Internal.is_valid_widget image) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_controls.rimage_set_texture ~image:(Internal.widget_raw_rid image) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let image_set_tint_color image ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_tint_color (Internal.widget_raw_rid image) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let image_set_tint_text image enabled =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_tint_text (Internal.widget_raw_rid image) (enabled)

let image_set_stretch image stretch =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_stretch (Internal.widget_raw_rid image) (Types.Stretch.to_int stretch)

let image_set_region image ~min_u ~min_v ~max_u ~max_v =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_region (Internal.widget_raw_rid image) ~min_u:(min_u) ~min_v:(min_v) ~max_u:(max_u) ~max_v:(max_v)

let image_set_corner_radius image radius =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_corner_radius (Internal.widget_raw_rid image) (radius)

let image_is_animated image =
  if not ((Internal.is_valid_widget image)) then false
  else
    Raw_controls.rimage_is_animated (Internal.widget_raw_rid image)

let image_get_frame_count image =
  if not ((Internal.is_valid_widget image)) then 0
  else
    Raw_controls.rimage_get_frame_count (Internal.widget_raw_rid image)

let image_get_duration image =
  if not ((Internal.is_valid_widget image)) then 0.0
  else
    Raw_controls.rimage_get_duration (Internal.widget_raw_rid image)

let image_get_frame_delay image frame =
  if not ((Internal.is_valid_widget image)) then 0.0
  else
    Raw_controls.rimage_get_frame_delay (Internal.widget_raw_rid image) (frame)

let image_play image =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_play (Internal.widget_raw_rid image)

let image_pause image =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_pause (Internal.widget_raw_rid image)

let image_stop image =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_stop (Internal.widget_raw_rid image)

let image_is_playing image =
  if not ((Internal.is_valid_widget image)) then false
  else
    Raw_controls.rimage_is_playing (Internal.widget_raw_rid image)

let image_set_frame image frame =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_frame (Internal.widget_raw_rid image) (frame)

let image_get_frame image =
  if not ((Internal.is_valid_widget image)) then 0
  else
    Raw_controls.rimage_get_frame (Internal.widget_raw_rid image)

let image_set_loop_count image count =
  if not ((Internal.is_valid_widget image)) then ()
  else
    Raw_controls.rimage_set_loop_count (Internal.widget_raw_rid image) (count)

let image_get_loop_count image =
  if not ((Internal.is_valid_widget image)) then 0
  else
    Raw_controls.rimage_get_loop_count (Internal.widget_raw_rid image)

let lottie_view_create () =
  let rid = Raw_controls.rlottie_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rlottie_view_create")

let lottie_view_load_file view path =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rlottie_view_load_file (Internal.widget_raw_rid view) (path)

let lottie_view_is_loaded view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rlottie_view_is_loaded (Internal.widget_raw_rid view)

let lottie_view_get_error view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rlottie_view_get_error (Internal.widget_raw_rid view)

let lottie_view_get_name view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rlottie_view_get_name (Internal.widget_raw_rid view)

let lottie_view_play view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_play (Internal.widget_raw_rid view)

let lottie_view_pause view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_pause (Internal.widget_raw_rid view)

let lottie_view_stop view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_stop (Internal.widget_raw_rid view)

let lottie_view_is_playing view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rlottie_view_is_playing (Internal.widget_raw_rid view)

let lottie_view_set_autoplay view autoplay =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_autoplay (Internal.widget_raw_rid view) (autoplay)

let lottie_view_set_frame view frame =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_frame (Internal.widget_raw_rid view) (frame)

let lottie_view_get_frame view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_frame (Internal.widget_raw_rid view)

let lottie_view_set_progress view progress =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_progress (Internal.widget_raw_rid view) (progress)

let lottie_view_get_progress view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_progress (Internal.widget_raw_rid view)

let lottie_view_set_loop view loop =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_loop (Internal.widget_raw_rid view) (loop)

let lottie_view_get_loop view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rlottie_view_get_loop (Internal.widget_raw_rid view)

let lottie_view_set_speed view speed =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_speed (Internal.widget_raw_rid view) (speed)

let lottie_view_get_speed view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_speed (Internal.widget_raw_rid view)

let lottie_view_set_segment view ~from_frame ~to_frame =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_segment (Internal.widget_raw_rid view) ~from_frame:(from_frame) ~to_frame:(to_frame)

let lottie_view_get_segment view =
  if not ((Internal.is_valid_widget view)) then (0.0, 0.0)
  else
    Raw_controls.rlottie_view_get_segment (Internal.widget_raw_rid view)

let lottie_view_get_frame_count view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_frame_count (Internal.widget_raw_rid view)

let lottie_view_get_frame_rate view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_frame_rate (Internal.widget_raw_rid view)

let lottie_view_get_duration view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rlottie_view_get_duration (Internal.widget_raw_rid view)

let lottie_view_get_size view =
  if not ((Internal.is_valid_widget view)) then (0.0, 0.0)
  else
    Raw_controls.rlottie_view_get_size (Internal.widget_raw_rid view)

let lottie_view_set_stretch view stretch =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rlottie_view_set_stretch (Internal.widget_raw_rid view) (Types.Stretch.to_int stretch)

let text_input_set_text text_input text =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_text (Internal.widget_raw_rid text_input) (text)

let text_input_get_text text_input =
  if not ((Internal.is_valid_widget text_input)) then ""
  else
    Raw_controls.rtext_input_get_text (Internal.widget_raw_rid text_input)

let text_input_set_placeholder text_input text =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_placeholder (Internal.widget_raw_rid text_input) (text)

let text_input_set_password text_input password =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_password (Internal.widget_raw_rid text_input) (password)

let text_input_is_password text_input =
  if not ((Internal.is_valid_widget text_input)) then false
  else
    Raw_controls.rtext_input_is_password (Internal.widget_raw_rid text_input)

let text_input_is_read_only text_input =
  if not ((Internal.is_valid_widget text_input)) then false
  else
    Raw_controls.rtext_input_is_read_only (Internal.widget_raw_rid text_input)

let text_input_set_read_only text_input read_only =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_read_only (Internal.widget_raw_rid text_input) (read_only)

let text_input_set_max_length text_input max_length =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_max_length (Internal.widget_raw_rid text_input) (max_length)

let text_input_select_all text_input =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_select_all (Internal.widget_raw_rid text_input)

let text_input_set_input_type text_input type_ =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_input_type (Internal.widget_raw_rid text_input) (Types.Text_input_type.to_int type_)

let text_input_get_input_type text_input =
  if not ((Internal.is_valid_widget text_input)) then Types.Text_input_type.of_int 0
  else
    let raw_value = Raw_controls.rtext_input_get_input_type (Internal.widget_raw_rid text_input) in
    Types.Text_input_type.of_int raw_value

let text_input_set_return_key text_input key =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_return_key (Internal.widget_raw_rid text_input) (Types.Return_key.to_int key)

let text_input_get_return_key text_input =
  if not ((Internal.is_valid_widget text_input)) then Types.Return_key.of_int 0
  else
    let raw_value = Raw_controls.rtext_input_get_return_key (Internal.widget_raw_rid text_input) in
    Types.Return_key.of_int raw_value

let text_input_set_spell_check text_input enabled =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_spell_check (Internal.widget_raw_rid text_input) (enabled)

let text_input_get_spell_check text_input =
  if not ((Internal.is_valid_widget text_input)) then false
  else
    Raw_controls.rtext_input_get_spell_check (Internal.widget_raw_rid text_input)

let text_input_set_spell_language text_input language =
  if not ((Internal.is_valid_widget text_input)) then ()
  else
    Raw_controls.rtext_input_set_spell_language (Internal.widget_raw_rid text_input) (language)

let spell_is_supported () =
  Raw_controls.rspell_is_supported ()

let spell_get_language_count () =
  Raw_controls.rspell_get_language_count ()

let spell_get_language_at index =
  Raw_controls.rspell_get_language_at (index)

let spell_set_language language =
  Raw_controls.rspell_set_language (language)

let spell_get_language () =
  Raw_controls.rspell_get_language ()

let spell_check text language =
  Raw_controls.rspell_check (text) (language)

let spell_get_misspelling index =
  Raw_controls.rspell_get_misspelling (index)

let spell_suggest ~word ~language =
  Raw_controls.rspell_suggest ~word:(word) ~language:(language)

let spell_get_suggestion index =
  Raw_controls.rspell_get_suggestion (index)

let spell_learn ~word ~language =
  Raw_controls.rspell_learn ~word:(word) ~language:(language)

let spell_ignore word =
  Raw_controls.rspell_ignore (word)

let spin_box_set_range spin_box ~minimum ~maximum =
  if not ((Internal.is_valid_widget spin_box)) then ()
  else
    Raw_controls.rspin_box_set_range (Internal.widget_raw_rid spin_box) ~minimum:(minimum) ~maximum:(maximum)

let spin_box_set_value spin_box value =
  if not ((Internal.is_valid_widget spin_box)) then ()
  else
    Raw_controls.rspin_box_set_value (Internal.widget_raw_rid spin_box) (value)

let spin_box_get_value spin_box =
  if not ((Internal.is_valid_widget spin_box)) then 0.0
  else
    Raw_controls.rspin_box_get_value (Internal.widget_raw_rid spin_box)

let spin_box_get_range spin_box =
  if not ((Internal.is_valid_widget spin_box)) then (0.0, 0.0, 0.0)
  else
    Raw_controls.rspin_box_get_range (Internal.widget_raw_rid spin_box)

let spin_box_set_step spin_box step =
  if not ((Internal.is_valid_widget spin_box)) then ()
  else
    Raw_controls.rspin_box_set_step (Internal.widget_raw_rid spin_box) (step)

let spin_box_set_decimals spin_box decimals =
  if not ((Internal.is_valid_widget spin_box)) then ()
  else
    Raw_controls.rspin_box_set_decimals (Internal.widget_raw_rid spin_box) (decimals)

let spin_box_set_buttons spin_box buttons =
  if not ((Internal.is_valid_widget spin_box)) then ()
  else
    Raw_controls.rspin_box_set_buttons (Internal.widget_raw_rid spin_box) (buttons)

let spin_box_get_buttons spin_box =
  if not ((Internal.is_valid_widget spin_box)) then false
  else
    Raw_controls.rspin_box_get_buttons (Internal.widget_raw_rid spin_box)

let combo_box_add_item combo_box text =
  if not ((Internal.is_valid_widget combo_box)) then 0
  else
    Raw_controls.rcombo_box_add_item (Internal.widget_raw_rid combo_box) (text)

let combo_box_clear_items combo_box =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget combo_box in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rcombo_box_clear_items (Internal.widget_raw_rid combo_box)
    )

let combo_box_get_item_count combo_box =
  if not ((Internal.is_valid_widget combo_box)) then 0
  else
    Raw_controls.rcombo_box_get_item_count (Internal.widget_raw_rid combo_box)

let combo_box_get_item_text combo_box index =
  if not ((Internal.is_valid_widget combo_box)) then ""
  else
    Raw_controls.rcombo_box_get_item_text (Internal.widget_raw_rid combo_box) (index)

let combo_box_set_selected combo_box index =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    Raw_controls.rcombo_box_set_selected (Internal.widget_raw_rid combo_box) (index)

let combo_box_get_selected combo_box =
  if not ((Internal.is_valid_widget combo_box)) then 0
  else
    Raw_controls.rcombo_box_get_selected (Internal.widget_raw_rid combo_box)

let combo_box_set_editable combo_box editable =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget combo_box in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rcombo_box_set_editable (Internal.widget_raw_rid combo_box) (editable)
    )

let combo_box_is_editable combo_box =
  if not ((Internal.is_valid_widget combo_box)) then false
  else
    Raw_controls.rcombo_box_is_editable (Internal.widget_raw_rid combo_box)

let combo_box_set_searchable combo_box searchable =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget combo_box in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rcombo_box_set_searchable (Internal.widget_raw_rid combo_box) (searchable)
    )

let combo_box_is_searchable combo_box =
  if not ((Internal.is_valid_widget combo_box)) then false
  else
    Raw_controls.rcombo_box_is_searchable (Internal.widget_raw_rid combo_box)

let combo_box_get_text combo_box =
  if not ((Internal.is_valid_widget combo_box)) then ""
  else
    Raw_controls.rcombo_box_get_text (Internal.widget_raw_rid combo_box)

let combo_box_set_text combo_box text =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    Raw_controls.rcombo_box_set_text (Internal.widget_raw_rid combo_box) (text)

let combo_box_set_open combo_box open_ =
  if not ((Internal.is_valid_widget combo_box)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget combo_box in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rcombo_box_set_open (Internal.widget_raw_rid combo_box) (open_)
    )

let combo_box_is_open combo_box =
  if not ((Internal.is_valid_widget combo_box)) then false
  else
    Raw_controls.rcombo_box_is_open (Internal.widget_raw_rid combo_box)

let separator_set_orientation separator orientation =
  if not ((Internal.is_valid_widget separator)) then ()
  else
    Raw_controls.rseparator_set_orientation (Internal.widget_raw_rid separator) (Types.Orientation.to_int orientation)

let list_view_add_item list_view text =
  if not ((Internal.is_valid_widget list_view)) then 0
  else
    Raw_controls.rlist_view_add_item (Internal.widget_raw_rid list_view) (text)

let list_view_set_item_text list_view index text =
  if not ((Internal.is_valid_widget list_view)) then ()
  else
    Raw_controls.rlist_view_set_item_text (Internal.widget_raw_rid list_view) (index) (text)

let list_view_get_item_text list_view index =
  if not ((Internal.is_valid_widget list_view)) then ""
  else
    Raw_controls.rlist_view_get_item_text (Internal.widget_raw_rid list_view) (index)

let list_view_remove_item list_view index =
  if not ((Internal.is_valid_widget list_view)) then ()
  else
    Raw_controls.rlist_view_remove_item (Internal.widget_raw_rid list_view) (index)

let list_view_clear_items list_view =
  if not ((Internal.is_valid_widget list_view)) then ()
  else
    Raw_controls.rlist_view_clear_items (Internal.widget_raw_rid list_view)

let list_view_get_item_count list_view =
  if not ((Internal.is_valid_widget list_view)) then 0
  else
    Raw_controls.rlist_view_get_item_count (Internal.widget_raw_rid list_view)

let list_view_set_selected list_view index =
  if not ((Internal.is_valid_widget list_view)) then ()
  else
    Raw_controls.rlist_view_set_selected (Internal.widget_raw_rid list_view) (index)

let list_view_get_selected list_view =
  if not ((Internal.is_valid_widget list_view)) then 0
  else
    Raw_controls.rlist_view_get_selected (Internal.widget_raw_rid list_view)

let list_view_scroll_to_item list_view index =
  if not ((Internal.is_valid_widget list_view)) then ()
  else
    Raw_controls.rlist_view_scroll_to_item (Internal.widget_raw_rid list_view) (index)

let tree_view_add_item ~tree_view ~parent_item text =
  if not ((Internal.is_valid_widget tree_view) && ((match parent_item with None -> true | Some value -> Internal.is_valid_widget value))) then Error (Error.invalid_handle "Rtree_view_add_item")
  else
    let rid = Raw_controls.rtree_view_add_item ~tree_view:(Internal.widget_raw_rid tree_view) ~parent_item:((match parent_item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value)) (text) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rtree_view_add_item")

let tree_item_destroy item =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Internal.destroy_tree_item item

let tree_view_clear_items tree_view =
  if not ((Internal.is_valid_widget tree_view)) then ()
  else
    Internal.clear_tree_view_items tree_view

let tree_item_is_valid item =
  if not ((Internal.is_valid_widget item)) then false
  else
    Raw_controls.rtree_item_is_valid (Internal.widget_raw_rid item)

let tree_item_set_text item text =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rtree_item_set_text (Internal.widget_raw_rid item) (text)

let tree_item_get_text item =
  if not ((Internal.is_valid_widget item)) then ""
  else
    Raw_controls.rtree_item_get_text (Internal.widget_raw_rid item)

let tree_item_set_expanded item expanded =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rtree_item_set_expanded (Internal.widget_raw_rid item) (expanded)

let tree_item_is_expanded item =
  if not ((Internal.is_valid_widget item)) then false
  else
    Raw_controls.rtree_item_is_expanded (Internal.widget_raw_rid item)

let tree_view_get_item_count tree_view =
  if not ((Internal.is_valid_widget tree_view)) then 0
  else
    Raw_controls.rtree_view_get_item_count (Internal.widget_raw_rid tree_view)

let tree_view_get_item tree_view index =
  if not ((Internal.is_valid_widget tree_view)) then None
  else
    let rid = Raw_controls.rtree_view_get_item (Internal.widget_raw_rid tree_view) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_item_get_parent item =
  if not ((Internal.is_valid_widget item)) then None
  else
    let rid = Raw_controls.rtree_item_get_parent (Internal.widget_raw_rid item) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_item_get_child_count item =
  if not ((Internal.is_valid_widget item)) then 0
  else
    Raw_controls.rtree_item_get_child_count (Internal.widget_raw_rid item)

let tree_item_get_child item index =
  if not ((Internal.is_valid_widget item)) then None
  else
    let rid = Raw_controls.rtree_item_get_child (Internal.widget_raw_rid item) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_view_set_selected_item ~tree_view ~item =
  if not ((Internal.is_valid_widget tree_view) && ((match item with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_controls.rtree_view_set_selected_item ~tree_view:(Internal.widget_raw_rid tree_view) ~item:((match item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let tree_view_get_selected_item tree_view =
  if not ((Internal.is_valid_widget tree_view)) then None
  else
    let rid = Raw_controls.rtree_view_get_selected_item (Internal.widget_raw_rid tree_view) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 =
  if not ((Internal.is_valid_widget item) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_controls.rtree_item_set_icon ~item:(Internal.widget_raw_rid item) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1)

let tree_item_set_text_color item ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rtree_item_set_text_color (Internal.widget_raw_rid item) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let tree_view_set_multi_select tree_view enabled =
  if not ((Internal.is_valid_widget tree_view)) then ()
  else
    Raw_controls.rtree_view_set_multi_select (Internal.widget_raw_rid tree_view) (enabled)

let tree_item_set_selected item selected =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rtree_item_set_selected (Internal.widget_raw_rid item) (selected)

let tree_item_is_selected item =
  if not ((Internal.is_valid_widget item)) then false
  else
    Raw_controls.rtree_item_is_selected (Internal.widget_raw_rid item)

let tree_view_clear_selection tree_view =
  if not ((Internal.is_valid_widget tree_view)) then ()
  else
    Raw_controls.rtree_view_clear_selection (Internal.widget_raw_rid tree_view)

let tree_view_get_selection_count tree_view =
  if not ((Internal.is_valid_widget tree_view)) then 0
  else
    Raw_controls.rtree_view_get_selection_count (Internal.widget_raw_rid tree_view)

let tree_view_get_selection tree_view index =
  if not ((Internal.is_valid_widget tree_view)) then None
  else
    let rid = Raw_controls.rtree_view_get_selection (Internal.widget_raw_rid tree_view) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_view_scroll_to_item ~tree_view ~item =
  if not ((Internal.is_valid_widget tree_view) && (Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rtree_view_scroll_to_item ~tree_view:(Internal.widget_raw_rid tree_view) ~item:(Internal.widget_raw_rid item)

let tree_view_set_drag_type tree_view type_ =
  if not ((Internal.is_valid_widget tree_view)) then ()
  else
    Raw_controls.rtree_view_set_drag_type (Internal.widget_raw_rid tree_view) (type_)

let tree_view_get_item_at tree_view ~local_x ~local_y =
  if not ((Internal.is_valid_widget tree_view)) then None
  else
    let rid = Raw_controls.rtree_view_get_item_at (Internal.widget_raw_rid tree_view) ~local_x:(local_x) ~local_y:(local_y) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tree_view_set_drop_highlight ~tree_view ~item whole_tree =
  if not ((Internal.is_valid_widget tree_view) && ((match item with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_controls.rtree_view_set_drop_highlight ~tree_view:(Internal.widget_raw_rid tree_view) ~item:((match item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value)) (whole_tree)

let menu_bar_set_native menu_bar native =
  if not ((Internal.is_valid_widget menu_bar)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget menu_bar in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rmenu_bar_set_native (Internal.widget_raw_rid menu_bar) (native)
    )

let menu_bar_is_native menu_bar =
  if not ((Internal.is_valid_widget menu_bar)) then false
  else
    Raw_controls.rmenu_bar_is_native (Internal.widget_raw_rid menu_bar)

let menu_add_menu menu_bar_or_menu title =
  if not ((Internal.is_valid_widget menu_bar_or_menu)) then Error (Error.invalid_handle "Rmenu_add_menu")
  else
    let rid = Raw_controls.rmenu_add_menu (Internal.widget_raw_rid menu_bar_or_menu) (title) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rmenu_add_menu")

let menu_set_title menu title =
  if not ((Internal.is_valid_widget menu)) then ()
  else
    Raw_controls.rmenu_set_title (Internal.widget_raw_rid menu) (title)

let menu_add_item menu text =
  if not ((Internal.is_valid_widget menu)) then Error (Error.invalid_handle "Rmenu_add_item")
  else
    let rid = Raw_controls.rmenu_add_item (Internal.widget_raw_rid menu) (text) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rmenu_add_item")

let menu_add_separator menu =
  if not ((Internal.is_valid_widget menu)) then Error (Error.invalid_handle "Rmenu_add_separator")
  else
    let rid = Raw_controls.rmenu_add_separator (Internal.widget_raw_rid menu) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rmenu_add_separator")

let menu_add_header menu text =
  if not ((Internal.is_valid_widget menu)) then Error (Error.invalid_handle "Rmenu_add_header")
  else
    let rid = Raw_controls.rmenu_add_header (Internal.widget_raw_rid menu) (text) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rmenu_add_header")

let menu_bar_add_divider menu_bar =
  if not ((Internal.is_valid_widget menu_bar)) then Error (Error.invalid_handle "Rmenu_bar_add_divider")
  else
    let rid = Raw_controls.rmenu_bar_add_divider (Internal.widget_raw_rid menu_bar) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rmenu_bar_add_divider")

let menu_set_title_color menu ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget menu)) then ()
  else
    Raw_controls.rmenu_set_title_color (Internal.widget_raw_rid menu) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let menu_item_set_text item text =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rmenu_item_set_text (Internal.widget_raw_rid item) (text)

let menu_item_get_text item =
  if not ((Internal.is_valid_widget item)) then ""
  else
    Raw_controls.rmenu_item_get_text (Internal.widget_raw_rid item)

let menu_item_set_shortcut item ~key ~modifiers =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rmenu_item_set_shortcut (Internal.widget_raw_rid item) ~key:(Types.Key.to_int key) ~modifiers:(Types.Modifier.to_int modifiers)

let menu_item_set_shortcut_text item text =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rmenu_item_set_shortcut_text (Internal.widget_raw_rid item) (text)

let menu_item_set_checkable item checkable =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rmenu_item_set_checkable (Internal.widget_raw_rid item) (checkable)

let menu_item_set_checked item checked =
  if not ((Internal.is_valid_widget item)) then ()
  else
    Raw_controls.rmenu_item_set_checked (Internal.widget_raw_rid item) (checked)

let menu_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 tint =
  if not ((Internal.is_valid_widget item) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_controls.rmenu_item_set_icon ~item:(Internal.widget_raw_rid item) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let menu_item_is_checked item =
  if not ((Internal.is_valid_widget item)) then false
  else
    Raw_controls.rmenu_item_is_checked (Internal.widget_raw_rid item)

let menu_open ~menu ~window ~x ~y =
  if not ((Internal.is_valid_widget menu) && (Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rmenu_open ~menu:(Internal.widget_raw_rid menu) ~window:(Internal.window_raw_rid window) ~x:(x) ~y:(y)
    )

let window_close_popups window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Internal.close_window_popups window

let tile_view_refresh tile_view =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_refresh (Internal.widget_raw_rid tile_view)

let tile_view_get_count tile_view =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_count (Internal.widget_raw_rid tile_view)

let tile_view_set_tile_size tile_view ~width ~height ~icon_size =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_tile_size (Internal.widget_raw_rid tile_view) ~width:(width) ~height:(height) ~icon_size:(icon_size)

let tile_view_set_empty_text tile_view text =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_empty_text (Internal.widget_raw_rid tile_view) (text)

let tile_view_set_icon_width tile_view width =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_icon_width (Internal.widget_raw_rid tile_view) (width)

let tile_view_get_section_count tile_view =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_section_count (Internal.widget_raw_rid tile_view)

let tile_view_get_section_of tile_view index =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_section_of (Internal.widget_raw_rid tile_view) (index)

let tile_view_set_section_folded tile_view section folded =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_section_folded (Internal.widget_raw_rid tile_view) (section) (folded)

let tile_view_is_section_folded tile_view section =
  if not ((Internal.is_valid_widget tile_view)) then false
  else
    Raw_controls.rtile_view_is_section_folded (Internal.widget_raw_rid tile_view) (section)

let tile_view_get_section_at tile_view ~local_x ~local_y =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_section_at (Internal.widget_raw_rid tile_view) ~local_x:(local_x) ~local_y:(local_y)

let tile_view_set_selected tile_view index selected =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_selected (Internal.widget_raw_rid tile_view) (index) (selected)

let tile_view_is_selected tile_view index =
  if not ((Internal.is_valid_widget tile_view)) then false
  else
    Raw_controls.rtile_view_is_selected (Internal.widget_raw_rid tile_view) (index)

let tile_view_clear_selection tile_view =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_clear_selection (Internal.widget_raw_rid tile_view)

let tile_view_select_only tile_view index =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_select_only (Internal.widget_raw_rid tile_view) (index)

let tile_view_get_current tile_view =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_current (Internal.widget_raw_rid tile_view)

let tile_view_get_selection_count tile_view =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_selection_count (Internal.widget_raw_rid tile_view)

let tile_view_get_selection tile_view nth =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_selection (Internal.widget_raw_rid tile_view) (nth)

let tile_view_scroll_to tile_view index =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_scroll_to (Internal.widget_raw_rid tile_view) (index)

let tile_view_get_item_at tile_view ~local_x ~local_y =
  if not ((Internal.is_valid_widget tile_view)) then 0
  else
    Raw_controls.rtile_view_get_item_at (Internal.widget_raw_rid tile_view) ~local_x:(local_x) ~local_y:(local_y)

let tile_view_set_drop_highlight tile_view index =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_drop_highlight (Internal.widget_raw_rid tile_view) (index)

let tile_view_set_drag_type tile_view type_ =
  if not ((Internal.is_valid_widget tile_view)) then ()
  else
    Raw_controls.rtile_view_set_drag_type (Internal.widget_raw_rid tile_view) (type_)

let table_add_column table header width =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_add_column (Internal.widget_raw_rid table) (header) (width)

let table_get_column_count table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_column_count (Internal.widget_raw_rid table)

let table_clear_columns table =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_clear_columns (Internal.widget_raw_rid table)

let table_set_column_header table column header =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_header (Internal.widget_raw_rid table) (column) (header)

let table_get_column_header table column =
  if not ((Internal.is_valid_widget table)) then ""
  else
    Raw_controls.rtable_get_column_header (Internal.widget_raw_rid table) (column)

let table_set_column_width table column width =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_width (Internal.widget_raw_rid table) (column) (width)

let table_get_column_width table column =
  if not ((Internal.is_valid_widget table)) then 0.0
  else
    Raw_controls.rtable_get_column_width (Internal.widget_raw_rid table) (column)

let table_set_column_fill table column fill =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_fill (Internal.widget_raw_rid table) (column) (fill)

let table_set_column_sortable table column sortable =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_sortable (Internal.widget_raw_rid table) (column) (sortable)

let table_set_column_align table column align =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_align (Internal.widget_raw_rid table) (column) (align)

let table_add_row table cells =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_add_row (Internal.widget_raw_rid table) (cells)

let table_set_cell table ~row ~column text =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_cell (Internal.widget_raw_rid table) ~row:(row) ~column:(column) (text)

let table_get_cell table ~row ~column =
  if not ((Internal.is_valid_widget table)) then ""
  else
    Raw_controls.rtable_get_cell (Internal.widget_raw_rid table) ~row:(row) ~column:(column)

let table_remove_row table row =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_remove_row (Internal.widget_raw_rid table) (row)

let table_clear_rows table =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_clear_rows (Internal.widget_raw_rid table)

let table_get_row_count table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_row_count (Internal.widget_raw_rid table)

let table_set_cell_text_color table ~row ~column ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_cell_text_color (Internal.widget_raw_rid table) ~row:(row) ~column:(column) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let table_set_multi_select table enabled =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_multi_select (Internal.widget_raw_rid table) (enabled)

let table_set_selection_mode table mode =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_selection_mode (Internal.widget_raw_rid table) (Types.Table_selection_mode.to_int mode)

let table_get_selection_mode table =
  if not ((Internal.is_valid_widget table)) then Types.Table_selection_mode.of_int 0
  else
    let raw_value = Raw_controls.rtable_get_selection_mode (Internal.widget_raw_rid table) in
    Types.Table_selection_mode.of_int raw_value

let table_set_row_selected table row selected =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_row_selected (Internal.widget_raw_rid table) (row) (selected)

let table_is_row_selected table row =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_is_row_selected (Internal.widget_raw_rid table) (row)

let table_select_range table ~first ~last selected =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_select_range (Internal.widget_raw_rid table) ~first:(first) ~last:(last) (selected)

let table_select_all table =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_select_all (Internal.widget_raw_rid table)

let table_clear_selection table =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_clear_selection (Internal.widget_raw_rid table)

let table_get_selection_count table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_selection_count (Internal.widget_raw_rid table)

let table_get_selection table index =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_selection (Internal.widget_raw_rid table) (index)

let table_get_selection_range_count table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_selection_range_count (Internal.widget_raw_rid table)

let table_get_selection_range table index =
  if not ((Internal.is_valid_widget table)) then (false, 0, 0)
  else
    Raw_controls.rtable_get_selection_range (Internal.widget_raw_rid table) (index)

let table_set_selected table row =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_selected (Internal.widget_raw_rid table) (row)

let table_get_selected table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_selected (Internal.widget_raw_rid table)

let table_get_current_row table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_current_row (Internal.widget_raw_rid table)

let table_scroll_to_row table row =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_scroll_to_row (Internal.widget_raw_rid table) (row)

let table_sort table column descending =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_sort (Internal.widget_raw_rid table) (column) (descending)

let table_get_sort_column table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_sort_column (Internal.widget_raw_rid table)

let table_is_sort_descending table =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_is_sort_descending (Internal.widget_raw_rid table)

let table_set_header_visible table visible =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_header_visible (Internal.widget_raw_rid table) (visible)

let table_set_grid_lines table visible =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_grid_lines (Internal.widget_raw_rid table) (visible)

let table_set_striped table striped =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_striped (Internal.widget_raw_rid table) (striped)

let table_set_column_editable table column editable =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_editable (Internal.widget_raw_rid table) (column) (editable)

let table_is_column_editable table column =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_is_column_editable (Internal.widget_raw_rid table) (column)

let table_edit_cell table ~row ~column =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_edit_cell (Internal.widget_raw_rid table) ~row:(row) ~column:(column)

let table_is_editing table =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_is_editing (Internal.widget_raw_rid table)

let table_end_edit table commit =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_end_edit (Internal.widget_raw_rid table) (commit)

let table_set_frozen_columns table count =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_frozen_columns (Internal.widget_raw_rid table) (count)

let table_get_frozen_columns table =
  if not ((Internal.is_valid_widget table)) then 0
  else
    Raw_controls.rtable_get_frozen_columns (Internal.widget_raw_rid table)

let table_set_column_kind table ~column ~kind =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_column_kind (Internal.widget_raw_rid table) ~column:(column) ~kind:(Types.Table_column_kind.to_int kind)

let table_get_column_kind table column =
  if not ((Internal.is_valid_widget table)) then Types.Table_column_kind.of_int 0
  else
    let raw_value = Raw_controls.rtable_get_column_kind (Internal.widget_raw_rid table) (column) in
    Types.Table_column_kind.of_int raw_value

let table_is_cell_checked table ~row ~column =
  if not ((Internal.is_valid_widget table)) then false
  else
    Raw_controls.rtable_is_cell_checked (Internal.widget_raw_rid table) ~row:(row) ~column:(column)

let table_set_cell_checked table ~row ~column checked =
  if not ((Internal.is_valid_widget table)) then ()
  else
    Raw_controls.rtable_set_cell_checked (Internal.widget_raw_rid table) ~row:(row) ~column:(column) (checked)

let tree_table_add_node tree_table parent cells =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_add_node (Internal.widget_raw_rid tree_table) (parent) (cells)

let tree_table_insert_node tree_table ~parent ~index cells =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_insert_node (Internal.widget_raw_rid tree_table) ~parent:(parent) ~index:(index) (cells)

let tree_table_remove_node tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_remove_node (Internal.widget_raw_rid tree_table) (node)

let tree_table_move_node tree_table ~node ~parent ~index =
  if not ((Internal.is_valid_widget tree_table)) then false
  else
    Raw_controls.rtree_table_move_node (Internal.widget_raw_rid tree_table) ~node:(node) ~parent:(parent) ~index:(index)

let tree_table_is_node_valid tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then false
  else
    Raw_controls.rtree_table_is_node_valid (Internal.widget_raw_rid tree_table) (node)

let tree_table_get_node_count tree_table =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_node_count (Internal.widget_raw_rid tree_table)

let tree_table_get_parent tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_parent (Internal.widget_raw_rid tree_table) (node)

let tree_table_get_child_count tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_child_count (Internal.widget_raw_rid tree_table) (node)

let tree_table_get_child tree_table ~node ~index =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_child (Internal.widget_raw_rid tree_table) ~node:(node) ~index:(index)

let tree_table_get_depth tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_depth (Internal.widget_raw_rid tree_table) (node)

let tree_table_set_node_cell tree_table ~node ~column text =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_set_node_cell (Internal.widget_raw_rid tree_table) ~node:(node) ~column:(column) (text)

let tree_table_get_node_cell tree_table ~node ~column =
  if not ((Internal.is_valid_widget tree_table)) then ""
  else
    Raw_controls.rtree_table_get_node_cell (Internal.widget_raw_rid tree_table) ~node:(node) ~column:(column)

let tree_table_set_node_icon tree_table node texture =
  if not ((Internal.is_valid_widget tree_table) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_controls.rtree_table_set_node_icon (Internal.widget_raw_rid tree_table) (node) ((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let tree_table_get_node_icon tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then None
  else
    let rid = Raw_controls.rtree_table_get_node_icon (Internal.widget_raw_rid tree_table) (node) in
    if Internal.is_valid_rid rid then
      Some (Internal.texture_of_rid rid)
    else None

let tree_table_set_node_has_children tree_table node has_children =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_set_node_has_children (Internal.widget_raw_rid tree_table) (node) (has_children)

let tree_table_set_expanded tree_table node expanded =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_set_expanded (Internal.widget_raw_rid tree_table) (node) (expanded)

let tree_table_is_expanded tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then false
  else
    Raw_controls.rtree_table_is_expanded (Internal.widget_raw_rid tree_table) (node)

let tree_table_expand_all tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_expand_all (Internal.widget_raw_rid tree_table) (node)

let tree_table_collapse_all tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_collapse_all (Internal.widget_raw_rid tree_table) (node)

let tree_table_get_row_node tree_table row =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_row_node (Internal.widget_raw_rid tree_table) (row)

let tree_table_get_node_row tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_node_row (Internal.widget_raw_rid tree_table) (node)

let tree_table_reveal_node tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_reveal_node (Internal.widget_raw_rid tree_table) (node)

let tree_table_select_node tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_select_node (Internal.widget_raw_rid tree_table) (node)

let tree_table_get_selected_node tree_table =
  if not ((Internal.is_valid_widget tree_table)) then 0
  else
    Raw_controls.rtree_table_get_selected_node (Internal.widget_raw_rid tree_table)

let tree_table_refresh tree_table node =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_refresh (Internal.widget_raw_rid tree_table) (node)

let tree_table_set_guide_lines tree_table visible =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_set_guide_lines (Internal.widget_raw_rid tree_table) (visible)

let tree_table_get_guide_lines tree_table =
  if not ((Internal.is_valid_widget tree_table)) then false
  else
    Raw_controls.rtree_table_get_guide_lines (Internal.widget_raw_rid tree_table)

let tree_table_set_type_search tree_table enabled =
  if not ((Internal.is_valid_widget tree_table)) then ()
  else
    Raw_controls.rtree_table_set_type_search (Internal.widget_raw_rid tree_table) (enabled)

let date_picker_set_date date_picker ~year ~month ~day =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_date (Internal.widget_raw_rid date_picker) ~year:(year) ~month:(month) ~day:(day)

let date_picker_get_date date_picker =
  if not ((Internal.is_valid_widget date_picker)) then (0, 0, 0)
  else
    Raw_controls.rdate_picker_get_date (Internal.widget_raw_rid date_picker)

let date_picker_set_range date_picker ~min_year ~min_month ~min_day ~max_year ~max_month ~max_day =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_range (Internal.widget_raw_rid date_picker) ~min_year:(min_year) ~min_month:(min_month) ~min_day:(min_day) ~max_year:(max_year) ~max_month:(max_month) ~max_day:(max_day)

let date_picker_set_first_day_of_week date_picker day =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_first_day_of_week (Internal.widget_raw_rid date_picker) (day)

let date_picker_set_format date_picker format =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_format (Internal.widget_raw_rid date_picker) (format)

let date_picker_get_text date_picker =
  if not ((Internal.is_valid_widget date_picker)) then ""
  else
    Raw_controls.rdate_picker_get_text (Internal.widget_raw_rid date_picker)

let date_picker_set_open date_picker open_ =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget date_picker in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_controls.rdate_picker_set_open (Internal.widget_raw_rid date_picker) (open_)
    )

let date_picker_is_open date_picker =
  if not ((Internal.is_valid_widget date_picker)) then false
  else
    Raw_controls.rdate_picker_is_open (Internal.widget_raw_rid date_picker)

let date_picker_set_time_zone date_picker zone =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_time_zone (Internal.widget_raw_rid date_picker) (zone)

let date_picker_get_time_zone date_picker =
  if not ((Internal.is_valid_widget date_picker)) then ""
  else
    Raw_controls.rdate_picker_get_time_zone (Internal.widget_raw_rid date_picker)

let date_picker_set_instant date_picker utc =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_instant (Internal.widget_raw_rid date_picker) (utc)

let date_picker_get_instant date_picker =
  if not ((Internal.is_valid_widget date_picker)) then 0.0
  else
    Raw_controls.rdate_picker_get_instant (Internal.widget_raw_rid date_picker)

let date_picker_set_selection_mode date_picker mode =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_selection_mode (Internal.widget_raw_rid date_picker) (Types.Date_selection_mode.to_int mode)

let date_picker_get_selection_mode date_picker =
  if not ((Internal.is_valid_widget date_picker)) then Types.Date_selection_mode.of_int 0
  else
    let raw_value = Raw_controls.rdate_picker_get_selection_mode (Internal.widget_raw_rid date_picker) in
    Types.Date_selection_mode.of_int raw_value

let date_picker_set_selection date_picker ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_selection (Internal.widget_raw_rid date_picker) ~start_year:(start_year) ~start_month:(start_month) ~start_day:(start_day) ~end_year:(end_year) ~end_month:(end_month) ~end_day:(end_day)

let date_picker_get_selection date_picker =
  if not ((Internal.is_valid_widget date_picker)) then (false, 0, 0, 0, 0, 0, 0)
  else
    Raw_controls.rdate_picker_get_selection (Internal.widget_raw_rid date_picker)

let date_picker_clear_selection date_picker =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_clear_selection (Internal.widget_raw_rid date_picker)

let date_picker_get_selection_instants date_picker =
  if not ((Internal.is_valid_widget date_picker)) then (false, 0.0, 0.0)
  else
    Raw_controls.rdate_picker_get_selection_instants (Internal.widget_raw_rid date_picker)

let date_picker_set_month_count date_picker months =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_month_count (Internal.widget_raw_rid date_picker) (months)

let date_picker_get_month_count date_picker =
  if not ((Internal.is_valid_widget date_picker)) then 0
  else
    Raw_controls.rdate_picker_get_month_count (Internal.widget_raw_rid date_picker)

let date_picker_set_selection_limits date_picker ~min_days ~max_days =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_selection_limits (Internal.widget_raw_rid date_picker) ~min_days:(min_days) ~max_days:(max_days)

let date_picker_set_placeholder date_picker text =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_set_placeholder (Internal.widget_raw_rid date_picker) (text)

let date_picker_add_preset date_picker label ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_add_preset (Internal.widget_raw_rid date_picker) (label) ~start_year:(start_year) ~start_month:(start_month) ~start_day:(start_day) ~end_year:(end_year) ~end_month:(end_month) ~end_day:(end_day)

let date_picker_clear_presets date_picker =
  if not ((Internal.is_valid_widget date_picker)) then ()
  else
    Raw_controls.rdate_picker_clear_presets (Internal.widget_raw_rid date_picker)

let date_picker_get_preset_count date_picker =
  if not ((Internal.is_valid_widget date_picker)) then 0
  else
    Raw_controls.rdate_picker_get_preset_count (Internal.widget_raw_rid date_picker)

let time_picker_set_time time_picker ~hour ~minute ~second =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_time (Internal.widget_raw_rid time_picker) ~hour:(hour) ~minute:(minute) ~second:(second)

let time_picker_get_time time_picker =
  if not ((Internal.is_valid_widget time_picker)) then (0, 0, 0)
  else
    Raw_controls.rtime_picker_get_time (Internal.widget_raw_rid time_picker)

let time_picker_set_seconds_visible time_picker visible =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_seconds_visible (Internal.widget_raw_rid time_picker) (visible)

let time_picker_set_minute_step time_picker step =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_minute_step (Internal.widget_raw_rid time_picker) (step)

let time_picker_set_clock time_picker clock =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_clock (Internal.widget_raw_rid time_picker) (Types.Clock.to_int clock)

let time_picker_get_clock time_picker =
  if not ((Internal.is_valid_widget time_picker)) then Types.Clock.of_int 0
  else
    let raw_value = Raw_controls.rtime_picker_get_clock (Internal.widget_raw_rid time_picker) in
    Types.Clock.of_int raw_value

let time_picker_get_text time_picker =
  if not ((Internal.is_valid_widget time_picker)) then ""
  else
    Raw_controls.rtime_picker_get_text (Internal.widget_raw_rid time_picker)

let time_picker_set_time_zone time_picker zone =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_time_zone (Internal.widget_raw_rid time_picker) (zone)

let time_picker_get_time_zone time_picker =
  if not ((Internal.is_valid_widget time_picker)) then ""
  else
    Raw_controls.rtime_picker_get_time_zone (Internal.widget_raw_rid time_picker)

let time_picker_set_time_zone_visible time_picker visible =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_time_zone_visible (Internal.widget_raw_rid time_picker) (visible)

let time_picker_set_date time_picker ~year ~month ~day =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_date (Internal.widget_raw_rid time_picker) ~year:(year) ~month:(month) ~day:(day)

let time_picker_get_date time_picker =
  if not ((Internal.is_valid_widget time_picker)) then (0, 0, 0)
  else
    Raw_controls.rtime_picker_get_date (Internal.widget_raw_rid time_picker)

let time_picker_set_instant time_picker utc =
  if not ((Internal.is_valid_widget time_picker)) then ()
  else
    Raw_controls.rtime_picker_set_instant (Internal.widget_raw_rid time_picker) (utc)

let time_picker_get_instant time_picker =
  if not ((Internal.is_valid_widget time_picker)) then 0.0
  else
    Raw_controls.rtime_picker_get_instant (Internal.widget_raw_rid time_picker)

let toast_show toast text seconds =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_show (Internal.widget_raw_rid toast) (text) (seconds)

let toast_show_kind toast text kind seconds =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_show_kind (Internal.widget_raw_rid toast) (text) (Types.Toast_kind.to_int kind) (seconds)

let toast_hide toast =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_hide (Internal.widget_raw_rid toast)

let toast_clear toast =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_clear (Internal.widget_raw_rid toast)

let toast_is_shown toast =
  if not ((Internal.is_valid_widget toast)) then false
  else
    Raw_controls.rtoast_is_shown (Internal.widget_raw_rid toast)

let toast_get_count toast =
  if not ((Internal.is_valid_widget toast)) then 0
  else
    Raw_controls.rtoast_get_count (Internal.widget_raw_rid toast)

let toast_get_text toast =
  if not ((Internal.is_valid_widget toast)) then ""
  else
    Raw_controls.rtoast_get_text (Internal.widget_raw_rid toast)

let toast_set_queue toast queue =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_set_queue (Internal.widget_raw_rid toast) (Types.Toast_queue.to_int queue)

let toast_get_queue toast =
  if not ((Internal.is_valid_widget toast)) then Types.Toast_queue.of_int 0
  else
    let raw_value = Raw_controls.rtoast_get_queue (Internal.widget_raw_rid toast) in
    Types.Toast_queue.of_int raw_value

let toast_set_max_visible toast count =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_set_max_visible (Internal.widget_raw_rid toast) (count)

let toast_set_kind toast kind =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_set_kind (Internal.widget_raw_rid toast) (Types.Toast_kind.to_int kind)

let toast_set_action_text toast text =
  if not ((Internal.is_valid_widget toast)) then ()
  else
    Raw_controls.rtoast_set_action_text (Internal.widget_raw_rid toast) (text)

let breadcrumb_set_items breadcrumb items =
  if not ((Internal.is_valid_widget breadcrumb)) then ()
  else
    Raw_controls.rbreadcrumb_set_items (Internal.widget_raw_rid breadcrumb) (items)

let breadcrumb_add_item breadcrumb text =
  if not ((Internal.is_valid_widget breadcrumb)) then 0
  else
    Raw_controls.rbreadcrumb_add_item (Internal.widget_raw_rid breadcrumb) (text)

let breadcrumb_truncate breadcrumb count =
  if not ((Internal.is_valid_widget breadcrumb)) then ()
  else
    Raw_controls.rbreadcrumb_truncate (Internal.widget_raw_rid breadcrumb) (count)

let breadcrumb_get_item_count breadcrumb =
  if not ((Internal.is_valid_widget breadcrumb)) then 0
  else
    Raw_controls.rbreadcrumb_get_item_count (Internal.widget_raw_rid breadcrumb)

let breadcrumb_get_item_text breadcrumb index =
  if not ((Internal.is_valid_widget breadcrumb)) then ""
  else
    Raw_controls.rbreadcrumb_get_item_text (Internal.widget_raw_rid breadcrumb) (index)

let rating_set_value rating value =
  if not ((Internal.is_valid_widget rating)) then ()
  else
    Raw_controls.rrating_set_value (Internal.widget_raw_rid rating) (value)

let rating_get_value rating =
  if not ((Internal.is_valid_widget rating)) then 0.0
  else
    Raw_controls.rrating_get_value (Internal.widget_raw_rid rating)

let rating_set_max rating max =
  if not ((Internal.is_valid_widget rating)) then ()
  else
    Raw_controls.rrating_set_max (Internal.widget_raw_rid rating) (max)

let rating_get_max rating =
  if not ((Internal.is_valid_widget rating)) then 0
  else
    Raw_controls.rrating_get_max (Internal.widget_raw_rid rating)

let rating_set_allow_half rating allow =
  if not ((Internal.is_valid_widget rating)) then ()
  else
    Raw_controls.rrating_set_allow_half (Internal.widget_raw_rid rating) (allow)

let rating_set_read_only rating read_only =
  if not ((Internal.is_valid_widget rating)) then ()
  else
    Raw_controls.rrating_set_read_only (Internal.widget_raw_rid rating) (read_only)

let rating_set_star_size rating size =
  if not ((Internal.is_valid_widget rating)) then ()
  else
    Raw_controls.rrating_set_star_size (Internal.widget_raw_rid rating) (size)

let pagination_set_page_count pagination count =
  if not ((Internal.is_valid_widget pagination)) then ()
  else
    Raw_controls.rpagination_set_page_count (Internal.widget_raw_rid pagination) (count)

let pagination_get_page_count pagination =
  if not ((Internal.is_valid_widget pagination)) then 0
  else
    Raw_controls.rpagination_get_page_count (Internal.widget_raw_rid pagination)

let pagination_set_page pagination page =
  if not ((Internal.is_valid_widget pagination)) then ()
  else
    Raw_controls.rpagination_set_page (Internal.widget_raw_rid pagination) (page)

let pagination_get_page pagination =
  if not ((Internal.is_valid_widget pagination)) then 0
  else
    Raw_controls.rpagination_get_page (Internal.widget_raw_rid pagination)

let pagination_set_siblings pagination siblings =
  if not ((Internal.is_valid_widget pagination)) then ()
  else
    Raw_controls.rpagination_set_siblings (Internal.widget_raw_rid pagination) (siblings)

let plot_set_title plot title =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_title (Internal.widget_raw_rid plot) (title)

let plot_get_title plot =
  if not ((Internal.is_valid_widget plot)) then ""
  else
    Raw_controls.rplot_get_title (Internal.widget_raw_rid plot)

let plot_add_series plot name =
  if not ((Internal.is_valid_widget plot)) then 0
  else
    Raw_controls.rplot_add_series (Internal.widget_raw_rid plot) (name)

let plot_remove_series plot series =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_remove_series (Internal.widget_raw_rid plot) (series)

let plot_clear plot =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_clear (Internal.widget_raw_rid plot)

let plot_get_series_count plot =
  if not ((Internal.is_valid_widget plot)) then 0
  else
    Raw_controls.rplot_get_series_count (Internal.widget_raw_rid plot)

let plot_set_series_name plot series name =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_name (Internal.widget_raw_rid plot) (series) (name)

let plot_get_series_name plot series =
  if not ((Internal.is_valid_widget plot)) then ""
  else
    Raw_controls.rplot_get_series_name (Internal.widget_raw_rid plot) (series)

let plot_add_point plot series ~x ~y =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_add_point (Internal.widget_raw_rid plot) (series) ~x:(x) ~y:(y)

let plot_clear_series_data plot series =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_clear_series_data (Internal.widget_raw_rid plot) (series)

let plot_get_point_count plot series =
  if not ((Internal.is_valid_widget plot)) then 0
  else
    Raw_controls.rplot_get_point_count (Internal.widget_raw_rid plot) (series)

let plot_get_point plot ~series ~index =
  if not ((Internal.is_valid_widget plot)) then (false, 0.0, 0.0)
  else
    Raw_controls.rplot_get_point (Internal.widget_raw_rid plot) ~series:(series) ~index:(index)

let plot_set_series_max_points plot ~series ~max =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_max_points (Internal.widget_raw_rid plot) ~series:(series) ~max:(max)

let plot_set_series_color plot series ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_color (Internal.widget_raw_rid plot) (series) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let plot_set_series_line plot ~series ~line width =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_line (Internal.widget_raw_rid plot) ~series:(series) ~line:(Types.Plot_line.to_int line) (width)

let plot_set_series_marker plot ~series ~marker size =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_marker (Internal.widget_raw_rid plot) ~series:(series) ~marker:(Types.Plot_marker.to_int marker) (size)

let plot_set_series_marker_filled plot series filled =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_marker_filled (Internal.widget_raw_rid plot) (series) (filled)

let plot_set_series_step plot ~series ~step =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_step (Internal.widget_raw_rid plot) ~series:(series) ~step:(step)

let plot_set_series_fill plot series opacity =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_fill (Internal.widget_raw_rid plot) (series) (opacity)

let plot_set_series_axes plot ~series ~x_axis ~y_axis =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_axes (Internal.widget_raw_rid plot) ~series:(series) ~x_axis:(Types.Plot_axis.to_int x_axis) ~y_axis:(Types.Plot_axis.to_int y_axis)

let plot_set_series_visible plot series visible =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_series_visible (Internal.widget_raw_rid plot) (series) (visible)

let plot_is_series_visible plot series =
  if not ((Internal.is_valid_widget plot)) then false
  else
    Raw_controls.rplot_is_series_visible (Internal.widget_raw_rid plot) (series)

let plot_set_axis_label plot axis label =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_label (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (label)

let plot_get_axis_label plot axis =
  if not ((Internal.is_valid_widget plot)) then ""
  else
    Raw_controls.rplot_get_axis_label (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_scale plot ~axis ~scale =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_scale (Internal.widget_raw_rid plot) ~axis:(Types.Plot_axis.to_int axis) ~scale:(Types.Plot_scale.to_int scale)

let plot_get_axis_scale plot axis =
  if not ((Internal.is_valid_widget plot)) then Types.Plot_scale.of_int 0
  else
    let raw_value = Raw_controls.rplot_get_axis_scale (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) in
    Types.Plot_scale.of_int raw_value

let plot_set_axis_linear_threshold plot axis threshold =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_linear_threshold (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (threshold)

let plot_set_axis_range plot axis ~min ~max =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_range (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) ~min:(min) ~max:(max)

let plot_get_axis_range plot axis =
  if not ((Internal.is_valid_widget plot)) then (0.0, 0.0)
  else
    Raw_controls.rplot_get_axis_range (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_auto_fit plot axis auto_fit =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_auto_fit (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (auto_fit)

let plot_is_axis_auto_fit plot axis =
  if not ((Internal.is_valid_widget plot)) then false
  else
    Raw_controls.rplot_is_axis_auto_fit (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_format plot axis format =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_format (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (format)

let plot_set_axis_visible plot ~axis ~visible =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_visible (Internal.widget_raw_rid plot) ~axis:(Types.Plot_axis.to_int axis) ~visible:(visible)

let plot_set_axis_grid plot axis grid =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_grid (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (grid)

let plot_set_axis_inverted plot axis inverted =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_inverted (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (inverted)

let plot_set_axis_locked plot axis locked =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_axis_locked (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (locked)

let plot_fit plot =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_fit (Internal.widget_raw_rid plot)

let plot_set_legend plot legend =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_legend (Internal.widget_raw_rid plot) (Types.Plot_legend.to_int legend)

let plot_set_crosshair plot crosshair =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_crosshair (Internal.widget_raw_rid plot) (crosshair)

let plot_set_mouse_text plot shown =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_mouse_text (Internal.widget_raw_rid plot) (shown)

let plot_set_tooltips plot shown =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_tooltips (Internal.widget_raw_rid plot) (shown)

let plot_get_mouse_position plot =
  if not ((Internal.is_valid_widget plot)) then (false, 0.0, 0.0)
  else
    Raw_controls.rplot_get_mouse_position (Internal.widget_raw_rid plot)

let plot_data_to_point plot ~x ~y =
  if not ((Internal.is_valid_widget plot)) then (0.0, 0.0)
  else
    Raw_controls.rplot_data_to_point (Internal.widget_raw_rid plot) ~x:(x) ~y:(y)

let plot_point_to_data plot ~point_x ~point_y =
  if not ((Internal.is_valid_widget plot)) then (0.0, 0.0)
  else
    Raw_controls.rplot_point_to_data (Internal.widget_raw_rid plot) ~point_x:(point_x) ~point_y:(point_y)

let plot_add_drag_line plot axis value label =
  if not ((Internal.is_valid_widget plot)) then 0
  else
    Raw_controls.rplot_add_drag_line (Internal.widget_raw_rid plot) (Types.Plot_axis.to_int axis) (value) (label)

let plot_remove_drag_line plot line =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_remove_drag_line (Internal.widget_raw_rid plot) (line)

let plot_get_drag_line_count plot =
  if not ((Internal.is_valid_widget plot)) then 0
  else
    Raw_controls.rplot_get_drag_line_count (Internal.widget_raw_rid plot)

let plot_set_drag_line_value plot line value =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_drag_line_value (Internal.widget_raw_rid plot) (line) (value)

let plot_get_drag_line_value plot line =
  if not ((Internal.is_valid_widget plot)) then 0.0
  else
    Raw_controls.rplot_get_drag_line_value (Internal.widget_raw_rid plot) (line)

let plot_set_drag_line_color plot line ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget plot)) then ()
  else
    Raw_controls.rplot_set_drag_line_color (Internal.widget_raw_rid plot) (line) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_create kind =
  let rid = Raw_controls.rchart_create (Types.Chart_kind.to_int kind) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rchart_create")

let chart_set_kind chart kind =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_kind (Internal.widget_raw_rid chart) (Types.Chart_kind.to_int kind)

let chart_get_kind chart =
  if not ((Internal.is_valid_widget chart)) then Types.Chart_kind.of_int 0
  else
    let raw_value = Raw_controls.rchart_get_kind (Internal.widget_raw_rid chart) in
    Types.Chart_kind.of_int raw_value

let chart_set_title chart title =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_title (Internal.widget_raw_rid chart) (title)

let chart_get_title chart =
  if not ((Internal.is_valid_widget chart)) then ""
  else
    Raw_controls.rchart_get_title (Internal.widget_raw_rid chart)

let chart_set_format chart format =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_format (Internal.widget_raw_rid chart) (format)

let chart_set_color chart ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_color (Internal.widget_raw_rid chart) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_set_legend chart shown =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_legend (Internal.widget_raw_rid chart) (shown)

let chart_clear chart =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_clear (Internal.widget_raw_rid chart)

let chart_get_hovered chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_hovered (Internal.widget_raw_rid chart)

let chart_add_slice chart label value =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_add_slice (Internal.widget_raw_rid chart) (label) (value)

let chart_remove_slice chart slice =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_remove_slice (Internal.widget_raw_rid chart) (slice)

let chart_get_slice_count chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_slice_count (Internal.widget_raw_rid chart)

let chart_set_slice_value chart slice value =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_slice_value (Internal.widget_raw_rid chart) (slice) (value)

let chart_get_slice_value chart slice =
  if not ((Internal.is_valid_widget chart)) then 0.0
  else
    Raw_controls.rchart_get_slice_value (Internal.widget_raw_rid chart) (slice)

let chart_set_slice_label chart slice label =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_slice_label (Internal.widget_raw_rid chart) (slice) (label)

let chart_get_slice_label chart slice =
  if not ((Internal.is_valid_widget chart)) then ""
  else
    Raw_controls.rchart_get_slice_label (Internal.widget_raw_rid chart) (slice)

let chart_set_slice_color chart slice ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_slice_color (Internal.widget_raw_rid chart) (slice) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_get_total chart =
  if not ((Internal.is_valid_widget chart)) then 0.0
  else
    Raw_controls.rchart_get_total (Internal.widget_raw_rid chart)

let chart_set_selected chart slice =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_selected (Internal.widget_raw_rid chart) (slice)

let chart_get_selected chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_selected (Internal.widget_raw_rid chart)

let chart_set_hole chart ratio =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_hole (Internal.widget_raw_rid chart) (ratio)

let chart_set_center_text chart ~text ~caption =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_center_text (Internal.widget_raw_rid chart) ~text:(text) ~caption:(caption)

let chart_set_range chart ~min ~max =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_range (Internal.widget_raw_rid chart) ~min:(min) ~max:(max)

let chart_get_range chart =
  if not ((Internal.is_valid_widget chart)) then (0.0, 0.0)
  else
    Raw_controls.rchart_get_range (Internal.widget_raw_rid chart)

let chart_set_value chart value =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_value (Internal.widget_raw_rid chart) (value)

let chart_get_value chart =
  if not ((Internal.is_valid_widget chart)) then 0.0
  else
    Raw_controls.rchart_get_value (Internal.widget_raw_rid chart)

let chart_add_band chart ~from ~to_ ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_add_band (Internal.widget_raw_rid chart) ~from:(from) ~to_:(to_) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_clear_bands chart =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_clear_bands (Internal.widget_raw_rid chart)

let chart_get_band_count chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_band_count (Internal.widget_raw_rid chart)

let chart_get_row_count chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_row_count (Internal.widget_raw_rid chart)

let chart_get_column_count chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_column_count (Internal.widget_raw_rid chart)

let chart_set_cell chart ~row ~column value =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_cell (Internal.widget_raw_rid chart) ~row:(row) ~column:(column) (value)

let chart_get_cell chart ~row ~column =
  if not ((Internal.is_valid_widget chart)) then 0.0
  else
    Raw_controls.rchart_get_cell (Internal.widget_raw_rid chart) ~row:(row) ~column:(column)

let chart_set_row_labels chart labels =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_row_labels (Internal.widget_raw_rid chart) (labels)

let chart_set_column_labels chart labels =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_column_labels (Internal.widget_raw_rid chart) (labels)

let chart_get_row_label chart row =
  if not ((Internal.is_valid_widget chart)) then ""
  else
    Raw_controls.rchart_get_row_label (Internal.widget_raw_rid chart) (row)

let chart_get_column_label chart column =
  if not ((Internal.is_valid_widget chart)) then ""
  else
    Raw_controls.rchart_get_column_label (Internal.widget_raw_rid chart) (column)

let chart_set_color_scale chart ~low_r ~low_g ~low_b ~low_a ~high_r ~high_g ~high_b ~high_a =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_color_scale (Internal.widget_raw_rid chart) ~low_r:(low_r) ~low_g:(low_g) ~low_b:(low_b) ~low_a:(low_a) ~high_r:(high_r) ~high_g:(high_g) ~high_b:(high_b) ~high_a:(high_a)

let chart_push_value chart value max_count =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_push_value (Internal.widget_raw_rid chart) (value) (max_count)

let chart_get_value_count chart =
  if not ((Internal.is_valid_widget chart)) then 0
  else
    Raw_controls.rchart_get_value_count (Internal.widget_raw_rid chart)

let chart_get_value_at chart index =
  if not ((Internal.is_valid_widget chart)) then 0.0
  else
    Raw_controls.rchart_get_value_at (Internal.widget_raw_rid chart) (index)

let chart_set_fill chart fill =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_fill (Internal.widget_raw_rid chart) (fill)

let chart_set_marker chart shown =
  if not ((Internal.is_valid_widget chart)) then ()
  else
    Raw_controls.rchart_set_marker (Internal.widget_raw_rid chart) (shown)

let pdf_is_available () =
  Raw_controls.rpdf_is_available ()

let pdf_view_load_file view path password =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rpdf_view_load_file (Internal.widget_raw_rid view) (path) (password)

let pdf_view_load_memory view data password =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rpdf_view_load_memory (Internal.widget_raw_rid view) (data) (password)

let pdf_view_close view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rpdf_view_close (Internal.widget_raw_rid view)

let pdf_view_get_status view =
  if not ((Internal.is_valid_widget view)) then Types.Pdf_status.of_int 0
  else
    let raw_value = Raw_controls.rpdf_view_get_status (Internal.widget_raw_rid view) in
    Types.Pdf_status.of_int raw_value

let pdf_view_get_page_count view =
  if not ((Internal.is_valid_widget view)) then 0
  else
    Raw_controls.rpdf_view_get_page_count (Internal.widget_raw_rid view)

let pdf_view_get_page_size view page =
  if not ((Internal.is_valid_widget view)) then (0.0, 0.0)
  else
    Raw_controls.rpdf_view_get_page_size (Internal.widget_raw_rid view) (page)

let pdf_view_set_page view page =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rpdf_view_set_page (Internal.widget_raw_rid view) (page)

let pdf_view_get_page view =
  if not ((Internal.is_valid_widget view)) then 0
  else
    Raw_controls.rpdf_view_get_page (Internal.widget_raw_rid view)

let pdf_view_set_zoom view zoom =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rpdf_view_set_zoom (Internal.widget_raw_rid view) (zoom)

let pdf_view_get_zoom view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_controls.rpdf_view_get_zoom (Internal.widget_raw_rid view)

let pdf_view_set_fit view fit =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rpdf_view_set_fit (Internal.widget_raw_rid view) (Types.Pdf_fit.to_int fit)

let pdf_view_get_fit view =
  if not ((Internal.is_valid_widget view)) then Types.Pdf_fit.of_int 0
  else
    let raw_value = Raw_controls.rpdf_view_get_fit (Internal.widget_raw_rid view) in
    Types.Pdf_fit.of_int raw_value

let pdf_view_get_title view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rpdf_view_get_title (Internal.widget_raw_rid view)

let pdf_view_get_page_text view page =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rpdf_view_get_page_text (Internal.widget_raw_rid view) (page)

let carousel_create () =
  let rid = Raw_controls.rcarousel_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rcarousel_create")

let carousel_set_page carousel page animated =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_page (Internal.widget_raw_rid carousel) (page) (animated)

let carousel_get_page carousel =
  if not ((Internal.is_valid_widget carousel)) then 0
  else
    Raw_controls.rcarousel_get_page (Internal.widget_raw_rid carousel)

let carousel_get_page_count carousel =
  if not ((Internal.is_valid_widget carousel)) then 0
  else
    Raw_controls.rcarousel_get_page_count (Internal.widget_raw_rid carousel)

let carousel_next carousel =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_next (Internal.widget_raw_rid carousel)

let carousel_prev carousel =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_prev (Internal.widget_raw_rid carousel)

let carousel_set_loop carousel loop =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_loop (Internal.widget_raw_rid carousel) (loop)

let carousel_get_loop carousel =
  if not ((Internal.is_valid_widget carousel)) then false
  else
    Raw_controls.rcarousel_get_loop (Internal.widget_raw_rid carousel)

let carousel_set_autoplay carousel seconds =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_autoplay (Internal.widget_raw_rid carousel) (seconds)

let carousel_get_autoplay carousel =
  if not ((Internal.is_valid_widget carousel)) then 0.0
  else
    Raw_controls.rcarousel_get_autoplay (Internal.widget_raw_rid carousel)

let carousel_set_indicators_visible carousel visible =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_indicators_visible (Internal.widget_raw_rid carousel) (visible)

let carousel_get_indicators_visible carousel =
  if not ((Internal.is_valid_widget carousel)) then false
  else
    Raw_controls.rcarousel_get_indicators_visible (Internal.widget_raw_rid carousel)

let carousel_set_arrows_visible carousel visible =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_arrows_visible (Internal.widget_raw_rid carousel) (visible)

let carousel_get_arrows_visible carousel =
  if not ((Internal.is_valid_widget carousel)) then false
  else
    Raw_controls.rcarousel_get_arrows_visible (Internal.widget_raw_rid carousel)

let carousel_set_orientation carousel orientation =
  if not ((Internal.is_valid_widget carousel)) then ()
  else
    Raw_controls.rcarousel_set_orientation (Internal.widget_raw_rid carousel) (Types.Orientation.to_int orientation)

let carousel_get_orientation carousel =
  if not ((Internal.is_valid_widget carousel)) then Types.Orientation.of_int 0
  else
    let raw_value = Raw_controls.rcarousel_get_orientation (Internal.widget_raw_rid carousel) in
    Types.Orientation.of_int raw_value

let map_view_create () =
  let rid = Raw_controls.rmap_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmap_view_create")

let map_view_set_center map ~latitude ~longitude =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_center (Internal.widget_raw_rid map) ~latitude:(latitude) ~longitude:(longitude)

let map_view_get_center map =
  if not ((Internal.is_valid_widget map)) then (0.0, 0.0)
  else
    Raw_controls.rmap_view_get_center (Internal.widget_raw_rid map)

let map_view_set_zoom map zoom =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_zoom (Internal.widget_raw_rid map) (zoom)

let map_view_get_zoom map =
  if not ((Internal.is_valid_widget map)) then 0.0
  else
    Raw_controls.rmap_view_get_zoom (Internal.widget_raw_rid map)

let map_view_set_zoom_range map ~min_zoom ~max_zoom =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_zoom_range (Internal.widget_raw_rid map) ~min_zoom:(min_zoom) ~max_zoom:(max_zoom)

let map_view_get_zoom_range map =
  if not ((Internal.is_valid_widget map)) then (0.0, 0.0)
  else
    Raw_controls.rmap_view_get_zoom_range (Internal.widget_raw_rid map)

let map_view_animate_to map ~latitude ~longitude ~zoom =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_animate_to (Internal.widget_raw_rid map) ~latitude:(latitude) ~longitude:(longitude) ~zoom:(zoom)

let map_view_screen_to_latlon map ~x ~y =
  if not ((Internal.is_valid_widget map)) then (0.0, 0.0)
  else
    Raw_controls.rmap_view_screen_to_latlon (Internal.widget_raw_rid map) ~x:(x) ~y:(y)

let map_view_latlon_to_screen map ~latitude ~longitude =
  if not ((Internal.is_valid_widget map)) then (0.0, 0.0)
  else
    Raw_controls.rmap_view_latlon_to_screen (Internal.widget_raw_rid map) ~latitude:(latitude) ~longitude:(longitude)

let map_view_set_tile_data map ~z ~x ~y data =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_tile_data (Internal.widget_raw_rid map) ~z:(z) ~x:(x) ~y:(y) (data)

let map_view_set_tile_failed map ~z ~x ~y =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_tile_failed (Internal.widget_raw_rid map) ~z:(z) ~x:(x) ~y:(y)

let map_view_set_tile_path map path_template =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_tile_path (Internal.widget_raw_rid map) (path_template)

let map_view_get_tile_path map =
  if not ((Internal.is_valid_widget map)) then ""
  else
    Raw_controls.rmap_view_get_tile_path (Internal.widget_raw_rid map)

let map_view_set_tile_size map size =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_tile_size (Internal.widget_raw_rid map) (size)

let map_view_get_tile_size map =
  if not ((Internal.is_valid_widget map)) then 0
  else
    Raw_controls.rmap_view_get_tile_size (Internal.widget_raw_rid map)

let map_view_set_cache_size map bytes =
  let bytes = Internal.size_t_of_int ~what:"Rmap_view_set_cache_size" bytes in
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_cache_size (Internal.widget_raw_rid map) (bytes)

let map_view_get_cache_usage map =
  if not ((Internal.is_valid_widget map)) then 0
  else
    let raw_value = Raw_controls.rmap_view_get_cache_usage (Internal.widget_raw_rid map) in
    Internal.int_of_size_t ~what:"Rmap_view_get_cache_usage" raw_value

let map_view_clear_tiles map =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_clear_tiles (Internal.widget_raw_rid map)

let map_view_get_tile_state map ~z ~x ~y =
  if not ((Internal.is_valid_widget map)) then Types.Map_tile_state.of_int 0
  else
    let raw_value = Raw_controls.rmap_view_get_tile_state (Internal.widget_raw_rid map) ~z:(z) ~x:(x) ~y:(y) in
    Types.Map_tile_state.of_int raw_value

let map_view_add_marker map ~latitude ~longitude label =
  if not ((Internal.is_valid_widget map)) then 0
  else
    Raw_controls.rmap_view_add_marker (Internal.widget_raw_rid map) ~latitude:(latitude) ~longitude:(longitude) (label)

let map_view_remove_marker map marker =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_remove_marker (Internal.widget_raw_rid map) (marker)

let map_view_clear_markers map =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_clear_markers (Internal.widget_raw_rid map)

let map_view_get_marker_count map =
  if not ((Internal.is_valid_widget map)) then 0
  else
    Raw_controls.rmap_view_get_marker_count (Internal.widget_raw_rid map)

let map_view_set_marker_position map marker ~latitude ~longitude =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_marker_position (Internal.widget_raw_rid map) (marker) ~latitude:(latitude) ~longitude:(longitude)

let map_view_set_marker_label map marker label =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_marker_label (Internal.widget_raw_rid map) (marker) (label)

let map_view_set_marker_color map marker ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_marker_color (Internal.widget_raw_rid map) (marker) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let map_view_set_attribution map text =
  if not ((Internal.is_valid_widget map)) then ()
  else
    Raw_controls.rmap_view_set_attribution (Internal.widget_raw_rid map) (text)

let map_view_get_attribution map =
  if not ((Internal.is_valid_widget map)) then ""
  else
    Raw_controls.rmap_view_get_attribution (Internal.widget_raw_rid map)

let system_web_view_is_supported () =
  Raw_controls.rsystem_web_view_is_supported ()

let system_web_view_create () =
  let rid = Raw_controls.rsystem_web_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rsystem_web_view_create")

let system_web_view_load_url view url =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_load_url (Internal.widget_raw_rid view) (url)

let system_web_view_load_file view path =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_load_file (Internal.widget_raw_rid view) (path)

let system_web_view_load_html view html base_url =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_load_html (Internal.widget_raw_rid view) (html) (base_url)

let system_web_view_reload view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_reload (Internal.widget_raw_rid view)

let system_web_view_stop view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_stop (Internal.widget_raw_rid view)

let system_web_view_go_back view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_go_back (Internal.widget_raw_rid view)

let system_web_view_go_forward view =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rsystem_web_view_go_forward (Internal.widget_raw_rid view)

let system_web_view_can_go_back view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rsystem_web_view_can_go_back (Internal.widget_raw_rid view)

let system_web_view_can_go_forward view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rsystem_web_view_can_go_forward (Internal.widget_raw_rid view)

let system_web_view_get_url view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rsystem_web_view_get_url (Internal.widget_raw_rid view)

let system_web_view_get_title view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rsystem_web_view_get_title (Internal.widget_raw_rid view)

let system_web_view_is_loading view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rsystem_web_view_is_loading (Internal.widget_raw_rid view)

let system_web_view_get_error view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_controls.rsystem_web_view_get_error (Internal.widget_raw_rid view)

let media_is_supported () =
  Raw_controls.rmedia_is_supported ()

let media_get_backend_name () =
  Raw_controls.rmedia_get_backend_name ()

let media_player_create () =
  let rid = Raw_controls.rmedia_player_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.media_player_of_rid rid)
  else Error (Error.last_or "Rmedia_player_create")

let media_player_destroy player =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Internal.destroy_media_player player

let media_player_is_valid player =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_is_valid (Internal.media_player_raw_rid player)

let media_player_load_file player path =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_load_file (Internal.media_player_raw_rid player) (path)

let media_player_load_url player url =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_load_url (Internal.media_player_raw_rid player) (url)

let media_player_close player =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_close (Internal.media_player_raw_rid player)

let media_player_get_source player =
  if not ((Internal.is_valid_media_player player)) then ""
  else
    Raw_controls.rmedia_player_get_source (Internal.media_player_raw_rid player)

let media_player_play player =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_play (Internal.media_player_raw_rid player)

let media_player_pause player =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_pause (Internal.media_player_raw_rid player)

let media_player_stop player =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_stop (Internal.media_player_raw_rid player)

let media_player_seek player seconds =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_seek (Internal.media_player_raw_rid player) (seconds)

let media_player_get_state player =
  if not ((Internal.is_valid_media_player player)) then Types.Media_state.of_int 0
  else
    let raw_value = Raw_controls.rmedia_player_get_state (Internal.media_player_raw_rid player) in
    Types.Media_state.of_int raw_value

let media_player_get_position player =
  if not ((Internal.is_valid_media_player player)) then 0.0
  else
    Raw_controls.rmedia_player_get_position (Internal.media_player_raw_rid player)

let media_player_get_duration player =
  if not ((Internal.is_valid_media_player player)) then 0.0
  else
    Raw_controls.rmedia_player_get_duration (Internal.media_player_raw_rid player)

let media_player_get_video_size player =
  if not ((Internal.is_valid_media_player player)) then (false, 0, 0)
  else
    Raw_controls.rmedia_player_get_video_size (Internal.media_player_raw_rid player)

let media_player_has_audio player =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_has_audio (Internal.media_player_raw_rid player)

let media_player_get_error player =
  if not ((Internal.is_valid_media_player player)) then ""
  else
    Raw_controls.rmedia_player_get_error (Internal.media_player_raw_rid player)

let media_player_set_volume player volume =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_set_volume (Internal.media_player_raw_rid player) (volume)

let media_player_get_volume player =
  if not ((Internal.is_valid_media_player player)) then 0.0
  else
    Raw_controls.rmedia_player_get_volume (Internal.media_player_raw_rid player)

let media_player_set_muted player muted =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_set_muted (Internal.media_player_raw_rid player) (muted)

let media_player_is_muted player =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_is_muted (Internal.media_player_raw_rid player)

let media_player_set_loop player loop =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_set_loop (Internal.media_player_raw_rid player) (loop)

let media_player_get_loop player =
  if not ((Internal.is_valid_media_player player)) then false
  else
    Raw_controls.rmedia_player_get_loop (Internal.media_player_raw_rid player)

let media_player_set_rate player rate =
  if not ((Internal.is_valid_media_player player)) then ()
  else
    Raw_controls.rmedia_player_set_rate (Internal.media_player_raw_rid player) (rate)

let media_player_get_rate player =
  if not ((Internal.is_valid_media_player player)) then 0.0
  else
    Raw_controls.rmedia_player_get_rate (Internal.media_player_raw_rid player)

let media_player_get_texture player =
  if not ((Internal.is_valid_media_player player)) then None
  else
    let rid = Raw_controls.rmedia_player_get_texture (Internal.media_player_raw_rid player) in
    if Internal.is_valid_rid rid then
      Some (Internal.texture_of_rid rid)
    else None

let media_player_get_frame_count player =
  if not ((Internal.is_valid_media_player player)) then 0
  else
    Raw_controls.rmedia_player_get_frame_count (Internal.media_player_raw_rid player)

let sound_play path volume =
  let rid = Raw_controls.rsound_play (path) (volume) in
  if Internal.is_valid_rid rid then
    Ok (Internal.media_player_of_rid rid)
  else Error (Error.last_or "Rsound_play")

let sound_stop_all () =
  Raw_controls.rsound_stop_all ()

let video_view_create () =
  let rid = Raw_controls.rvideo_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rvideo_view_create")

let video_view_get_player view =
  if not ((Internal.is_valid_widget view)) then None
  else
    let rid = Raw_controls.rvideo_view_get_player (Internal.widget_raw_rid view) in
    if Internal.is_valid_rid rid then
      Some (Internal.media_player_of_rid rid)
    else None

let video_view_load_file view path =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_load_file (Internal.widget_raw_rid view) (path)

let video_view_load_url view url =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_load_url (Internal.widget_raw_rid view) (url)

let video_view_set_autoplay view autoplay =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rvideo_view_set_autoplay (Internal.widget_raw_rid view) (autoplay)

let video_view_get_autoplay view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_get_autoplay (Internal.widget_raw_rid view)

let video_view_set_stretch view stretch =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rvideo_view_set_stretch (Internal.widget_raw_rid view) (Types.Stretch.to_int stretch)

let video_view_get_stretch view =
  if not ((Internal.is_valid_widget view)) then Types.Stretch.of_int 0
  else
    let raw_value = Raw_controls.rvideo_view_get_stretch (Internal.widget_raw_rid view) in
    Types.Stretch.of_int raw_value

let video_view_set_controls view shown =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rvideo_view_set_controls (Internal.widget_raw_rid view) (shown)

let video_view_get_controls view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_get_controls (Internal.widget_raw_rid view)

let video_view_are_controls_visible view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_are_controls_visible (Internal.widget_raw_rid view)

let video_view_set_fullscreen view fullscreen =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_controls.rvideo_view_set_fullscreen (Internal.widget_raw_rid view) (fullscreen)

let video_view_is_fullscreen view =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_controls.rvideo_view_is_fullscreen (Internal.widget_raw_rid view)

let pdf_document_create () =
  let rid = Raw_controls.rpdf_document_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.resource_of_rid rid)
  else Error (Error.last_or "Rpdf_document_create")

let pdf_document_delete document =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Internal.destroy_pdf_document document

let pdf_document_set_title document title =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_title (Internal.resource_raw_rid document) (title)

let pdf_document_set_author document author =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_author (Internal.resource_raw_rid document) (author)

let pdf_document_set_subject document subject =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_subject (Internal.resource_raw_rid document) (subject)

let pdf_document_add_page document ~width ~height =
  if not ((Internal.is_valid_resource document)) then 0
  else
    Raw_controls.rpdf_document_add_page (Internal.resource_raw_rid document) ~width:(width) ~height:(height)

let pdf_document_get_page_count document =
  if not ((Internal.is_valid_resource document)) then 0
  else
    Raw_controls.rpdf_document_get_page_count (Internal.resource_raw_rid document)

let pdf_document_set_fill_color document ~r ~g ~b ~a =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_fill_color (Internal.resource_raw_rid document) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let pdf_document_set_stroke_color document ~r ~g ~b ~a =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_stroke_color (Internal.resource_raw_rid document) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let pdf_document_set_line_width document width =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_line_width (Internal.resource_raw_rid document) (width)

let pdf_document_draw_rect document ~x ~y ~width ~height ~radius paint =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_draw_rect (Internal.resource_raw_rid document) ~x:(x) ~y:(y) ~width:(width) ~height:(height) ~radius:(radius) (Types.Pdf_paint.to_int paint)

let pdf_document_draw_ellipse document ~x ~y ~width ~height paint =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_draw_ellipse (Internal.resource_raw_rid document) ~x:(x) ~y:(y) ~width:(width) ~height:(height) (Types.Pdf_paint.to_int paint)

let pdf_document_draw_line document ~x1 ~y1 ~x2 ~y2 =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_draw_line (Internal.resource_raw_rid document) ~x1:(x1) ~y1:(y1) ~x2:(x2) ~y2:(y2)

let pdf_document_add_font document data =
  if not ((Internal.is_valid_resource document)) then 0
  else
    Raw_controls.rpdf_document_add_font (Internal.resource_raw_rid document) (data)

let pdf_document_add_font_from_file document path =
  if not ((Internal.is_valid_resource document)) then 0
  else
    Raw_controls.rpdf_document_add_font_from_file (Internal.resource_raw_rid document) (path)

let pdf_document_set_font document font size style =
  if not ((Internal.is_valid_resource document)) then ()
  else
    Raw_controls.rpdf_document_set_font (Internal.resource_raw_rid document) (font) (size) (Types.Pdf_text_style.to_int style)

let pdf_document_get_line_height document =
  if not ((Internal.is_valid_resource document)) then 0.0
  else
    Raw_controls.rpdf_document_get_line_height (Internal.resource_raw_rid document)

let pdf_document_measure_text document text =
  if not ((Internal.is_valid_resource document)) then 0.0
  else
    Raw_controls.rpdf_document_measure_text (Internal.resource_raw_rid document) (text)

let pdf_document_draw_text document ~x ~y text =
  if not ((Internal.is_valid_resource document)) then 0.0
  else
    Raw_controls.rpdf_document_draw_text (Internal.resource_raw_rid document) ~x:(x) ~y:(y) (text)

let pdf_document_draw_paragraph document ~x ~y ~width text align =
  if not ((Internal.is_valid_resource document)) then 0.0
  else
    Raw_controls.rpdf_document_draw_paragraph (Internal.resource_raw_rid document) ~x:(x) ~y:(y) ~width:(width) (text) (Types.Rh_align.to_int align)

let pdf_document_draw_window ~document ~window ~x ~y ~width ~height =
  if not ((Internal.is_valid_resource document) && (Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_controls.rpdf_document_draw_window ~document:(Internal.resource_raw_rid document) ~window:(Internal.window_raw_rid window) ~x:(x) ~y:(y) ~width:(width) ~height:(height)

let pdf_document_save document path =
  if not ((Internal.is_valid_resource document)) then false
  else
    Raw_controls.rpdf_document_save (Internal.resource_raw_rid document) (path)
