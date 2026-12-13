-- Runs the mod against stubbed REFramework globals.
-- Usage: lua5.4 tests/test_mod.lua reframework/autorun/permanent_third_wirebug.lua

local WILD = "<HunterWireWildNum>k__BackingField"
local TIME = "_HunterWireNumAddTime"

local update, draw, dumped
local hud_calls = 0
local fields = { [WILD] = 0, [TIME] = 0.0 }

local function stub_type(name, methods)
    return {
        get_full_name = function() return name end,
        get_fields = function() return {} end,
        get_methods = function() return {} end,
        get_parent_type = function() return nil end,
        get_method = function(_, method_name) return methods[method_name] end,
    }
end

local hud_method = {
    get_num_params = function() return 0 end,
    call = function() hud_calls = hud_calls + 1 end,
}
local player_type = stub_type("snow.player.LongSword", { addHunterWireWildUI = hud_method })
local player = {
    get_type_definition = function() return player_type end,
    get_field = function(_, k) return fields[k] end,
    set_field = function(_, k, v) fields[k] = v end,
}
-- A player type without the wirebug fields, like the lobby player.
local lobby = {
    get_type_definition = function() return stub_type("snow.player.PlayerLobbyBase", {}) end,
    get_field = function() return nil end,
    set_field = function() error("must not write to the lobby player") end,
}
local current = player
local manager = {
    get_type_definition = function() return stub_type("snow.player.PlayerManager", {}) end,
    call = function() return current end,
}

re = {
    on_pre_application_entry = function(_, f) update = f end,
    on_draw_ui = function(f) draw = f end,
    on_config_save = function() end,
}
json = { load_file = function() return nil end, dump_file = function(_, d) dumped = d end }
sdk = { get_managed_singleton = function() return manager end }
local press = false
imgui = {
    tree_node = function() return true end,
    tree_pop = function() end,
    checkbox = function(_, v) return false, v end,
    text = function() end,
    button = function() return press end,
}

dofile(assert(arg[1], "pass the path to the mod script"))

update()
assert(fields[WILD] == 1, "third wirebug granted")
assert(fields[TIME] == 5400.0, "timer set")
assert(hud_calls == 1, "HUD told about the third wirebug once")

fields[TIME] = 100.0
update()
assert(fields[TIME] == 5400.0, "timer refilled")
assert(hud_calls == 1, "HUD not called again while the wirebug is there")

current = lobby
update()
current = nil
update()

current = player
press = true
draw()
assert(dumped ~= nil and dumped.player_type == "snow.player.LongSword", "scanner saves a dump")

print("all tests passed")
