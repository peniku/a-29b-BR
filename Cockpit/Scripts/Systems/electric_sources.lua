-- Power sources of the electrical system. Loaded by electric_system.lua, which feeds the bars with them.
-- battery:   switch in ON and some charge left
-- generator: switch in ON and engine running
-- external:  EXT PWR switch in ON and the ground unit connected by the ground crew (radio menu, Ground Crew)

GROUND_POWER_EVENTS = {"GroundPowerOn", "GroundPowerOff"}

power_sources = {battery = false, generator = false, external = false}

-- Estimated values, to be replaced when there is real data. Only the 56 Ah come from the notes in electric_system.lua.
local CAPACITY = 56                 -- Ah
local EMPTY_VOLTAGE, FULL_VOLTAGE = 21, 25      -- V without load; below LOW_CHARGE it falls faster, to 18 V
local LOW_CHARGE, LOW_CHARGE_DROP = 0.1, 30     -- fraction, V for each 1.0 of charge
local BATTERY_RESISTANCE, EXTERNAL_RESISTANCE = 0.006, 0.005    -- ohm
local GENERATOR_VOLTAGE, EXTERNAL_VOLTAGE = 28.8, 28.5
local RECOVERED_CHARGE = 0.05       -- an empty battery feeds the bars again from this charge
local CHARGE_CURRENT, CHARGE_GAIN = 60, 200     -- A at most, A for each 1.0 of charge that is missing
local LOAD = {EMERGENCY = 10, MAIN = 15, MDP = 15, AVIONICS = 25, FUEL_PUMP = 8}    -- A
local STARTER_CURRENT, STARTER_END = 800, 0.5   -- A with the engine stopped, Ng where the starter leaves
local STARTER_LIMIT = 40            -- s, for a start where the engine does not light

local ground_unit_connected = false
local external_power = get_param_handle("ELEC_EXTERNAL_POWER")      -- 1 when the ground unit feeds the aircraft
local bus_voltage = get_param_handle("ELEC_BUS_VOLTAGE")            -- V, 0 without power. Read by engine.lua
local battery_current = get_param_handle("ELEC_BATTERY_CURRENT")    -- A, charging or discharging
local starter = get_param_handle("ELEC_STARTER")                    -- 1 while the starter turns, set by engine.lua
external_power:set(0)
bus_voltage:set(0)
battery_current:set(0)
starter:set(0)

local DISPLAY_ROUNDING = 0.05       -- V, the EICAS shows one decimal: the low battery comes on when it reads MIN_START_VOLTAGE
local LOW_VOLTAGE_MARGIN = 0.3      -- V above MIN_START_VOLTAGE to clear the low battery, so that it does not flicker

local charge, empty, low = 1, false, false
local starter_time = 0
local last_time

function ground_power_event(event)
    if event == "GroundPowerOn" then ground_unit_connected = true
    elseif event == "GroundPowerOff" then ground_unit_connected = false end
end

function battery_has_charge() return not empty end

-- The battery feeds the aircraft alone and can no longer start the engine
function battery_is_low() return low end
function battery_charge() return charge end

local function load_current()
    return LOAD.EMERGENCY + (get_elec_main_bar_ok() and LOAD.MAIN or 0) + (elec_avionics_master_mdp:get() > 0 and LOAD.MDP or 0)
        + (get_elec_avionics_ok() and LOAD.AVIONICS or 0) + (switch_value(801) > 0.5 and LOAD.FUEL_PUMP or 0)
end

local function starter_current(dt)
    if starter:get() ~= 1 then
        starter_time = 0
        return 0
    end
    starter_time = starter_time + dt
    local ng = get_engine_ng()
    if ng >= STARTER_END or starter_time > STARTER_LIMIT then
        starter:set(0)
        return 0
    end
    return STARTER_CURRENT * (1 - ng / STARTER_END)
end

local function open_voltage()
    return EMPTY_VOLTAGE + (FULL_VOLTAGE - EMPTY_VOLTAGE) * charge - math.max(0, LOW_CHARGE - charge) * LOW_CHARGE_DROP
end

local function update_battery(dt)
    local starting = starter_current(dt)
    local fed = power_sources.generator or power_sources.external
    local current = 0           -- positive leaves the battery
    if fed then
        if get_batt_on() then current = -math.min(CHARGE_CURRENT, (1 - charge) * CHARGE_GAIN) end
        bus_voltage:set(power_sources.generator and GENERATOR_VOLTAGE or EXTERNAL_VOLTAGE - starting * EXTERNAL_RESISTANCE)
    elseif power_sources.battery then
        current = load_current() + starting
        bus_voltage:set(open_voltage() - current * BATTERY_RESISTANCE)
    else
        bus_voltage:set(0)
    end
    if fed or not power_sources.battery then low = false
    elseif starter:get() ~= 1 then      -- the drop during a start is normal
        low = bus_voltage:get() < MIN_START_VOLTAGE + (low and LOW_VOLTAGE_MARGIN or DISPLAY_ROUNDING)
    end
    battery_current:set(math.abs(current))
    charge = math.max(0, math.min(1, charge - current * dt / 3600 / CAPACITY))
    if charge <= 0 then empty = true elseif charge >= RECOVERED_CHARGE then empty = false end
end

-- On the rear PC with two players: everything comes from the pilot's PC
local function copy_pilot(pilot)
    power_sources.battery, power_sources.generator, power_sources.external = pilot.battery, pilot.generator, pilot.external
    charge, low = pilot.charge, pilot.low
    if charge <= 0 then empty = true elseif charge >= RECOVERED_CHARGE then empty = false end
    local powered = pilot.battery or pilot.generator or pilot.external
    if not powered then bus_voltage:set(0) elseif pilot.voltage then bus_voltage:set(pilot.voltage) end
    if pilot.current then battery_current:set(pilot.current) end
end

local copied = false
-- pilot: see crew_electric.lua, nil on the pilot's PC and without the other player
-- Returns true when the supply of the DCS electrical device has to change for a reason other than the battery switch
function update_power_sources(on_ground, pilot)
    if pilot or copied then
        local supply = power_sources.battery or power_sources.external
        local was_copied = copied
        copied = pilot ~= nil
        if pilot then
            copy_pilot(pilot)
            external_power:set(pilot.external and 1 or 0)
            last_time = get_absolute_model_time()
            return not was_copied or supply ~= (power_sources.battery or power_sources.external)
        end
        update_power_sources(on_ground)     -- the other player left: back to the own switches
        return true
    end
    if not on_ground then ground_unit_connected = false end     -- the cable does not fly with the aircraft

    local external, was_empty = ground_unit_connected and get_ext_pwr_on(), empty
    local changed = external ~= power_sources.external
    power_sources.generator = get_generator_on() and get_engine_on()
    power_sources.external = external
    power_sources.battery = get_batt_on() and not empty

    local time = get_absolute_model_time()
    update_battery(math.max(0, math.min(1, time - (last_time or time))))
    last_time = time
    power_sources.battery = get_batt_on() and not empty

    if changed then
        external_power:set(external and 1 or 0)
    end
    return changed or empty ~= was_empty
end
