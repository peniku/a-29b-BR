-- Automatic engine start (Keys.AutoStart, Win+Home) and shutdown (Keys.AutoStop, Win+End).
--
-- The usual DCS way (Macro_sequencies.lua with iCommandEnginesStart / iCommandEnginesStop) is not
-- used on purpose: engine.lua sends those two commands itself from the starter switch and from the
-- throttle cutoff, so they would start the macros again.
--
-- The steps move the real cockpit switches and wait for the real engine speed (Ng), not for a timer.

dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."Systems/engine_api.lua")

local dev = GetSelf()

local update_time_step = 0.1
make_default_activity(update_time_step)

local sensor_data = get_base_data()
local THROTTLE_LEVER = get_param_handle("ENGINE_THROTTLE") -- engine.lua: -1 = cutoff, -0.5 = start, 0..1 = on

local MESSAGE_TIME = 5
local CANOPY_ARG = 38

local sequence = nil    -- steps being run, nil when idle
local step_index = 0
local step_time = 0

local function say(text)
    print_message_to_user(text, MESSAGE_TIME)
end

local function click(device_id, command, value)
    local device = GetDevice(device_id)
    if device then device:performClickableAction(command, value, true) end
end

local ng = get_engine_ng    -- 0..1

local function on_ground()
    return sensor_data.getWOW_LeftMainLandingGear() > 0
end

local function throttle_at_idle()
    return sensor_data.getThrottleLeftPosition() < 0.1
end

-- Step fields, all optional:
--   text    message shown when the step begins
--   run     function called once when the step begins
--   wait    seconds to stay in the step
--   done    function; the step ends when it returns true
--   limit   seconds allowed for done(), then the sequence stops with the message in fail

local start_sequence = {
    {text = "AUTO START: running", wait = 0.5, run = function()
        if on_ground() then click(devices.BRAKES, device_commands.EmerParkBrake, 1) end
    end},
    {text = "Battery and generator: ON", wait = 1.0, run = function()
        click(devices.ELECTRIC_SYSTEM, device_commands.ElecBatt, 0)
        click(devices.ELECTRIC_SYSTEM, device_commands.ElecGen, 1)
        click(devices.ELECTRIC_SYSTEM, device_commands.ElecBkp, 1)
    end},
    {text = "Fuel pumps: AUTO", wait = 1.0, run = function()
        click(devices.FUEL, device_commands.FuelMain, 1)
        click(devices.FUEL, device_commands.FuelAux, 0.25)
        click(devices.FUEL, device_commands.FuelXfr, 0)
        click(devices.ENGINE, device_commands.FuelHydBleed, -1)
    end},
    {text = "PMU and ignition: AUTO", wait = 1.0, run = function()
        click(devices.ENGINE, device_commands.EnginePMU, 1)
        click(devices.ENGINE, device_commands.EngineIgnition, 0)
    end},
    {wait = 0.5, run = function()               -- close the canopy only if it is fully open
        if get_aircraft_draw_argument_value(CANOPY_ARG) > 0.85 and get_aircraft_draw_argument_value(CANOPY_ARG) < 0.95 then
            say("Canopy: CLOSE")
            dispatch_action(nil, Keys.Canopy)
        end
    end},
    -- The lever must leave cutoff before the starter: at cutoff, engine.lua stops the engine at 15% Ng.
    {text = "Throttle lever: START", wait = 0.5, run = function()
        if THROTTLE_LEVER:get() < -0.75 then click(devices.ENGINE, device_commands.ThrottleClick, 1) end
    end},
    {wait = 0.5, run = function() click(devices.ENGINE, device_commands.ThrottleClick, 0) end},
    {text = "Starter: ON", wait = 0.5, run = function() click(devices.ENGINE, device_commands.EngineStart, 1) end},
    {run = function() click(devices.ENGINE, device_commands.EngineStart, 0) end,
     done = function() return ng() > 0.10 end, limit = 10, fail = "AUTO START stopped: the engine did not turn. Check the fuel and the battery voltage."},
    {done = function() return ng() > 0.57 end, limit = 60, fail = "AUTO START stopped: the engine did not reach idle."},
    {text = "Throttle lever: IDLE", wait = 0.5, run = function()
        if THROTTLE_LEVER:get() < -0.1 then click(devices.ENGINE, device_commands.ThrottleClick, 1) end
    end},
    {wait = 1.0, run = function() click(devices.ENGINE, device_commands.ThrottleClick, 0) end},
    {text = "Avionics, air conditioning and lights: ON", wait = 1.0, run = function()
        click(devices.ELECTRIC_SYSTEM, device_commands.AviMdp1, 1)
        click(devices.ELECTRIC_SYSTEM, device_commands.AviMdp2, 1)
        click(devices.ELECTRIC_SYSTEM, device_commands.AviSms, 1)
        click(devices.ELECTRIC_SYSTEM, device_commands.AviMst, 1)
        click(devices.UFCP, device_commands.UFCP_DVR, 1)
        click(devices.UFCP, device_commands.UFCP_RALT, 1)
        click(devices.ENVIRON, device_commands.EnvAC, 1)
        click(devices.ENVIRON, device_commands.EnvECS, 1)
        click(devices.ENVIRON, device_commands.EnvRecFan, 1)
        click(devices.ICEPROT, device_commands.IceWindshield, 0)
        click(devices.ICEPROT, device_commands.IcePitotPri, 1)
        click(devices.ICEPROT, device_commands.IcePitotSec, 1)
        click(devices.EXTLIGHTS, device_commands.ExtLightBeacon, 1)
        click(devices.EXTLIGHTS, device_commands.ExtLightStrobe, 1)
    end},
    {done = function() return ng() > 0.63 end, limit = 30, fail = "AUTO START stopped: the engine did not reach idle."},
    {run = function()
        say(on_ground() and "AUTO START: complete. The parking brake is ON." or "AUTO START: complete")
    end},
}

