-- Permanent Third Wirebug
-- REFramework script for Monster Hunter Rise: Sunbreak (also works on base Rise)
--
-- Keeps the bonus (third) wirebug, the one you normally get from a golden or
-- ruby wirebug, active at all times, and stops its timer from running out.
--
-- This script was written by an AI (Claude, by Anthropic). See README.md.
-- License: MIT (see LICENSE).

local MOD_NAME = "Permanent Third Wirebug"
local CONFIG_PATH = "permanent_third_wirebug.json"

-- How many bonus wirebugs to grant. The game shows at most one extra wirebug.
local BONUS_WIREBUG_COUNT = 1

-- The bonus wirebug timer counts down in frames (60 per second). A golden
-- wirebug normally lasts about 90 seconds (5400 frames). We keep the timer
-- above that value, so it never reaches zero.
local BONUS_WIREBUG_TIME = 7200.0

local config = {
    enabled = true,
}

-- Load the saved settings, if any. REFramework stores them in reframework/data.
local function load_config()
    local saved = json.load_file(CONFIG_PATH)
    if type(saved) == "table" and type(saved.enabled) == "boolean" then
        config.enabled = saved.enabled
    end
end

local function save_config()
    json.dump_file(CONFIG_PATH, config)
end

load_config()

-- What the script saw on the last game update. Shown under "Debug info" in
-- the REFramework menu, to help find out why the mod is not working.
local debug_info = {
    updates = 0,
    player_manager = "not found yet",
    player = "not found yet",
    wild_num_before = "n/a",
    add_time_before = "n/a",
    wild_num_after = "n/a",
    add_time_after = "n/a",
    last_error = "none",
}

-- Returns the local player's character, or nil when there is none
-- (title screen, loading screens and so on).
local function get_master_player()
    local player_manager = sdk.get_managed_singleton("snow.player.PlayerManager")
    if player_manager == nil then
        debug_info.player_manager = "not found"
        return nil
    end
    debug_info.player_manager = "found"

    local player = player_manager:call("findMasterPlayer")
    if player == nil then
        debug_info.player = "none (not in the game world)"
        return nil
    end
    debug_info.player = player:get_type_definition():get_full_name()
    return player
end

local function read_field(player, name)
    local ok, value = pcall(player.get_field, player, name)
    if not ok then
        return "error: " .. tostring(value)
    end
    return tostring(value)
end

local function record_values(player, suffix)
    debug_info["wild_num_" .. suffix] = read_field(player, "_HunterWireWildNum")
    debug_info["add_time_" .. suffix] = read_field(player, "_HunterWireNumAddTime")
end

-- Some player types (for example the one used in the lobby) do not have the
-- wirebug fields. Reading a field that does not exist raises an error, so the
-- caller wraps this in pcall.
local function refresh_bonus_wirebug(player)
    local wild_num = player:get_field("_HunterWireWildNum")
    if wild_num == nil then
        return
    end

    if wild_num < BONUS_WIREBUG_COUNT then
        player:set_field("_HunterWireWildNum", BONUS_WIREBUG_COUNT)
    end

    local add_time = player:get_field("_HunterWireNumAddTime")
    if add_time ~= nil and add_time < BONUS_WIREBUG_TIME then
        player:set_field("_HunterWireNumAddTime", BONUS_WIREBUG_TIME)
    end
end

re.on_pre_application_entry("UpdateBehavior", function()
    debug_info.updates = debug_info.updates + 1

    local ok, player = pcall(get_master_player)
    if not ok then
        debug_info.last_error = tostring(player)
        return
    end
    if player == nil then
        return
    end

    record_values(player, "before")

    if config.enabled then
        local refreshed, err = pcall(refresh_bonus_wirebug, player)
        if not refreshed then
            debug_info.last_error = tostring(err)
        end
    end

    record_values(player, "after")
end)

-- Field scanner (debug): lists every field whose name contains "wire" on the
-- player's type and all of its parent types, plus PlayerManager, with the
-- current values. Used to find the real name of the bonus wirebug field.
local DUMP_PATH = "permanent_third_wirebug_dump.json"
local last_scan = nil
local last_dump_message = ""

