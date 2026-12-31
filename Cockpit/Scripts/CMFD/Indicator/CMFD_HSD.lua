dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")
dofile(LockOn_Options.script_path .. "Systems/avionics_api.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_HSD_ID_defs.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_MAP_defs.lua")
dofile(LockOn_Options.script_path.."CMFD/Indicator/MAP_draw.lua")

local CMFDNumber=get_param_handle("CMFDNumber")
local CMFDNu = CMFDNumber:get()


DEFAULT_LEVEL = 9
default_material = CMFD_FONT_DEF
stroke_font			= "cmfd_font_def"
stroke_material		= "HUD"
stroke_thickness  = 1 --0.25
stroke_fuzziness  = 0.6
additive_alpha		= true
default_element_params={"CMFD"..tostring(CMFDNu).."_BRIGHT"}
default_controllers={{"opacity_using_parameter", 0}}

local page_root = create_page_root()
page_root.element_params = {"CMFD"..CMFDNu.."Format"}
page_root.controllers = {{"parameter_compare_with_number",0,SUB_PAGE_ID.HSD}}
default_parent      = page_root.name


local aspect = GetAspect()

local object

local CMFD_HSD_origin = addPlaceholder(nil, {0,0}, page_root.name)

------------------- HSI
local SCALE = GetScale()        -- the controllers that move work in metres
local BRIGHT = "CMFD"..tostring(CMFDNu).."_BRIGHT"

local HSI_Origin = addPlaceholder("HSD_HSI_Origin", {0, 0})        -- names must not repeat in another page
HSI_Origin.element_params = {"HSD_HSI_ORIGIN", "CMFD_HSD_FORMAT"}
HSI_Origin.controllers = {{"move_up_down_using_parameter", 0, SCALE}, {"parameter_in_range", 1, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}}
local HSI_Origin_Rot = addPlaceholder("HSD_HSI_Origin_Rot", {0,0}, HSI_Origin.name)
HSI_Origin_Rot.element_params = {"AVIONICS_HDG"}
HSI_Origin_Rot.controllers = {{"rotate_using_parameter", 0, math.rad(1)}}

