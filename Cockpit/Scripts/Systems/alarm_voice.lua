-- Voice and tone alarms, run by alarm.lua. One message at a time, the most important first.
-- The flight limits come from the flight model (EFM_* parameters). The limits of the UFCP LMT page
-- are used only after the pilot changes them: their defaults (220 kt, 0.45 Mach) are normal flight.

local EFM_STALL_WARN = get_param_handle("EFM_STALL_WARN")
local EFM_OVER_G = get_param_handle("EFM_OVER_G")
local EFM_OVERSPEED = get_param_handle("EFM_OVERSPEED")
local EFM_G_LOAD = get_param_handle("EFM_G_LOAD")
local UFCP_DAH_RALT = get_param_handle("UFCP_DAH_RALT")
local UFCP_DAH_BARO = get_param_handle("UFCP_DAH_BARO")
local AP_ON = get_param_handle("AP_ON")

local MPS_KT = 1.943844
local M_FT = 3.28084
local DAH_BARO_DEFAULT = 2000       -- UFCP/dah.lua

-- Limits of the LMT page and their start values (UFCP/lmt.lua)
local LMT = {
    max_g = {param = get_param_handle("UFCP_LMT_MAX_G"), default = 6},
    max_vel = {param = get_param_handle("UFCP_LMT_MAX_VEL"), default = 220},
    min_vel = {param = get_param_handle("UFCP_LMT_MIN_VEL"), default = 80},
    max_mach = {param = get_param_handle("UFCP_LMT_MAX_MACH"), default = 0.45},
    max_aoa = {param = get_param_handle("UFCP_LMT_MAX_AOA"), default = 15},
    max_aoa_flaps = {param = get_param_handle("UFCP_LMT_MAX_AOA_FLAPS"), default = 13},
}

local function lmt(name)
    local value = LMT[name].param:get()
    if value ~= 0 and math.abs(value - LMT[name].default) > 0.001 then return value end
    return nil
end

-- In order of importance. time: length of the sound; period: s between repeats while the condition lasts
local messages = {
    {id = VOICE_ID.PULL_UP,           sound = "VoicePullUp",      time = 1.3, period = 1.8},
    {id = VOICE_ID.STALL,             sound = "VoiceStall",       time = 1.3, period = 2.0},
    {id = VOICE_ID.OVER_G,            sound = "VoiceOverG",       time = 0.9, period = 2.0},
    {id = VOICE_ID.SPEED,             sound = "VoiceSpeed",       time = 1.2, period = 3.0},
    {id = VOICE_ID.LANDING_GEAR,      sound = "VoiceLandingGear", time = 1.0, period = 3.0},
    {id = VOICE_ID.MINIMUM,           sound = "VoiceMinimum",     time = 0.8},
    {id = VOICE_ID.DECISION_ALTITUDE, sound = "VoiceAltitude",    time = 0.8},
    {id = VOICE_ID.AUTOPILOT,         sound = "VoiceAutopilot",   time = 0.9},
    {id = VOICE_ID.BINGO,             sound = "VoiceBingo",       time = 1.0},
    {id = VOICE_ID.JOKER,             sound = "VoiceJoker",       time = 1.0},
    {id = "WARNING",                  sound = "ToneWarning",      time = 0.8},
    {id = "CAUTION",                  sound = "ToneCaution",      time = 0.4},
}
local by_id = {}
for order, m in ipairs(messages) do
    m.order = order
    m.wait = 0          -- s until it may repeat
    m.held = 0          -- s the condition has been true
    by_id[m.id] = m
end

local ALARM_MIN_VOLUME = 0.4    -- the VOLUME knob cannot silence the alarms
local START_QUIET = 5   -- s without alarms after the cockpit loads, while the systems settle
local time = 0
local playing, playing_left = nil, 0

function alarm_voice_init()
    local host = create_sound_host("COCKPIT_ALARMS", "HEADPHONES", 0, 0, 0)
    for _, m in ipairs(messages) do
        m.snd = host:create_sound("Aircrafts/A-29B/" .. m.sound)
    end
end

function alarm_voice_say(id)
    if by_id[id] and time > START_QUIET then by_id[id].once = true end
end

