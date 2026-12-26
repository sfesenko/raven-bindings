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
			h.eq(player:is_valid(), false, "internal player invalid after view destroy")
			h.eq(app:wrap(player_id), nil, "destroyed internal player does not wrap")
			h.eq(app:wrap(raw.R_INVALID_ID), nil, "R_INVALID_ID wraps as nil")
			h.eq(app:wrap(0), nil, "zero handle wraps as nil")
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
