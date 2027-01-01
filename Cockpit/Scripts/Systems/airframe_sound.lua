-- Sounds of the airframe in the cockpit: buffet before the stall and at high G, the air around gear and flaps,
-- the outside sounds that come in when the canopy is open or lost, and the phases of the engine: fuel pump, starter,
-- igniters, run-down, slow blades, reverse and air conditioning.
-- In the front seat also part of the outside engine sound, because DCS plays the closed cockpit more muffled there.
-- The engine, propeller and wind are in Sounds/Sounders/Aircraft/Planes/A-29B.lua.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."REAR/REAR_switches.lua")
dofile(LockOn_Options.script_path.."Systems/engine_api.lua")

local dev = GetSelf()
local update_time_step = 0.05
make_default_activity(update_time_step)

local sensor_data = get_base_data()
local MPS_KT = 1.943844
local STALL_AOA = 11.6      -- degrees, STALL_A0 of the flight model
local SMOOTH = 0.2
local CANOPY_ARG = 38       -- 0 closed, 0.9 open, more than 0.95 lost
local IDLE_NG = 0.646       -- same as the flight model

local buffet, drag
local buffet_gain, drag_gain = 0, 0
local open_state = {canopy = 0, np = 0, ng = 0, power = 0, ias = 0}

local function ramp(x, a, b) return math.max(0, math.min(1, (x - a) / (b - a))) end

local function play(snd, gain, pitch)
    if gain < 0.02 then
        if snd:is_playing() then snd:stop() end
        return
    end
    snd:update(pitch, gain, nil)
    if not snd:is_playing() then
        snd:play_continue()
        snd:update(pitch, gain, nil)        -- so that it does not start at full volume
    end
end

-- Outside sounds in the cockpit. s: canopy (0 closed, 1 open), np (propeller), ng (turbine), power, ias (kt). Pitch, gain.
-- They grow less at high power, where the closed cockpit is already close to full scale.
local open_layers = {
    {name = "cpt_open_prop",    f = function(s) return s.np, ramp(s.np, 0.10, 0.65) * (0.78 - 0.28 * s.power) end},
    {name = "cpt_open_exhaust", f = function(s) return 0.75 + 0.25 * s.power, ramp(s.ng, 0.15, 0.70) * (0.75 - 0.15 * s.power) end},
    {name = "cpt_open_whine",   f = function(s) return s.ng, ramp(s.ng, 0.12, 0.64) ^ 2 * (1.00 - 0.35 * s.power) end},
    {name = "cpt_open_wind",    f = function(s) return 0.75 + 0.35 * ramp(s.ias, 40, 260), math.max(ramp(s.ias, 15, 220) ^ 0.8 * (1.00 - 0.40 * s.power), 0.22 * s.np * s.power) end},
}

-- Front seat only, canopy closed: the outside engine sounds, with the gains of A-29B.lua in Sounds/Sounders.
-- FRONT_SHARE: 0 as before, 1 all of the outside sound. The rear seat never plays them.
local FRONT_SHARE = 0.73
local front_gain = 0
local front_layers = {
    {name = "cpt_front_prop",    f = function(s) return s.np, ramp(s.np, 0.30, 0.95) * (0.40 + 0.60 * s.power) end},
    {name = "cpt_front_body",    f = function(s) return s.np, ramp(s.np, 0.04, 0.60) * (0.45 + 0.55 * s.power) end},
    {name = "cpt_front_low",     f = function(s) return s.np, ramp(s.np, 0.15, 0.80) * (0.35 + 0.65 * s.power) end},
    {name = "cpt_front_exhaust", f = function(s) return 0.75 + 0.25 * s.power, ramp(s.ng, 0.15, 0.70) * (0.30 + 0.70 * s.power) end},
    {name = "cpt_front_whine",   f = function(s) return s.ng, ramp(s.ng, 0.12, 0.64) ^ 2 * (1.00 - 0.35 * s.power) end},
}

-- After update_open_canopy, which updates open_state
local function update_front_seat()
    local s = open_state
    if get_player_crew_index() == 0 then
        front_gain = front_gain + (FRONT_SHARE * (1 - s.canopy) - front_gain) * SMOOTH
    else
        front_gain = 0      -- at once, so that the rear seat never hears them
    end
    for _, layer in ipairs(front_layers) do
        if layer.snd then
            local pitch, gain = layer.f(s)
            play(layer.snd, gain * front_gain, math.max(0.05, pitch))
        end
    end
