-- Map drawn over the HSD and ADHSI pages. Contents: Systems/CMFD/map.lua
dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_MAP_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")

local CMFD = "CMFD" .. tostring(get_param_handle("CMFDNumber"):get())
local BRIGHT = CMFD .. "_BRIGHT"
local SCALE = GetScale()        -- the controllers that move work in metres

DEFAULT_LEVEL = 9
default_material = CMFD_FONT_DEF
stroke_font = "cmfd_font_def"
stroke_material = "HUD"
stroke_thickness = 1.5
stroke_fuzziness = 0.6
additive_alpha = true
default_element_params = {BRIGHT}
default_controllers = {{"opacity_using_parameter", 0}}

local page_root = create_page_root()
page_root.element_params = {CMFD .. "_MAP_ON"}
page_root.controllers = {{"parameter_compare_with_number", 0, 1}}
default_parent = page_root.name

local center = addPlaceholder(nil, {0, 0}, page_root.name)
center.element_params = {CMFD .. "_MAP_Y"}
center.controllers = {{"move_up_down_using_parameter", 0, SCALE}}
local north = addPlaceholder(nil, {0, 0}, center.name)
north.element_params = {"AVIONICS_HDG"}
north.controllers = {{"rotate_using_parameter", 0, math.rad(1)}}

local object
for i = 1, CMFD_MAP.LINES do
    local line = CMFD .. "_MAP_LINE" .. i
    object = addSimpleLine(nil, 0.2, {0, 0}, 0, north.name, nil, 0.005, nil, nil, false, "CMFD_IND_RED")
    object.element_params = {BRIGHT, line .. "_DIST", line .. "_BRG", line .. "_BRG2", "CMFD_MAP_ZERO", line .. "_LENGTH"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 5, 0.00001, 100},
        {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)},
        {"rotate_using_parameter", 3, -math.rad(1)}, {"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}}
end

-- Upright text at a point of the map
local function map_text(point, field, format, align, font, shown_field, shown_value)
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, align, {0, 0}, north.name, nil, {format}, font)
    object.element_params = {BRIGHT, point .. "_DIST", point .. "_BRG", point .. field, "AVIONICS_HDG", point .. shown_field}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 5, shown_value}, {"text_using_parameter", 3, 0},
        {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)},
        {"rotate_using_parameter", 4, -math.rad(1)}}
end

for i = 1, CMFD_MAP.CIRCLES do
    local circle = CMFD .. "_MAP_CIRCLE" .. i
    map_text(circle, "_NUMBER", "%2.0f", "CenterCenter", CMFD_FONT_R, "_KIND", 1)
    map_text(circle, "_NAME", "%s", "CenterCenter", CMFD_FONT_R, "_KIND", 2)
end

for i = 1, CMFD_MAP.WAYPOINTS do
    local point = CMFD .. "_MAP_WP" .. i
    object = addStrokeCircle(nil, 0.03, {0, 0}, north.name, nil, nil, 0.5, 0.5, false, "CMFD_IND_MAGENTA")
    object.thickness = 0.01
    object.element_params = {BRIGHT, point .. "_DIST", point .. "_BRG", point .. "_ON"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 3, 1},
        {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}}
    map_text(point, "_NUMBER", " %02.0f", "LeftCenter", CMFD_FONT_MAGENTA, "_ON", 1)
end
