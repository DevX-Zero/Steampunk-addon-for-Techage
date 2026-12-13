-- Kupfertüren und -falltüren (auf Basis der doors-Mod)

local S = kupferwerk.suffix
local D = kupferwerk.desc

for stage = 0, 3 do
	for _, waxed in ipairs({false, true}) do
		local door = "kupferwerk:door" .. S(stage, waxed)
		doors.register(door, {
			tiles = {{name = "kupferwerk_door_" .. stage .. ".png",
				backface_culling = true}},
			description = D("Kupfertür", stage, waxed),
			inventory_image = "kupferwerk_door_item_" .. stage .. ".png",
			groups = {node = 1, cracky = 2},
			sounds = kupferwerk.metal,
			sound_open = "doors_steel_door_open",
			sound_close = "doors_steel_door_close",
			recipe = (stage == 0 and not waxed) and {
				{"default:copper_ingot", "kupferwerk:cogwheel"},
				{"default:copper_ingot", "default:copper_ingot"},
				{"default:copper_ingot", "default:copper_ingot"},
			} or nil,
		})

		local trap = "kupferwerk:trapdoor" .. S(stage, waxed)
		local front = "kupferwerk_trapdoor_" .. stage .. ".png"
		doors.register_trapdoor(trap, {
			description = D("Kupferfalltür", stage, waxed),
			inventory_image = front,
			wield_image = front,
			tile_front = front,
			tile_side = "kupferwerk_trapdoor_side_" .. stage .. ".png",
			groups = {cracky = 2, door = 1},
			sounds = kupferwerk.metal,
			sound_open = "doors_steel_door_open",
			sound_close = "doors_steel_door_close",
		})
	end
end

for _, part in ipairs({"_a", "_b", "_c", "_d"}) do
	kupferwerk.link_variants(function(s, w)
		return "kupferwerk:door" .. S(s, w) .. part
	end)
end
for _, part in ipairs({"", "_open"}) do
	kupferwerk.link_variants(function(s, w)
		return "kupferwerk:trapdoor" .. S(s, w) .. part
	end)
end
