-- Tones of the radar warning receiver, run by alarm.lua, with DCS's own RWR sounds.
-- A radar locked on us: lock tone. A radar guiding a missile: launch tone, which replaces the lock tone.
-- They have their own channel, so the voice alarms are still heard.
local RWR_ON = get_param_handle("RWR_ON")
local MAX_THREATS = 16      -- MaxThreats of Systems/rwr.lua
local MIN_VOLUME = 0.4      -- the VOLUME knob cannot silence them

local contacts = {}
for i = 1, MAX_THREATS do
    contacts[i] = {
        signal = get_param_handle(string.format("RWR_CONTACT_%02d_SIGNAL", i)),
        power = get_param_handle(string.format("RWR_CONTACT_%02d_POWER", i)),
    }
end

-- gap: s of silence between repeats
local tones = {
    [2] = {sound = "Aircrafts/Cockpits/RWR/LockNewUS", gap = 1.0},
    [3] = {sound = "Aircrafts/Cockpits/RWR/LaunchWarningUS", gap = 0.3},
}
local current, silence = 0, 0

function alarm_rwr_init()
    local host = create_sound_host("COCKPIT_RWR", "HEADPHONES", 0, 0, 0)
    for _, tone in pairs(tones) do tone.snd = host:create_sound(tone.sound) end
end

local function threat_level()
    local level = 0
    if RWR_ON:get() ~= 1 then return level end
    for _, c in ipairs(contacts) do
        local signal, power = c.signal:get(), c.power:get()
        if type(signal) == "number" and type(power) == "number" and power > 0 then level = math.max(level, signal) end
    end
    return level >= 3 and 3 or level >= 2 and 2 or 0
end

function alarm_rwr_update(dt)
    local level = threat_level()
    if level ~= current then
        if tones[current] then tones[current].snd:stop() end
        current, silence = level, math.huge     -- the new tone starts at once
    end
    local tone = tones[level]
    if not tone then return end
    if tone.snd:is_playing() then
        silence = 0
    else
        silence = silence + dt
        if silence >= tone.gap then
            tone.snd:update(nil, MIN_VOLUME + (1 - MIN_VOLUME) * get_cockpit_draw_argument_value(770), nil)
            tone.snd:play_once()
            silence = 0
        end
    end
end
