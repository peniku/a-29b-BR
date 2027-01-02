-- Drawing of the phone. Nothing is drawn while PHONE_ON is 0.
dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")
dofile(LockOn_Options.script_path .. "PHONE/PHONE_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/Indicator/MAP_draw.lua")
local ON_SERVER = PHONE_SERVER ~= nil
dofile(LockOn_Options.script_path .. "PHONE/os_page.lua")
dofile(LockOn_Options.script_path .. "PHONE/map_page.lua")
dofile(LockOn_Options.script_path .. "PHONE/plane_page.lua")

SetScale(FOV)       -- half the width of the screen, set by sw in device_init.lua

local TEXT, SMALL = PHONE_OS.CAP.BODY, PHONE_OS.CAP.LABEL

DEFAULT_LEVEL = 8
stroke_thickness = 1.5
stroke_fuzziness = 0.6
additive_alpha = false

local WHITE, GREY_TEXT = "INK", "INK2"
local COLORS = {[PHONE_STYLE.NORMAL] = "INK", [PHONE_STYLE.DIM] = "INK2", [PHONE_STYLE.HEADING] = "WARN"}

local root = addPlaceholder(nil, {0, 0})
root.element_params = {"PHONE_ON"}
root.controllers = {{"parameter_compare_with_number", 0, 1}}
default_parent = root.name

local content

local function add_app(id)
    local app = addPlaceholder(nil, {0, 0}, content.name)
    app.element_params = {"PHONE_APP"}
    app.controllers = {{"parameter_compare_with_number", 0, id}}
    return app.name
end

local function add_label(parent, value, size, align, x, y, color) return add_os_text(parent, nil, value, "UI", size, color, align, x, y) end
local function add_param_text(parent, param, size, align, x, y, color) return add_os_text(parent, param, nil, "UI", size, color, align, x, y) end