local stop_sequence = {
    {text = "AUTO STOP: running", wait = 0.5},
    {text = "Avionics, air conditioning and lights: OFF", wait = 1.0, run = function()
        click(devices.EXTLIGHTS, device_commands.ExtLightSearch, 0)
        click(devices.EXTLIGHTS, device_commands.ExtLightTaxi, 0)
        click(devices.EXTLIGHTS, device_commands.ExtLightLng, 0)
        click(devices.EXTLIGHTS, device_commands.ExtLightNav, 0)
        click(devices.EXTLIGHTS, device_commands.ExtLightStrobe, 0)
        click(devices.ICEPROT, device_commands.IcePropeller, 0)
        click(devices.ICEPROT, device_commands.IceWindshield, -1)
        click(devices.ICEPROT, device_commands.IcePitotPri, 0)
        click(devices.ICEPROT, device_commands.IcePitotSec, 0)
        click(devices.ENVIRON, device_commands.EnvAC, 0)
        click(devices.ENVIRON, device_commands.EnvECS, 0)
        click(devices.ENVIRON, device_commands.EnvRecFan, 0)
        click(devices.UFCP, device_commands.UFCP_DVR, -1)
        click(devices.UFCP, device_commands.UFCP_RALT, 0)
        click(devices.ELECTRIC_SYSTEM, device_commands.AviMst, 0)
    end},
    {text = "Throttle lever: CUTOFF", wait = 0.5, run = function() click(devices.ENGINE, device_commands.ThrottleClick, -1) end},
    {run = function() click(devices.ENGINE, device_commands.ThrottleClick, 0) end,
     done = function() return ng() < 0.10 end, limit = 40, fail = "AUTO STOP stopped: the engine is still running. Set the throttle to idle and try again."},
    {text = "Fuel pump and battery: OFF", wait = 1.0, run = function()
        click(devices.FUEL, device_commands.FuelMain, 0)
        click(devices.FUEL, device_commands.FuelXfr, -1)
        click(devices.EXTLIGHTS, device_commands.ExtLightBeacon, 0)
        click(devices.ELECTRIC_SYSTEM, device_commands.ElecBatt, -1)
    end},
    {text = "AUTO STOP: complete"},
}

local function begin(new_sequence)
    sequence = new_sequence
    step_index = 0
    step_time = 0
end

local function next_step()
    step_index = step_index + 1
    step_time = 0
    local step = sequence[step_index]
    if not step then
        sequence = nil
        return
    end
    if step.text then say(step.text) end
    if step.run then step.run() end
end

function update()
    if not sequence then return end
    if step_index == 0 then
        next_step()
        return
    end
    local step = sequence[step_index]
    step_time = step_time + update_time_step
    if step.done then
        if step.done() then
            next_step()
        elseif step_time >= step.limit then
            say(step.fail)
            sequence = nil
        end
    elseif step_time >= (step.wait or 0) then
        next_step()
    end
end

function post_initialize()
end

dev:listen_command(Keys.AutoStart)
dev:listen_command(Keys.AutoStop)

function SetCommand(command, value)
    if command == Keys.AutoStart then
        if sequence == start_sequence then return end
        if ng() > 0.57 and THROTTLE_LEVER:get() > -0.1 then
            say("AUTO START: the engine is already running")
        elseif not throttle_at_idle() then
            say("AUTO START: set the throttle to idle and try again")
        else
            begin(start_sequence)
        end
    elseif command == Keys.AutoStop then
        if sequence == stop_sequence then return end
        if not on_ground() then
            say("AUTO STOP: only available on the ground")
        elseif not throttle_at_idle() then
            say("AUTO STOP: set the throttle to idle and try again")
        else
            begin(stop_sequence)
        end
    end
end

need_to_be_closed = false -- keep the lua state after initialization