-- Compass rose and what is on it. Small, as on the real display: the map goes past it
do
    local HSI_radius = CMFD_MAP.HSD_ROSE
    local rose = addPlaceholder(nil, {0, 0}, HSI_Origin.name)
    rose.element_params = {"CMFD_HSD_SYM_CHECKED"}
    rose.controllers = {{"parameter_compare_with_number", 0, 0}}
    local north = addPlaceholder(nil, {0, 0}, rose.name)
    north.element_params = {"AVIONICS_HDG"}
    north.controllers = {{"rotate_using_parameter", 0, math.rad(1)}}

    stroke_thickness, stroke_fuzziness = 0.35, 0.3
    for i = 0, 350, 10 do
        local x, y = math.sin(math.rad(i)), math.cos(math.rad(i))
        if i % 30 ~= 0 then
            addStrokeLine(nil, 0.035, {HSI_radius * x, HSI_radius * y}, -i, north.name, nil, nil, nil, nil, "CMFD_IND_WHITE")
        else
            local text = ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[i] or string.format("%02.0f", i/10)
            object = addStrokeText(nil, text, CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {(HSI_radius + 0.0175) * x, (HSI_radius + 0.0175) * y}, north.name, nil, {"%s"}, CMFD_FONT_W)
            object.element_params = {BRIGHT, "AVIONICS_HDG"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 1, -math.rad(1)}}
        end
    end

    -- Fixed marks around the rose: ahead (longer), sides and behind
    for i = 0, 270, 90 do
        local x, y = math.sin(math.rad(i)), math.cos(math.rad(i))
        addStrokeLine(nil, i == 0 and 0.08 or 0.045, {(HSI_radius + 0.055) * x, (HSI_radius + 0.055) * y}, -i, rose.name, nil, nil, nil, nil, "CMFD_IND_WHITE")
    end

    -- Mark that turns with a bearing, seen when shown is 1 (nil: always)
    local function add_mark(bearing, shown, radius, vertices, indices, material)
        local mark = addPlaceholder(nil, {0, 0}, north.name)
        if shown then
            mark.element_params = {bearing, shown}
            mark.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}, {"parameter_compare_with_number", 1, 1}}
        else
            mark.element_params = {bearing}
            mark.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}}
        end
        object = addStrokeLine(nil, 0, {0, radius}, 0, mark.name, nil, nil, nil, nil, material)
        object.vertices, object.indices = vertices, indices
        return mark
    end

    stroke_thickness, stroke_fuzziness = 0.8, 0.6
    -- Selected heading (the autopilot HDG mode follows it) and ground track
    add_mark("ADHSI_HDG_SEL", nil, HSI_radius - 0.012, {{-0.035, 0}, {-0.035, -0.04}, {-0.012, -0.04}, {0, -0.015}, {0.012, -0.04}, {0.035, -0.04}, {0.035, 0}},
        {0,1, 1,2, 2,3, 3,4, 4,5, 5,6, 6,0}, "CMFD_IND_CYAN")
    add_mark("CMFD_HSD_TRK", "CMFD_HSD_TRK_VALID", HSI_radius - 0.012, {{0, 0}, {0.022, -0.03}, {0, -0.06}, {-0.022, -0.03}}, {0,1, 1,2, 2,3, 3,0}, "CMFD_IND_DEF")

    -- Waypoint: arrow outside of the rose
    local arrow, arrow_lines = {{0,0.07}, {0.035, 0.02}, {0.015, 0.02}, {0.015,0}, {-0.015, 0}, {-0.015, 0.02}, {-0.035, 0.02}}, {0,1, 1,2, 2,3, 3,4, 4,5, 5,6, 6,0}
    add_mark("CMFD_NAV_FYT_DTK_BRG", "CMFD_HSD_FYT_MARK", HSI_radius + 0.055, arrow, arrow_lines, "CMFD_IND_MAGENTA")

    -- GPS diamond
    local diamond, diamond_lines = {{0, 0.022}, {0.022, 0}, {0, -0.022}, {-0.022, 0}}, {0,1, 1,2, 2,3, 3,0}
    add_mark("ADHSI_GPS_HDG", "CMFD_HSD_GPS_MARK", HSI_radius - 0.1, diamond, diamond_lines, "CMFD_IND_CYAN")
end

-- Below the line: waypoint; heading, ground speed and track; wind
stroke_thickness, stroke_fuzziness = 0.5, 0.6
local HSI_Data = addPlaceholder(nil, {0, 0}, page_root.name)
HSI_Data.element_params = {"CMFD_HSD_FORMAT"}
HSI_Data.controllers = {{"parameter_in_range", 0, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}}