function alarm_voice_new_alert(is_warning, id)
    -- landing gear and bingo have their own voice
    if is_warning and id == WARNING_ID.LDG_GEAR then return end
    if not is_warning and id == CAUTION_ID.BINGO then return alarm_voice_say(VOICE_ID.BINGO) end
    if is_warning then alarm_voice_say("WARNING") else alarm_voice_say("CAUTION") end
end

-- on: condition now; delay: s it must last before the first message
local function condition(id, on, dt, delay)
    local m = by_id[id]
    m.held = on and m.held + dt or 0
    m.active = on and m.held >= (delay or 0)
    if not on then m.wait = 0 end
end

local armed = {}
-- One message when the height falls through the limit; ready again 100 ft above it
local function crossing(id, height, limit, enabled)
    if not enabled or height > limit + 100 then
        armed[id] = enabled
    elseif armed[id] and height <= limit then
        armed[id] = false
        alarm_voice_say(id)
    end
end

local ap_last = 0

local function update_conditions(dt, sensor_data, gear_warning)
    local ground = sensor_data.getWOW_LeftMainLandingGear() > 0 or sensor_data.getWOW_RightMainLandingGear() > 0
        or sensor_data.getWOW_NoseLandingGear() > 0
    local air = not ground
    local gear_down = get_aircraft_draw_argument_value(0) > 0.5
    local flaps = sensor_data.getFlapsPos() > 0.5
    local ias = sensor_data.getIndicatedAirSpeed() * MPS_KT
    local aoa = math.deg(sensor_data.getAngleOfAttack())
    local ralt = sensor_data.getRadarAltitude()
    local _, vy = sensor_data.getSelfVelocity()

    local max_aoa = lmt(flaps and "max_aoa_flaps" or "max_aoa")
    local min_vel = not gear_down and lmt("min_vel")
    condition(VOICE_ID.STALL, air and (EFM_STALL_WARN:get() > 0.5 or (max_aoa and ias > 40 and aoa > max_aoa)
        or (min_vel and ias < min_vel)), dt, 0.15)

    local max_g = lmt("max_g")
    condition(VOICE_ID.OVER_G, air and (EFM_OVER_G:get() > 0.5 or (max_g and EFM_G_LOAD:get() > max_g)), dt, 0.1)

    local max_vel, max_mach = lmt("max_vel"), lmt("max_mach")
    condition(VOICE_ID.SPEED, air and (EFM_OVERSPEED:get() > 0.5 or (max_vel and ias > max_vel)
        or (max_mach and sensor_data.getMachNumber() > max_mach)), dt, 0.5)

    condition(VOICE_ID.LANDING_GEAR, gear_warning, dt, 0.5)

    -- Ground closer than 4.5 s at the present descent, gear up
    condition(VOICE_ID.PULL_UP, air and not gear_down and vy < -10 and ralt < 1500 and ralt < -vy * 4.5, dt, 0.2)

    crossing(VOICE_ID.MINIMUM, ralt * M_FT, UFCP_DAH_RALT:get(), air and gear_down)
    local baro_limit = UFCP_DAH_BARO:get()
    crossing(VOICE_ID.DECISION_ALTITUDE, sensor_data.getBarometricAltitude() * M_FT, baro_limit,
        air and gear_down and baro_limit ~= 0 and baro_limit ~= DAH_BARO_DEFAULT)

    local ap = AP_ON:get()
    if ap_last == 1 and ap == 0 then alarm_voice_say(VOICE_ID.AUTOPILOT) end
    ap_last = ap
end

function alarm_voice_update(dt, sensor_data, gear_warning)
    time = time + dt
    update_conditions(dt, sensor_data, gear_warning)

    playing_left = playing_left - dt
    if playing_left <= 0 then playing = nil end

    local power = get_elec_emergency_ok()
    for _, m in ipairs(messages) do
        m.wait = m.wait - dt
        if not power or time < START_QUIET then
            m.once = false
        elseif (m.once or (m.active and m.wait <= 0)) and (not playing or m.order < playing.order) then
            if playing then playing.snd:stop() end
            m.snd:stop()
            m.snd:update(nil, ALARM_MIN_VOLUME + (1 - ALARM_MIN_VOLUME) * get_cockpit_draw_argument_value(770), nil)
            m.snd:play_once()
            m.once = false
            m.wait = m.period or 0
            playing, playing_left = m, m.time + 0.15
        end
    end
end
