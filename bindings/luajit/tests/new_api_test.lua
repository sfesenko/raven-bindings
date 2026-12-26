local function callback(app, widget, event)
	local registry = app._callbacks[widget.id]
	assert(registry, "no callback registry for " .. tostring(widget.id))
	local bound = assert(registry[event], "no bound event " .. tostring(event))
	return bound.callback, bound
end

return function(h)
	h.test("MediaPlayer wrapper supports lifecycle, properties and methods", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local native_errors = {}
			app:on_error(function(info)
				native_errors[#native_errors + 1] = info
			end)
			app:last_error()
			local player = assert(app:media_player())
			local player_id = player.id
			h.eq(player._class.name, "MediaPlayer", "media player class")
			h.eq(player._class.kind, "media_player", "media player kind")
			h.eq(player:is_valid(), true, "new media player valid")
			h.eq(player_id > 0, true, "media player id positive")
			h.eq(app:wrap(player_id) == player, true, "media player wrapper cached")
			h.eq(raw.Rmedia_player_is_valid(player_id) ~= 0, true,
				"raw media player valid")

			h.eq(player.source, "", "default source")
			h.eq(player.state, "empty", "default state")
			h.eq(player.position, 0, "default position")
			h.eq(player.duration, 0, "default duration")
			local size = player.video_size
			h.eq(size.has_video, false, "default has_video")
			h.eq(size.width, 0, "default video width")
			h.eq(size.height, 0, "default video height")
			h.eq(player.has_audio, false, "default has_audio")
			h.eq(player.error, "", "default error")
			h.eq(player.volume, 1, "default volume")
			h.eq(player.muted, false, "default muted")
			h.eq(player.loop, false, "default loop")
			h.eq(player.rate, 1, "default rate")
			h.eq(player.frame_count, 0, "default frame_count")

			player.volume = 0.25
			h.eq(player.volume, 0.25, "volume setter/getter")
			h.raises(function() player.volume = math.huge end, "finite number")
			player.muted = true
			h.eq(player.muted, true, "muted setter/getter")
			player.muted = 0
			h.eq(player.muted, false, "muted bool 0")
			player.loop = 1
			h.eq(player.loop, true, "loop bool 1")
			player.loop = nil
			h.eq(player.loop, false, "loop nil")
			player.rate = 2
			h.eq(player.rate, 2, "rate setter/getter")
			h.raises(function() player.muted = "yes" end, "boolean or 0/1")

			h.eq(player:load_file(""), false, "empty file load false")
			h.eq(player.source, "", "empty load source")
			h.eq(player.state, "empty", "empty load state")
			h.eq(player:load_url(""), false, "empty url load false")
			player:play()
			player:pause()
			player:stop()
			player:seek(0)
			player:close()
			app:step(0)
			h.eq(#native_errors, 0,
				"media player operations do not report native errors")
			h.eq(player:is_valid(), true, "empty player survives transport calls")

			h.eq(player:destroy(), player, "destroy returns wrapper")
			h.eq(player:is_valid(), false, "destroyed media player invalid")
			h.eq(app._wrappers[player_id], nil, "destroyed player wrapper removed")
			h.eq(app:wrap(player_id), nil, "destroyed player does not wrap")
			h.raises(function() player:play() end, "is gone")

			local native = assert(app:media_player())
			local native_id = native.id
			raw.Rmedia_player_destroy(native_id)
			for _ = 1, 60 do app:step(0) end
			h.eq(app._wrappers[native_id], nil,
				"native media player destruction pruned by periodic sweep")
			h.eq(native:is_valid(), false, "native destroyed player invalid")
		end)
	end)

	h.test("VideoView.player wraps its internal MediaPlayer and refuses destroy", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local view = assert(app:wrap(raw.Rvideo_view_create()))
			h.eq(view._class.name, "VideoView", "video view class")
			local player_id = raw.Rvideo_view_get_player(view.id)
			h.eq(player_id > 0, true, "internal player id positive")
			local player = assert(view.player)
			h.eq(player._class.name, "MediaPlayer", "view.player class")
			h.eq(player._class.kind, "media_player", "view.player kind")
			h.eq(player.id, player_id, "view.player id")
			h.eq(view.player == player, true, "view.player cached")
			h.eq(app:wrap(player_id) == player, true, "internal player cached by App")
			h.eq(player:is_valid(), true, "internal player valid")

			player:destroy()
			local refused = app:last_error()
			h.eq(refused.code, "R_ERROR_INVALID_OPERATION",
				"destroying a VideoView player is refused")
			h.eq(player:is_valid(), true, "refused destroy keeps player valid")
			h.eq(app:wrap(player_id) == player, true,
				"refused destroy keeps wrapper cached")

			view:destroy()
			h.eq(view:is_valid(), false, "video view destroyed")
			h.eq(app._wrappers[player_id], nil,
				"destroyed internal player wrapper pruned immediately")
			h.eq(player._disposed, true,
				"destroyed internal player wrapper marked disposed")
			h.raises(function() player:play() end, "is gone")
			h.eq(player:is_valid(), false, "internal player invalid after view destroy")
			h.eq(app:wrap(player_id), nil, "destroyed internal player does not wrap")
			h.eq(app:wrap(raw.R_INVALID_ID), nil, "R_INVALID_ID wraps as nil")
			h.eq(app:wrap(0), nil, "zero handle wraps as nil")
		end)
	end)

	h.test("window destroy prunes VideoView-owned MediaPlayer wrappers", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local window = assert(app:window(
				"<Window Title='video-prune' Width='120' Height='80'/>"))
			local view = assert(app:wrap(raw.Rvideo_view_create()))
			window.content = view
			local player_id = raw.Rvideo_view_get_player(view.id)
			local player = assert(view.player)
			local snapshot_calls = 0
			local original_popup_count = raw.Rwindow_get_popup_count
			raw.Rwindow_get_popup_count = function(id)
				snapshot_calls = snapshot_calls + 1
				return original_popup_count(id)
			end
			local ok, err = pcall(function() player:play() end)
			raw.Rwindow_get_popup_count = original_popup_count
			if not ok then error(err, 0) end
			h.eq(snapshot_calls > 0, true,
				"view-owned player snapshots its owner window popups")
			window:destroy()
			h.eq(app._wrappers[player_id], nil,
				"window destroy prunes VideoView player wrapper")
			h.raises(function() player:play() end, "is gone")

			local cleared = assert(app:window(
				"<Window Title='video-clear' Width='120' Height='80'/>"))
			local cleared_view = assert(app:wrap(raw.Rvideo_view_create()))
			cleared.content = cleared_view
			local cleared_player_id = raw.Rvideo_view_get_player(cleared_view.id)
			local cleared_player = assert(cleared_view.player)
			cleared.content = nil
			h.eq(app._wrappers[cleared_player_id], nil,
				"content replacement prunes VideoView player wrapper")
			h.raises(function() cleared_player:play() end, "is gone")
			cleared:destroy()
		end)
	end)

	h.test("VideoView ownership maps prune stale entries", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local view = assert(app:wrap(raw.Rvideo_view_create()))
			local player = assert(view.player)
			local view_id, player_id = view.id, player.id
			h.eq(app._player_views[player_id], view_id,
				"player ownership recorded by wrapper")
			app._wrappers[view_id] = nil
			app._wrappers[player_id] = nil
			raw.Rwidget_destroy(view_id)
			for _ = 1, 60 do app:step(0) end
			h.eq(app._player_views[player_id], nil,
				"periodic sweep prunes stale player owner")
			h.eq(app._player_owner_views[view_id], nil,
				"periodic sweep prunes stale view owner")

			local view2 = assert(app:wrap(raw.Rvideo_view_create()))
			local player2 = assert(view2.player)
			local view2_id, player2_id = view2.id, player2.id
			raw.Rwidget_destroy(view2_id)
			h.eq(player2:is_valid(), false, "native destroyed player invalid")
			h.eq(app._player_views[player2_id], nil,
				"is_valid retirement prunes player owner")
			h.eq(app._player_owner_views[view2_id], nil,
				"is_valid retirement prunes view owner")
		end)
	end)

	h.test("RichTextEditor paragraphs and selection use 1-based positions", function()
		local raw = require("raven.raw")
		local ffi = require("ffi")
		h.with_app({ backend = "null", headless = true }, function(app)
			local editor = assert(app:wrap(raw.Rrich_text_editor_create()))
			editor.text = "first\nsecond"
			h.eq(editor.paragraph_count, 2, "plain text creates paragraphs")
			h.eq(editor:get_paragraph_text(1), "first",
				"get_paragraph_text(1) is first paragraph")
			h.eq(editor:get_paragraph_text(2), "second",
				"get_paragraph_text(2) is second paragraph")
			h.eq(editor:get_paragraph_block(1), "paragraph",
				"get_paragraph_block converts paragraph index")
			h.eq(editor:get_paragraph_indent(2), 0,
				"get_paragraph_indent converts paragraph index")
			h.raises(function() editor:get_paragraph_text(0) end,
				"positive integer")
			h.raises(function() editor:get_paragraph_block(0) end,
				"positive integer")
			h.raises(function() editor:get_paragraph_indent(0) end,
				"positive integer")
			h.raises(function() editor:get_style_at(1, 0) end,
				"positive integer")
			h.raises(function() editor:set_selection(0, 1, 2, 2) end,
				"positive integer")
			editor:set_selection(1, 1, 2, 2)
			local selection = editor.selection
			h.eq(selection.anchor_paragraph, 1,
				"selection anchor paragraph is 1-based")
			h.eq(selection.anchor_offset, 1,
				"selection anchor offset is 1-based")
			h.eq(selection.caret_paragraph, 2,
				"selection caret paragraph is 1-based")
			h.eq(selection.caret_offset, 2,
				"selection caret offset is 1-based")
			local ap, ao, cp, co = ffi.new("int[1]"), ffi.new("int[1]"),
				ffi.new("int[1]"), ffi.new("int[1]")
			raw.Rrich_text_editor_get_selection(editor.id, ap, ao, cp, co)
			h.eq(ap[0], 0, "converted selection sets raw anchor paragraph 0")
			h.eq(ao[0], 0, "converted selection sets raw anchor offset 0")
			h.eq(cp[0], 1, "converted selection sets raw caret paragraph 1")
			h.eq(co[0], 1, "converted selection sets raw caret offset 1")
			editor:destroy()
		end)
	end)

	h.test("DatePicker selection properties report whether a range exists", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local picker = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER)))
			local selection = picker.selection
			h.eq(selection.selected, false, "no selection initially")
			h.eq(picker.selection_instants.selected, false,
				"no selection instants initially")
			picker.selection_mode = "range"
			picker:set_selection(2024, 2, 28, 2024, 3, 1)
			selection = picker.selection
			h.eq(selection.selected, true, "selection reports present range")
			h.eq(selection.start_year, 2024, "selection start year")
			h.eq(selection.start_month, 2, "selection start month")
			h.eq(selection.start_day, 28, "selection start day")
			h.eq(selection.end_year, 2024, "selection end year")
			h.eq(selection.end_month, 3, "selection end month")
			h.eq(selection.end_day, 1, "selection end day")
			local instants = picker.selection_instants
			h.eq(instants.selected, true, "selection instants report present range")
			h.eq(instants.end_utc > instants.start_utc, true,
				"selection instants are ordered")
			picker:clear_selection()
			h.eq(picker.selection.selected, false, "cleared selection reports false")
			h.eq(picker.selection_instants.selected, false,
				"cleared selection instants report false")
			picker:destroy()
		end)
	end)

	h.test("Label code_copy and LottieView properties are exposed", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local label = assert(app:wrap(raw.Rlabel_create("`code`")))
			h.eq(label.code_copy, true, "Label.code_copy defaults on")
			label.code_copy = false
			h.eq(label.code_copy, false, "Label.code_copy accepts false")
			label.code_copy = 1
			h.eq(label.code_copy, true, "Label.code_copy accepts 1")
			h.raises(function() label.code_copy = "yes" end, "boolean or 0/1")
			label:destroy()

			local lottie = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_LOTTIE_VIEW)))
			h.eq(lottie.loaded, false, "LottieView starts unloaded")
			h.eq(lottie.playing, false, "LottieView starts stopped")
			h.eq(lottie.frame, 0, "LottieView starts at frame 0")
			h.eq(lottie.progress, 0, "LottieView starts at progress 0")
			h.eq(lottie.duration, 0, "LottieView duration starts 0")
			lottie.loop = true
			h.eq(lottie.loop, true, "LottieView.loop setter/getter")
			lottie.speed = 2
			h.eq(lottie.speed, 2, "LottieView.speed setter/getter")
			lottie.frame = 1
			h.eq(lottie.frame, 0, "empty LottieView frame clamps to frame_count")
			lottie.progress = 0.5
			h.eq(lottie.progress, 0, "empty LottieView progress clamps to frame_range")
			local segment = lottie.segment
			h.eq(segment.from_frame, 0, "LottieView.segment from_frame")
			h.eq(segment.to_frame, 0, "LottieView.segment to_frame")
			lottie:set_segment(1, 5)
			segment = lottie.segment
			h.eq(segment.from_frame, 0, "empty LottieView segment starts at 0")
			h.eq(segment.to_frame, 0, "empty LottieView segment ends at 0")
			h.eq(lottie.frame_count, 0, "LottieView frame_count defaults 0")
			h.eq(lottie.frame_rate, 0, "LottieView frame_rate defaults 0")
			lottie:destroy()
		end)
	end)

	h.test("raw-only new APIs cover window list, group rect and node icon", function()
		local raw = require("raven.raw")
		local ffi = require("ffi")
		h.with_app({ backend = "null", headless = true }, function(app)
			local window = assert(app:window(
				"<Window Title='raw-window-list' Width='100' Height='80'/>"))
			local count = raw.Rwindow_get_count()
			local found = false
			for index = 0, count - 1 do
				if raw.Rwindow_get_at(index) == window.id then found = true end
			end
			h.eq(found, true, "raw Rwindow_get_at finds window by 0-based index")
			h.eq(raw.Rwindow_get_at(count), raw.R_INVALID_ID,
				"raw Rwindow_get_at out of range is R_INVALID_ID")

			local graph = assert(app:wrap(raw.Rnode_graph_create()))
			local group = graph:add_group("G", 10, 20, 100, 80)
			local rect = ffi.new("float[4]")
			raw.Rnode_graph_get_group_rect(graph.id, group,
				rect, rect + 1, rect + 2, rect + 3)
			h.eq(rect[0], 10, "raw group rect x")
			h.eq(rect[1], 20, "raw group rect y")
			h.eq(rect[2], 100, "raw group rect width")
			h.eq(rect[3], 80, "raw group rect height")
			graph:destroy()

			local tree = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_TABLE)))
			raw.Rtable_add_column(tree.id, "Name", 160)
			local node = tree:add_node(0, "docs|")
			local icon = raw.Ricon_get("folder")
			h.eq(icon ~= raw.R_INVALID_ID, true, "raw icon texture available")
			raw.Rtree_table_set_node_icon(tree.id, node, icon)
			h.eq(raw.Rtree_table_get_node_icon(tree.id, node), icon,
				"raw Rtree_table_get_node_icon returns the texture")
			tree:destroy()
			window:destroy()
		end)
	end)

	h.test("NodeGraph group IDs and 1-based group lookups", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local graph = assert(app:wrap(raw.Rnode_graph_create()))
			h.eq(graph.group_count, 0, "fresh group count")
			local g1 = graph:add_group("G1", 10, 10, 100, 100)
			local g2 = graph:add_group("G2", 200, 10, 100, 100)
			local node = graph:add_node("N", 30, 30)
			h.eq(g1 > 0 and g2 > 0 and node > 0, true, "positive graph IDs")
			h.eq(g1 ~= g2 and g1 ~= node and g2 ~= node, true,
				"group IDs are distinct from node IDs")
			h.eq(graph.group_count, 2, "group count")
			h.eq(graph:get_group(1), g1, "get_group(1) is first group ID")
			h.eq(graph:get_group(2), g2, "get_group(2) is second group ID")
			h.eq(graph:get_group(3), nil, "get_group past end is nil")
			h.raises(function() graph:get_group(0) end, "positive integer index")
			h.raises(function() graph:get_group(1.5) end, "positive integer index")
			h.eq(graph:get_group_title(g1), "G1", "group title getter")
			graph:set_group_title(g1, "Renamed")
			h.eq(graph:get_group_title(g1), "Renamed", "group title setter")
			h.eq(graph:is_group_selected(g1), false, "group starts unselected")
			h.eq(graph:get_group_at(20, 20), g1, "get_group_at returns group ID")
			h.eq(graph:get_group_at(500, 500), nil, "get_group_at none is nil")
			h.raises(function() graph:set_group_title(0, "x") end,
				"positive integer")
			h.raises(function() graph:remove_group(0) end, "positive integer")
			h.raises(function() graph:is_group_selected(0) end,
				"positive integer")

			local changed, removed
			graph:on_group_changed(function(sender, id)
				changed = { sender, id }
			end)
			graph:on_group_removed(function(sender, id)
				removed = { sender, id }
			end)
			local changed_cb = callback(app, graph, "group_changed")
			local removed_cb = callback(app, graph, "group_removed")
			changed_cb(graph.id, g1, nil)
			removed_cb(graph.id, g2, nil)
			h.eq(changed[1] == graph, true, "group_changed sender wrapper")
			h.eq(changed[2], g1, "group_changed preserves group ID")
			h.eq(removed[1] == graph, true, "group_removed sender wrapper")
			h.eq(removed[2], g2, "group_removed preserves group ID")
			graph:on_group_changed(nil)
			graph:on_group_removed(nil)
			h.eq(app._callbacks[graph.id], nil, "group callback registry cleaned")

			graph:remove_group(g1)
			h.eq(graph.group_count, 1, "group removed")
			h.eq(graph:get_group(1), g2, "remaining group reindexed")
			graph:destroy()
		end)
	end)

	h.test("TreeTable node IDs, rows, columns and expanded events", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_TABLE)))
			raw.Rtable_add_column(tree.id, "Name", 160)
			raw.Rtable_add_column(tree.id, "Size", 80)
			local docs = tree:add_node(0, "docs|")
			local a = tree:add_node(docs, "a.txt|5")
			local b = tree:add_node(docs, "b.txt|30")
			local src = tree:add_node(0, "src|")
			h.eq(docs > 0 and a > 0 and b > 0 and src > 0, true,
				"positive node IDs")
			h.eq(docs ~= a and docs ~= b and docs ~= src and a ~= b, true,
				"distinct node IDs")
			h.eq(tree.node_count, 4, "node count")
			h.eq(tree:get_parent(a), docs, "get_parent returns node ID")
			h.eq(tree:get_parent(docs), nil, "top-level parent is nil")
			h.eq(tree:get_child_count(0), 2, "top-level child count")
			h.eq(tree:get_child_count(docs), 2, "node child count")
			h.eq(tree:get_child(docs, 1), a, "get_child(1) is first child ID")
			h.eq(tree:get_child(docs, 2), b, "get_child(2) is second child ID")
			h.eq(tree:get_child(docs, 3), nil, "get_child past end is nil")
			h.raises(function() tree:get_child(docs, 0) end,
				"positive integer index")
			h.eq(tree:get_depth(a), 1, "child depth")
			h.eq(tree:get_depth(docs), 0, "top-level depth")
			h.eq(tree:get_depth(0), -1, "root depth sentinel")
			h.eq(tree:get_row_node(1), docs, "get_row_node(1)")
			h.eq(tree:get_row_node(2), src, "get_row_node(2)")
			h.eq(tree:get_row_node(3), nil, "get_row_node past end is nil")
			h.raises(function() tree:get_row_node(0) end,
				"positive integer index")
			h.eq(tree:get_node_row(a), nil, "closed child has no row")

			local expanded_calls = {}
			tree:on_expanded(function(sender, node, expanded)
				expanded_calls[#expanded_calls + 1] = { sender, node, expanded }
			end)
			tree:set_expanded(docs, true)
			h.eq(#expanded_calls, 1, "expanded callback called once")
			h.eq(expanded_calls[1][1] == tree, true, "expanded sender wrapper")
			h.eq(expanded_calls[1][2], docs,
				"expanded callback preserves node ID")
			h.eq(expanded_calls[1][3], true, "expanded callback bool true")
			h.eq(tree:is_expanded(docs), true, "node expanded")
			h.eq(tree:get_node_row(a), 2, "get_node_row child is 1-based")
			h.eq(tree:get_node_row(b), 3, "get_node_row second child")
			h.eq(tree:get_row_node(2), a, "get_row_node after expand")
			tree:set_expanded(docs, false)
			h.eq(#expanded_calls, 2, "collapsed callback called")
			h.eq(expanded_calls[2][3], false, "collapsed callback bool false")
			h.eq(tree:get_node_row(a), nil, "collapsed child has no row")
			h.raises(function() tree:set_expanded(0, true) end,
				"positive integer")

			tree:on_expanded(nil)
			h.eq(app._callbacks[tree.id], nil, "expanded registry cleaned")

			tree:set_node_cell(a, 2, "9")
			h.eq(tree:get_node_cell(a, 2), "9", "node cell 1-based column")
			h.raises(function() tree:set_node_cell(a, 0, "x") end,
				"positive integer index")
			h.raises(function() tree:set_node_cell(0, 1, "x") end,
				"positive integer")
			h.raises(function() tree:get_node_cell(0, 1) end,
				"positive integer")
			h.raises(function() tree:get_node_row(0) end, "positive integer")
			h.raises(function() tree:reveal_node(0) end, "positive integer")

			h.eq(tree.selected_node, nil, "selected_node initially nil")
			tree:select_node(a)
			h.eq(tree.selected_node, a, "selected_node returns node ID")
			h.raises(function() tree:remove_node(0) end, "positive integer")

			local middle = tree:insert_node(docs, 1, "m.txt|1")
			h.eq(middle > 0, true, "insert_node returns node ID")
			h.eq(tree:get_child_count(docs), 3, "inserted child count")
			h.eq(tree:get_child(docs, 1), middle, "insert_node 1-based first")
			h.eq(tree:get_child(docs, 2), a, "insert_node shifts second child")
			h.raises(function() tree:insert_node(docs, 0, "x|") end,
				"positive integer index")
			h.eq(tree:move_node(middle, 0, 1), true, "move_node 1-based first")
			h.eq(tree:get_parent(middle), nil, "moved node top-level")
			h.eq(tree:get_child(0, 1), middle, "move_node first top-level")
			h.eq(tree:get_child(0, 2), docs, "move_node shifts docs")
			h.raises(function() tree:move_node(middle, 0, 0) end,
				"positive integer index")

			tree:remove_node(middle)
			tree:remove_node(docs)
			h.eq(tree.node_count, 1, "subtree removed")
			h.eq(tree:get_child_count(0), 1, "remaining top-level node")
			h.eq(tree:get_child(0, 1), src, "remaining node ID unchanged")
			tree:destroy()
		end)
	end)
end
