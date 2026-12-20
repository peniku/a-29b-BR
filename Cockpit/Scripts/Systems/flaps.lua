dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")

local dev = GetSelf()

local update_time_step = 0.02
make_default_activity(update_time_step)

local flaps_ind        = get_param_handle("D_FLAPS_IND")
local EFM_READY        = get_param_handle("EFM_READY")
local EFM_FLAPS_TARGET = get_param_handle("EFM_FLAPS_TARGET")
local EFM_FLAPS_JAMMED = get_param_handle("EFM_FLAPS_JAMMED")

local syncing            = false
local flaps_dmg_reported = false

dev:listen_command(device_commands.flaps)

function SetCommand(command, value)
    if syncing then return end

    if command == device_commands.flaps then
        -- Cockpit lever click (PNT_912, arg 912: 0 = UP, 1 = DOWN) -> send request to EFM (single source of truth)
        if value >= 0.5 then
            dispatch_action(nil, Keys.PlaneFlapsOn)
        else
            dispatch_action(nil, Keys.PlaneFlapsOff)
        end
    end
end

function post_initialize()
    local birth = LockOn_Options.init_conditions.birth_place
    syncing = true
    if birth == "GROUND_COLD" then
        dev:performClickableAction(device_commands.flaps, 1, true)
        dispatch_action(nil, Keys.PlaneFlapsOn)
    else
        dev:performClickableAction(device_commands.flaps, 0, true)
        dispatch_action(nil, Keys.PlaneFlapsOff)
    end
    syncing = false
end

function update()
    if EFM_READY:get() > 0.5 then
        local target = (EFM_FLAPS_TARGET:get() >= 0.5) and 1 or 0
        local lever  = get_cockpit_draw_argument_value(912)
        if math.abs(lever - target) > 0.05 then
            syncing = true
            dev:performClickableAction(device_commands.flaps, target, false)
            syncing = false
        end
    end
    flaps_ind:set(get_aircraft_draw_argument_value(9))

    -- Flaps overspeed jam notification + Master Warning (until acknowledged or repaired)
    local flaps_dmg = (EFM_FLAPS_JAMMED:get() >= 0.5)
    if flaps_dmg and not flaps_dmg_reported then
        flaps_dmg_reported = true
        set_warning(WARNING_ID.FLAPS_OVSPD, 1)
        print_message_to_user("FLAPS OVERSPEED — FLAPS JAMMED!", 10)
    elseif (not flaps_dmg) and flaps_dmg_reported then
        flaps_dmg_reported = false
        set_warning(WARNING_ID.FLAPS_OVSPD, 0)
    end
end

need_to_be_closed = false -- close lua state after initialization
