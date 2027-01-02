-- Values shared between the players in one aircraft, by Pipo.
-- Any cockpit script can share a value: crew_share() creates it and its update() runs in the update of that script.
-- The DLL bin/A29B_sync.dll carries them (see SYNC/src). Without it SYNC_STATE is not 1 and nothing happens here.

-- Name and largest value. All of them are whole numbers from 0. Both players need the same list.
CREW_SYNC_VALUES = {
    {"LASER", 4095},
    {"JOIN", 999},                      -- number of joins: the pilot answers with what he changed before (UFCP/crew_com.lua)
    {"BEAT0", 2}, {"BEAT1", 2},         -- changes every second while the player of that seat is there
    {"FLIR_OWN", 1},                    -- seat that holds the FLIR. These and the next ones: CMFD/crew_flir.lua
    {"FLIR_X", 16777213}, {"FLIR_Y", 120000}, {"FLIR_Z", 16777213},
    {"FLIR_STATE", 1023},
    {"LASE0", 2}, {"LASE1", 2},         -- laser of the FLIR of each seat: 0 off, 1 on, 2 switched off by the player
    {"FYT", 99},                        -- selected waypoint (CMFD/crew_nav.lua)
    {"GEAR", 1}, {"FLAPS", 1}, {"BRAKE", 100}, {"CANOPY", 1},
    {"SWITCH_A", 262143}, {"SWITCH_B", 531440}, {"SWITCH_C", 83},   -- crew_switches.lua
    {"CTL_THROTTLE", 201}, {"CTL_PITCH", 401}, {"CTL_ROLL", 401}, {"CTL_YAW", 401},   -- of the player who flies: crew_controls.lua
    {"STORES_A", 8388606}, {"STORES_B", 32767},     -- weapons left on the pilot's PC: crew_weapons.lua
    {"WPN_MODE", 25}, {"WPN_AG", 5}, {"WPN_SET_A", 479999}, {"WPN_SET_B", 18431}, {"WPN_IS_M", 999}, {"WPN_IS_TIME", 9999},   -- crew_sms.lua
    {"AP", 127}, {"ADHSI", 1439},       -- autopilot.lua, CMFD/adhsi.lua
    {"CMFD1", 786431}, {"CMFD2", 786431},       -- page and state of the front displays, of the pilot's PC: cmfds.lua
    {"ELEC_STATE", 12927}, {"ELEC_VOLT", 400}, {"ELEC_AMP", 1000},      -- of the pilot's PC: crew_electric.lua
    {"ALARM", 255},                     -- alarms of the pilot's PC, see crew_pilot_alarm()
}
for seat = 0, 1 do                      -- one waypoint at a time from each seat: CMFD/crew_nav.lua
    for _, value in ipairs({{"HEAD", 7999999}, {"ACK", 7999999}, {"LAT", 5400000}, {"LON", 5400000}, {"ALT", 200000},
        {"TIME", 8000007}, {"OAPB", 3601}, {"OAPR", 8000000}, {"OAPE", 200000}}) do
        CREW_SYNC_VALUES[#CREW_SYNC_VALUES + 1] = {"WP"..seat.."_"..value[1], value[2]}
    end
end
for _, com in ipairs({"COM1", "COM2"}) do
    for _, value in ipairs({
        {"TUNE", 400099},       -- frequency in kHz, or 400000 + channel when the preset channel is in use
        {"CH", 99},             -- channel shown while the manual frequency is in use
        {"MAN", 400000},        -- manual frequency shown while the preset channel is in use, kHz
        {"NEXT", 400000},       -- kHz
        {"PWR", 2}, {"MOD", 1}, {"SQL", 1}, {"MODE", 2},
        {"PRSTA", 99999},       -- last preset changed by hand: channel * 1000 + kHz part
        {"PRSTB", 99999},       -- the same: channel * 1000 + MHz part
    }) do
        CREW_SYNC_VALUES[#CREW_SYNC_VALUES + 1] = {com.."_"..value[1], value[2]}
    end
end

CREW_SYNC_VALUES[#CREW_SYNC_VALUES + 1] = {"SIGN_1215", 1}      -- canopy.lua
CREW_SYNC_VALUES[#CREW_SYNC_VALUES + 1] = {"SIGN_FREQ", 9999}   -- the same, 1215 = 121.5

local CONFLICT_TIME = 1     -- s: both players changed the value in this time, the one of the pilot wins
local CONFIRM_TIME = 1      -- s after any change: the pilot's PC sends the value once more, so both always end equal
local APPLY_TIME = 1        -- s for a received value to appear in get()
local BLANK_TIME = 0.3      -- s with "no value" before the same value is sent again; longer than one update of the DLL
local JOIN_TIME = 5         -- s after joining: changes are the systems starting, not the player

local sync_state = get_param_handle("SYNC_STATE")

local function is_pilot() return get_player_crew_index() == 0 end

local function say(text)
    if log and log.info then log.info("A-29B crew: "..text) end
end

-- Returns a function(step) that tells if the other player is on board: the values BEAT0 and BEAT1 change every second
function crew_watch()
    local BEAT_LIMIT = 4        -- s
    local counts = {[0] = get_param_handle("SYNC_BEAT0_N"), get_param_handle("SYNC_BEAT1_N")}
    local time, seen, seen_at = 0, nil, -10
    return function(step)
        time = time + step
        if sync_state:get() ~= 1 then return false end
        local count = counts[is_pilot() and 1 or 0]:get()
        if seen and count ~= seen then seen_at = time end
        seen = count
        return time - seen_at < BEAT_LIMIT
    end
end

-- The rear PC has its own flight model, which does not get the pilot's inputs: with two players the alarms are the ones of
-- the pilot. CREW_ALARM is written by alarm.lua, 0 = use your own.
CREW_ALARM = {STALL = 1, OVER_G = 2, SPEED = 4, PULL_UP = 8, GEAR = 16, GEAR_DAMAGE = 32, FLAPS_JAM = 64,
    PROP_BROKEN = 128}         -- not an alarm: read by A29B_EFM.dll in the rear seat
local crew_alarm = get_param_handle("CREW_ALARM")
function crew_pilot_alarm(bit, own)
    local bits = crew_alarm:get() - 1
    if bits < 0 or not bit then return own end
    return math.floor(bits / bit) % 2 == 1
end

-- get() returns the whole number in use, or nil when the value has no meaning now. set(value) applies a received one.
-- options.event: get() starts to return something only when a player changes it, so the first value is sent by both seats
-- options.confirm: s, in place of CONFIRM_TIME
function crew_share(name, get, set, options)
    options = options or {}
    local confirm_time = options.confirm or CONFIRM_TIME
    local shared = get_param_handle("SYNC_"..name.."_TX")           -- value + 1, 0 = no value
    local received = get_param_handle("SYNC_"..name.."_RX")
    local received_count = get_param_handle("SYNC_"..name.."_N")
    shared:set(0)

    local time = 0
    local known             -- value that both players have, as far as this PC knows
    local seen = 0
    local got_value = false
    local changed_at = -10  -- last change made on this PC
    local waiting_until     -- a received value was applied and get() does not show it yet
    local replaced          -- value in use before that
    local confirm_at, blank_until   -- only on the pilot's PC

    local function send(value) shared:set(value + 1) end

    local function apply(value)
        replaced = get()
        if replaced ~= value then
            set(value)
            waiting_until = time + APPLY_TIME
        end
        known = value
    end

    local function check_received()
        local count = received_count:get()
        if count == seen then return end
        seen = count
        local value = math.floor(received:get() + 0.5) - 1
        if value < 0 then return end
        if is_pilot() then confirm_at = time + confirm_time end
        if is_pilot() and value ~= known and time - changed_at < CONFLICT_TIME then
            say(string.format("%s %d refused, the pilot has just set %s", name, value, tostring(known)))
            return
        end
        if value ~= known then say(string.format("%s %d received", name, value)) end
        got_value = true
        apply(value)
    end

    local item = {}
    function item.update(step)
        if sync_state:get() ~= 1 then return end
        time = time + step
        check_received()

        local value = get()
        if value == nil then
            known, waiting_until, confirm_at, blank_until = nil, nil, nil, nil
            return
        end
        if waiting_until and (value == known or value == replaced) then
            if value == known or time > waiting_until then known, waiting_until = value, nil end
        elseif known == nil then
            -- A player who joins must take the values in use and not send the start ones: only the pilot sends them
            known = value
            if is_pilot() or options.event and time >= JOIN_TIME then send(value) end
            if is_pilot() then confirm_at = time + confirm_time end
        elseif value ~= known then
            waiting_until = nil
            if not is_pilot() and time < JOIN_TIME then
                if got_value then apply(known) else known = value end
            else
                known, changed_at = value, time
                send(value)
                if is_pilot() then confirm_at, blank_until = time + confirm_time, nil end
                say(string.format("%s %d sent", name, value))
            end
        end

        -- "No value" for a moment and then the value: the DLL does not send one that did not change
        if blank_until then
            if time > blank_until then
                send(known)
                blank_until = nil
            end
        elseif confirm_at and not waiting_until and time > confirm_at then
            shared:set(0)
            confirm_at, blank_until = nil, time + BLANK_TIME
        end
    end
    return item
end

-- For what the flight model can refuse (gear on the ground): the rear PC asks again while it differs from the last value sent
function crew_keep_as_pilot(name, get, request)
    local RETRY = 2     -- s
    local shared = get_param_handle("SYNC_"..name.."_TX")
    local present = crew_watch()
    local apart = 0
    return function(step)
        local value = math.floor(shared:get() + 0.5) - 1
        if not present(step) or is_pilot() or value < 0 or value == get() then
            apart = 0
            return
        end
        apart = apart + step
        if apart > RETRY then
            apart = 0
            request(value)
        end
    end
end
