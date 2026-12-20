dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")

startup_print("gear: load")

local dev = GetSelf()
local sensor_data = get_base_data()
local update_time_step = 0.02 -- 50 Hz
make_default_activity(update_time_step)

local PANEL_ALARM_TEST  = get_param_handle("PANEL_ALARM_TEST")
local GEAR_NOSE_LIGHT   = get_param_handle("GEAR_NOSE_LIGHT")
local GEAR_LEFT_LIGHT   = get_param_handle("GEAR_LEFT_LIGHT")
local GEAR_RIGHT_LIGHT  = get_param_handle("GEAR_RIGHT_LIGHT")
local GEAR_HANDLE_LIGHT = get_param_handle("GEAR_HANDLE_LIGHT")
local EFM_READY         = get_param_handle("EFM_READY")
local EFM_GEAR_TARGET   = get_param_handle("EFM_GEAR_TARGET")
local EFM_GEAR_DAMAGED  = get_param_handle("EFM_GEAR_DAMAGED")

local syncing              = false
local gear_beep_suppressed = false
local gear_warning_active  = false
local gear_dmg_reported    = false

function post_initialize()
    startup_print("gear: postinit start")
    local birth = LockOn_Options.init_conditions.birth_place
    syncing = true
    if birth == "AIR_HOT" then
        dev:performClickableAction(device_commands.LndGear, 0, true)
    else
        dev:performClickableAction(device_commands.LndGear, 1, true)
    end
    dev:performClickableAction(device_commands.LndGearEmer, 0, true)
    syncing = false
    startup_print("gear: postinit end")
end

dev:listen_command(device_commands.LndGear)
dev:listen_command(device_commands.LndGearBeep)
dev:listen_command(device_commands.LndGearOvr)
dev:listen_command(device_commands.LndGearEmer)

function SetCommand(command, value)
    if syncing then return end

    if command == device_commands.LndGear then
        -- Cockpit lever click (arg 821: 1 = DOWN, 0 = UP) -> send request to EFM (single source of truth)
        if value >= 0.5 then
            dispatch_action(nil, Keys.PlaneGearDown)
        else
            dispatch_action(nil, Keys.PlaneGearUp)
        end
    elseif command == device_commands.LndGearEmer and value >= 0.5 then
        -- Emergency Gear Down (always allowed by EFM)
        dispatch_action(nil, Keys.PlaneGearDown)
    elseif command == device_commands.LndGearBeep and value >= 0.5 then
        -- Silence active landing gear warning until condition resets
        gear_beep_suppressed = true
        if gear_warning_active then
            set_warning(WARNING_ID.LDG_GEAR, 0)
            gear_warning_active = false
        end
    end
end

function update()
    -- Sync 3D cockpit lever with actual EFM gear_target (reverts lever if WOW interlock blocks retraction)
    if EFM_READY:get() > 0.5 then
        local target = (EFM_GEAR_TARGET:get() >= 0.5) and 1 or 0
        local lever  = get_cockpit_draw_argument_value(821)
        if math.abs(lever - target) > 0.05 then
            syncing = true
            dev:performClickableAction(device_commands.LndGear, target, false)
            syncing = false
        end
    end

    if not get_elec_main_bar_ok() then
        GEAR_NOSE_LIGHT:set(0)
        GEAR_LEFT_LIGHT:set(0)
        GEAR_RIGHT_LIGHT:set(0)
        GEAR_HANDLE_LIGHT:set(0)
        if gear_warning_active then
            set_warning(WARNING_ID.LDG_GEAR, 0)
            gear_warning_active = false
        end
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

    -- Landing gear unsafe warning: airborne, gear not locked down, low throttle, low IAS, low radar alt
    local gear_down = (nose > 0.90 and left > 0.90 and right > 0.90)
    local wow = (sensor_data.getWOW_LeftMainLandingGear() > 0.01)
             or (sensor_data.getWOW_RightMainLandingGear() > 0.01)
             or (sensor_data.getWOW_NoseLandingGear() > 0.01)
    local throttle = sensor_data.getThrottleLeftPosition()
    local ias_kt   = sensor_data.getIndicatedAirSpeed() * 1.943844
    local ralt_m   = sensor_data.getRadarAltitude()

    if gear_down or throttle >= 0.30 or wow then
        gear_beep_suppressed = false
    end

    local warn_cond = (not wow) and (not gear_down) and (throttle < 0.25) and (ias_kt < 125.0) and (ralt_m < 500.0)
    local want_warn = warn_cond and (not gear_beep_suppressed)
    if want_warn and not gear_warning_active then
        set_warning(WARNING_ID.LDG_GEAR, 1)
        gear_warning_active = true
    elseif (not want_warn) and gear_warning_active then
        set_warning(WARNING_ID.LDG_GEAR, 0)
        gear_warning_active = false
    end

    -- Landing gear overspeed damage notification + Master Warning (until acknowledged or repaired)
    local gear_dmg = (EFM_GEAR_DAMAGED:get() >= 0.5)
    if gear_dmg and not gear_dmg_reported then
        gear_dmg_reported = true
        set_warning(WARNING_ID.GEAR_OVSPD, 1)
        print_message_to_user("LANDING GEAR OVERSPEED — GEAR DAMAGED!", 10)
    elseif (not gear_dmg) and gear_dmg_reported then
        gear_dmg_reported = false
        set_warning(WARNING_ID.GEAR_OVSPD, 0)
    end
end

startup_print("gear: load end")
need_to_be_closed = false
