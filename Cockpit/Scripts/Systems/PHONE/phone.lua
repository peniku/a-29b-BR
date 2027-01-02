-- Phone on a cockpit mount, by Pipo. It has its own battery and works without electrical power.
-- It lies on the shelf at the left of the CMFD and comes out with a click. Nothing is computed while it is there. The map of the SA page is drawn by Systems/CMFD/map.lua.
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."PHONE/PHONE_defs.lua")
dofile(LockOn_Options.script_path.."PHONE/charts.lua")
dofile(LockOn_Options.script_path.."Systems/PHONE/language.lua")
dofile(LockOn_Options.script_path.."Systems/PHONE/os.lua")
dofile(LockOn_Options.script_path.."Systems/PHONE/keys.lua")
dofile(LockOn_Options.script_path.."Systems/PHONE/plane.lua")
if PHONE_SERVER then
    dofile(LockOn_Options.script_path.."Systems/PHONE/server_app.lua")
    dofile(LockOn_Options.script_path.."Systems/PHONE/server_link.lua")
end

local Terrain = require('terrain')
local tr = phone_tr

local dev = GetSelf()
local MOVE_STEP = 0.02           -- s between updates, for a smooth movement
local UPDATE_TIME = 0.1          -- s between updates of the screen
make_default_activity(MOVE_STEP)
local sensor_data = get_base_data()

local NM = 0.000539957
local M_FT = 3.28084
local MPS_KT = 1.943844
local RANGES = {1, 2, 5, 10, 20, 40, 80, 160}       -- NM; 1 and 2 only to place a waypoint
local SA_FIRST_RANGE = 3
local LAST_RANGE = #RANGES
do
    local chart = PHONE.CHARTS and PHONE_CHARTS[get_terrain_related_data("name") or ""]
    while chart and LAST_RANGE > SA_FIRST_RANGE and not phone_chart_scale(chart, RANGES[LAST_RANGE]) do LAST_RANGE = LAST_RANGE - 1 end
end
local LAST_WAYPOINT = 79                            -- 80 to 89 are the MARK points, 90 to 99 the airfields
local AIRFIELDS_LISTED = 30
local VHF_MIN, VHF_MAX, UHF_MIN, UHF_MAX = 118e6, 156e6, 225e6, 400e6

-- Parameters: only changes are sent. DCS turns text that looks like a number into a number, and drawing it
-- as text crashes the game, so every text starts with a letter, a space or a symbol.
local sent = {}
local handles = {}
local function put(name, value)
    if sent[name] == value then return end
    sent[name] = value
    handles[name] = handles[name] or get_param_handle(name)
    handles[name]:set(value)
end
local function put_text(name, text)
    text = tostring(text or "")
    if text == "" then text = " " elseif not text:find("%a") then text = text .. "~" end
    put(name, text)
end

local on = PHONE.TEST       -- taken out by the pilot
local out = 0               -- 0 on the shelf, 1 in front of the pilot; the screen lights up only at 1
local elapsed = 0
local stowed = false         -- phone and mount taken out of the cockpit
local app = PHONE_APP.HOME
local range_index = 5
local notes, note_line = {}, 1
for i = 1, PHONE.NOTES do notes[i] = "" end
local wpt = {}              -- x, y: centre of the map (nil: our position); number: chosen by the pilot; saved, steer: last one
local GROUPS = {[PHONE_APP.CHECKLIST] = phone_checklists, [PHONE_APP.WEAPONS] = phone_guides}
local TITLES = {[PHONE_APP.SA] = "Situation", [PHONE_APP.CHECKLIST] = "Checklists",
    [PHONE_APP.AIRFIELDS] = "Airfields", [PHONE_APP.WEAPONS] = "Weapons",
    [PHONE_APP.NOTES] = "Notepad", [PHONE_APP.WAYPOINT] = "Map waypoint",
    [PHONE_APP.COORDS] = "Coordinates", [PHONE_APP.SETTINGS] = "Settings", [PHONE_APP.SERVER] = "Server", [PHONE_APP.PLANE] = "Plane"}
local HOME_APPS = {{PHONE_APP.SA, "SA"}, {PHONE_APP.CHECKLIST, "Checklist"}, {PHONE_APP.AIRFIELDS, "Airfields"}, {PHONE_APP.WEAPONS, "Weapons"},
    {PHONE_APP.NOTES, "Notepad"}, {PHONE_APP.WAYPOINT, "Waypoint"}, {PHONE_APP.PLANE, "Plane"}, {PHONE_APP.SETTINGS, "Settings"}}
local KIND, TONE, STYLE, CAP, SKIN = PHONE_OS.KIND, PHONE_OS.TONE, PHONE_OS.TEXT_STYLE, PHONE_OS.CAP, PHONE_OS.SKIN
local open = {}
local views = {}
local done = {}             -- checklist items already ticked: done[group][item]
local airfields, radios = {}, nil
local os
local show_ground
local plane
local server
local link

local function clamp(value, low, high) return math.max(low, math.min(high, value)) end