end

local function update_open_canopy(ias)
    local ng = get_engine_ng()
    local new = {
        -- a small gap already lets most of the sound in
        canopy = ramp(get_aircraft_draw_argument_value(CANOPY_ARG), 0, 0.9) ^ 0.6,
        np = math.max(0, math.min(1.1, sensor_data.getEngineLeftRPM())),
        ng = math.max(0, math.min(1.1, ng)),
        power = ramp(ng, IDLE_NG + 0.05, 1.0) ^ 1.3,
        ias = ias,
    }
    local s = open_state
    for key, value in pairs(new) do s[key] = s[key] + (value - s[key]) * SMOOTH end
    for _, layer in ipairs(open_layers) do
        if layer.snd then
            local pitch, gain = layer.f(s)
            play(layer.snd, gain * s.canopy, math.max(0.05, pitch))
        end
    end
end

-- Phases of the engine. s: up (starter turning), spark, down (engine stopping), ng, np, rpm (propeller), power,
-- blades (0 normal pitch, 0.5 flat, 1 reverse), pump, air, canopy. Pitch, gain.
local PROP_REV_TIME = 3.0   -- s, same as the flight model
local PUMP_FADE_IN = 1.2    -- s
local prop_reverse = get_param_handle("EFM_PROP_REVERSE")
local phase = {up = 0, spark = 0, down = 0, ng = 0, np = 0, rpm = 0, power = 0, blades = 0, pump = 0, air = 0, canopy = 0}
local ng_rising, ng_mark = true, nil
local starter_on, starter_relay, igniter_slow, was_starting, phase_ready

local phase_layers = {
    {name = "cpt_fuel",     f = function(s) return 1, s.pump * (1 - ramp(s.ng, 0.10, 0.45)) end},
    {name = "cpt_starter",  f = function(s) return 0.30 + 1.40 * s.ng, s.up * (1 - ramp(s.ng, 0.50, 0.58)) end},
    {name = "cpt_igniter",  f = function(s) return 1, s.spark * (1 - 0.55 * ramp(s.ng, 0.30, 0.65)) * (0.7 + 0.3 * s.canopy) end},
    {name = "cpt_rundown",  f = function(s) return 0.35 + s.ng, s.down * ramp(s.ng, 0.02, 0.14) * (0.35 + 0.65 * ramp(s.ng, 0.10, 0.55)) end},
    {name = "cpt_blades",   f = function(s) return math.min(1.5, s.rpm / 240), ramp(s.rpm, 25, 90) * (1 - ramp(s.rpm, 330, 520)) * (0.45 + 0.55 * s.canopy) end},
    {name = "cpt_beta",     f = function(s) return s.np, (1 - math.abs(2 * s.blades - 1)) * ramp(s.np, 0.30, 0.60) end},
    {name = "cpt_reverse",  f = function(s) return s.np, math.max(0, 2 * s.blades - 1) * ramp(s.np, 0.30, 0.60) * (0.75 - 0.22 * s.power) * (1 - 0.65 * s.canopy * s.power) end},
    {name = "cpt_aircon",   f = function(s) return 1, s.air * ramp(s.ng, 0.45, 0.62) end},
}

-- Below idle the turbine only turns faster in a start and slower in a stop
local function follow_ng(ng)
    ng_mark = ng_mark or ng
    if ng_rising then
        ng_mark = math.max(ng_mark, ng)
        if ng < ng_mark - 0.01 then ng_rising, ng_mark = false, ng end
    else
        ng_mark = math.min(ng_mark, ng)
        if ng > ng_mark + 0.01 then ng_rising, ng_mark = true, ng end
    end
end

local elec_power = get_param_handle("ELEC_EMERGENCY_OK")     -- electric_system.lua
local relay_chatter = get_param_handle("ELEC_RELAY_CHATTER")  -- engine.lua

