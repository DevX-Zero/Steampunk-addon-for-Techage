local C = "default:copper_ingot"
local G = "kupferwerk:cogwheel"
local Z = "default:tin_ingot"

local function craft(output, recipe)
	minetest.register_craft({output = output, recipe = recipe})
end

craft("kupferwerk:cogwheel 4", {{"", C, ""}, {C, Z, C}, {"", C, ""}})
minetest.register_craft({type = "shapeless", output = "kupferwerk:wax 8",
	recipe = {"default:coal_lump", "default:paper"}})

craft("kupferwerk:grate_0 8", {{"", C, ""}, {C, "", C}, {"", C, ""}})
craft("kupferwerk:chiseled_0 4", {{C, C}, {C, G}})
craft("kupferwerk:bulb_0 2", {{C, G, C}, {G, "default:torch", G}, {C, G, C}})
craft("kupferwerk:trapdoor_0 2", {{C, G, C}, {C, C, C}})
craft("kupferwerk:chain_0 6", {{Z}, {C}, {Z}})
craft("kupferwerk:bars_0 16", {{C, "", C}, {C, "", C}, {C, "", C}})
craft("kupferwerk:lantern_0", {{"", G, ""}, {Z, "default:torch", Z}, {"", C, ""}})
craft("kupferwerk:rod_0", {{C}, {C}, {C}})

craft("kupferwerk:gear 4", {{"", G, ""}, {G, "default:steel_ingot", G}, {"", G, ""}})
craft("kupferwerk:gear_big", {{G, G, G}, {G, "default:steelblock", G}, {G, G, G}})
craft("kupferwerk:gear_brass 4", {{"", G, ""}, {G, "default:gold_ingot", G}, {"", G, ""}})
craft("kupferwerk:pipe 12", {{C, C, C}, {"", "", ""}, {C, C, C}})
craft("kupferwerk:chimney 2", {
	{"default:clay_brick", C, "default:clay_brick"},
	{"default:clay_brick", "", "default:clay_brick"},
	{"default:clay_brick", "", "default:clay_brick"}})
craft("kupferwerk:whistle", {{"", "default:gold_ingot", ""}, {"", C, ""}, {G, C, G}})
craft("kupferwerk:clock_0", {{"", C, ""}, {C, G, C}, {"", "default:gold_ingot", ""}})

if kupferwerk.has_techage then
	craft("kupferwerk:manometer_0", {
		{C, "default:glass", C},
		{G, "techage:vacuum_tube", G},
		{"", C, ""}})
end

-- Wachsen auch in der Werkbank
for name, v in pairs(kupferwerk.variants) do
	if v.waxed and minetest.registered_items[name]
			and not name:find("_on$") and not name:find("_hang$")
			and not name:find("_open$") and not name:find("_[abcd]$") then
		minetest.register_craft({type = "shapeless", output = v.waxed,
			recipe = {name, "kupferwerk:wax"}})
	end
end
for stage = 0, 3 do
	minetest.register_craft({type = "shapeless",
		output = "kupferwerk:door_" .. stage .. "w",
		recipe = {"kupferwerk:door_" .. stage, "kupferwerk:wax"}})
end
