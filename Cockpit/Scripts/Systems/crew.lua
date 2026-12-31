-- Crew seats, by Pipo: tells the displays which seat this player is in and logs the crew events.
-- The DCS log lines "A-29B crew" of both players show which systems follow each other in multiplayer.
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."REAR/REAR_defs.lua")
dofile(LockOn_Options.script_path.."REAR/REAR_switches.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."Systems/crew_switches.lua")

local dev = GetSelf()
local STEP = 0.1
make_default_activity(STEP)

local LOG_PERIOD = 10       -- s between two state lines, only with two players on board

local rear_displays = get_param_handle("REAR_DISPLAYS")
local crew_seat = get_param_handle("CREW_SEAT")      -- read by cmfds.lua
local seat, log_time, together

local function say(text)
    if log and log.info then log.info("A-29B crew: "..text) end
end

-- Arguments of the cockpit model, and values shown on the displays
local ARGUMENTS = {{"battery", 961}, {"generator", 962}, {"gear", 821}, {"flaps", 912}, {"throttle", 911}, {"mass", 781}, {"late_arm", 782}}
local VALUES = {"CMFD1Format", "CMFD2Format", "CMFD3Format", "CMFD4Format", "CMFD_IND1", "CMFD_IND2", "CMFDDoi", "CMFD1_BRIGHT", "FLIR_STATUS", "WPN_AG_QTY", "WPN_POS_1_TEXT", "WPN_POS_2_TEXT", "WPN_POS_4_TEXT", "WPN_POS_5_TEXT", "UFCP_BRIGHT", "DC"}
local handles = {}
for i, name in ipairs(VALUES) do handles[i] = get_param_handle(name) end

local function state_line()
    local parts = {string.format("t=%.0f seat=%d", get_absolute_model_time(), seat)}
    for _, a in ipairs(ARGUMENTS) do
        parts[#parts + 1] = string.format("%s=%.2f", a[1], get_cockpit_draw_argument_value(a[2]) or -9)
    end
    for i, name in ipairs(VALUES) do
        parts[#parts + 1] = name.."="..tostring(handles[i]:get())
    end
    return table.concat(parts, " ")
end

local function check_seat()
    local now = get_player_crew_index()
    if now == seat then return end
    seat = now
    rear_displays:set((REAR_DISPLAYS_MODE == "always" or seat == CREW_REAR) and 1 or 0)
    crew_seat:set(seat)
    local apart = {}
    for _, switch in ipairs(REAR_SWITCHES) do
        local front, rear = get_cockpit_draw_argument_value(switch[1]), get_cockpit_draw_argument_value(switch[1] + REAR_ARG)
        if front and rear and math.abs(front - rear) > 0.01 then apart[#apart + 1] = string.format("%d=%.2f/%.2f", switch[1], front, rear) end
    end
    say("now in seat "..tostring(seat).." - switches front/rear apart: "..(#apart > 0 and table.concat(apart, " ") or "none"))
end

function post_initialize()
    log_time, together = 0, false
    check_seat()
end

for _, event in ipairs({"NetCrewMemberAttach", "NetCrewMemberDetach", "NetCrewMemberTakeControl", "NetCrewMemberChangeSeat"}) do
    dev:listen_event(event)
end

local crew_control = get_param_handle("CREW_CONTROL")    -- seat that has the control of the aircraft. Read by crew_controls.lua
crew_control:set(0)

function CockpitEvent(event, value)
    local seat_of_event = type(value) == "table" and value[1]
    say("event "..tostring(event).." seat "..tostring(seat_of_event))
    if event == "NetCrewMemberTakeControl" and seat_of_event then crew_control:set(seat_of_event)
    elseif event == "NetCrewMemberDetach" and seat_of_event == crew_control:get() then crew_control:set(get_player_crew_index()) end
    if event == "NetCrewMemberAttach" then together = true
    elseif event == "NetCrewMemberDetach" then together = false end
end

-- Pilot bodies in the cockpit, 1 shown and 0 hidden. Read by mainpanel_init.lua.
-- The standard DCS command is not used: in this two-seat aircraft it needed one more press to hide the bodies
local pilot_body = get_param_handle("PILOT_BODY")
local body_shown = 1      -- written again in update(): a value set only while loading did not show the bodies on entry
dev:listen_command(Keys.ShowPilotBody)

function SetCommand(command, value)
    if command == Keys.ShowPilotBody and value > 0 then
        body_shown = 1 - body_shown
        pilot_body:set(body_shown)
    end
end

function update()
    check_seat()
    pilot_body:set(body_shown)
    update_crew_switches(STEP)
    if together then
        log_time = log_time + STEP
        if log_time >= LOG_PERIOD then
            log_time = 0
            say(state_line())
        end
    end
end

need_to_be_closed = false
