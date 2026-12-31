-- Electrical system with two players. Loaded by electric_system.lua, after electric_sources.lua.
-- The switches of the sources exist only in the front cockpit and the ground unit is known only on the pilot's PC,
-- so the rear PC uses the sources, the charge, the voltage and the current of the pilot. Alone, each PC uses its own.
dofile(LockOn_Options.script_path.."Systems/crew_sync_api.lua")

if not get_player_crew_index then       -- always the pilot where DCS does not have it
    function get_player_crew_index() return 0 end
end

local SAMPLE_TIME = 1       -- s between two values of voltage and current: they change all the time in a start
local present = crew_watch()
local here = false
local pilot = {}            -- what the pilot's PC sent: state, voltage (0.1 V), current (A)
local sample = {}
local sample_age = SAMPLE_TIME

local function is_pilot() return get_player_crew_index() == 0 end
local function bit(value, b) return math.floor(value / b) % 2 == 1 end

-- Bits of the state: 1, 2 and 4 are the sources, 64 the low battery, and these the switches of the pilot
local own_batt_on, own_generator_on, own_ext_pwr_on = get_batt_on, get_generator_on, get_ext_pwr_on
local function switch_on(b, own)
    if here and pilot.state then return bit(pilot.state, b) end
    return own()
end
function get_batt_on() return switch_on(8, own_batt_on) end
function get_generator_on() return switch_on(16, own_generator_on) end
function get_ext_pwr_on() return switch_on(32, own_ext_pwr_on) end

local function own_state()
    local bits = (power_sources.battery and 1 or 0) + (power_sources.generator and 2 or 0) + (power_sources.external and 4 or 0)
        + (own_batt_on() and 8 or 0) + (own_generator_on() and 16 or 0) + (own_ext_pwr_on() and 32 or 0)
    return bits + (battery_is_low() and 64 or 0) + 128 * math.floor(battery_charge() * 100 + 0.5)
end

local function share(value, name, get)
    return crew_share(name, function() if is_pilot() then return get() end end, function(received) pilot[value] = received end)
end
local items = {
    share("state", "ELEC_STATE", own_state),
    share("voltage", "ELEC_VOLT", function() return sample.voltage end),
    share("current", "ELEC_AMP", function() return sample.current end),
}

-- Returns what the pilot's PC sent, or nil on his own PC and without the other player
function update_crew_electric(step)
    sample_age = sample_age + step
    if sample_age >= SAMPLE_TIME then
        sample_age = 0
        sample.voltage = math.min(400, math.floor(elec_bus_voltage:get() * 10 + 0.5))
        sample.current = math.min(1000, math.floor(elec_battery_current:get() + 0.5))
    end
    for _, item in ipairs(items) do item.update(step) end
    here = present(step) and not is_pilot()
    if not here then pilot = {} end
    if not here or not pilot.state then return end
    return {
        battery = bit(pilot.state, 1), generator = bit(pilot.state, 2), external = bit(pilot.state, 4), low = bit(pilot.state, 64),
        charge = math.floor(pilot.state / 128) / 100,
        voltage = pilot.voltage and pilot.voltage / 10, current = pilot.current,
    }
end