local function show_lines(lines, selected)
    for i = 1, PHONE.ROWS do
        local line = lines[i - 1]
        put_text("PHONE_ROW" .. i .. "_TEXT", line and line[1])
        put_text("PHONE_ROW" .. i .. "_VALUE", line and line[2])
        put("PHONE_ROW" .. i .. "_STYLE", line and (line[3] or PHONE_STYLE.NORMAL) or 0)
    end
    put("PHONE_ROW_SEL", selected and selected + 1 or 0)
end

local function view_of(id, cells)
    views[id] = views[id] or {}
    local view = views[id][open[id] or 0] or {}
    views[id][open[id] or 0] = view
    view.cells = cells
    return view
end
local function open_page(id, number)
    open[id] = number
    views[id] = views[id] or {}
    views[id][number] = nil
    os.new_page()
end
local function heading(text) return {kind = KIND.TEXT, {" ", STYLE.NORMAL}, {text, STYLE.HEADING}} end

------------------------------------------------------------------ airfields
local function position()
    local x, _, z = sensor_data.getSelfCoordinates()
    return x, z
end

local function bearing_distance(field)
    local x, y = position()
    local dx, dy = field.x - x, field.y - y
    return math.deg(math.atan2(dy, dx)) % 360, math.sqrt(dx * dx + dy * dy)
end

local function load_airfields()
    for id, info in pairs(get_terrain_related_data("Airdromes") or {}) do
        local point = info.reference_point
        if point and point.x and point.y and info.abandoned ~= true then
            local name = type(info.names) == "table" and info.names.en or info.display_name or info.code or info.id
            airfields[#airfields + 1] = {id = id, info = info, x = point.x, y = point.y,
                name = tostring(name or "Airfield"), code = tostring(info.code or "")}
        end
    end
end

local function sort_airfields()
    for _, field in ipairs(airfields) do _, field.distance = bearing_distance(field) end
    table.sort(airfields, function(a, b) return a.distance < b.distance end)
end

