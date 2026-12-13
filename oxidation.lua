-- Oxidation, Wachsen und Abschaben

local function swap(pos, node, new)
	-- swap_node erhält Ausrichtung und Metadaten (Techage-Nummer, Türzustand)
	minetest.swap_node(pos, {name = new, param2 = node.param2})
end

local function sparkle(pos, texture)
	minetest.add_particlespawner({
		amount = 12, time = 0.2,
		minpos = vector.subtract(pos, 0.55), maxpos = vector.add(pos, 0.55),
		minvel = {x = 0, y = 0.1, z = 0}, maxvel = {x = 0, y = 0.6, z = 0},
		minexptime = 0.3, maxexptime = 0.8,
		minsize = 1, maxsize = 2,
		texture = texture,
	})
end

-- Liefert Position, Node und Variante; bei Türen zählt auch die obere Hälfte
local function target(pointed)
	if not pointed or pointed.type ~= "node" then return end
	local pos = pointed.under
	local node = minetest.get_node(pos)
	if node.name == "doors:hidden" then
		pos = {x = pos.x, y = pos.y - 1, z = pos.z}
		node = minetest.get_node(pos)
	end
	local v = steampunk_addon_ta.variants[node.name]
	if v then return pos, node, v end
end

local function allowed(pos, user)
	local name = user and user:get_player_name() or ""
	if minetest.is_protected(pos, name) then
		minetest.record_protection_violation(pos, name)
		return false
	end
	return true
end

minetest.register_craftitem("steampunk_addon_ta:wax", {
	description = "Maschinenwachs\nRechtsklick: Kupfer versiegeln",
	inventory_image = "steampunk_addon_ta_wax.png",
	on_place = function(itemstack, user, pointed)
		local pos, node, v = target(pointed)
		if pos and v.waxed then
			if allowed(pos, user) then
				swap(pos, node, v.waxed)
				sparkle(pos, "steampunk_addon_ta_spark_wax.png")
				if not minetest.is_creative_enabled(user:get_player_name()) then
					itemstack:take_item()
				end
			end
			return itemstack
		end
		return minetest.item_place(itemstack, user, pointed)
	end,
})

-- Äxte: Rechtsklick entfernt erst Wachs, dann eine Oxidationsstufe
minetest.register_on_mods_loaded(function()
	for name, def in pairs(minetest.registered_tools) do
		if def.groups and def.groups.axe then
			local old_on_place = def.on_place or minetest.item_place
			minetest.override_item(name, {
				on_place = function(itemstack, user, pointed)
					local pos, node, v = target(pointed)
					local new = v and (v.unwaxed or v.younger)
					if pos and new and user and user:is_player() then
						if allowed(pos, user) then
							swap(pos, node, new)
							sparkle(pos, "steampunk_addon_ta_spark_scrape.png")
							if not minetest.is_creative_enabled(user:get_player_name()) then
								itemstack:add_wear(65535 / 200)
							end
						end
						return itemstack
					end
					return old_on_place(itemstack, user, pointed)
				end,
			})
		end
	end
end)

-- Oxidation nur per Rechtsklick mit dem Wassereimer (der Eimer bleibt voll).
-- Mit Schleichtaste wird wie gewohnt Wasser ausgegossen.
minetest.register_on_mods_loaded(function()
	for _, name in ipairs({"bucket:bucket_water", "bucket:bucket_river_water"}) do
		local def = minetest.registered_items[name]
		if def then
			local old_on_place = def.on_place or minetest.item_place
			minetest.override_item(name, {
				on_place = function(itemstack, user, pointed)
					local pos, node, v = target(pointed)
					if pos and user and user:is_player()
							and not user:get_player_control().sneak then
						if v.older and allowed(pos, user) then
							swap(pos, node, v.older)
							sparkle(pos, "steampunk_addon_ta_spark_scrape.png")
							minetest.sound_play("default_water_footstep",
								{pos = pos, gain = 0.6}, true)
						end
						return itemstack
					end
					return old_on_place(itemstack, user, pointed)
				end,
			})
		end
	end
end)
