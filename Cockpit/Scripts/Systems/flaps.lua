dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")

local dev = GetSelf()

local update_time_step = 0.02
make_default_activity(update_time_step)

local flaps_ind = get_param_handle("D_FLAPS_IND")

local flap_cmd = 0      -- 0 = UP, 1 = DOWN
local syncing  = false

dev:listen_command(Keys.PlaneFlaps)
dev:listen_command(Keys.PlaneFlapsOn)
dev:listen_command(Keys.PlaneFlapsOff)
dev:listen_command(Keys.PlaneFlapsStop)
dev:listen_command(Keys.PlaneFlapsUpHotas)
dev:listen_command(Keys.PlaneFlapsDownHotas)
dev:listen_command(device_commands.flaps)

function SetCommand(command, value)
    if syncing then return end

    if command == device_commands.flaps then
        -- Cockpit lever click (PNT_912, arg 912: 0 = UP, 1 = DOWN) -> notify EFM
        local target = (value >= 0.5) and 1 or 0
        if target ~= flap_cmd then
            flap_cmd = target
            syncing = true
            if flap_cmd == 1 then
                dispatch_action(nil, Keys.PlaneFlapsOn)
            else
                dispatch_action(nil, Keys.PlaneFlapsOff)
            end
            syncing = false
        end
    elseif command == Keys.PlaneFlaps then
        -- HOTAS / Keyboard toggle ('F') -> animate 3D cockpit lever
        flap_cmd = (flap_cmd == 1) and 0 or 1
        syncing = true
        dev:performClickableAction(device_commands.flaps, flap_cmd, false)
        syncing = false
    elseif command == Keys.PlaneFlapsOn or command == Keys.PlaneFlapsDownHotas then
        flap_cmd = 1
        syncing = true
        dev:performClickableAction(device_commands.flaps, 1, false)
        syncing = false
    elseif command == Keys.PlaneFlapsOff or command == Keys.PlaneFlapsUpHotas then
        flap_cmd = 0
        syncing = true
        dev:performClickableAction(device_commands.flaps, 0, false)
        syncing = false
    end
end

function post_initialize()
    local birth = LockOn_Options.init_conditions.birth_place
    syncing = true
    if birth == "GROUND_HOT" or birth == "AIR_HOT" then
        flap_cmd = 0
        dev:performClickableAction(device_commands.flaps, 0, true)
        dispatch_action(nil, Keys.PlaneFlapsOff)
    elseif birth == "GROUND_COLD" then
        flap_cmd = 1
        dev:performClickableAction(device_commands.flaps, 1, true)
        dispatch_action(nil, Keys.PlaneFlapsOn)
    end
    syncing = false
end

function update()
    flaps_ind:set(get_aircraft_draw_argument_value(9))
end

need_to_be_closed = false -- close lua state after initialization
