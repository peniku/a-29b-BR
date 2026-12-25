-- Tones of the radar warning receiver, run by alarm.lua, in their own channel so the voice alarms are still heard.
-- A radar locked on us: lock tone. A radar guiding a missile: launch tone, which replaces the lock tone.
-- The tone goes on, even if the threat ends, until the pilot presses the WARNING button.
-- After that it returns only with a worse threat, or with a new one after the last is gone.
local RWR_ON = get_param_handle("RWR_ON")
local MAX_THREATS = 16      -- MaxThreats of Systems/rwr.lua
local MIN_VOLUME = 0.4      -- the VOLUME knob cannot silence them
local GONE_TIME = 3         -- s without the threat before it counts as a new one

local contacts = {}
for i = 1, MAX_THREATS do
    contacts[i] = {
        signal = get_param_handle(string.format("RWR_CONTACT_%02d_SIGNAL", i)),
        power = get_param_handle(string.format("RWR_CONTACT_%02d_POWER", i)),
    }
end

-- By threat level. time: length of the sound; without it, the sound itself says when it ends.
-- DCS's own lock sound (LockNewUS) was not heard in the game, so this one is ours.
local tones = {
    [2] = {sound = "Aircrafts/A-29B/ToneRwrLock", time = 1.0},
    [3] = {sound = "Aircrafts/Cockpits/RWR/LaunchWarningUS"},
}
local sounding = 0          -- level of the tone being played
local silenced = 0          -- level the pilot has silenced
local gone, left = 0, 0

function alarm_rwr_init()
    local host = create_sound_host("COCKPIT_RWR", "HEADPHONES", 0, 0, 0)
    for _, tone in pairs(tones) do tone.snd = host:create_sound(tone.sound) end
end

local function threat_level()
    local level = 0
    for _, c in ipairs(contacts) do
        local signal, power = c.signal:get(), c.power:get()
        if type(signal) == "number" and type(power) == "number" and power > 0 then level = math.max(level, signal) end
    end
    return level >= 3 and 3 or level >= 2 and 2 or 0
end

local function set_tone(level)
    if level == sounding then return end
    if tones[sounding] then tones[sounding].snd:stop() end
    sounding, left = level, 0
end

function alarm_rwr_silence()
    silenced = math.max(silenced, sounding)
    set_tone(0)
end

function alarm_rwr_update(dt)
    if RWR_ON:get() ~= 1 then
        silenced = 0
        return set_tone(0)
    end

    local level = threat_level()
    gone = level < silenced and gone + dt or 0
    if gone > GONE_TIME then silenced = level end
    if level > silenced and level > sounding then set_tone(level) end

    local tone = tones[sounding]
    if not tone then return end
    left = left - dt
    if left <= 0 and (tone.time or not tone.snd:is_playing()) then
        tone.snd:stop()
        tone.snd:update(nil, MIN_VOLUME + (1 - MIN_VOLUME) * get_cockpit_draw_argument_value(770), nil)
        tone.snd:play_once()
        left = tone.time or 0.1
    end
end
