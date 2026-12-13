-- Kupfer-Bauteile mit 4 Oxidationsstufen, jeweils auch gewachst

local S = steampunk_addon_ta.suffix
local D = steampunk_addon_ta.desc

local function each(func)
	for stage = 0, 3 do
		func(stage, false)
		func(stage, true)
	end
end

local function tex(name, stage)
	return "steampunk_addon_ta_" .. name .. "_" .. stage .. ".png"
end

local function link(kind, extra)
	steampunk_addon_ta.link_variants(function(s, w)
		return "steampunk_addon_ta:" .. kind .. S(s, w) .. (extra or "")
	end)
end

local BLANK = "steampunk_addon_ta_blank.png"

---------------- Gitter, gemeißeltes Kupfer -------------------------
each(function(stage, waxed)
	minetest.register_node("steampunk_addon_ta:grate" .. S(stage, waxed), {
		description = D("Kupfergitter", stage, waxed),
		drawtype = "glasslike",
		tiles = {tex("grate", stage)},
		use_texture_alpha = "clip",
		paramtype = "light",
		sunlight_propagates = true,
		is_ground_content = false,
		groups = {cracky = 2},
		sounds = steampunk_addon_ta.metal,
	})

	minetest.register_node("steampunk_addon_ta:chiseled" .. S(stage, waxed), {
		description = D("Gemeißeltes Kupfer", stage, waxed),
		tiles = {tex("chiseled", stage)},
		is_ground_content = false,
		groups = {cracky = 2},
		sounds = steampunk_addon_ta.metal,
	})
end)
link("grate")
link("chiseled")

---------------- Kupferlampe ----------------------------------------
-- Je stärker oxidiert, desto schwächer das Licht.
local LIGHT = {[0] = 14, [1] = 12, [2] = 9, [3] = 6}

local function bulb_set(pos, on)
	local node = minetest.get_node(pos)
	local base = node.name:gsub("_on$", "")
	local new = on and (base .. "_on") or base
	if new ~= node.name and minetest.registered_nodes[new] then
		minetest.swap_node(pos, {name = new})
		minetest.sound_play("steampunk_addon_ta_click", {pos = pos, gain = 0.5}, true)
	end
end

local function bulb_is_on(pos)
	return minetest.get_node(pos).name:sub(-3) == "_on"
end

local function bulb_toggle(pos)
	bulb_set(pos, not bulb_is_on(pos))
end

