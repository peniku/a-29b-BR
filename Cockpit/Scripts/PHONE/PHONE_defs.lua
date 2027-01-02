-- Phone on a cockpit mount, by Pipo. Shared by Systems/PHONE/phone.lua, Systems/CMFD/map.lua and PHONE/page.lua.
-- Screen units: 1 is half the distance between the sides of the touch area (0.036 m).
-- The body, the screen connectors and the touch zones PNT_PHONE_* are in Cockpit_A-29B.EDM.

-- If DCS stops loading the cockpit because of the phone, set PHONE_INSTALLED to false: it also hides the body.
PHONE_INSTALLED = true

PHONE = {
    TEST = false,           -- true for tests in DCS: starts switched on and shows a message for each button
    ROWS = 17,              -- lines of text
    COLUMNS = 6,            -- touch zones in each line
    TOUCH = 106,
    MOVE_TIME = 1.0,        -- s to come from the shelf or to go back
    MAP_LINES = 160,        -- shared by all the circles of the map
    MAP_WAYPOINTS = 24,
    MAP_AIRFIELDS = 10,
    CHARTS = true,
    MAP_ROUTE = 24,         -- legs of the route
    NOTES = 8,
    KEYS_ROW = 11,
    MAP_Y = -0.2, MAP_RADIUS = 0.88, MAP_EDGE = 1.75,
}

PHONE_APP = {HOME = 0, SA = 1, CHECKLIST = 2, AIRFIELDS = 3, WEAPONS = 4, NOTES = 5, WAYPOINT = 6,
    SERVER = 7,
    COORDS = 8,             -- opened from the waypoint app, without an icon
    SERVER_MAP = 9,
    SETTINGS = 10, PLANE = 11}
PHONE_KEYS = {}             -- six in each line
for key in ("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-/"):gmatch(".") do PHONE_KEYS[#PHONE_KEYS + 1] = key end
for _, key in ipairs({"SPACE", "DEL", "NEXT"}) do PHONE_KEYS[#PHONE_KEYS + 1] = key end
PHONE_WPT_BUTTONS = {
    {{"LEFT", 1, 1}, {"RIGHT", 2, 2}, {"UP", 3, 3}, {"DOWN", 4, 4}, {"OUT", 5, 5}, {"IN", 6, 6}},
    {{"WP -", 1, 1}, {"SAVE", 2, 4}, {"WP +", 5, 5}, {"ME", 6, 6}},
}
PHONE_WORDS = {"SPACE", "DEL", "NEXT", "SHOW", "TYPE", "ME"}
-- Coordinates of the waypoint: each line of keys uses two lines of text, from line 8. {text, first column, last column}
PHONE_COORD_ROW = 8
PHONE_COORD_KEYS = {
    {{"1", 1, 2}, {"2", 3, 4}, {"3", 5, 6}},
    {{"4", 1, 2}, {"5", 3, 4}, {"6", 5, 6}},
    {{"7", 1, 2}, {"8", 3, 4}, {"9", 5, 6}},
    {{"N/S E/W", 1, 2}, {"0", 3, 4}, {"DEL", 5, 6}},
    {{"NEXT", 1, 3}, {"SHOW", 4, 6}},
}
PHONE_STYLE = {NORMAL = 1, DIM = 2, HEADING = 3}
dofile(LockOn_Options.script_path .. "PHONE/fonts.lua")
PHONE_OS = {
    SKIN = {PHONE = 0, SERVER = 1},
    SLOTS = 8,
    SERVER_SLOTS = 7,
    SEGMENTS = 20,
    LEVELS = 10,
    TILES = 9,
    TILE_ROW = 6,
    TILE_ROWS = 4,
    TABS = 6,
    KIND = {ITEM = 1, PAIR = 2, HERO = 3, TEXT = 4, ACTION = 5, DONE = 6, BANNER = 7, SLIDER = 8},
    HEROES = 3,
    TONE = {NORMAL = 1, GREEN = 2, WARN = 3, BLUE = 4, RED = 5},
    TEXT_STYLE = {NORMAL = 1, HEADING = 2},
    GROUP = {ONE = 1, FIRST = 2, MIDDLE = 3, LAST = 4},
    ICONS = {map = 1, missions = 2, pilot = 3, server = 4, events = 5, clock = 6, briefing = 7, radio = 8, marks = 9, career = 10, home = 11},
    ICON_COUNT = 11,
    CAP = {HEADER = 0.118, HERO = 0.215, FIGURE = 0.115, BODY = 0.086, VALUE = 0.078, TEXT = 0.08, LABEL = 0.064, TILE = 0.07, TAB = 0.048, BANNER = 0.17},
    SMALL = {HEADER = 0.073, HERO = 0.155, FIGURE = 0.078, BANNER = 0.092, BODY = 0.066},
    PRESS = 200,
}
function PHONE_OS.slot_y(slot) return 1.58 - 0.4 * slot end
function PHONE_OS.width(text, font, cap)
    local widths, total = PHONE_FONTS[font].widths, 0
    for i = 1, #text do total = total + (widths[text:byte(i) - 31] or 0) end
    return total / 144 * cap / PHONE_FONTS[font].cap
end
local function read_server()
    if not load_mission_file then return nil end
    local ok, chunk = pcall(load_mission_file, "phone/server.lua")
    if not ok or type(chunk) ~= "function" then return nil end
    local env = {}
    setfenv(chunk, env)
    local source = pcall(chunk) and env.server
    if type(source) ~= "table" then return nil end
    local host, path = tostring(source.url):match("^https://([%l%d%.%-]+)(/[%w/%._%-]*)$")
    if not host or #host > 40 or #path > 100 or not host:match("%.%l[%l%d%-]*%l$") then return nil end
    local token = source.token or ""
    if type(token) ~= "string" or #token > 400 or token:find("[^%w%._%-]") then return nil end
    local chimera = host == "api.chimeradcs.com"
    local name = chimera and "Chimera" or source.name
    if type(name) ~= "string" or not name:find("%w") then return nil end
    return {name = name, icon = source.icon, host = host, path = path, token = token, chimera = chimera}
end
PHONE_SERVER = read_server()
PHONE_OS.CAPITALS = {TITLE = true, MONO = true}
if PHONE_SERVER and not PHONE_SERVER.chimera then
    for _, family in ipairs({"TITLE", "BODY", "MONO"}) do PHONE_FONTS[family] = PHONE_FONTS.UI end
    PHONE_OS.CAPITALS = {}
end
PHONE_PLANE = {
    STORE = {BOMB = 1, MISSILE = 2, POD = 3, TANK = 4, EMPTY = 5},
    ZONES = {"PROP", "ENGINE", "COCKPIT", "FUSELAGE", "WING_L_IN", "WING_L_MID", "WING_L_OUT", "AILERON_L", "FLAP_L", "WING_R_IN", "WING_R_MID", "WING_R_OUT", "AILERON_R", "FLAP_R",
        "STAB_L", "STAB_R", "ELEVATOR_L", "ELEVATOR_R", "TAIL", "FIN", "RUDDER"},
}
PHONE_POINT = {BLUE = 1, RED = 2, NEUTRAL = 3, LAST_ZONE = 3, TARGET = 4, PILOT = 5}
PHONE_POINT_SLOTS = {ZONE = 24, MARK = 10}
