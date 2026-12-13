-- Kupfertüren und -falltüren (auf Basis der doors-Mod)

local S = steampunk_addon_ta.suffix
local D = steampunk_addon_ta.desc

for stage = 0, 3 do
	for _, waxed in ipairs({false, true}) do
		local door = "steampunk_addon_ta:door" .. S(stage, waxed)
		doors.register(door, {
			tiles = {{name = "steampunk_addon_ta_door_" .. stage .. ".png",
				backface_culling = true}},
			description = D("Kupfertür", stage, waxed),
			inventory_image = "steampunk_addon_ta_door_item_" .. stage .. ".png",
			groups = {node = 1, cracky = 2},
			sounds = steampunk_addon_ta.metal,
			sound_open = "doors_steel_door_open",
			sound_close = "doors_steel_door_close",
			recipe = (stage == 0 and not waxed) and {
				{"default:copper_ingot", "steampunk_addon_ta:cogwheel"},
				{"default:copper_ingot", "default:copper_ingot"},
				{"default:copper_ingot", "default:copper_ingot"},
			} or nil,
		})

		local trap = "steampunk_addon_ta:trapdoor" .. S(stage, waxed)
		local front = "steampunk_addon_ta_trapdoor_" .. stage .. ".png"
		doors.register_trapdoor(trap, {
			description = D("Kupferfalltür", stage, waxed),
			inventory_image = front,
			wield_image = front,
			tile_front = front,
			tile_side = "steampunk_addon_ta_trapdoor_side_" .. stage .. ".png",
			groups = {cracky = 2, door = 1},
			sounds = steampunk_addon_ta.metal,
			sound_open = "doors_steel_door_open",
			sound_close = "doors_steel_door_close",
		})
	end
end

for _, part in ipairs({"_a", "_b", "_c", "_d"}) do
	steampunk_addon_ta.link_variants(function(s, w)
		return "steampunk_addon_ta:door" .. S(s, w) .. part
	end)
end
for _, part in ipairs({"", "_open"}) do
	steampunk_addon_ta.link_variants(function(s, w)
		return "steampunk_addon_ta:trapdoor" .. S(s, w) .. part
	end)
end