local function update_phases()
    local ng = math.max(0, math.min(1.1, get_engine_ng()))
    local powered = elec_power:get() == 1       -- from any source: battery, generator or external power
    follow_ng(ng)
    local starting = ng_rising and ng > 0.012 and ng < 0.60
    if starting and not was_starting and ng < 0.10 and starter_on then starter_on:play_once() end
    was_starting = starting

    local chatter = relay_chatter:get()
    local ignition = get_cockpit_draw_argument_value(922)       -- 1 ON, 0 AUTO, -1 OFF
    if starter_relay then play(starter_relay, chatter, 1) end
    -- igniters under the relay, with more time between the clicks. In ON the normal sound is already playing.
    if igniter_slow then play(igniter_slow, (ignition > -0.5 and ignition < 0.5) and 0.7 * chatter or 0, 1) end

    local s = phase
    -- the igniters are heard only in the start, or all the time with the switch in ON
    s.spark = ((starting and ng > 0.03 and ng < 0.52) or (powered and ignition > 0.5)) and 1 or 0
    local step = update_time_step / PROP_REV_TIME
    s.blades = math.max(0, math.min(1, s.blades + (prop_reverse:get() > 0.5 and step or -step)))
    local np = math.max(0, math.min(1.1, sensor_data.getEngineLeftRPM()))
    local new = {
        up = starting and 1 or 0,
        down = (not ng_rising and ng < 0.62) and 1 or 0,
        ng = ng,
        np = np,
        rpm = np * 2000,
        power = open_state.power,
        pump = (powered and switch_value(801) > 0.5) and 1 or 0,
        air = switch_value(832) > 0.5 and 1 or 0,
        canopy = open_state.canopy,
    }
    local share = phase_ready and SMOOTH or 1      -- no fuel pump or slow blades for a moment when the engine is already running
    phase_ready = true
    local pump = s.pump
    for key, value in pairs(new) do s[key] = s[key] + (value - s[key]) * share end
    if new.pump == 1 and share < 1 then     -- the fuel pump comes in slowly; the fade-out stays as above
        s.pump = math.min(1, math.sqrt(pump) + update_time_step / PUMP_FADE_IN) ^ 2
    end
    for _, layer in ipairs(phase_layers) do
        if layer.snd then
            local pitch, gain = layer.f(s)
            play(layer.snd, gain, math.max(0.05, math.min(1.5, pitch)))
        end
    end
end

function post_initialize()
    local host = create_sound_host("COCKPIT_AIRFRAME", "2D", 0, 0, 0)
    buffet = host:create_sound("Aircrafts/A-29B/Engine/cpt_buffet")
    drag = host:create_sound("Aircrafts/A-29B/Engine/cpt_drag")
    for _, layer in ipairs(open_layers) do
        layer.snd = host:create_sound("Aircrafts/A-29B/Engine/" .. layer.name)
    end
    for _, layer in ipairs(front_layers) do
        layer.snd = host:create_sound("Aircrafts/A-29B/Engine/" .. layer.name)
    end
    for _, layer in ipairs(phase_layers) do
        layer.snd = host:create_sound("Aircrafts/A-29B/Engine/" .. layer.name)
    end
    starter_on = host:create_sound("Aircrafts/A-29B/Engine/cpt_starter_on")
    starter_relay = host:create_sound("Aircrafts/A-29B/Engine/cpt_starter_relay")
    igniter_slow = host:create_sound("Aircrafts/A-29B/Engine/cpt_igniter_slow")
end

function update()
    if not buffet or not drag then return end
    local ias = sensor_data.getIndicatedAirSpeed() * MPS_KT
    local ground = sensor_data.getWOW_LeftMainLandingGear() > 0 or sensor_data.getWOW_RightMainLandingGear() > 0
    local flaps = math.max(get_aircraft_draw_argument_value(9), 0)
    local gear = get_aircraft_draw_argument_value(0)

    local shake = 0
    if not ground and ias > 50 then
        local aoa = math.deg(sensor_data.getAngleOfAttack())
        local stall = STALL_AOA - 2 * flaps - 0.7 * gear
        shake = math.max(ramp(aoa, stall - 2, stall + 3), 0.7 * ramp(sensor_data.getVerticalAcceleration(), 5, 7.5)) * (0.5 + 0.5 * ramp(ias, 60, 180))
    end
    buffet_gain = buffet_gain + (shake - buffet_gain) * SMOOTH
    drag_gain = drag_gain + (ramp(ias, 60, 200) * math.min(1, 0.7 * gear + 0.5 * flaps) - drag_gain) * SMOOTH

    play(buffet, buffet_gain, 0.9 + 0.2 * buffet_gain)
    play(drag, drag_gain, 0.85 + 0.3 * ramp(ias, 60, 200))
    update_open_canopy(ias)
    update_front_seat()
    update_phases()
end

need_to_be_closed = false
