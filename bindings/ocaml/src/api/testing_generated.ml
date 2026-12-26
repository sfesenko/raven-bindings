(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let test_set_deterministic enabled =
  Raw_testing.rtest_set_deterministic (enabled)

let test_is_deterministic () =
  Raw_testing.rtest_is_deterministic ()

let test_set_fake_media duration ~width ~height fps =
  Raw_testing.rtest_set_fake_media (duration) ~width:(width) ~height:(height) (fps)

let test_get_platform_tag () =
  Raw_testing.rtest_get_platform_tag ()

let test_find scope path =
  if not ((Internal.is_valid_target scope)) then None
  else
    let rid = Raw_testing.rtest_find (Internal.target_raw_rid scope) (path) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let test_click widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_click (Internal.widget_raw_rid widget)
    )

let test_double_click widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_double_click (Internal.widget_raw_rid widget)
    )

let test_right_click widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_right_click (Internal.widget_raw_rid widget)
    )

let test_click_at target ~x ~y ~button ~clicks ~modifiers =
  if not ((Internal.is_valid_target target)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_target target in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_click_at (Internal.target_raw_rid target) ~x:(x) ~y:(y) ~button:(Types.Mouse_button.to_int button) ~clicks:(clicks) ~modifiers:(Types.Modifier.to_int modifiers)
    )

let test_hover widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_hover (Internal.widget_raw_rid widget)
    )

let test_hover_at target ~x ~y =
  if not ((Internal.is_valid_target target)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_target target in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_hover_at (Internal.target_raw_rid target) ~x:(x) ~y:(y)
    )

let test_drag widget ~dx ~dy =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_drag (Internal.widget_raw_rid widget) ~dx:(dx) ~dy:(dy)
    )

let test_drag_to ~from ~to_ =
  if not ((Internal.is_valid_widget from) && (Internal.is_valid_widget to_)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget from @ Internal.snapshot_popups_of_widget to_ in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_drag_to ~from:(Internal.widget_raw_rid from) ~to_:(Internal.widget_raw_rid to_)
    )

let test_scroll widget ~wheel_x ~wheel_y =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_scroll (Internal.widget_raw_rid widget) ~wheel_x:(wheel_x) ~wheel_y:(wheel_y)
    )

let test_key target ~key ~modifiers =
  if not ((Internal.is_valid_target target)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_target target in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_key (Internal.target_raw_rid target) ~key:(Types.Key.to_int key) ~modifiers:(Types.Modifier.to_int modifiers)
    )

let test_type_text target text =
  if not ((Internal.is_valid_target target)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_target target in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_type_text (Internal.target_raw_rid target) (text)
    )

let test_tap widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_tap (Internal.widget_raw_rid widget)
    )

let test_swipe widget ~dx ~dy ~seconds =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget widget in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_testing.rtest_swipe (Internal.widget_raw_rid widget) ~dx:(dx) ~dy:(dy) ~seconds:(seconds)
    )

let test_pump frames =
  let __popup_snapshots = Internal.snapshot_known_popups () in
  Fun.protect
    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
    (fun () ->
      Raw_testing.rtest_pump (frames)
  )

let test_is_idle () =
  Raw_testing.rtest_is_idle ()

let test_settle max_seconds =
  let __popup_snapshots = Internal.snapshot_known_popups () in
  Fun.protect
    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
    (fun () ->
      Raw_testing.rtest_settle (max_seconds)
  )

let test_get_text widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_testing.rtest_get_text (Internal.widget_raw_rid widget)

let test_is_shown widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_testing.rtest_is_shown (Internal.widget_raw_rid widget)

let test_is_checked widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_testing.rtest_is_checked (Internal.widget_raw_rid widget)

let test_dump_tree target =
  if not (((match target with None -> true | Some value -> Internal.is_valid_target value))) then ""
  else
    Raw_testing.rtest_dump_tree ((match target with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.target_raw_rid value))

let test_save_tree target path =
  if not (((match target with None -> true | Some value -> Internal.is_valid_target value))) then false
  else
    Raw_testing.rtest_save_tree ((match target with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.target_raw_rid value)) (path)

let test_save_png target path =
  if not ((Internal.is_valid_target target)) then false
  else
    Raw_testing.rtest_save_png (Internal.target_raw_rid target) (path)

let test_run_script script source_name =
  let __popup_snapshots = Internal.snapshot_known_popups () in
  Fun.protect
    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
    (fun () ->
      Raw_testing.rtest_run_script (script) (source_name)
  )

let test_get_script_error () =
  Raw_testing.rtest_get_script_error ()