local bulbs = {}
each(function(stage, waxed)
	local off = "steampunk_addon_ta:bulb" .. S(stage, waxed)
	for _, on in ipairs({false, true}) do
		local name = on and (off .. "_on") or off
		bulbs[#bulbs + 1] = name
		minetest.register_node(name, {
			description = D("Kupferlampe", stage, waxed),
			tiles = {tex(on and "bulb_on" or "bulb", stage)},
			paramtype = "light",
			light_source = on and LIGHT[stage] or 0,
			is_ground_content = false,
			groups = {cracky = 2, not_in_creative_inventory = on and 1 or 0},
			drop = off,
			sounds = steampunk_addon_ta.metal,
			after_place_node = function(pos, placer)
				steampunk_addon_ta.add_number(pos, placer, "Kupferlampe")
			end,
			after_dig_node = steampunk_addon_ta.remove_number,
			on_rightclick = function(pos, node, clicker)
				local pname = clicker and clicker:get_player_name() or ""
				if not minetest.is_protected(pos, pname) then
					bulb_toggle(pos)
				end
			end,
			-- Wie in Minecraft: jeder neue Impuls schaltet um
			mesecons = steampunk_addon_ta.mesecon_effector(bulb_toggle),
		})
	end
end)
link("bulb")
link("bulb", "_on")
steampunk_addon_ta.register_switchable(bulbs, bulb_set, bulb_is_on)

---------------- Kette, Stangen, Laterne, Blitzableiter -------------
each(function(stage, waxed)
	local chain = tex("chain", stage)
	minetest.register_node("steampunk_addon_ta:chain" .. S(stage, waxed), {
		description = D("Kupferkette", stage, waxed),
		drawtype = "nodebox",
		node_box = {type = "fixed", fixed = {
			{-2/16, -0.5, 0, 2/16, 0.5, 0},
			{0, -0.5, -2/16, 0, 0.5, 2/16},
		}},
		selection_box = {type = "fixed", fixed = {-2/16, -0.5, -2/16, 2/16, 0.5, 2/16}},
		collision_box = {type = "fixed", fixed = {-2/16, -0.5, -2/16, 2/16, 0.5, 2/16}},
		tiles = {BLANK, BLANK, chain, chain, chain, chain},
		inventory_image = tex("chain_item", stage),
		wield_image = tex("chain_item", stage),
		use_texture_alpha = "clip",
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		on_place = minetest.rotate_node,
		is_ground_content = false,
		groups = {cracky = 2},
		sounds = steampunk_addon_ta.metal,
	})

	local bars = tex("bars", stage)
	minetest.register_node("steampunk_addon_ta:bars" .. S(stage, waxed), {
		description = D("Kupferstangen", stage, waxed),
		drawtype = "nodebox",
		node_box = {
			type = "connected",
			fixed = {-1/16, -0.5, -1/16, 1/16, 0.5, 1/16},
			connect_front = {-1/16, -0.5, -0.5, 1/16, 0.5, -1/16},
			connect_back = {-1/16, -0.5, 1/16, 1/16, 0.5, 0.5},
			connect_left = {-0.5, -0.5, -1/16, -1/16, 0.5, 1/16},
			connect_right = {1/16, -0.5, -1/16, 0.5, 0.5, 1/16},
		},
		connects_to = {"group:steampunk_addon_ta_bars", "group:stone", "group:cracky"},
		tiles = {bars},
		inventory_image = bars,
		wield_image = bars,
		use_texture_alpha = "clip",
		paramtype = "light",
		sunlight_propagates = true,
		is_ground_content = false,
		groups = {cracky = 2, steampunk_addon_ta_bars = 1},
		sounds = steampunk_addon_ta.metal,
	})

	local standing = "steampunk_addon_ta:lantern" .. S(stage, waxed)
	local side, top = tex("lantern", stage), tex("lantern_top", stage)
	local body = {
		{-3/16, -8/16, -3/16, 3/16, -1/16, 3/16},
		{-2/16, -1/16, -2/16, 2/16, 1/16, 2/16},
	}
	for _, hang in ipairs({false, true}) do
		local boxes = table.copy(body)
		if hang then
			boxes[#boxes + 1] = {-0.5/16, 1/16, -0.5/16, 0.5/16, 8/16, 0.5/16}
		end
		minetest.register_node(standing .. (hang and "_hang" or ""), {
			description = D("Kupferlaterne", stage, waxed),
			drawtype = "nodebox",
			node_box = {type = "fixed", fixed = boxes},
			tiles = {top, top, side, side, side, side},
			paramtype = "light",
			light_source = 13,
			sunlight_propagates = true,
			is_ground_content = false,
			groups = {cracky = 3, not_in_creative_inventory = hang and 1 or 0},
			drop = standing,
			inventory_image = tex("lantern_item", stage),
			wield_image = tex("lantern_item", stage),
			sounds = steampunk_addon_ta.metal,
			-- An die Decke gesetzt -> hängende Variante
			on_place = (not hang) and function(itemstack, placer, pointed)
				if pointed.type == "node" and pointed.above.y < pointed.under.y then
					local stack = ItemStack(standing .. "_hang")
					stack:set_count(itemstack:get_count())
					local rest = minetest.item_place(stack, placer, pointed)
					if rest and rest:get_name() == standing .. "_hang" then
						itemstack:set_count(rest:get_count())
					end
					return itemstack
				end
				return minetest.item_place(itemstack, placer, pointed)
			end or nil,
		})
	end

	local rod = tex("rod", stage)
	minetest.register_node("steampunk_addon_ta:rod" .. S(stage, waxed), {
		description = D("Kupfer-Blitzableiter", stage, waxed),
		drawtype = "nodebox",
		node_box = {type = "fixed", fixed = {
			{-1/16, -0.5, -1/16, 1/16, 4/16, 1/16},
			{-2/16, 4/16, -2/16, 2/16, 0.5, 2/16},
		}},
		tiles = {rod},
		inventory_image = tex("rod_item", stage),
		wield_image = tex("rod_item", stage),
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		on_place = minetest.rotate_node,
		is_ground_content = false,
		groups = {cracky = 2},
		sounds = steampunk_addon_ta.metal,
	})
end)
link("chain")
link("bars")
link("lantern")
link("lantern", "_hang")
link("rod")