-- Runways and tower frequencies, read once, when the airfield is opened
local function airfield_details(field)
    if field.details then return field.details end
    local details = {}
    pcall(function()
        for _, runway in pairs(Terrain.getRunwayList(field.info.roadnet)) do
            local length = runway.edge1x and runway.edge2x
                and math.sqrt((runway.edge1x - runway.edge2x) ^ 2 + (runway.edge1y - runway.edge2y) ^ 2)
            details[#details + 1] = {"Runway %s", tostring(runway.edge1name) .. "/" .. tostring(runway.edge2name),
                length and string.format("%.0f m", length)}
        end
    end)
    pcall(function()
        radios = radios or Terrain.getRadio() or {}
        local own = {["airfield" .. tostring(field.id) .. "_0"] = true}
        for _, id in pairs(field.info.radio or {}) do own[id] = true end
        for _, radio in pairs(radios) do
            if own[radio.radioId] then
                for _, frequency in pairs(radio.frequency or {}) do
                    local hz = frequency[2]
                    local band = hz >= VHF_MIN and hz <= VHF_MAX and "Tower VHF" or hz >= UHF_MIN and hz <= UHF_MAX and "Tower UHF"
                    if band then details[#details + 1] = {band, nil, string.format("%.3f MHz", hz / 1e6)} end
                end
            end
        end
    end)
    pcall(function() field.elevation = Terrain.GetHeight(field.x, field.y) * M_FT end)
    field.details = details
    return details
end

local function speed()
    local vx, _, vz = sensor_data.getSelfVelocity()
    return math.sqrt(vx * vx + vz * vz)
end
function phone_distance(metres)
    local miles = metres * NM
    return string.format(miles < 99.95 and "%.1f NM" or "%.0f NM", miles)
end
local function heading_now() return get_param_handle("AVIONICS_HDG"):get() end

local function airfield_hero(field, title)
    local bearing, distance = bearing_distance(field)
    return {kind = KIND.HERO, title = title, value = phone_distance(distance), arrow = bearing - heading_now(),
        detail = string.format("%03.0f`", bearing) .. (speed() > 20 and string.format("  |  %.0f min", distance / speed() / 60) or "")}
end

local function airfield_cells()
    if #airfields == 0 then return {{kind = KIND.ITEM, title = tr("No airfield data")}} end
    local cells, field = {}, airfields[open[app]]
    if field then
        cells = {airfield_hero(field, field.code ~= "" and field.code or tr("Airfield")), false}
        for _, line in ipairs(airfield_details(field)) do
            cells[#cells + 1] = {kind = KIND.ITEM, title = line[2] and string.format(tr(line[1]), line[2]) or tr(line[1]), value = line[3]}
        end
        cells[#cells + 1] = {kind = KIND.ITEM, title = tr("Elevation"), value = field.elevation and string.format("%.0f ft", field.elevation) or "-"}
        return cells
    end
    for i = 1, math.min(#airfields, AIRFIELDS_LISTED) do
        local bearing, distance = bearing_distance(airfields[i])
        cells[i] = {kind = KIND.ITEM, title = airfields[i].name, value = string.format("%03.0f`  %.0f NM", bearing, distance * NM), act = function() open_page(PHONE_APP.AIRFIELDS, i) end}
    end
    return cells
end

------------------------------------------------------------------ checklist and weapons
local function count_done(group)
    local count = 0
    for _ in pairs(done[group] or {}) do count = count + 1 end
    return count
end
local function count_steps(list)
    local count = 0
    for _, line in ipairs(list) do if line[2] and not line.note then count = count + 1 end end
    return count
end
local function group_cells()
    local id, list, cells = app, GROUPS[app](), {}
    local ticks = id == PHONE_APP.CHECKLIST
    if not open[id] then
        for i, group in ipairs(list) do
            local count, steps = count_done(i), count_steps(group[2])
            cells[i] = {kind = KIND.ITEM, title = group[1], value = ticks and count .. "/" .. steps, tone = ticks and count == steps and TONE.GREEN or nil,
                act = function() open_page(id, i) end}
        end
        return cells
    end
    local group = open[id]
    local marks = done[group] or {}
    done[group] = ticks and marks or done[group]
    local number = 0
    for i, item in ipairs(list[group][2]) do
        if not item[2] then
            cells[i] = heading(item[1])
        elseif item.note then
            cells[i] = {kind = KIND.ITEM, title = item[1], value = item[2], tone = TONE.WARN, under = true}
        elseif ticks then
            number = number + 1
            cells[i] = {kind = KIND.ITEM, title = number .. ". " .. item[1], value = item[2], key = phone_key(item[3]), check = marks[i] and 2 or 1, tone = marks[i] and TONE.GREEN or nil,
                act = function() marks[i] = not marks[i] and true or nil end}
        else
            cells[i] = {kind = KIND.ITEM, title = item[1], value = item[2]}
        end
    end
    return cells
end

local set_language
local function set_brightness(level, save)
    phone_set_brightness(level, save)
    put("PHONE_DIM", 1 - 2 ^ (-4 * (1 - (phone_brightness() - 1) / (PHONE_OS.LEVELS - 1))))
end
local function settings_cells()
    local level = phone_brightness()
    local cells = {heading(tr("Brightness")), {kind = KIND.SLIDER, progress = level / PHONE_OS.LEVELS,
        step = function(step) set_brightness(level + step, true) end,
        act = function() set_brightness(level % PHONE_OS.LEVELS + 1, true) end},
        heading(tr("Language"))}
    for _, language in ipairs(PHONE_LANGUAGES) do
        cells[#cells + 1] = {kind = KIND.ITEM, title = phone_text(language[2]), check = phone_language() == language[1] and 2 or 1, act = function() set_language(language[1], true) end}
    end
    return cells
end

local LISTS = {[PHONE_APP.CHECKLIST] = group_cells, [PHONE_APP.WEAPONS] = group_cells, [PHONE_APP.AIRFIELDS] = airfield_cells, [PHONE_APP.SETTINGS] = settings_cells,
    [PHONE_APP.PLANE] = function() return plane.cells(open[app], function(page) open_page(PHONE_APP.PLANE, page) end) end}

local function runway_course(field)
    if field.course then return field.course end
    field.course = 0
    pcall(function()
        local longest = 0
        for _, runway in pairs(Terrain.getRunwayList(field.info.roadnet)) do
            local dx, dy = runway.edge2x - runway.edge1x, runway.edge2y - runway.edge1y
            if dx * dx + dy * dy > longest then longest, field.course = dx * dx + dy * dy, math.deg(math.atan2(dy, dx)) end
        end
    end)
    return field.course
end

function show_ground(x, y)
    local range = RANGES[range_index]
    local scale = NM / range * PHONE.MAP_RADIUS
    put("PHONE_CHART_X", x)
    put("PHONE_CHART_Z", y)
    put("PHONE_CHART_RIGHT", -y * scale)
    put("PHONE_CHART_UP", -x * scale)
    put_text("PHONE_SA_RANGE", range .. " NM")
    put_text("PHONE_SA_HALF", range / 2 .. " NM")
    if app == PHONE_APP.SERVER then return end
    local near, limit = {}, (PHONE.MAP_EDGE - 0.05) / scale
    for _, field in ipairs(airfields) do
        local dx, dy = field.x - x, field.y - y
        local distance = math.sqrt(dx * dx + dy * dy)
        if distance < limit then near[#near + 1] = {field = field, distance = distance, bearing = math.deg(math.atan2(dy, dx)) % 360} end
    end
    table.sort(near, function(a, b) return a.distance < b.distance end)
    for i = 1, PHONE.MAP_AIRFIELDS do
        local item, prefix = near[i], "PHONE_MAP_AF" .. i
        put(prefix .. "_ON", item and 1 or 0)
        if item then
            put_text(prefix .. "_NAME", phone_cut(item.field.name, "UI", 0.056, 0.7))
            put(prefix .. "_DIST", item.distance * scale)
            put(prefix .. "_BRG", item.bearing)
            put(prefix .. "_RUNWAY", runway_course(item.field))
        end
    end
end

------------------------------------------------------------------ SA
local function show_sa()
    put("PHONE_RANGE", RANGES[range_index])
    show_ground(position())
    put_text("PHONE_SA_HDG", string.format("%03.0f`", math.floor(heading_now() + 0.5) % 360))
    put_text("PHONE_SA_GS", string.format("%.0f kt", speed() * MPS_KT))
    put_text("PHONE_SA_ALT", string.format("%.0f ft", sensor_data.getBarometricAltitude() * M_FT))
end

------------------------------------------------------------------ notepad
-- Every line starts with "- ": text that looks like a number would crash the drawing
local function show_notes()
    local lines = {}
    for i, text in ipairs(notes) do lines[i] = {"- " .. text .. (i == note_line and "_" or "")} end
    show_lines(lines, note_line)
end

local function press_key(key)
    local text = notes[note_line]
    if key == "NEXT" then
        note_line = note_line % PHONE.NOTES + 1
    elseif key == "DEL" then
        if text == "" then note_line = math.max(1, note_line - 1) else notes[note_line] = text:sub(1, -2) end
    else
        text = text .. (key == "SPACE" and " " or key)
        if PHONE_OS.width("- " .. text .. "_", "UI", CAP.BODY) <= 1.8 then notes[note_line] = text end
    end
end

------------------------------------------------------------------ waypoint from the map
-- The cross is always in the centre: a touch on the map brings that point to the centre
local NAV = {}
for _, name in ipairs({"INDEX", "LAT", "LON", "ELV", "TIME"}) do NAV[name] = get_param_handle("CMFD_NAV_SET_" .. name) end
local NAV_FYT_SET = get_param_handle("CMFD_NAV_FYT_SET")
local UFCP_WPT_NUM_LAST = get_param_handle("UFCP_WPT_NUM_LAST")
local WPT_FREE = get_param_handle("PHONE_WPT_FREE")         -- first free waypoint, from Systems/CMFD/map.lua
local WPT_USED = get_param_handle("PHONE_WPT_USED")         -- 1: PHONE_WPT_NUMBER exists

local function map_center()
    if wpt.x then return wpt.x, wpt.y end
    return position()
end

-- right, up: screen units of the page
local function pan(right, up)
    local x, y = map_center()
    local heading, scale = math.rad(heading_now()), RANGES[range_index] / NM / PHONE.MAP_RADIUS
    wpt.x = x + (up * math.cos(heading) - right * math.sin(heading)) * scale
    wpt.y = y + (up * math.sin(heading) + right * math.cos(heading)) * scale
    if wpt.saved then wpt.saved, wpt.steer, wpt.number = nil, nil, nil end
end

local function wpt_number()
    return wpt.saved or wpt.number or clamp(WPT_FREE:get(), 1, LAST_WAYPOINT)
end

local function change_number(step)
    wpt.number = (wpt_number() - 1 + step) % LAST_WAYPOINT + 1
    wpt.saved, wpt.steer = nil, nil
end

local function degrees(value, positive, negative, digits)
    local minutes = math.floor(math.abs(value) * 60000 + 0.5)
    return string.format("%s %0" .. digits .. "d %06.3f", value < 0 and negative or positive,
        math.floor(minutes / 60000), minutes % 60000 / 1000)
end

local function store_waypoint(number, x, y)
    if NAV.INDEX:get() >= 0 then return false end       -- same entry as the WPT page of the UFCP
    local lat, lon = Terrain.convertMetersToLatLon(x, y)
    NAV.LAT:set(lat)
    NAV.LON:set(lon)
    NAV.ELV:set(Terrain.GetHeight(x, y) * M_FT)
    NAV.TIME:set(0)
    NAV.INDEX:set(number)
    UFCP_WPT_NUM_LAST:set(-1)           -- the UFCP reads it again
    return true
end

local function save_waypoint()
    local number = wpt_number()
    if wpt.saved then
        NAV_FYT_SET:set(number)
        wpt.steer = true
    else
        local x, y = map_center()
        if store_waypoint(number, x, y) then wpt.saved, wpt.x, wpt.y = number, x, y end
    end
end

local function show_waypoint()
    local x, y = map_center()
    local own_x, own_y = position()
    local dx, dy = x - own_x, y - own_y
    local heading, scale = math.rad(heading_now()), NM / RANGES[range_index] * PHONE.MAP_RADIUS
    local right, up = (dx * math.sin(heading) - dy * math.cos(heading)) * scale, -(dx * math.cos(heading) + dy * math.sin(heading)) * scale
    put("PHONE_OWN_X", right)
    put("PHONE_OWN_Y", up)
    put("PHONE_OWN_ON", right * right + up * up < PHONE.MAP_EDGE ^ 2 and 1 or 0)
    put("PHONE_RANGE", RANGES[range_index])
    show_ground(x, y)
    put("PHONE_MAP_X", x)
    put("PHONE_MAP_Z", y)
    local lat, lon = Terrain.convertMetersToLatLon(x, y)
    put_text("PHONE_WPT_POS", degrees(lat, "N", "S", 2) .. "   " .. degrees(lon, "E", "W", 3))
    put_text("PHONE_WPT_FROM", string.format("%03.0f`   %s", math.floor(math.deg(math.atan2(dy, dx)) + 0.5) % 360, phone_distance(math.sqrt(dx * dx + dy * dy))))
    put_text("PHONE_WPT_INFO", string.format("%s %.0f ft", tr("Elevation"), Terrain.GetHeight(x, y) * M_FT))
    local number = wpt_number()
    put("PHONE_WPT_NUMBER", number)
    put_text("PHONE_WPT_ACTION", string.format(tr(wpt.steer and "Active: WP %02d" or wpt.saved and "Go to WP %02d" or WPT_USED:get() == 1 and "Replace WP %02d" or "Save WP %02d"), number))
end

------------------------------------------------------------------ waypoint from typed coordinates
-- Degrees and minutes with three decimals, like the map waypoint page and the UFCP. Digits not typed count as zero.
local COORDS = {
    {name = "Latitude", key = "lat", degrees = 2, limit = 90, positive = "N", negative = "S"},
    {name = "Longitude", key = "lon", degrees = 3, limit = 180, positive = "E", negative = "W"},
}
local coord = {field = 1, message = nil}

local function open_coords()
    os.new_page()
    local lat, lon = Terrain.convertMetersToLatLon(map_center())
    coord = {field = 1, lat = {digits = "", negative = lat < 0}, lon = {digits = "", negative = lon < 0}}
    app = PHONE_APP.COORDS
end

local function coord_text(field)
    local entry = coord[field.key]
    local digits = entry.digits .. string.rep("_", field.degrees + 5 - #entry.digits)
    local d = field.degrees
    return string.format("%s %s %s.%s", entry.negative and field.negative or field.positive,
        digits:sub(1, d), digits:sub(d + 1, d + 2), digits:sub(d + 3))
end

-- nil without the degrees or out of the limits
local function coord_value(field)
    local entry = coord[field.key]
    local d = field.degrees
    if #entry.digits < d then return nil end
    local digits = entry.digits .. string.rep("0", d + 5 - #entry.digits)
    local minutes = tonumber(digits:sub(d + 1)) / 1000
    local value = tonumber(digits:sub(1, d)) + minutes / 60
    if minutes >= 60 or value > field.limit then return nil end
    return entry.negative and -value or value
end

local function show_coords_on_map()
    local values = {}
    for i, field in ipairs(COORDS) do
        values[i] = coord_value(field)
        if not values[i] then
            coord.field, coord.message = i, tr("Check the " .. field.name:lower())
            return
        end
    end
    local ok, x, y = pcall(Terrain.convertLatLonToMeters, values[1], values[2])
    if not ok or not x or not y then
        coord.message = tr("Not on this map")
        return
    end
    wpt = {x = x, y = y, number = not wpt.saved and wpt.number or nil}
    app = PHONE_APP.WAYPOINT
end

local function press_coord(key)
    local field = COORDS[coord.field]
    local entry = coord[field.key]
    coord.message = nil
    if key == "NEXT" then
        coord.field = coord.field % #COORDS + 1
    elseif key == "SHOW" then
        show_coords_on_map()
    elseif key == "DEL" then
        entry.digits = entry.digits:sub(1, -2)
    elseif key == "N/S E/W" then
        entry.negative = not entry.negative
    elseif #entry.digits < field.degrees + 5 then
        entry.digits = entry.digits .. key
        if coord.field == 1 and #entry.digits == field.degrees + 5 then coord.field = 2 end
    end
end

local function show_coords()
    local lines = {}
    for i, field in ipairs(COORDS) do lines[i] = {tr(field.name), coord_text(field)} end
    lines[3] = coord.message and {coord.message, nil, PHONE_STYLE.HEADING} or {tr("Format: 00 00.000"), nil, PHONE_STYLE.DIM}
    show_lines(lines, coord.field)
end

local function touch_coords(row, column)
    if row >= 2 and row <= #COORDS + 1 then
        coord.field, coord.message = row - 1, nil
        return
    end
    for _, key in ipairs(PHONE_COORD_KEYS[math.floor((row - PHONE_COORD_ROW) / 2) + 1] or {}) do
        if column >= key[2] and column <= key[3] then return press_coord(key[1]) end
    end
end

local WPT_ACTIONS = {
    ["LEFT"] = function() pan(-0.05, 0) end, ["RIGHT"] = function() pan(0.05, 0) end,
    ["UP"] = function() pan(0, 0.05) end, ["DOWN"] = function() pan(0, -0.05) end,
    ["OUT"] = function() range_index = math.min(range_index + 1, LAST_RANGE) end,
    ["IN"] = function() range_index = math.max(range_index - 1, 1) end,
    ["WP -"] = function() change_number(-1) end, ["WP +"] = function() change_number(1) end,
    ["SAVE"] = save_waypoint, ["ME"] = function() wpt = {number = not wpt.saved and wpt.number or nil} end,
}

local function touch_waypoint(row, column)
    if row >= 14 then
        for _, button in ipairs(PHONE_WPT_BUTTONS[row <= 15 and 1 or 2]) do
            if column >= button[2] and column <= button[3] then WPT_ACTIONS[button[1]]() end
        end
    elseif row >= 4 then                    -- same places as the zones of the 3D model
        pan((column - 3.5) * 0.34, 1.48 - (row - 1) * 0.2 - PHONE.MAP_Y)
    else
        open_coords()
    end
end

os = new_phone_os(put)
plane = new_phone_plane(os, {put = put, sensors = sensor_data, speed = speed})

local function open_app(id)
    app = id
    if app == PHONE_APP.AIRFIELDS then sort_airfields() elseif app == PHONE_APP.CHECKLIST then phone_load_keys() end
    open[app], views[app] = nil, nil
    os.new_page()
end

local home = {cells = {false}, acts = {}}
for i, icon in ipairs(HOME_APPS) do home.acts[i] = function() open_app(icon[1]) end end

local function go_home()
    if app == PHONE_APP.HOME then return end
    app = PHONE_APP.HOME
    home.sel = nil
    os.new_page()
end

local function show_home()
    local nearest, distance
    for _, field in ipairs(airfields) do
        local _, away = bearing_distance(field)
        if not distance or away < distance then nearest, distance = field, away end
    end
    local card = nearest and airfield_hero(nearest, tr("Nearest airfield")) or false
    if card then
        local rest = "  |  " .. card.detail
        card.detail = phone_cut(nearest.name, "UI", CAP.TEXT, 1.72 - PHONE_OS.width(rest, "UI", CAP.TEXT)) .. rest
        card.act = function()
            open_app(PHONE_APP.AIRFIELDS)
            open[app] = 1
        end
    end
    home.cells[1], home.cells[2] = card, false
    os.header(SKIN.PHONE, "A-29B", nil, false)
    os.show(home, true)
end

local NAV_FYT = get_param_handle("CMFD_NAV_FYT")
server = PHONE_SERVER and new_server_app(os, {
    put = put, position = position, heading = heading_now, speed = speed,
    save = store_waypoint, saved = function() return NAV.INDEX:get() < 0 end,
    steer = function(number) NAV_FYT_SET:set(number) end, active_waypoint = function() return NAV_FYT:get() end,
    free_waypoint = function() return clamp(WPT_FREE:get(), 1, LAST_WAYPOINT) end,
    show_app = function() app = PHONE_APP.SERVER end,
    zoom = function(step) range_index = clamp(range_index + step, SA_FIRST_RANGE, LAST_RANGE) end,
}) or nil
local function open_server()
    if not server then return open_app(PHONE_APP.SERVER) end
    put("PHONE_SRV_NEW", 0)
    if link then link.open() end
    server.open()
end

local NO_SERVER = {"This server has no app yet", "Any server can add its own app,", "with its map, missions and more.", "Is it your server? The guide is", "on the Discord of the A-29B.", "Join a server that has it", "Brazilian DCS server"}
function set_language(name, save)
    phone_set_language(name, save)
    put("PHONE_LANG", name == "pt" and 1 or 0)
    for i, icon in ipairs(HOME_APPS) do put_text("PHONE_OS_ICON" .. i .. "_NAME", tr(icon[2])) end
    for _, word in ipairs(PHONE_WORDS) do put_text("PHONE_WORD_" .. word, tr(word)) end
    if server then
        server.translate()
        put_text("PHONE_OS_ICON" .. PHONE_OS.TILES .. "_NAME", phone_cut(server.name(), "UI", CAP.TILE, 0.62))
    else
        put_text("PHONE_OS_ICON" .. PHONE_OS.TILES .. "_NAME", tr("Server"))
        for i, line in ipairs(NO_SERVER) do put_text("PHONE_NO_SERVER" .. i, tr(line)) end
    end
end

local function own_ship_centred()
    range_index = math.max(range_index, SA_FIRST_RANGE)
    put("PHONE_OWN_X", 0)
    put("PHONE_OWN_Y", 0)
    put("PHONE_OWN_ON", 1)
    show_sa()
end

local function show()
    local server_map = server and app == PHONE_APP.SERVER and server.is_map()
    put("PHONE_APP", server_map and PHONE_APP.SERVER_MAP or app)
    local time = math.floor(get_absolute_model_time() / 60) % 1440
    put_text("PHONE_CLOCK", string.format("%02d:%02d", math.floor(time / 60), time % 60))
    local map = app == PHONE_APP.SA or app == PHONE_APP.WAYPOINT
    put("PHONE_MAP_SHOWN", (map or server_map) and 1 or 0)
    put("PHONE_MAP_OWN", map and 1 or 0)
    if app == PHONE_APP.COORDS then show_coords() elseif app == PHONE_APP.NOTES then show_notes() else show_lines({}) end
    if app == PHONE_APP.SA or server_map then own_ship_centred() elseif app == PHONE_APP.WAYPOINT then show_waypoint() end
    plane.draw(app == PHONE_APP.PLANE and not open[app])
    if app == PHONE_APP.HOME then
        show_home()
    elseif server and app == PHONE_APP.SERVER then
        server.show(RANGES[range_index])
    elseif LISTS[app] then
        local title, sub, number = tr(TITLES[app]), nil, open[app]
        if number then title = GROUPS[app] and GROUPS[app]()[number][1] or app == PHONE_APP.PLANE and plane.title(number) or airfields[number].name end
        if number and app == PHONE_APP.CHECKLIST then sub = string.format(tr("%d of %d"), count_done(number), count_steps(GROUPS[app]()[number][2])) end
        if app == PHONE_APP.PLANE and not number then sub = plane.status() end
        os.header(SKIN.PHONE, title, sub, true)
        local view = view_of(app, LISTS[app]())
        view.place = app == PHONE_APP.PLANE and not number and plane.place or nil
        os.show(view)
    else
        os.hide()
        os.header(SKIN.PHONE, tr(TITLES[app]), nil, true)
    end
end

------------------------------------------------------------------ buttons
local function zoom(step) range_index = clamp(range_index + step, app == PHONE_APP.WAYPOINT and 1 or SA_FIRST_RANGE, LAST_RANGE) end
local function on_map() return app == PHONE_APP.SA or app == PHONE_APP.WAYPOINT or server and app == PHONE_APP.SERVER and server.is_map() end

local function move(step)
    if on_map() then
        zoom(-step)
    elseif app == PHONE_APP.NOTES then
        note_line = clamp(note_line + step, 1, PHONE.NOTES)
    elseif app == PHONE_APP.COORDS then
        coord.field = clamp(coord.field + step, 1, #COORDS)
    else
        os.move(step)
    end
end

local function scroll(value)
    local step = value > 0 and -1 or 1
    if on_map() then zoom(step) elseif app ~= PHONE_APP.NOTES and app ~= PHONE_APP.COORDS then os.scroll(step) end
end

local function select()
    if server and app == PHONE_APP.SERVER then
        server.select()
    elseif app == PHONE_APP.NOTES then
        press_key("NEXT")
    elseif app == PHONE_APP.WAYPOINT then
        save_waypoint()
    elseif app == PHONE_APP.COORDS then
        press_coord("SHOW")
    elseif app ~= PHONE_APP.SA and app ~= PHONE_APP.SERVER then
        local before = app == PHONE_APP.CHECKLIST and open[app] and count_done(open[app])
        os.select()
        if before and count_done(open[app]) > before then os.move(1) end
    end
end

local function back()
    if app == PHONE_APP.HOME then
        on = false
    elseif server and app == PHONE_APP.SERVER then
        if not server.back() then go_home() end
    elseif open[app] then
        open[app] = nil
        os.new_page()
    elseif app == PHONE_APP.COORDS then
        app = PHONE_APP.WAYPOINT
        os.new_page()
    else
        go_home()
    end
end

local function touch(zone)
    local row = math.floor((zone - 1) / PHONE.COLUMNS) + 1
    local column = (zone - 1) % PHONE.COLUMNS + 1
    local bar = row > PHONE.ROWS
    if not on then
        on = true
    elseif os.busy() or os.touch_toast(row) then
        return
    elseif bar then
        os.flash_key(2)
        go_home()
    elseif row == 1 then
        if column <= 2 and sent.PHONE_OS_BACK == 1 then
            os.flash_key(1)
            back()
        end
    elseif app == PHONE_APP.SERVER then
        if server then server.touch(row, column, (column - 3.5) * 0.34, 1.48 - (row - 1) * 0.2 - PHONE.MAP_Y) end
    elseif app == PHONE_APP.NOTES then
        local key = PHONE_KEYS[(row - PHONE.KEYS_ROW) * PHONE.COLUMNS + column]
        if row <= PHONE.NOTES + 1 then note_line = row - 1 elseif row >= PHONE.KEYS_ROW and key then press_key(key) end
    elseif app == PHONE_APP.WAYPOINT then
        touch_waypoint(row, column)
    elseif app == PHONE_APP.COORDS then
        touch_coords(row, column)
    elseif app == PHONE_APP.SA then
        if (row == 14 or row == 15) and (column == 1 or column == 6) then zoom(column == 1 and 1 or -1) end
    else
        os.touch(row, column)
    end
end

-- The touch zones do not move with the phone: they are in the use pose and exist only while it is there.
-- The zone on the shelf exists only while the phone lies on it, or a touch would go through the screen to it.
local zones_state
local function update_zones()
    local state = stowed and "none" or out == 1 and "use" or out == 0 and "shelf" or "none"
    if state == zones_state then return end
    zones_state = state
    local function hide(name, value)
        local zone = get_clickable_element_reference(name)
        if zone then zone:hide(value) end
    end
    hide("PNT_PHONE_STOWED", state ~= "shelf")
    hide("PNT_PHONE_POWER", state ~= "use")
    for i = 1, PHONE.TOUCH do hide("PNT_PHONE_" .. i, state ~= "use") end
end

local function set_stowed(value)
    stowed = value
    if stowed then on, out = false, 0 end
    put("PHONE_OUT", out)
    put("PHONE_STOWED", stowed and 1 or 0)
    update_zones()
end

local TOUCH_FIRST = device_commands.PHONE_TOUCH_1
function SetCommand(command, value)
    if PHONE.TEST then print_message_to_user("Phone: button " .. command .. ", value " .. tostring(value)) end
    if command == device_commands.PHONE_SCROLL then
        if type(value) ~= "number" or value == 0 or not on or out < 1 or os.busy() then return end
        scroll(value)
        show()
        return
    end
    if value ~= 1 then return end
    if command == device_commands.PHONE_STOW then
        set_stowed(not stowed)
    elseif stowed then
        return
    elseif command >= TOUCH_FIRST and command < TOUCH_FIRST + PHONE.TOUCH then
        if out == (on and 1 or 0) then touch(command - TOUCH_FIRST + 1) end        -- not while it moves
    elseif command == device_commands.PHONE_TOGGLE then
        on = not on
    elseif command == device_commands.PHONE_TAKE then
        on = true
    elseif not on then
        return
    elseif command == device_commands.PHONE_UP then
        move(-1)
    elseif command == device_commands.PHONE_DOWN then
        move(1)
    elseif command == device_commands.PHONE_SELECT then
        select()
    elseif command == device_commands.PHONE_BACK then
        back()
    end
    local lit = on and out == 1
    if lit then show() end
    put("PHONE_ON", lit and 1 or 0)
end

function update()
    local target = on and 1 or 0
    if out ~= target then
        local step = MOVE_STEP / PHONE.MOVE_TIME
        out = clamp(out + (on and step or -step), 0, 1)
        put("PHONE_OUT", out * out * (3 - 2 * out))      -- slow at both ends
        elapsed = UPDATE_TIME
    end
    update_zones()
    if not on or out < 1 then return end
    if server then
        if link then link.tick() end
        server.tick()
    end
    if os.tick(MOVE_STEP) then elapsed = UPDATE_TIME end
    elapsed = elapsed + MOVE_STEP
    if elapsed < UPDATE_TIME then return end
    elapsed = 0
    plane.tick()
    show()                  -- before it appears, so no old page is seen
    put("PHONE_ON", 1)
    if server then server.notify() end
end

function post_initialize()
    load_airfields()
    if server then
        local fields, route = {}, {}
        for i, field in ipairs(airfields) do
            local lat, lon = Terrain.convertMetersToLatLon(field.x, field.y)
            fields[i] = {name = field.name, lat = lat, lon = lon}
        end
        for i, point in ipairs(get_mission_route and get_mission_route() or {}) do
            local lat, lon = Terrain.convertMetersToLatLon(point.x, point.y)
            if i > 1 then route[i - 1] = {name = string.format("WP %02d", i - 1), lat = lat, lon = lon} end
        end
        link = new_server_link(server, fields, route)
    end
    home.acts[PHONE_OS.TILES] = open_server
    phone_load_settings()
    set_brightness(phone_brightness())
    set_language(phone_language())
    for i = 1, PHONE_OS.TILES do put("PHONE_OS_ICON" .. i, home.acts[i] and 1 or 0) end
end

put("PHONE_ON", 0)
for i in ipairs(NO_SERVER) do put_text("PHONE_NO_SERVER" .. i, nil) end
for i = 1, PHONE_OS.TILES do
    put("PHONE_OS_ICON" .. i, 0)
    put_text("PHONE_OS_ICON" .. i .. "_NAME", nil)
end
for _, word in ipairs(PHONE_WORDS) do put_text("PHONE_WORD_" .. word, nil) end
put("PHONE_LANG", 0)
put("PHONE_DIM", 0)
put("PHONE_STOWED", 0)
put("PHONE_OUT", 0)
put("PHONE_RANGE", RANGES[range_index])
for _, name in ipairs({"CLOCK", "SA_RANGE", "SA_HALF", "SA_HDG", "SA_GS", "SA_ALT", "WPT_POS", "WPT_FROM", "WPT_INFO", "WPT_ACTION"}) do put_text("PHONE_" .. name, " ") end
show_lines({})
put("PHONE_APP", app)
put("PHONE_MAP_SHOWN", 0)
put("PHONE_MAP_OWN", 0)
put("PHONE_OWN_ON", 0)
for i = 1, PHONE.MAP_AIRFIELDS do
    for _, name in ipairs({"_ON", "_DIST", "_BRG", "_RUNWAY"}) do put("PHONE_MAP_AF" .. i .. name, 0) end
    put_text("PHONE_MAP_AF" .. i .. "_NAME", "-")
end
do
    local x, z = position()
    put("PHONE_START_X", x or 0)
    put("PHONE_START_Z", z or 0)
end
put("PHONE_WPT_NUMBER", 1)
for _, name in ipairs({"SCROLL", "TOGGLE", "UP", "DOWN", "SELECT", "BACK", "STOW", "TAKE"}) do dev:listen_command(device_commands["PHONE_" .. name]) end
for i = 1, PHONE.TOUCH do dev:listen_command(device_commands["PHONE_TOUCH_" .. i]) end

need_to_be_closed = false