-- Clip area first, as in the clock. DCS draws it black: it is the screen inside the glass of the 3D body
local outline, triangles = {{0, 0}}, {}
for i, corner in ipairs({{1, 1}, {1, -1}, {-1, -1}, {-1, 1}}) do
    for step = 0, 6 do
        local a = math.rad((i - 1) * 90 + step * 15)
        outline[#outline + 1] = {corner[1] * 0.84 + 0.18 * math.sin(a), corner[2] * 1.94 + 0.18 * math.cos(a)}
    end
end
for i = 1, #outline - 1 do
    for _, k in ipairs({0, i, i % (#outline - 1) + 1}) do triangles[#triangles + 1] = k end
end
local area = CreateElement "ceMeshPoly"
area.name = create_guid_string()
area.parent_element = root.name
area.material = MakeMaterial(nil, {0, 0, 0, 255})
area.primitivetype = "triangles"
area.vertices = outline
area.indices = triangles
area.level = DEFAULT_LEVEL
area.h_clip_relation = h_clip_relations.REWRITE_LEVEL
area.blend_mode = blend_mode.IBM_NO_WRITECOLOR
area.collimated = false
area.isvisible = true
Add(area)

draw_os_background(root.name)
content = addPlaceholder(nil, {0, 0}, root.name)

-- Lines of text, used by all the apps
for i = 1, PHONE.ROWS do
    local row, y = "PHONE_ROW" .. i, 1.48 - (i - 1) * 0.2
    local box = os_rounded(content.name, 0, y, 1.88, 0.19, 0.06, "RAISED")
    box.element_params = {"PHONE_ROW_SEL"}
    box.controllers = {{"parameter_compare_with_number", 0, i}}
    for style, color in pairs(COLORS) do
        local text = add_param_text(content.name, row .. "_TEXT", TEXT, "LeftCenter", -0.86, y, color)
        text.element_params = {row .. "_TEXT", row .. "_STYLE"}
        text.controllers = {{"parameter_compare_with_number", 1, style}, {"text_using_parameter", 0, 0}}
    end
    local value = add_param_text(content.name, row .. "_VALUE", TEXT, "RightCenter", 0.86, y, WHITE)
    value.element_params = {row .. "_VALUE", row .. "_STYLE"}
    value.controllers = {{"parameter_in_range", 1, 0.5, 9}, {"text_using_parameter", 0, 0}}
end

draw_phone_maps(content.name, ON_SERVER)
local function cover(parent, top, bottom) addFillBox(nil, 2.04, top - bottom, "CenterCenter", {0, (top + bottom) / 2}, parent, nil, os_material("BG")) end

local sa = add_app(PHONE_APP.SA)
cover(sa, 2.12, 1.36)
cover(sa, -1.42, -2.12)
draw_map_zoom(sa, "ACCENT")
for i, figure in ipairs({"HDG", "GS", "ALT"}) do
    local x = (i - 2) * 0.62
    add_label(sa, figure, SMALL, "CenterCenter", x, -1.5, GREY_TEXT)
    add_param_text(sa, "PHONE_SA_" .. figure, 0.095, "CenterCenter", x, -1.64, WHITE)
end
for near, color in pairs({[0] = "INK", [1] = "RED"}) do
    local alert = addPlaceholder(nil, {0, 1.24}, sa)
    alert.element_params = {"PHONE_SA_INSIDE"}
    alert.controllers = {{"parameter_compare_with_number", 0, near}}
    os_rounded(alert.name, 0, 0, 1.5, 0.15, 0.075, "BG")
    add_param_text(alert.name, "PHONE_SA_THREAT", SMALL, "CenterCenter", 0, 0, color)
end

if ON_SERVER then
    local server_map = add_app(PHONE_APP.SERVER_MAP)
    cover(server_map, 2.12, 1.40)
    cover(server_map, -1.42, -2.12)
    draw_map_zoom(server_map, "GREEN", true)
end

if not ON_SERVER then draw_no_server(add_app(PHONE_APP.SERVER)) end

local function add_key(parent, x, y, w, h, label, font_size, color)
    os_rounded(parent, x, y, w, h, 0.055, color or "KEY")
    if not label then return end
    for _, word in ipairs(PHONE_WORDS) do
        if word == label then return add_param_text(parent, "PHONE_WORD_" .. word, 0.055, "CenterCenter", x, y, WHITE) end
    end
    add_label(parent, label, font_size, "CenterCenter", x, y, WHITE)
end

-- Notepad: the text uses the lines above
local notes = add_app(PHONE_APP.NOTES)
for i, key in ipairs(PHONE_KEYS) do
    local column, line = (i - 1) % PHONE.COLUMNS, math.floor((i - 1) / PHONE.COLUMNS)
    add_key(notes, (column - 2.5) * 0.32, 1.48 - (PHONE.KEYS_ROW - 1 + line) * 0.2, 0.30, 0.175, key, TEXT)
end

-- Waypoint from the map: the cross marks the point
local waypoint = add_app(PHONE_APP.WAYPOINT)
cover(waypoint, 2.12, 0.91)
cover(waypoint, -1.13, -2.12)
local CROSS = os_material("WARN")
for _, box in ipairs({{0.12, 0, 0.144, 0.038, "BG"}, {-0.12, 0, 0.144, 0.038, "BG"}, {0, 0.12, 0.038, 0.144, "BG"}, {0, -0.12, 0.038, 0.144, "BG"}, {0, 0, 0.044, 0.044, "BG"},
    {0.12, 0, 0.12, 0.014}, {-0.12, 0, 0.12, 0.014}, {0, 0.12, 0.014, 0.12}, {0, -0.12, 0.014, 0.12}, {0, 0, 0.02, 0.02}}) do
    addFillBox(nil, box[3], box[4], "CenterCenter", {box[1], PHONE.MAP_Y + box[2]}, waypoint, nil, box[5] and os_material(box[5]) or CROSS)
end
add_param_text(waypoint, "PHONE_WPT_POS", TEXT, "LeftCenter", -0.9, 1.29, WHITE)
add_param_text(waypoint, "PHONE_WPT_FROM", SMALL, "LeftCenter", -0.9, 1.13, GREY_TEXT)
add_param_text(waypoint, "PHONE_WPT_INFO", SMALL, "LeftCenter", -0.9, 1.0, GREY_TEXT)
add_key(waypoint, 0.67, 1.08, 0.46, 0.2, "TYPE", SMALL)
local SYMBOLS = {
    LEFT = function(x, y) os_chevron(waypoint, x, y, WHITE, 0.055, -1) end, RIGHT = function(x, y) os_chevron(waypoint, x, y, WHITE, 0.055, 1) end,
    UP = function(x, y) os_chevron_down(waypoint, x, y, WHITE, 0.055, -1) end, DOWN = function(x, y) os_chevron_down(waypoint, x, y, WHITE, 0.055, 1) end,
    OUT = function(x, y) addFillBox(nil, 0.11, 0.02, "CenterCenter", {x, y}, waypoint, nil, os_material(WHITE)) end,
    SAVE = function(x, y) add_param_text(waypoint, "PHONE_WPT_ACTION", 0.075, "CenterCenter", x, y, "BG") end,
}
SYMBOLS.IN = function(x, y)
    SYMBOLS.OUT(x, y)
    addFillBox(nil, 0.02, 0.11, "CenterCenter", {x, y}, waypoint, nil, os_material(WHITE))
end
for line, buttons in ipairs(PHONE_WPT_BUTTONS) do
    for _, button in ipairs(buttons) do
        local x, y, symbol = ((button[2] + button[3]) / 2 - 3.5) * 0.32, line == 1 and -1.3 or -1.63, SYMBOLS[button[1]]
        add_key(waypoint, x, y, (button[3] - button[2] + 1) * 0.32 - 0.02, 0.3, not symbol and button[1], 0.06, button[1] == "SAVE" and "ACCENT")
        if symbol then symbol(x, y) end
    end
end

-- Coordinates of the waypoint: the text uses the lines above
local coords = add_app(PHONE_APP.COORDS)
for line, keys in ipairs(PHONE_COORD_KEYS) do
    for _, key in ipairs(keys) do
        add_key(coords, ((key[2] + key[3]) / 2 - 3.5) * 0.32, 1.38 - (PHONE_COORD_ROW - 1 + (line - 1) * 2) * 0.2,
            (key[3] - key[2] + 1) * 0.32 - 0.02, 0.38, key[1], #key[1] > 4 and SMALL or 0.12, key[1] == "SHOW" and "RAISED")
    end
end

draw_phone_plane(content.name)
draw_os_pages(root.name, ON_SERVER)
draw_os_title(root.name)
draw_os_frame(root.name)
draw_os_dimmer(root.name)