local function value_to_string(value)
    if value == nil then
        return "nil"
    end
    local value_type = type(value)
    if value_type == "number" or value_type == "boolean" or value_type == "string" then
        return tostring(value)
    end
    -- Managed objects (arrays, classes): show their type instead of an address.
    local ok, name = pcall(function()
        return value:get_type_definition():get_full_name()
    end)
    if ok and name ~= nil then
        return "<" .. name .. ">"
    end
    return tostring(value)
end

local function scan_object(obj, out_fields, out_methods)
    local td = obj:get_type_definition()
    while td ~= nil do
        local owner = td:get_full_name()

        for _, field in ipairs(td:get_fields()) do
            local name = field:get_name()
            if name:lower():find("wire", 1, true) then
                local entry = {
                    owner = owner,
                    name = name,
                    type = field:get_type():get_full_name(),
                    static = field:is_static(),
                }
                local ok, value = pcall(field.get_data, field, field:is_static() and nil or obj)
                entry.value = ok and value_to_string(value) or ("error: " .. tostring(value))
                table.insert(out_fields, entry)
            end
        end

        for _, method in ipairs(td:get_methods()) do
            local name = method:get_name()
            local lower = name:lower()
            if lower:find("wirenum", 1, true) or lower:find("wild", 1, true) then
                table.insert(out_methods, owner .. "." .. name)
            end
        end

        td = td:get_parent_type()
    end
end

local function scan_wire_members()
    local result = { player_fields = {}, player_methods = {}, manager_fields = {}, manager_methods = {} }

    local player_manager = sdk.get_managed_singleton("snow.player.PlayerManager")
    if player_manager ~= nil then
        scan_object(player_manager, result.manager_fields, result.manager_methods)
        local player = player_manager:call("findMasterPlayer")
        if player ~= nil then
            result.player_type = player:get_type_definition():get_full_name()
            scan_object(player, result.player_fields, result.player_methods)
        end
    end

    return result
end

local function save_dump()
    local ok, result = pcall(scan_wire_members)
    if not ok then
        last_dump_message = "Scan failed: " .. tostring(result)
        return
    end
    last_scan = result
    json.dump_file(DUMP_PATH, result)
    last_dump_message = "Saved " .. #result.player_fields .. " player fields to reframework\\data\\" .. DUMP_PATH
end

-- Settings in the REFramework menu (press Insert in game to open it).
re.on_draw_ui(function()
    if imgui.tree_node(MOD_NAME) then
        local changed, value = imgui.checkbox("Always have the third wirebug", config.enabled)
        if changed then
            config.enabled = value
            save_config()
        end
        imgui.text("The bonus wirebug never expires while this is on.")

        if imgui.tree_node("Debug info") then
            imgui.text("Game updates seen: " .. tostring(debug_info.updates))
            imgui.text("PlayerManager: " .. debug_info.player_manager)
            imgui.text("Player: " .. debug_info.player)
            imgui.text("_HunterWireWildNum (before / after): "
                .. debug_info.wild_num_before .. " / " .. debug_info.wild_num_after)
            imgui.text("_HunterWireNumAddTime (before / after): "
                .. debug_info.add_time_before .. " / " .. debug_info.add_time_after)
            imgui.text("Last error: " .. debug_info.last_error)

            imgui.text(" ")
            if imgui.button("Scan wirebug fields and save to file") then
                save_dump()
            end
            if last_dump_message ~= "" then
                imgui.text(last_dump_message)
            end
            if last_scan ~= nil then
                imgui.text("Player type: " .. tostring(last_scan.player_type))
                for _, f in ipairs(last_scan.player_fields) do
                    imgui.text(f.name .. " (" .. f.type .. ") = " .. f.value)
                end
            end
            imgui.tree_pop()
        end

        imgui.tree_pop()
    end
end)

re.on_config_save(function()
    save_config()
end)