local function add_data(x, y, align, formats, params, font, shown, value)
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, align, {x, y}, HSI_Data.name, nil, formats, font)
    -- Complete tables, set once: DCS gives a table with one item back as the item itself
    local element_params, controllers = {BRIGHT}, {{"opacity_using_parameter", 0}}
    for i, param in ipairs(params) do
        element_params[i + 1] = param
        controllers[i + 1] = {"text_using_parameter", i, i - 1}
    end
    if shown then
        element_params[#params + 2] = shown
        controllers[#params + 2] = {"parameter_compare_with_number", #params + 1, value}
    end
    object.element_params, object.controllers = element_params, controllers
end

local DATA_Y = -0.89
add_data(-0.93, DATA_Y, "LeftCenter", {"FT %02.0f\n", "%03.0f`\n", "%2.1f NM\n", "%02.0f:", "%02.0f"},
    {"CMFD_NAV_FYT", "CMFD_NAV_FYT_DTK_BRG_TEXT", "CMFD_NAV_FYT_DTK_DIST", "CMFD_NAV_FYT_DTK_MINS", "CMFD_NAV_FYT_DTK_SECS"}, CMFD_FONT_MAGENTA, "CMFD_NAV_FYT_VALID", 1)
add_data(-0.93, DATA_Y, "LeftCenter", {"FT %02.0f\nXXX`\nX.X NM\nXX:XX"}, {"CMFD_NAV_FYT"}, CMFD_FONT_MAGENTA, "CMFD_NAV_FYT_VALID", 0)
add_data(-0.2, DATA_Y, "LeftCenter", {"HDG %03.0f`\n", "GS  %1.0f KT\n", "TRK %03.0f`"}, {"AVIONICS_HDG", "CMFD_HSD_GS", "CMFD_HSD_TRK_TEXT"}, CMFD_FONT_W, "CMFD_HSD_TRK_VALID", 1)
add_data(-0.2, DATA_Y, "LeftCenter", {"HDG %03.0f`\n", "GS  %1.0f KT\nTRK XXX`"}, {"AVIONICS_HDG", "CMFD_HSD_GS"}, CMFD_FONT_W, "CMFD_HSD_TRK_VALID", 0)
add_data(0.48, DATA_Y, "LeftCenter", {"WIND\n%03.0f`/", "%02.0f"}, {"CMFD_HSD_WIND_DIR", "CMFD_HSD_WIND_SPEED"}, CMFD_FONT_W)

-- RAD SEL. Between the arrows, a little towards the centre of the page, as on the real display
object = addStrokeText("HSD_HSI_RAD_SEL_text", "20", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.828, 0.850}, nil, nil, {"%1.0f"})
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "HSD_RAD_SEL", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSArrow(28, 1, CMFD_HSD_origin.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSArrow(27, 0, CMFD_HSD_origin.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- GPS DATA Indicator
object = addStrokeText("HSD_HSI_GPS_DATA_text", "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, 1.0}, nil, nil, {"GPS\n", "%03.0f`\n", "%2.1f\n", "%02.0f:", "%02.0f"}, CMFD_FONT_CYAN)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_GPS_HDG", "ADHSI_GPS_DIST", "ADHSI_GPS_MIN", "ADHSI_GPS_SEC", "AVIONICS_ANS_MODE"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 360.05}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 1, 1}, {"text_using_parameter", 2, 2}, {"text_using_parameter", 3, 3}, {"text_using_parameter", 4, 4}, {"parameter_compare_with_number", 5, AVIONICS_ANS_MODE_IDS.GPS}}
object = addStrokeText("HSD_HSI_GPS_NOATA_text", "GPS\nXXX`\nX.XX\nXX:XX", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, 1.0}, nil, nil, nil, CMFD_FONT_CYAN)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_GPS_HDG", "ADHSI_GPS_DIST", "ADHSI_GPS_MIN", "ADHSI_GPS_SEC", "AVIONICS_ANS_MODE"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 1, 1}, {"text_using_parameter", 2, 2}, {"text_using_parameter", 3, 3}, {"text_using_parameter", 4, 4}, {"parameter_compare_with_number", 5, AVIONICS_ANS_MODE_IDS.GPS}}

stroke_thickness  = 0.5 --0.25
stroke_fuzziness  = 0.6

-- Waypoints
for k=1,100 do

    -- TODO don't hide waypoints when WP is checked if they are part of a selected route 

    -- Outer purple circle outline dashed
    object = addStrokeCircle(nil, 0.03, {0,0}, HSI_Origin_Rot.name, nil, nil, 0.5, 0.5, true, "CMFD_IND_MAGENTA")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_DTK" .. k .. "_DIST", "CMFD_HSD_DTK" .. k .. "_BRG", "CMFD_HSD_DTK" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_WP_CHECKED"}
    object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"parameter_in_range",1,0.01,100}, {"parameter_compare_with_number", 3, 1}, {"parameter_compare_with_number", 4, 0}, {"parameter_in_range", 5, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 6, 0}}
    object.thickness = 0.05

    -- Outer purple circle outline
    object = addStrokeCircle(nil, 0.03, {0,0}, HSI_Origin_Rot.name, nil, nil, 0.5, 0.5, false, "CMFD_IND_MAGENTA")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_WP" .. k .. "_DIST", "CMFD_HSD_WP" .. k .. "_BRG", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_WP_CHECKED"}
    object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"parameter_in_range",1,0.01,100}, {"parameter_compare_with_number", 3, 0}, {"parameter_in_range", 4, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 5, 0}}
    object.thickness = 0.01

    -- Inner purple circle fill
    object = addMesh(nil, nil, nil, {0,0}, "triangles", HSI_Origin_Rot.name, nil, "CMFD_IND_MAGENTA")
    object = SetMeshCircle(object, 0.02, 10)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_WP" .. k .. "_DIST", "CMFD_HSD_WP" .. k .. "_BRG", "CMFD_NAV_FYT", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_WP_CHECKED"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 3, k-1}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"parameter_in_range",1,0.01,100}, {"parameter_compare_with_number", 4, 0}, {"parameter_in_range", 5, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 6, 0}}

    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0,0}, HSI_Origin_Rot.name, nil, {" %02.0f"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_WP" .. k .. "_DIST", "CMFD_HSD_WP" .. k .. "_BRG", "CMFD_HSD_WP" .. k .. "_ID", "AVIONICS_HDG", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_WP_CHECKED"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 3, 0}, {"parameter_in_range",1,0.01,100}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 4, -math.rad(1)}, {"parameter_compare_with_number", 5, 0}, {"parameter_in_range", 6, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 7, 0}}
