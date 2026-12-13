-- Zahnräder, Dampfrohre, Schornstein, Dampfpfeife, Manometer, Uhr

minetest.register_craftitem("steampunk_addon_ta:cogwheel", {
	description = "Kupfer-Zahnrädchen (Bauteil)",
	inventory_image = "steampunk_addon_ta_cogwheel.png",
})

local function protected(pos, player)
	return minetest.is_protected(pos, player and player:get_player_name() or "")
end

---------------- Zahnräder an Wand, Boden, Decke ---------------------
local function gear_is_on(pos)
	return minetest.get_node(pos).name:sub(-3) == "_on"
end

local function gear_set(pos, on)
	local node = minetest.get_node(pos)
	local base = node.name:gsub("_on$", "")
	minetest.swap_node(pos, {name = on and base .. "_on" or base, param2 = node.param2})
end

local gears = {}
local function register_gear(id, desc, texture, scale, length, size)
	size = size or 32
	local off = "steampunk_addon_ta:" .. id
	for _, on in ipairs({false, true}) do
		local name = on and off .. "_on" or off
		gears[#gears + 1] = name
		local tile = texture .. ".png"
		if on then
			tile = {name = texture .. "_anim.png", animation = {
				type = "vertical_frames", aspect_w = size, aspect_h = size, length = length}}
		end
		minetest.register_node(name, {
			description = desc,
			drawtype = "signlike",
			visual_scale = scale,
			tiles = {tile},
			inventory_image = texture .. ".png",
			wield_image = texture .. ".png",
			use_texture_alpha = "clip",
			paramtype = "light",
			paramtype2 = "wallmounted",
			sunlight_propagates = true,
			walkable = false,
			is_ground_content = false,
			selection_box = {type = "wallmounted"},
			groups = {cracky = 3, dig_immediate = 2, not_in_creative_inventory = on and 1 or 0},
			drop = off,
			sounds = steampunk_addon_ta.metal,
			after_place_node = function(pos, placer)
				-- frisch aufgehängte Zahnräder drehen sich sofort
				gear_set(pos, true)
				steampunk_addon_ta.add_number(pos, placer, desc)
			end,
			after_dig_node = steampunk_addon_ta.remove_number,
			on_rightclick = function(pos, node, clicker)
				if not protected(pos, clicker) then
					gear_set(pos, not gear_is_on(pos))
				end
			end,
			mesecons = steampunk_addon_ta.mesecon_effector(
				function(pos) gear_set(pos, true) end,
				function(pos) gear_set(pos, false) end),
		})
	end
end

register_gear("gear", "Zahnrad", "steampunk_addon_ta_gear", 1.0, 0.8)
register_gear("gear_big", "Großes Zahnrad", "steampunk_addon_ta_gear_big", 2.0, 1.6, 64)
register_gear("gear_brass", "Messing-Zahnrad", "steampunk_addon_ta_gear_brass", 1.0, 1.2)
steampunk_addon_ta.register_switchable(gears, gear_set, gear_is_on)

---------------- Dampfrohr (Deko) ------------------------------------
minetest.register_node("steampunk_addon_ta:pipe", {
	description = "Kupfer-Dampfrohr",
	inventory_image = "steampunk_addon_ta_pipe_item.png",
	wield_image = "steampunk_addon_ta_pipe_item.png",
	drawtype = "nodebox",
	node_box = {
		type = "connected",
		fixed = {-4/16, -4/16, -4/16, 4/16, 4/16, 4/16},
		connect_top = {-3/16, 4/16, -3/16, 3/16, 0.5, 3/16},
		connect_bottom = {-3/16, -0.5, -3/16, 3/16, -4/16, 3/16},
		connect_front = {-3/16, -3/16, -0.5, 3/16, 3/16, -4/16},
		connect_back = {-3/16, -3/16, 4/16, 3/16, 3/16, 0.5},
		connect_left = {-0.5, -3/16, -3/16, -4/16, 3/16, 3/16},
		connect_right = {4/16, -3/16, -3/16, 0.5, 3/16, 3/16},
	},
	connects_to = {"group:steampunk_addon_ta_pipe"},
	tiles = {"steampunk_addon_ta_pipe.png"},
	paramtype = "light",
	sunlight_propagates = true,
	is_ground_content = false,
	groups = {cracky = 2, steampunk_addon_ta_pipe = 1},
	sounds = steampunk_addon_ta.metal,
})

local function steam(pos, height, amount, time, color)
	minetest.add_particlespawner({
		amount = amount, time = time,
		minpos = {x = pos.x - 0.15, y = pos.y + height, z = pos.z - 0.15},
		maxpos = {x = pos.x + 0.15, y = pos.y + height + 0.1, z = pos.z + 0.15},
		minvel = {x = -0.2, y = 0.8, z = -0.2}, maxvel = {x = 0.2, y = 1.6, z = 0.2},
		minacc = {x = 0.1, y = 0.1, z = 0}, maxacc = {x = 0.3, y = 0.2, z = 0.1},
		minexptime = 1.5, maxexptime = 3.5,
		minsize = 3, maxsize = 8,
		texture = color,
	})
end

---------------- Schornstein -----------------------------------------
local function chimney_is_on(pos)
	return minetest.get_meta(pos):get_int("on") == 1
end

local function chimney_set(pos, on)
	minetest.get_meta(pos):set_int("on", on and 1 or 0)
	local timer = minetest.get_node_timer(pos)
	if on then
		steam(pos, 0.5, 10, 2, "steampunk_addon_ta_smoke.png")
		timer:start(2)
	else
		timer:stop()
	end
end

minetest.register_node("steampunk_addon_ta:chimney", {
	description = "Schornstein mit Kupferhaube",
	drawtype = "nodebox",
	node_box = {type = "fixed", fixed = {
		{-5/16, -0.5, -5/16, 5/16, 0.5, -3/16},
		{-5/16, -0.5, 3/16, 5/16, 0.5, 5/16},
		{-5/16, -0.5, -3/16, -3/16, 0.5, 3/16},
		{3/16, -0.5, -3/16, 5/16, 0.5, 3/16},
	}},
	tiles = {"steampunk_addon_ta_chimney_top.png", "steampunk_addon_ta_chimney_top.png",
		"steampunk_addon_ta_chimney.png"},
	paramtype = "light",
	sunlight_propagates = true,
	is_ground_content = false,
	groups = {cracky = 2, steampunk_addon_ta_pipe = 1},
	sounds = steampunk_addon_ta.metal,
	after_place_node = function(pos, placer)
		steampunk_addon_ta.add_number(pos, placer, "Schornstein")
	end,
	after_dig_node = steampunk_addon_ta.remove_number,
	on_rightclick = function(pos, node, clicker)
		if not protected(pos, clicker) then
			chimney_set(pos, not chimney_is_on(pos))
		end
	end,
	on_timer = function(pos)
		steam(pos, 0.5, 10, 2, "steampunk_addon_ta_smoke.png")
		return true
	end,
	mesecons = steampunk_addon_ta.mesecon_effector(
		function(pos) chimney_set(pos, true) end,
		function(pos) chimney_set(pos, false) end),
})
steampunk_addon_ta.register_switchable({"steampunk_addon_ta:chimney"}, chimney_set, chimney_is_on)

---------------- Dampfpfeife -----------------------------------------
local function blow(pos)
	local meta = minetest.get_meta(pos)
	local now = minetest.get_us_time() / 1e6
	local last = tonumber(meta:get_string("last")) or 0
	-- 2 s Sperre gegen Lärm-Spam (auch nach Serverneustart korrekt)
	if now - last < 2 and now >= last then return end
	meta:set_string("last", tostring(now))
	minetest.sound_play("steampunk_addon_ta_whistle", {pos = pos, gain = 1.0, max_hear_distance = 48}, true)
	steam(pos, 0.45, 40, 1.2, "steampunk_addon_ta_steam.png")
end

minetest.register_node("steampunk_addon_ta:whistle", {
	description = "Dampfpfeife",
	inventory_image = "steampunk_addon_ta_whistle_item.png",
	wield_image = "steampunk_addon_ta_whistle_item.png",
	drawtype = "nodebox",
	node_box = {type = "fixed", fixed = {
		{-2/16, -0.5, -2/16, 2/16, -2/16, 2/16},
		{-4/16, -2/16, -4/16, 4/16, 0, 4/16},
		{-3/16, 0, -3/16, 3/16, 6/16, 3/16},
		{-1/16, 6/16, -1/16, 1/16, 8/16, 1/16},
	}},
	tiles = {"steampunk_addon_ta_brass.png"},
	paramtype = "light",
	sunlight_propagates = true,
	is_ground_content = false,
	groups = {cracky = 2, steampunk_addon_ta_pipe = 1},
	sounds = steampunk_addon_ta.metal,
	after_place_node = function(pos, placer)
		steampunk_addon_ta.add_number(pos, placer, "Dampfpfeife")
	end,
	after_dig_node = steampunk_addon_ta.remove_number,
	on_rightclick = blow,
	mesecons = steampunk_addon_ta.mesecon_effector(blow),
})
steampunk_addon_ta.register_switchable({"steampunk_addon_ta:whistle"},
	function(pos, on) if on then blow(pos) end end,
	function() return false end)

---------------- Uhr ---------------------------------------------------
for h = 0, 11 do
	minetest.register_node("steampunk_addon_ta:clock_" .. h, {
		description = "Messing-Wanduhr",
		drawtype = "signlike",
		tiles = {"steampunk_addon_ta_clock_" .. h .. ".png"},
		inventory_image = "steampunk_addon_ta_clock_10.png",
		wield_image = "steampunk_addon_ta_clock_10.png",
		use_texture_alpha = "clip",
		paramtype = "light",
		paramtype2 = "wallmounted",
		sunlight_propagates = true,
		walkable = false,
		is_ground_content = false,
		selection_box = {type = "wallmounted"},
		groups = {cracky = 3, dig_immediate = 2, not_in_creative_inventory = h == 0 and 0 or 1},
		drop = "steampunk_addon_ta:clock_0",
		sounds = steampunk_addon_ta.metal,
		on_construct = function(pos)
			minetest.get_node_timer(pos):start(1)
		end,
		on_timer = function(pos)
			local minutes = math.floor((minetest.get_timeofday() or 0) * 1440)
			local hour = math.floor(minutes / 60)
			minetest.get_meta(pos):set_string("infotext",
				string.format("%02d:%02d Uhr", hour, minutes % 60))
			local node = minetest.get_node(pos)
			local new = "steampunk_addon_ta:clock_" .. (hour % 12)
			if node.name ~= new then
				minetest.swap_node(pos, {name = new, param2 = node.param2})
			end
			minetest.get_node_timer(pos):start(5)
		end,
	})
end

---------------- Manometer: zeigt Techage-Werte an --------------------
if not steampunk_addon_ta.has_techage then return end

local STATE_NEEDLE = {
	running = 6, loading = 6, charging = 6, discharging = 6,
	standby = 3, inactive = 3,
	stopped = 0, unloaded = 0,
	nopower = 8, fault = 8, blocked = 8, defect = 8, full = 8,
}

local function formspec(meta)
	return "size[6,4.2]" ..
		"field[0.5,0.8;5.5,1;target;Techage-Nummer des Ziels;" ..
			minetest.formspec_escape(meta:get_string("target")) .. "]" ..
		"label[0.2,1.5;Anzeige]" ..
		"dropdown[0.2,1.9;5.6;mode;Zustand,Füllstand (load);" ..
			(meta:get_string("mode") == "load" and 2 or 1) .. "]" ..
		"field[0.5,3.1;2.5,1;max;Vollausschlag bei;" ..
			(meta:get_int("max") > 0 and meta:get_int("max") or 100) .. "]" ..
		"button_exit[3.2,2.8;2.6,1;save;Speichern]"
end

local function update(pos)
	local meta = minetest.get_meta(pos)
	local target = meta:get_string("target")
	local own = meta:get_string("node_number")
	local needle, text = 0, "nicht verbunden"
	if target ~= "" then
		local load_mode = meta:get_string("mode") == "load"
		local res = techage.send_single(own, target, load_mode and "load" or "state")
		if load_mode and type(res) == "number" then
			local max = math.max(meta:get_int("max"), 1)
			needle = math.floor(math.min(math.max(res / max, 0), 1) * 8 + 0.5)
			text = string.format("Füllstand %d / %d", math.floor(res + 0.5), max)
		elseif not load_mode and type(res) == "string" and STATE_NEEDLE[res] then
			needle = STATE_NEEDLE[res]
			text = res
		else
			text = "keine Daten"
		end
		text = "#" .. target .. ": " .. text
	end
	meta:set_string("infotext", "Manometer " .. own .. "\n" .. text)
	local node = minetest.get_node(pos)
	local new = "steampunk_addon_ta:manometer_" .. needle
	if node.name ~= new then
		minetest.swap_node(pos, {name = new, param2 = node.param2})
	end
end

local names = {}
for i = 0, 8 do
	local name = "steampunk_addon_ta:manometer_" .. i
	names[#names + 1] = name
	minetest.register_node(name, {
		description = "Manometer (Techage)",
		drawtype = "signlike",
		tiles = {"steampunk_addon_ta_manometer_" .. i .. ".png"},
		inventory_image = "steampunk_addon_ta_manometer_2.png",
		wield_image = "steampunk_addon_ta_manometer_2.png",
		use_texture_alpha = "clip",
		paramtype = "light",
		paramtype2 = "wallmounted",
		sunlight_propagates = true,
		walkable = false,
		is_ground_content = false,
		selection_box = {type = "wallmounted"},
		groups = {cracky = 3, dig_immediate = 2, not_in_creative_inventory = i == 0 and 0 or 1},
		drop = "steampunk_addon_ta:manometer_0",
		sounds = steampunk_addon_ta.metal,
		after_place_node = function(pos, placer)
			steampunk_addon_ta.add_number(pos, placer, "Manometer")
			minetest.get_node_timer(pos):start(2)
		end,
		after_dig_node = steampunk_addon_ta.remove_number,
		on_rightclick = function(pos, node, clicker)
			if protected(pos, clicker) then return end
			local p = minetest.pos_to_string(pos)
			minetest.show_formspec(clicker:get_player_name(),
				"steampunk_addon_ta:manometer" .. p, formspec(minetest.get_meta(pos)))
		end,
		on_timer = function(pos)
			update(pos)
			return true
		end,
	})
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
	local p = formname:match("^steampunk_addon_ta:manometer(%(.*%))$")
	if not p then return false end
	local pos = minetest.string_to_pos(p)
	local pname = player:get_player_name()
	if not pos or not fields.save or minetest.is_protected(pos, pname) then return true end
	if not minetest.get_node(pos).name:find("^steampunk_addon_ta:manometer_") then return true end
	local meta = minetest.get_meta(pos)
	local target = (fields.target or ""):trim()
	if target ~= "" and not (target:match("^%d+$") and techage.check_numbers(target, pname)) then
		minetest.chat_send_player(pname, "Ungültige oder geschützte Techage-Nummer.")
		return true
	end
	meta:set_string("target", target)
	meta:set_string("mode", fields.mode == "Zustand" and "state" or "load")
	local max = math.floor(tonumber(fields.max) or 100)
	meta:set_int("max", math.min(math.max(max, 1), 1000000000))
	update(pos)
	return true
end)

techage.register_node(names, {
	on_recv_message = function(pos, src, topic, payload)
		if topic == "state" then return "running" end
		return "unsupported"
	end,
})
