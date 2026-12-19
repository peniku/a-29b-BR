dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")

startup_print("gear: load")

local dev = GetSelf()
local update_time_step = 0.02 -- 50 Hz
make_default_activity(update_time_step)

local PANEL_ALARM_TEST  = get_param_handle("PANEL_ALARM_TEST")
local GEAR_NOSE_LIGHT   = get_param_handle("GEAR_NOSE_LIGHT")
local GEAR_LEFT_LIGHT   = get_param_handle("GEAR_LEFT_LIGHT")
local GEAR_RIGHT_LIGHT  = get_param_handle("GEAR_RIGHT_LIGHT")
local GEAR_HANDLE_LIGHT = get_param_handle("GEAR_HANDLE_LIGHT")

local gear_cmd = 1       -- 1 = DOWN, 0 = UP
local syncing  = false

function post_initialize()
    startup_print("gear: postinit start")
    local birth = LockOn_Options.init_conditions.birth_place
    syncing = true
    if birth == "AIR_HOT" then
        gear_cmd = 0
        dev:performClickableAction(device_commands.LndGear, 0, true)
    else
        gear_cmd = 1
        dev:performClickableAction(device_commands.LndGear, 1, true)
    end
    dev:performClickableAction(device_commands.LndGearEmer, 0, true)
    syncing = false
    startup_print("gear: postinit end")
end

dev:listen_command(Keys.PlaneGear)
dev:listen_command(Keys.PlaneGearUp)
dev:listen_command(Keys.PlaneGearDown)

dev:listen_command(device_commands.LndGear)
dev:listen_command(device_commands.LndGearBeep)
dev:listen_command(device_commands.LndGearOvr)
dev:listen_command(device_commands.LndGearEmer)

function SetCommand(command, value)
    if syncing then return end

    if command == device_commands.LndGear then
        -- Cockpit lever click (arg 821: 1 = DOWN, 0 = UP) -> notify EFM
        local target = (value >= 0.5) and 1 or 0
        if target ~= gear_cmd then
            gear_cmd = target
            syncing = true
            if gear_cmd == 1 then
                dispatch_action(nil, Keys.PlaneGearDown)
            else
                dispatch_action(nil, Keys.PlaneGearUp)
            end
            syncing = false
        end
    elseif command == Keys.PlaneGear then
        -- Keyboard / HOTAS toggle ('G') -> animate 3D cockpit lever
        gear_cmd = (gear_cmd == 1) and 0 or 1
        syncing = true
        dev:performClickableAction(device_commands.LndGear, gear_cmd, false)
        syncing = false
    elseif command == Keys.PlaneGearUp then
        gear_cmd = 0
        syncing = true
        dev:performClickableAction(device_commands.LndGear, 0, false)
        syncing = false
    elseif command == Keys.PlaneGearDown then
        gear_cmd = 1
        syncing = true
        dev:performClickableAction(device_commands.LndGear, 1, false)
        syncing = false
    elseif command == device_commands.LndGearEmer and value >= 0.5 then
        -- Emergency Gear Down
        gear_cmd = 1
        syncing = true
        dev:performClickableAction(device_commands.LndGear, 1, false)
        dispatch_action(nil, Keys.PlaneGearDown)
        syncing = false
    end
end

function update()
    if not get_elec_main_bar_ok() then
        GEAR_NOSE_LIGHT:set(0)
        GEAR_LEFT_LIGHT:set(0)
        GEAR_RIGHT_LIGHT:set(0)
        GEAR_HANDLE_LIGHT:set(0)
        return
    end

    local alarm_test = (PANEL_ALARM_TEST:get() == 1)
    local nose  = get_aircraft_draw_argument_value(0)
    local right = get_aircraft_draw_argument_value(3)
    local left  = get_aircraft_draw_argument_value(5)

    local in_transit = (nose > 0.05 and nose < 0.95)
                    or (left > 0.05 and left < 0.95)
                    or (right > 0.05 and right < 0.95)

    GEAR_NOSE_LIGHT:set((nose > 0.95 or alarm_test) and 1 or 0)
    GEAR_LEFT_LIGHT:set((left > 0.95 or alarm_test) and 1 or 0)
    GEAR_RIGHT_LIGHT:set((right > 0.95 or alarm_test) and 1 or 0)
    GEAR_HANDLE_LIGHT:set((in_transit or alarm_test) and 1 or 0)
end

startup_print("gear: load end")
need_to_be_closed = false