end

-- Contact line
for k=101,104 do
    -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
    object = addSimpleLine("CNT_LINE1", 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_RED")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_CNTLINE" .. k .. "_DIST", "CMFD_HSD_CNTLINE" .. k .. "_BRG", "CMFD_HSD_CNTLINE" .. k .. "_BRG2", "CMFD_HSD_CNTLINE" .. k .. "_X", "CMFD_HSD_CNTLINE" .. k .. "_Y", "CMFD_HSD_FORMAT", "CMFD_HSD_INT_CHECKED"}
    object.controllers = {{"opacity_using_parameter", 0},{"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_in_range", 6, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 7, 0}}
end

-- Flight area

-- Yellow areas

        -- Dotted
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_YELLOW")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.A}}
        end

        -- Dashed
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_YELLOW")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.D}}
        end

        -- Continuous
        for k=201,350 do
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, nil, nil, false, "CMFD_IND_YELLOW")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.G}}
        end

    -- Green areas

        -- Dotted
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_GREEN")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.B}}
        end

        -- Dashed
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_GREEN")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.E}}
        end

    -- Purple areas

        -- Dotted
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_PINK")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.C}}
        end

        -- Dashed
        for k=201,350 do
            -- ERROR the line should be dashed. I changed the addSimpleLine method, but apparently, it didn't work.
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, 0.5, 0.5, true, "CMFD_IND_PINK")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.F}}
        end

        -- Continuous
        for k=201,350 do
            object = addSimpleLine(nil, 0.2, {0, 0}, 0, HSI_Origin_Rot.name, nil, 0.005, nil, nil, false, "CMFD_IND_PINK")
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA" .. k .. "_DIST", "CMFD_HSD_FLTAREA" .. k .. "_BRG", "CMFD_HSD_FLTAREA" .. k .. "_BRG2", "CMFD_HSD_FLTAREA" .. k .. "_X", "CMFD_HSD_FLTAREA" .. k .. "_Y", "CMFD_HSD_FLTAREA" .. k, "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA" .. k .. "_TYPE"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)},{"line_object_set_point_using_parameters", 1, 4, 5, SCALE, SCALE}, {"parameter_compare_with_number", 6, 1}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_TYPES.H}}
        end

