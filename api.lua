-- Gemeinsame Helfer: Oxidationsstufen, Wachs und Techage-Anbindung

steampunk_addon_ta.STAGES = {
	[0] = "",
	[1] = "Angelaufene(s) ",
	[2] = "Verwitterte(s) ",
	[3] = "Oxidierte(s) ",
}

-- Beschreibung zusammensetzen, z. B. "Kupfergitter (verwittert, gewachst)"
function steampunk_addon_ta.desc(base, stage, waxed)
	local list = {}
	local names = {"angelaufen", "verwittert", "oxidiert"}
	if stage > 0 then list[#list + 1] = names[stage] end
	if waxed then list[#list + 1] = "gewachst" end
	if #list == 0 then return base end
	return base .. " (" .. table.concat(list, ", ") .. ")"
end

function steampunk_addon_ta.suffix(stage, waxed)
	return "_" .. stage .. (waxed and "w" or "")
end

-- name -> {older = .., younger = .., waxed = .., unwaxed = ..}
steampunk_addon_ta.variants = {}

-- Verknüpft alle 8 Varianten eines Bauteils.
-- fmt(stage, waxed) liefert den Node-Namen.
function steampunk_addon_ta.link_variants(fmt)
	for stage = 0, 3 do
		for _, waxed in ipairs({false, true}) do
			local v = {}
			if waxed then
				v.unwaxed = fmt(stage, false)
			else
				v.waxed = fmt(stage, true)
				if stage < 3 then v.older = fmt(stage + 1, false) end
			end
			if stage > 0 then v.younger = fmt(stage - 1, waxed) end
			steampunk_addon_ta.variants[fmt(stage, waxed)] = v
		end
	end
end

-- Geräusche
steampunk_addon_ta.metal = default.node_sound_metal_defaults()

---------------------------------------------------------------------
-- Techage (optional). Ohne Techage bleiben alle Funktionen harmlos.
---------------------------------------------------------------------
steampunk_addon_ta.has_techage = minetest.get_modpath("techage") ~= nil

function steampunk_addon_ta.add_number(pos, placer, label)
	local meta = minetest.get_meta(pos)
	if placer and placer:is_player() then
		meta:set_string("owner", placer:get_player_name())
	end
	if not steampunk_addon_ta.has_techage then
		meta:set_string("infotext", label)
		return
	end
	local number = techage.add_node(pos, minetest.get_node(pos).name)
	meta:set_string("node_number", number)
	meta:set_string("infotext", label .. " " .. number)
end

function steampunk_addon_ta.remove_number(pos, oldnode, oldmetadata)
	if steampunk_addon_ta.has_techage then
		techage.remove_node(pos, oldnode, oldmetadata)
	end
end

-- set(pos, bool) schaltet, get(pos) liefert den Zustand
function steampunk_addon_ta.register_switchable(names, set, get)
	if not steampunk_addon_ta.has_techage then return end
	techage.register_node(names, {
		on_recv_message = function(pos, src, topic, payload)
			if topic == "on" then
				set(pos, true)
				return true
			elseif topic == "off" then
				set(pos, false)
				return true
			elseif topic == "state" then
				return get(pos) and "running" or "stopped"
			end
			return "unsupported"
		end,
	})
end

function steampunk_addon_ta.mesecon_effector(on, off)
	if not minetest.get_modpath("mesecons") then return nil end
	return {effector = {rules = mesecon.rules.default, action_on = on, action_off = off}}
end
