steampunk_addon_ta = {}

local path = minetest.get_modpath("steampunk_addon_ta")

dofile(path .. "/api.lua")
dofile(path .. "/copper.lua")
dofile(path .. "/doors.lua")
dofile(path .. "/steampunk.lua")
dofile(path .. "/oxidation.lua")
dofile(path .. "/crafting.lua")

-- Alte Namen ("kupferwerk:...") weiterhin verstehen, damit bereits
-- platzierte Blöcke und Items erhalten bleiben
local names = {}
for name in pairs(minetest.registered_items) do
	if name:find("^steampunk_addon_ta:") then names[#names + 1] = name end
end
for _, name in ipairs(names) do
	minetest.register_alias((name:gsub("^steampunk_addon_ta:", "kupferwerk:")), name)
end
