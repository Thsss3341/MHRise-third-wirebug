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

-- Returns the local player's character, or nil when there is none
-- (title screen, loading screens and so on).
local function get_master_player()
    local player_manager = sdk.get_managed_singleton("snow.player.PlayerManager")
    if player_manager == nil then
        return nil
    end
    return player_manager:call("findMasterPlayer")
end

-- Some player types (for example the one used in the lobby) do not have the
-- wirebug fields. Reading a field that does not exist raises an error, so the
-- reads and writes are wrapped in pcall.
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
    if not config.enabled then
        return
    end

    local player = get_master_player()
    if player == nil then
        return
    end

    pcall(refresh_bonus_wirebug, player)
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
        imgui.tree_pop()
    end
end)

re.on_config_save(function()
    save_config()
end)
