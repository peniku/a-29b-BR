dofile(LockOn_Options.common_script_path.."devices_defs.lua")
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."Systems/crew_sync_api.lua")

local dev = GetSelf()

local update_time_step = 0.02  --50 time per second
make_default_activity(update_time_step)

local sensor_data = get_base_data()

local canopy_int_anim_arg = 26
local canopy_ext_anim_arg = 38
local canopy_lever_cpt_anim_arg = 129

--Creating local variables
local initial_canopy = get_aircraft_draw_argument_value(canopy_ext_anim_arg)
local CANOPY_COMMAND = 0   -- 0 closing, 1 opening, 2 jettisoned
if (initial_canopy > 0) then
    CANOPY_COMMAND = 1
end

dev:listen_command(Keys.Canopy)
dev:listen_command(Keys.ToggleStick)
dev:listen_command(device_commands.SIGN_1215)
for i = 1, 4 do
    dev:listen_command(device_commands["SIGN_UP_" .. i])
    dev:listen_command(device_commands["SIGN_DOWN_" .. i])
end

dev:listen_event("repair")

local stick_vis_state = 0   -- 0 = visible, 1 = hidden
local stick_vis_param = get_param_handle("HIDE_STICK")
local optionsData_hidestick =  get_option_value("difficulty.hideStick","local")

if optionsData_hidestick == true then
    stick_vis_state = 1
else
    stick_vis_state = 0
end

-- Frequency sign on the rear right glass: same arguments in the cockpit and in the exterior model
local SIGN_ARG = 499
local SIGN_DIGIT_ARG = 532          -- 533 to 536, value 0.0 to 0.9
local SIGN_CLICKS = {}               -- connectors in clickabledata.lua
for band = 1, 4 do
    for i = 1, 3 do SIGN_CLICKS[#SIGN_CLICKS + 1] = "PNT_SIGN_GLASS_" .. i .. "_" .. band end
    for i = 1, 4 do SIGN_CLICKS[#SIGN_CLICKS + 1] = "PNT_SIGN_DIGIT_" .. i .. "_" .. band end
end
local sign = 0                      -- 0 = down, 1 = up
local sign_digits = {1, 2, 1, 5}    -- 121.5
local sign_param = get_param_handle("SIGN_1215")
local sign_digit_param, sign_step = {}, {}
for i = 1, 4 do
    sign_digit_param[i] = get_param_handle("SIGN_DIGIT_" .. i)
    sign_step[device_commands["SIGN_UP_" .. i]] = {i, 1}
    sign_step[device_commands["SIGN_DOWN_" .. i]] = {i, -1}
end

local function sign_click(command)
    local step = sign_step[command]
    if not step or sign == 0 then   -- while the sign is down any click on the glass puts it up
        sign = 1 - sign
    else
        sign_digits[step[1]] = (sign_digits[step[1]] + step[2]) % 10
    end
end

local function sign_update()
    sign_param:set(sign)
    set_aircraft_draw_argument_value(SIGN_ARG, sign)
    for i = 1, 4 do
        sign_digit_param[i]:set(sign_digits[i] / 10)
        set_aircraft_draw_argument_value(SIGN_DIGIT_ARG + i, sign_digits[i] / 10)
    end
end

-- getCanopyPos
-- getCanopyState

function SetCommand(command,value)
	if (command == Keys.Canopy) then
        if CANOPY_COMMAND <= 1 then -- only toggle while not jettisoned
            CANOPY_COMMAND = 1-CANOPY_COMMAND --toggle
        end
    elseif command == Keys.ToggleStick then
        stick_vis_state = 1 - stick_vis_state
    elseif command == device_commands.SIGN_1215 or sign_step[command] then
        if value > 0 then sign_click(command) end     -- 0 = button released
	end
end

local prev_canopy_val = -1
local canopy_warning = 0

local sndhost
local canopy_snd
local canopy_move_snd

function post_initialize()
    sndhost = create_sound_host("COCKPIT_CANOPY","HEADPHONES",0,0,0)
    canopy_snd = sndhost:create_sound("Aircrafts/A-29B/Canopy")
    canopy_move_snd = sndhost:create_sound("Aircrafts/A-29B/CanopyMove")
end

-- Same canopy for the two players, see gear.lua. A jettisoned canopy (2) is not shared.
local crew_canopy = crew_share("CANOPY", function()
    if CANOPY_COMMAND <= 1 then return CANOPY_COMMAND end
end, function(value) if CANOPY_COMMAND <= 1 then CANOPY_COMMAND = value end end)

local crew_sign = crew_share("SIGN_1215", function() return sign end, function(value) sign = value end)
local crew_sign_freq = crew_share("SIGN_FREQ", function()
    return sign_digits[1] * 1000 + sign_digits[2] * 100 + sign_digits[3] * 10 + sign_digits[4]
end, function(value)
    for i = 4, 1, -1 do
        sign_digits[i] = value % 10
        value = math.floor(value / 10)
    end
end)

function update()
    crew_canopy.update(update_time_step)
    crew_sign.update(update_time_step)
    crew_sign_freq.update(update_time_step)
    local current_canopy_position = get_aircraft_draw_argument_value(canopy_ext_anim_arg)
    if current_canopy_position > 0.95 then
        CANOPY_COMMAND = 2 -- canopy was jettisoned
    end
	if (CANOPY_COMMAND == 0 and current_canopy_position > 0) then
		-- lower canopy in increments of 0.01 (50x per second)
        if current_canopy_position > 0.89 then 
            canopy_move_snd:play_once()
        end
        current_canopy_position = current_canopy_position - 0.01
	elseif (CANOPY_COMMAND == 1 and current_canopy_position <= 0.89) then
        -- raise canopy in increment of 0.01 (50x per second)
        if current_canopy_position == 0 then 
            canopy_snd:play_once() 
            canopy_move_snd:play_once()
        end
		current_canopy_position = current_canopy_position + 0.01
    elseif current_canopy_position < 0 then current_canopy_position = 0
        canopy_snd:play_once()
        canopy_move_snd:stop()
    elseif current_canopy_position >= 0.89 and current_canopy_position < 0.95 then current_canopy_position = 0.9
        canopy_move_snd:stop()
    end
    set_aircraft_draw_argument_value(canopy_ext_anim_arg, current_canopy_position)
    local cockpit_lever = get_cockpit_draw_argument_value(canopy_int_anim_arg)
    if prev_canopy_val ~= cockpit_lever then
        local canopy_lever_clickable_ref = get_clickable_element_reference("PNT_129")
        canopy_lever_clickable_ref:update() -- ensure the connector moves too
        for _, name in ipairs(SIGN_CLICKS) do
            local ref = get_clickable_element_reference(name)
            if ref then ref:update() end
        end
        prev_canopy_val = cockpit_lever
    end
    if current_canopy_position > 0 and canopy_warning == 0 then 
        set_warning(WARNING_ID.CANOPY,1) 
        canopy_warning = 1
    elseif current_canopy_position <= 0 and canopy_warning == 1 then 
        set_warning(WARNING_ID.CANOPY,0) 
        canopy_warning = 0
    end
    stick_vis_param:set(stick_vis_state)
    sign_update()
end

function CockpitEvent(event, val)
    if event == "repair" then
        CANOPY_COMMAND = 1 -- reset canopy from jettison state to open state
    end
end

need_to_be_closed = false -- close lua state after initialization