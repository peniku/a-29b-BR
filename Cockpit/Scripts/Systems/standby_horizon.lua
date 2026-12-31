-- OFF flag and PULL TO CAGE knob of the standby horizon. Loaded by externalanimations.lua, the device of the knob.
-- The gyro is on the standby bar, like the BFI. After power comes on, the flag stays in the window until the knob
-- has been pulled for ERECT_TIME. A power cut brings the flag back.

local ERECT_TIME = 3        -- s with the knob pulled; estimated, not from the manual
local FLAG_TIME  = 0.3      -- s for the flag to move
local AUTO_LIMIT = 10       -- s after the automatic start is asked for the power to come on

local power = get_param_handle("ELEC_EMERGENCY_RESERVE_OK")
local flag  = get_param_handle("STANDBY_HORIZON_OFF")       -- 1 = OFF in the window, 0 = stowed (mainpanel_init.lua)

local erected = LockOn_Options.init_conditions.birth_place ~= "GROUND_COLD"
local starting = erected    -- hot start: the electric system takes a moment to power the bar
local pulled = false
local held = 0
local auto_left = 0         -- the automatic start pulls the knob for the pilot
local flag_position = erected and 0 or 1
flag:set(flag_position)

function standby_horizon_command(command, value)
    if command == device_commands.ASICage then pulled = value > 0.5
    elseif command == Keys.AutoStart then auto_left = AUTO_LIMIT end
end

function update_standby_horizon(step)
    if power:get() == 1 then
        starting = false
        if not erected and (pulled or auto_left > 0) then
            held = held + step
            if held >= ERECT_TIME then erected = true end
        else
            held = 0
        end
    elseif not starting then
        erected, held = false, 0
    end
    auto_left = math.max(auto_left - step, 0)

    local target = erected and 0 or 1
    local move = step / FLAG_TIME
    flag_position = math.max(flag_position - move, math.min(flag_position + move, target))
    flag:set(flag_position)
end