-- Flight area names

    -- Yellow
    for k=1,25 do
        object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0,0}, HSI_Origin_Rot.name, nil, {" %6s"}, CMFD_FONT_Y)
        object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_DIST", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_BRG", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_ID", "AVIONICS_HDG", "CMFD_HSD_FLTAREA_LABEL" .. k, "CMFD_HSD_ANM_CHECKED", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_COLOR"}
        object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 3, 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 4, -math.rad(1)}, {"parameter_compare_with_number", 5, 1}, {"parameter_compare_with_number", 6, 0}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_COLORS.YELLOW}}
    end

    -- Green
    for k=1,25 do
        object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0,0}, HSI_Origin_Rot.name, nil, {" %6s"}, CMFD_FONT_G)
        object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_DIST", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_BRG", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_ID", "AVIONICS_HDG", "CMFD_HSD_FLTAREA_LABEL" .. k, "CMFD_HSD_ANM_CHECKED", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_COLOR"}
        object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 3, 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 4, -math.rad(1)}, {"parameter_compare_with_number", 5, 1}, {"parameter_compare_with_number", 6, 0}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_COLORS.GREEN}}
    end

    -- Purple
    for k=1,25 do
        object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0,0}, HSI_Origin_Rot.name, nil, {" %6s"}, CMFD_FONT_MAGENTA)
        object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_DIST", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_BRG", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_ID", "AVIONICS_HDG", "CMFD_HSD_FLTAREA_LABEL" .. k, "CMFD_HSD_ANM_CHECKED", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED", "CMFD_HSD_FLTAREA_LABEL" .. k .. "_COLOR"}
        object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 3, 0}, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, SCALE}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 4, -math.rad(1)}, {"parameter_compare_with_number", 5, 1}, {"parameter_compare_with_number", 6, 0}, {"parameter_compare_with_number", 7, 0}, {"parameter_in_range", 8, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}, {"parameter_compare_with_number", 9, 0}, {"parameter_compare_with_number", 10, CMFD_HSD_FLTAREA_COLORS.PURPLE}}
    end

-- Ownship
-- Piece of the texture. x1, y1, x2, y2: its corners, in pixels of the 600 x 800 page; cx, cy: pixel at the origin of the parent
local function add_texture(parent, x1, y1, x2, y2, cx, cy)
    local mesh_poly = CreateElement "ceTexPoly"
    mesh_poly.name = create_guid_string()
    mesh_poly.parent_element = parent
    mesh_poly.init_pos = {0, 0}
    mesh_poly.material = "cmfd_tex_eicas"
    mesh_poly.primitivetype = "triangles"
    local l, r, t, b = (x1 - cx) / 300, (x2 - cx) / 300, (cy - y1) / 300, (cy - y2) / 300
    mesh_poly.vertices = {{l, t}, {r, t}, {r, b}, {l, b}}
    mesh_poly.indices = default_box_indices
    mesh_poly.isvisible = true
    local u, v = 600 / 2048, 800 / 2048
    mesh_poly.tex_coords = {{u + x1 / 2048, v + y1 / 2048}, {u + x2 / 2048, v + y1 / 2048}, {u + x2 / 2048, v + y2 / 2048}, {u + x1 / 2048, v + y2 / 2048}}
    mesh_poly.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
    mesh_poly.controllers = {{"opacity_using_parameter", 0},{"parameter_in_range", 1, CMFD_HSD_FORMAT_IDS.HSD-1, CMFD_HSD_FORMAT_IDS.DCTL+1}}
    AddElementObject2(mesh_poly)
end
stroke_thickness, stroke_fuzziness = 0.5, 0.5
object = add_ownship(HSI_Origin.name)
object.vertices = {{0, 0.035}, {0, -0.075}, {-0.055, 0}, {0.055, 0}, {-0.025, -0.06}, {0.025, -0.06}}      -- smaller than on the phone, for the small rose
stroke_thickness, stroke_fuzziness = 0.5, 0.6
add_texture(page_root.name, 0, 600, 600, 630, 300, 400)

-- OSS Menus

local HW = 0.15
local HH = 0.04 * H2W_SCALE

-- HSD format

