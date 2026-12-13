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
            imgui.tree_pop()
        end

        imgui.tree_pop()
    end
end)

re.on_config_save(function()
    save_config()
end)
