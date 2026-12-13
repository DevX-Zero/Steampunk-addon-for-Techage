local C = "default:copper_ingot"
local G = "steampunk_addon_ta:cogwheel"
local Z = "default:tin_ingot"

local function craft(output, recipe)
	minetest.register_craft({output = output, recipe = recipe})
end

craft("steampunk_addon_ta:cogwheel 4", {{"", C, ""}, {C, Z, C}, {"", C, ""}})
minetest.register_craft({type = "shapeless", output = "steampunk_addon_ta:wax 8",
	recipe = {"default:coal_lump", "default:paper"}})

craft("steampunk_addon_ta:grate_0 8", {{"", C, ""}, {C, "", C}, {"", C, ""}})
craft("steampunk_addon_ta:chiseled_0 4", {{C, C}, {C, G}})
craft("steampunk_addon_ta:bulb_0 2", {{C, G, C}, {G, "default:torch", G}, {C, G, C}})
craft("steampunk_addon_ta:trapdoor_0 2", {{C, G, C}, {C, C, C}})
craft("steampunk_addon_ta:chain_0 6", {{Z}, {C}, {Z}})
craft("steampunk_addon_ta:bars_0 16", {{C, "", C}, {C, "", C}, {C, "", C}})
craft("steampunk_addon_ta:lantern_0", {{"", G, ""}, {Z, "default:torch", Z}, {"", C, ""}})
craft("steampunk_addon_ta:rod_0", {{C}, {C}, {C}})

craft("steampunk_addon_ta:gear 4", {{"", G, ""}, {G, "default:steel_ingot", G}, {"", G, ""}})
craft("steampunk_addon_ta:gear_big", {{G, G, G}, {G, "default:steelblock", G}, {G, G, G}})
craft("steampunk_addon_ta:gear_brass 4", {{"", G, ""}, {G, "default:gold_ingot", G}, {"", G, ""}})
craft("steampunk_addon_ta:pipe 12", {{C, C, C}, {"", "", ""}, {C, C, C}})
craft("steampunk_addon_ta:chimney 2", {
	{"default:clay_brick", C, "default:clay_brick"},
	{"default:clay_brick", "", "default:clay_brick"},
	{"default:clay_brick", "", "default:clay_brick"}})
craft("steampunk_addon_ta:whistle", {{"", "default:gold_ingot", ""}, {"", C, ""}, {G, C, G}})
craft("steampunk_addon_ta:clock_0", {{"", C, ""}, {C, G, C}, {"", "default:gold_ingot", ""}})

if steampunk_addon_ta.has_techage then
	craft("steampunk_addon_ta:manometer_0", {
		{C, "default:glass", C},
		{G, "techage:vacuum_tube", G},
		{"", C, ""}})
end

-- Wachsen auch in der Werkbank
for name, v in pairs(steampunk_addon_ta.variants) do
	if v.waxed and minetest.registered_items[name]
			and not name:find("_on$") and not name:find("_hang$")
			and not name:find("_open$") and not name:find("_[abcd]$") then
		minetest.register_craft({type = "shapeless", output = v.waxed,
			recipe = {name, "steampunk_addon_ta:wax"}})
	end
end
for stage = 0, 3 do
	minetest.register_craft({type = "shapeless",
		output = "steampunk_addon_ta:door_" .. stage .. "w",
		recipe = {"steampunk_addon_ta:door_" .. stage, "steampunk_addon_ta:wax"}})
end
