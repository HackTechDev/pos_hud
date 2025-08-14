-- pos_hud: simple player position HUD (and optional chat echo)
local modname = minetest.get_current_modname()

-- Settings
local enable_chat = minetest.settings:get_bool("pos_hud.enable_chat", false)
local chat_interval = tonumber(minetest.settings:get("pos_hud.chat_interval") or "1") or 1
local hud_interval = tonumber(minetest.settings:get("pos_hud.hud_interval") or "0.2") or 0.2
local decimals = math.max(0, tonumber(minetest.settings:get("pos_hud.decimals") or "1") or 1)

local pos_setting = minetest.settings:get("pos_hud.hud_position") or "0.02,0.02"
local function parse_vec2(str, default)
    local x,y = string.match(str, "^%s*([%d%.%-]+)%s*,%s*([%d%.%-]+)%s*$")
    if x and y then
        return {x=tonumber(x) or default.x, y=tonumber(y) or default.y}
    end
    return default
end
local hud_pos = parse_vec2(pos_setting, {x=0.02, y=0.02})

-- State
local ids = {}  -- [playername] = hud_id
local chat_accum = 0
local hud_accum = 0

-- Utility: format position with N decimals
local function fmt_pos(pos, n)
    local fmt = "%." .. n .. "f"
    return string.format("X="..fmt.."  Y="..fmt.."  Z="..fmt, pos.x, pos.y, pos.z)
end

-- Create HUD on join
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    -- Create HUD element (text)
    local id = player:hud_add({
        hud_elem_type = "text",
        position = hud_pos,
        offset = {x = 0, y = 0},
        text = "",
        alignment = {x = 1, y = 1},
        number = 0xFFFFFF,
        z_index = 100,
        scale = {x = 100, y = 100},
    })
    ids[name] = id
end)

-- Clean up on leave
minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    ids[name] = nil
end)

-- Also (re)create HUD after respawn to be safe
minetest.register_on_respawnplayer(function(player)
    local name = player:get_player_name()
    local old = ids[name]
    if old then
        -- Try to change existing element
        player:hud_change(old, "text", "")
    else
        local id = player:hud_add({
            hud_elem_type = "text",
            position = hud_pos,
            offset = {x = 0, y = 0},
            text = "",
            alignment = {x = 1, y = 1},
            number = 0xFFFFFF,
            z_index = 100,
            scale = {x = 100, y = 100},
        })
        ids[name] = id
    end
    return false
end)

-- Main update loop
minetest.register_globalstep(function(dtime)
    hud_accum = hud_accum + dtime
    chat_accum = chat_accum + dtime

    -- HUD update
    if hud_accum >= hud_interval then
        for _, player in ipairs(minetest.get_connected_players()) do
            local name = player:get_player_name()
            local id = ids[name]
            if id then
                local pos = player:get_pos()
                player:hud_change(id, "text", fmt_pos(pos, decimals))
            end
        end
        hud_accum = 0
    end

    -- Chat update (optional)
    if enable_chat and chat_accum >= chat_interval then
        for _, player in ipairs(minetest.get_connected_players()) do
            local pos = player:get_pos()
            minetest.chat_send_player(player:get_player_name(), fmt_pos(pos, 0))
        end
        chat_accum = 0
    end
end)