-- MAN/AUTO
object = addOSSText(1, "MAN", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- DL
object = addOSSText(3, "DL", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- Route
object = addOSSText(5, "", page_root.name, nil, nil, {"ROUTE\n%02.0f-", "%02.0f"})
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_ROUTE_FIRST", "CMFD_HSD_ROUTE_LAST"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}, {"text_using_parameter", 2, 0}, {"text_using_parameter", 3, 1}}

-- DEP/CTR
object = addOSSText(7, "D\nE\nP", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_DEP_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSText(7, "C\nT\nR", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_DEP_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 0}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- SYM
object = addOSSText(9, "S\nY\nM", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSStrokeBox(9,3, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_SYM_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- ANM
object = addOSSText(10, "A\nN\nM", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSStrokeBox(10,3, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_ANM_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- ROUT
object = addOSSText(11, "R\nO\nU\nT", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSStrokeBox(11,4, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_ROUT_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- CLR STRM
object = addOSSText(12, "CLR\nSTRM", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- BFI
object = addOSSText(14, "BFI", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSStrokeBox(14,1, nil, nil, nil, nil, 3)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_BFI_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- ALL/OFF
object = addOSSText(24, "ALL", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_ALL_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

object = addOSSText(24, "OFF", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_ALL_CHECKED", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 0}, {"parameter_compare_with_number", 2, CMFD_HSD_FORMAT_IDS.HSD}}

-- DEL
object = addOSSText(25, "D\nE\nL", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- ADHSI
object = addOSSText(26, "ADHSI", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.HSD}}

-- DL format

object = addOSSText(3, "DL", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}}

object = addOSSStrokeBox(3,1, nil, nil, nil, nil, 2)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}}

object = addOSSText(26, "SMTH", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}}

object = addOSSStrokeBox(26,1, nil, nil, nil, nil, 4)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_SMTH_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}, {"parameter_compare_with_number", 2, 1}}

object = addOSSText(27, "MODE", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_DL_MODE"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}, {"text_using_parameter", 2}}
object.formats = {"%s"}

object = addOSSText(28, "MSG", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}}

object = addOSSStrokeBox(28,1, nil, nil, nil, nil, 3)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_MSG_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DL}, {"parameter_compare_with_number", 2, 1}}

-- Route format

-- Route in use, new one and result
local function add_route_text(y, value, formats, params, controllers, font)
    object = addStrokeText(nil, value, CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0, y}, page_root.name, nil, formats, font)
    local element_params, all = {BRIGHT, "CMFD_HSD_FORMAT"}, {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}
    for _, param in ipairs(params) do element_params[#element_params + 1] = param end
    for _, controller in ipairs(controllers) do all[#all + 1] = controller end
    object.element_params, object.controllers = element_params, all
end
add_route_text(0.4, "", {"ROUTE %02.0f-", "%02.0f"}, {"CMFD_HSD_ROUTE_FIRST", "CMFD_HSD_ROUTE_LAST"}, {{"text_using_parameter", 2, 0}, {"text_using_parameter", 3, 1}}, CMFD_FONT_MAGENTA)
add_route_text(0.3, "ALL WAYPOINTS", nil, {"CMFD_HSD_ROUTE_SELECTED"}, {{"parameter_compare_with_number", 2, 0}}, CMFD_FONT_MAGENTA)
add_route_text(0.1, "", {"%s"}, {"CMFD_HSD_ROUTE_ENTRY"}, {{"text_using_parameter", 2, 0}}, CMFD_FONT_W)
add_route_text(0, "INVALID ROUTE", nil, {"CMFD_HSD_ROUTE_ERROR"}, {{"parameter_compare_with_number", 2, 1}}, CMFD_FONT_Y)

object = addOSSText(1, "HSD", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(2, "CLR", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(3, "ENT", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(7, "6", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(8, "7", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(9, "8", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(10, "9", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(11, "0", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(24, "5", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(25, "4", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(26, "3", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(27, "2", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

object = addOSSText(28, "1", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.ROUTE}}

-- DCTL format

object = addOSSText(25, "D\nE\nL", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSStrokeBox(25,3, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSText(7, "A\nR\nE\nA", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSStrokeBox(7,4, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_AREA_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}, {"parameter_compare_with_number", 2, 1}}

object = addOSSText(8, "W\nP", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSStrokeBox(8,2, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_WP_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}, {"parameter_compare_with_number", 2, 1}}

object = addOSSText(9, "I\nN\nT", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSStrokeBox(9,3, nil, nil, nil, nil, 1)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_INT_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}, {"parameter_compare_with_number", 2, 1}}

object = addOSSText(10, "STRM\n120`", page_root.name)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}}

object = addOSSStrokeBox(10,2, nil, nil, nil, nil, 4)
object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_HSD_FORMAT", "CMFD_HSD_STRM120_CHECKED"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, CMFD_HSD_FORMAT_IDS.DCTL}, {"parameter_compare_with_number", 2, 1}}