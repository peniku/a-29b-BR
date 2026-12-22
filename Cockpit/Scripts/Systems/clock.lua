-- Digital clock / chronometer (SEL and CTRL push buttons) by Pipo
--
-- C  (clock)        : HH:MM + seconds, mission local time
-- ET (elapsed time) : HH:MM + seconds, keeps counting while C is displayed
--
-- SEL  short press  : C <-> ET
-- SEL  held 3 s     : display test (88:88 88, E T C) until released
-- CTRL in ET        : start -> stop -> reset to zero
-- CTRL held 2 s in C, or SEL + CTRL together in C : time set mode
-- Set mode          : CTRL advances the flashing digit, SEL goes to the next one.
--                     After the last digit the clock restarts at the new HH:MM:00.
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")

startup_print("clock: load")

local dev = GetSelf()

local update_time_step = 0.05
make_default_activity(update_time_step)

local DAY           = 86400
local ET_MAX        = 100 * 3600 - 1 -- 99:59:59
local TEST_HOLD     = 3.0
local SET_HOLD      = 2.0
local BLANK         = -1

local MODE_C  = 0
local MODE_ET = 1
local ET_RESET, ET_RUN, ET_STOP = 0, 1, 2

local bright_param = get_param_handle("CLOCK_BRIGHT")
local colon_param  = get_param_handle("CLOCK_COLON")
local et_param     = get_param_handle("CLOCK_ANN_ET")
local c_param      = get_param_handle("CLOCK_ANN_C")
local tick_param   = get_param_handle("CLOCK_TICK")
local pnl_param    = get_param_handle("PNL_BACKLIGHT")
local digit_params = {}
for i = 1, 6 do digit_params[i] = get_param_handle("CLOCK_D"..i) end

local mode       = MODE_C
local offset     = 0        -- clock setting, seconds relative to mission time
local et_state   = ET_RESET
local et_start   = 0
local et_value   = 0

local set_digit  = 0        -- 0: not setting, 1..4: digit being set
local set_value  = {0, 0, 0, 0}
local set_dirty  = false

-- time of the press, nil when released or when the press was already used
local sel_since, ctrl_since = nil, nil
local sel_down, ctrl_down   = false, false
local testing    = false

local function now()
    return get_absolute_model_time()
end

local function powered()
    return get_elec_emergency_ok() or get_elec_emergency_reserve_ok()
end

local function clock_seconds()
    return math.floor(now() + offset) % DAY
end

local function elapsed_seconds()
    local value = et_value
    if et_state == ET_RUN then value = now() - et_start end
    return math.min(math.floor(value), ET_MAX)
end

local function split(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor(seconds / 60) % 60
    local s = seconds % 60
    return {math.floor(h / 10), h % 10, math.floor(m / 10), m % 10, math.floor(s / 10), s % 10}, s
end

local function start_setting()
    local digits = split(clock_seconds())
    for i = 1, 4 do set_value[i] = digits[i] end
    set_digit = 1
    set_dirty = false
    sel_since, ctrl_since = nil, nil -- these presses must not do anything else
end

local function next_set_digit()
    set_digit = set_digit + 1
    if set_digit > 4 then
        set_digit = 0
        if set_dirty then -- leaving without changes keeps the running time
            local wanted = (set_value[1] * 10 + set_value[2]) * 3600 + (set_value[3] * 10 + set_value[4]) * 60
            offset = (wanted - now()) % DAY
        end
    end
end

local function advance_set_digit()
    local limit = 9
    if set_digit == 1 then limit = 2
    elseif set_digit == 2 and set_value[1] == 2 then limit = 3
    elseif set_digit == 3 then limit = 5
    end
    set_value[set_digit] = (set_value[set_digit] + 1) % (limit + 1)
    if set_value[1] == 2 and set_value[2] > 3 then set_value[2] = 0 end
    set_dirty = true
end

local function chronometer_button()
    if et_state == ET_RESET then
        et_start = now()
        et_state = ET_RUN
    elseif et_state == ET_RUN then
        et_value = now() - et_start
        et_state = ET_STOP
    else
        et_value = 0
        et_state = ET_RESET
    end
end

local function sel_pressed()
    if set_digit > 0 then
        next_set_digit()
    elseif ctrl_down and mode == MODE_C then
        start_setting()
    else
        sel_since = now()
    end
end

local function sel_released()
    if sel_since and not testing then
        mode = mode == MODE_C and MODE_ET or MODE_C
        ctrl_since = nil
    end
    sel_since = nil
    testing = false
end

local function ctrl_pressed()
    if set_digit > 0 then
        advance_set_digit()
    elseif testing then
        return
    elseif mode == MODE_ET then
        chronometer_button()
    elseif sel_down then
        start_setting()
    else
        ctrl_since = now()
    end
end

function SetCommand(command, value)
    local pressed = value > 0.5
    if command == device_commands.ClockSel then
        if pressed == sel_down then return end
        sel_down = pressed
        if not pressed then
            if powered() then sel_released() else sel_since, testing = nil, false end
        elseif powered() then
            sel_pressed()
        end
    elseif command == device_commands.ClockCtrl then
        if pressed == ctrl_down then return end
        ctrl_down = pressed
        if not pressed then
            ctrl_since = nil
        elseif powered() then
            ctrl_pressed()
        end
    end
end

function post_initialize()
    startup_print("clock: postinit")
end

function update()
    -- The timekeeping has its own battery: only display and buttons need aircraft power
    if not powered() then
        bright_param:set(0)
        sel_since, ctrl_since, testing = nil, nil, false
        set_digit = 0
        return
    end
    bright_param:set(0.5 + 0.5 * math.max(0, math.min(1, pnl_param:get())))

    local t = now()
    if sel_since and t - sel_since >= TEST_HOLD then testing = true end
    if ctrl_since and t - ctrl_since >= SET_HOLD then start_setting() end

    local digits, seconds
    if set_digit > 0 then
        digits  = {set_value[1], set_value[2], set_value[3], set_value[4], 0, 0}
        seconds = 0
        if math.floor(t * 4) % 2 == 1 then digits[set_digit] = BLANK end
    elseif testing then
        digits, seconds = {8, 8, 8, 8, 8, 8}, 0
    else
        digits, seconds = split(mode == MODE_ET and elapsed_seconds() or clock_seconds())
    end

    for i = 1, 6 do digit_params[i]:set(digits[i]) end
    tick_param:set(seconds)
    colon_param:set(1)
    et_param:set((testing or mode == MODE_ET) and 1 or 0)
    c_param:set((testing or mode == MODE_C) and 1 or 0)
end

startup_print("clock: load end")
need_to_be_closed = false -- close lua state after initialization
