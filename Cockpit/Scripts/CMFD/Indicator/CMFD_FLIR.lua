dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")
dofile(LockOn_Options.script_path .. "Systems/CMFD/cmfd_text.lua")


dofile(LockOn_Options.script_path.."utils.lua")

local CMFDNumber=get_param_handle("CMFDNumber")
local CMFDNu = CMFDNumber:get()

local aspect = GetAspect()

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
page_root.element_params = {"CMFD"..CMFDNu.."Page"}
page_root.controllers = {{"parameter_compare_with_number",0,SUB_PAGE_ID.FLIR}}
default_parent      = page_root.name

local CMFD_FLIR_origin = addPlaceholder(nil, {0,0}, page_root.name)

local object

local CMFD_BRIGHT = "CMFD"..tostring(CMFDNu).."_BRIGHT"

-- FLIR Video

local FLIR_Video = addPlaceholder(nil, {0, aspect / 4}, page_root.name)
FLIR_Video.element_params = {"FLIR_STATUS"}
FLIR_Video.controllers = {{"parameter_compare_with_number", 0, 1, 1}}

-- The camera gives no picture while CMFDnFormat is a little under the number of this page: cmfds.lua
object = addTextureBox(nil, 2, 1.5, "CenterCenter", {0, 0}, FLIR_Video.name, nil, "render_target_"..string.format("%d",GetRenderTarget() + 1))
object.element_params = {"CMFD"..CMFDNu.."Format"}
object.controllers = {{"parameter_in_range", 0, SUB_PAGE_ID.FLIR - 0.02, SUB_PAGE_ID.FLIR + 0.02}}

-- The BRT rocker darkens the video with a black shade over it, under the symbols. The shade writes only colour: the video stays
-- opaque, or the lit surface of the display would show through. SYM does not change the video.
object = addFillBox(nil, 2, 1.5, "CenterCenter", {0, 0}, FLIR_Video.name, nil, "CMFD_IND_BLACK")
object.blend_mode = blend_mode.IBM_REGULAR_RGB_ONLY
object.additive_alpha = false
object.element_params = {"CMFD"..tostring(CMFDNu).."_SHADE"}
object.controllers = {{"opacity_using_parameter", 0}}


-- Elevation
for i = 30, -120, -30 do
    if i==0 then
        addStrokeText(nil, string.format("%i-", i), CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.79, 0.5 - (30-i) / 150 }, FLIR_Video.name, nil, nil, CMFD_FONT_W)
    else
        addStrokeText(nil, string.format("%+i-", i), CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.79, 0.5 - (30-i) / 150 }, FLIR_Video.name, nil, nil, CMFD_FONT_W)
    end
end
object = addFillArrow(nil, 0.05, 0.05, "LeftCenter", {-0.78, 0.3}, FLIR_Video.name, nil, CMFD_MATERIAL_WHITE)
object.element_params = {CMFD_BRIGHT, "FLIR_EL"}
object.controllers = {{"opacity_using_parameter", 0}, {"move_up_down_using_parameter", 1, GetScale() * 1/math.rad(150)}}

-- Azimuth
for i = -180, 180, 90 do
    if i==0 then
        addStrokeText(nil, string.format("|\n%i", i), CMFD_STRINGDEFS_DEF_X07, "CenterBottom", {0.6 * i/180, -0.75 }, FLIR_Video.name, nil, nil, CMFD_FONT_W)
    else
        addStrokeText(nil, string.format("|\n%+i", i), CMFD_STRINGDEFS_DEF_X07, "CenterBottom", {0.6 * i/180, -0.75 }, FLIR_Video.name, nil, nil, CMFD_FONT_W)
    end
end
object = addFillArrow(nil, 0.05, 0.05, "LeftCenter", {0, -0.62}, FLIR_Video.name, nil, CMFD_MATERIAL_WHITE)
object.init_rot = {90}
object.element_params = {CMFD_BRIGHT, "FLIR_AZ"}
object.controllers = {{"opacity_using_parameter", 0}, {"move_up_down_using_parameter", 1, -GetScale() * 0.6/math.pi}}

function flir_status_pos (i)
    return {-1 + 2 * i / 12, 0.005}
end

-- Top Bar. The black texts here and in the bottom bar do not dim: the white bar under them does, and they must stay readable on it
local FLIR_top_bar = addFillBox(nil, 2, 0.06, "CenterBottom", {0, 0.75}, FLIR_Video.name, nil, CMFD_MATERIAL_WHITE)

object = addStrokeText(nil, "HI/HI/EN", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(1), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_FILTER_STATUS, 0.5}}

object = addStrokeText(nil, "DAY/DCLT", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(2.7), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_SYMBOLOGY, 0.5}}

object = addStrokeText(nil, "AGN", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(4), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_GAIN, 0.5}}

object = addStrokeText(nil, "MOD", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(5), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_SCENE, 0.5}}

object = addStrokeText(nil, "TRK", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(6), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_TRACKER, 0.5}}

object = addStrokeText(nil, "INRPT", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(7), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_CURRENT_MODE, 0.5}}

object = addStrokeText(nil, "NRW", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(8), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_FOV, 0.5}}

object = addStrokeText(nil, "FRZ", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(9), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_FREEZE, 0.5}}

object = addStrokeText(nil, "WHT", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(10), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_POLARITY, 0.5}}

object = addStrokeText(nil, "RDY", CMFD_STRINGDEFS_DEF_X06, "CenterBottom", flir_status_pos(11), FLIR_top_bar.name, nil, nil, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_STATUS, 0.5}}

-- Bottom Bar
FLIR_bottom_bar = addFillBox(nil, 2, 0.06, "CenterBottom", {0, -0.81}, FLIR_Video.name, nil, CMFD_MATERIAL_WHITE)
object = addStrokeText(nil, "LAT N DD`MM.MM\' LON W DDD`MM.MM\'o", CMFD_STRINGDEFS_DEF_X05, "CenterBottom", flir_status_pos(2.75), FLIR_bottom_bar.name, nil, {"LAT %s/", "%s/", "%s"}, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"text_from_lua_function", CMFD_TEXT.FLIR_COORDS, 0.1}}

object = addStrokeText(nil, "-93.4oAZ", CMFD_STRINGDEFS_DEF_X05, "RightBottom", flir_status_pos(6.75), FLIR_bottom_bar.name, nil, {"%2.1f`AZ"}, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT, "FLIR_AZ_DEG"}
object.controllers = {{"text_using_parameter", 1, 0}}
object = addStrokeText(nil, "-93.4oAZ", CMFD_STRINGDEFS_DEF_X05, "RightBottom", flir_status_pos(8.25), FLIR_bottom_bar.name, nil, {"%2.1f`EL"}, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT, "FLIR_EL_DEG"}
object.controllers = {{"text_using_parameter", 1, 0}}
object = addStrokeText(nil, "DD-MM-YY HH:MM:SSL", CMFD_STRINGDEFS_DEF_X05, "RightBottom", flir_status_pos(11.5), FLIR_bottom_bar.name, nil, {"%s"}, CMFD_FONT_K)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"date_time"}}

-- Recticle
local FLIR_recticle = addPlaceholder(nil, {0, 0}, FLIR_Video.name)

local FLIR_recticle_NFOV = addPlaceholder(nil, {0, 0}, FLIR_recticle.name)
FLIR_recticle_NFOV.element_params = {"FLIR_FOV"}
FLIR_recticle_NFOV.controllers = {{"parameter_in_range", 0, 0, 2.5 * 0.02}, {"scale_using_parameter", 0, 1/0.004, 1}}

object = addStrokeLine(nil, 0.5, {0.0, 0.5}, 0,    FLIR_recticle_NFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {-0.5, 0}, 90,  FLIR_recticle_NFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0.0, -0.5}, 180, FLIR_recticle_NFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0.5, 0}, 270,  FLIR_recticle_NFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)

local FLIR_recticle_MFOV = addPlaceholder(nil, {0, 0}, FLIR_recticle.name)
FLIR_recticle_MFOV.element_params = {"FLIR_FOV"}
FLIR_recticle_MFOV.controllers = {{"parameter_in_range", 0, 2.5 * 0.02, 2.5 * 0.1}, {"scale_using_parameter", 0, 1/0.02, 1}}
object = addStrokeLine(nil, 0.5, {0, 0.5}, 0, FLIR_recticle_MFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.2, {0.1, 0.5}, 90, object.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {-0.5, 0}, 90, FLIR_recticle_MFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.2, {0.1, 0.5}, 90, object.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0, -0.5}, 180, FLIR_recticle_MFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.2, {0.1, 0.5}, 90, object.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0.5, 0}, -90, FLIR_recticle_MFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.2, {0.1, 0.5}, 90, object.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)

local FLIR_recticle_WFOV = addPlaceholder(nil, {0, 0}, FLIR_recticle.name)
FLIR_recticle_WFOV.element_params = {"FLIR_FOV"}
FLIR_recticle_WFOV.controllers = {{"parameter_in_range", 0, 2.5 * 0.1, 2.5 * math.pi}, {"scale_using_parameter", 0, 1/0.1, 1}}
object = addStrokeLine(nil, 0.5, {0, 0.5}, 0, FLIR_recticle_WFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {-0.5, 0}, 90, FLIR_recticle_WFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0, -0.5}, 180, FLIR_recticle_WFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
object = addStrokeLine(nil, 0.5, {0.5, 0}, -90, FLIR_recticle_WFOV.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)



-- Tracking INFO

-- FLIR format text
local FLIR_Info = addPlaceholder(nil, {0, -0.9}, CMFD_FLIR_origin.name)

-- FLIR_STATUS 0: no FLIR on the pylon or no power
for installed, msg in pairs({[0] = "FLIR NOT AVAILABLE", [1] = "FLIR OFF"}) do
    object = addStrokeText(nil, msg, CMFD_STRINGDEFS_DEF_X15, "CenterCenter", {0, 0}, CMFD_FLIR_origin.name)
    object.element_params = {CMFD_BRIGHT, "FLIR_STATUS", "FLIR_INSTALLED"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1, -1}, {"parameter_compare_with_number", 2, installed}}
end

-- 1, 2 and 3: the camera is starting (27 + 23 + 65 s in CockpitBase.dll), 5: ready
object = addStrokeText(nil, "FLIR COOLING\nPLEASE WAIT", CMFD_STRINGDEFS_DEF_X15, "CenterCenter", {0, aspect / 4 - 0.3}, CMFD_FLIR_origin.name, nil, nil, CMFD_FONT_Y)
object.element_params = {CMFD_BRIGHT, "FLIR_STATUS"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, 0.5, 4.5}}

local FLIR_Info_On = addPlaceholder(nil, {0, 0}, FLIR_Info.name)
object = addStrokeText(nil, "TARGET", CMFD_STRINGDEFS_DEF_X08, "LeftTop", {-0.5,0.25}, FLIR_Info_On.name)
object.element_params = {CMFD_BRIGHT, "FLIR_STATUS"}
object.controllers = { {"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1, 1}, {"text_from_lua_function", CMFD_TEXT.FLIR_TARGET, 0.5}}

-- OSS Menus

local HW = 0.15
local HH = 0.04 * H2W_SCALE

-- COMP
object = addOSSText(21, "COMP", page_root.name)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"opacity_using_parameter", 0}}

-- BRT/C
object = addOSSText(22, "BRT/C", page_root.name)
object.element_params = {CMFD_BRIGHT}
object.controllers = {{"opacity_using_parameter", 0}}

-- Controls (by Pipo). Hidden without the FLIR and during the laser code entry.
local FLIR_controls = addPlaceholder(nil, {0,0}, page_root.name)
FLIR_controls.element_params = {"FLIR_STATUS", "FLIR_LCODE_EDIT"}
FLIR_controls.controllers = {{"parameter_compare_with_number", 0, 1, 1}, {"parameter_compare_with_number", 1, 0}}

local function flir_oss(oss, value, param, format)
    object = addOSSText(oss, value, FLIR_controls.name)
    if param then
        object.formats = {format}
        object.element_params = {CMFD_BRIGHT, param}
        object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}
    end
end

local function flir_oss_box(oss, length, param, number, sign)
    object = addOSSStrokeBox(oss, 1, FLIR_controls.name, nil, nil, nil, length)
    object.element_params = {CMFD_BRIGHT, param}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, number, sign}}
end

flir_oss(1, "WIDE")
flir_oss(2, "NRW")
flir_oss(3, "POL")
flir_oss(4, "TRK")
flir_oss_box(4, 4, "FLIR_MODE")
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, 2.5, 5.5}}   -- 3, 4 and 5 are the track modes
flir_oss(5, "CAGE")
flir_oss_box(5, 5, "FLIR_CAGED", 1)
flir_oss(6, "LASR")
flir_oss_box(6, 5, "FLIR_LASER_ANY", 1)
flir_oss(11, "TYPE\nAREA", "FLIR_TRK_NAME", "TYPE\n%s")
flir_oss(10, "WPT\n01", "CMFD_NAV_FYT", "WPT\n%02.0f")
flir_oss_box(10, 4, "FLIR_LOOK_ON", 2)
flir_oss(13, "CODE\n1688", "FLIR_LASER_CODE", "CODE\n%04.0f")
flir_oss(14, "SLEW\nMED", "FLIR_SLEW_NAME", "SLEW\n%s")

object = addStrokeText(nil, "SR 10.0 NM", CMFD_STRINGDEFS_DEF_X08, "LeftTop", {0.1, 0.25}, FLIR_Info_On.name)
object.element_params = {CMFD_BRIGHT, "FLIR_STATUS", "FLIR_LCODE_EDIT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1, 1}, {"parameter_compare_with_number", 2, 0}, {"text_from_lua_function", CMFD_TEXT.FLIR_LASER, 0.1}}

object = addStrokeText(nil, "WPN 1688", CMFD_STRINGDEFS_DEF_X08, "LeftTop", {0.1, 0.05}, FLIR_Info_On.name, nil, nil, CMFD_FONT_Y)
object.element_params = {CMFD_BRIGHT, "FLIR_STATUS", "FLIR_LCODE_EDIT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1, 1}, {"parameter_compare_with_number", 2, 0}, {"text_from_lua_function", CMFD_TEXT.FLIR_WPN_CODE, 0.2}}

-- Laser message over the picture, LASER_MSG in Systems/CMFD/flir.lua
for number, msg in ipairs({
    {"LASER FIRING", CMFD_FONT_R},
    {"FLIR NOT READY", CMFD_FONT_Y},
    {"FLIR FAILED", CMFD_FONT_Y},
    {"LASER NOT READY", CMFD_FONT_Y},
    {"LASER OFF: CAGE", CMFD_FONT_Y},
    {"LASER OFF: LOOK", CMFD_FONT_Y},
    {"LASER STOPPED", CMFD_FONT_Y},
}) do
    object = addStrokeText(nil, msg[1], CMFD_STRINGDEFS_DEF_X15, "CenterCenter", {0, 0.6}, FLIR_Video.name, nil, nil, msg[2])
    object.element_params = {CMFD_BRIGHT, "FLIR_LASER_MSG"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, number}}
end

-- Look at waypoint message, LOOK_MSG in Systems/CMFD/flir.lua
for number, msg in ipairs({"NO WAYPOINT", "WPT NOT VISIBLE", "FLIR NOT READY"}) do
    object = addStrokeText(nil, msg, CMFD_STRINGDEFS_DEF_X15, "CenterCenter", {0, 0.45}, FLIR_Video.name, nil, nil, CMFD_FONT_Y)
    object.element_params = {CMFD_BRIGHT, "FLIR_LOOK_MSG"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, number}}
end

-- Laser code entry: same buttons as the number entry of the SMS and HSD formats. The picture stays on.
local FLIR_code = addPlaceholder(nil, {0,0}, page_root.name)
FLIR_code.element_params = {"FLIR_LCODE_EDIT"}
FLIR_code.controllers = {{"parameter_compare_with_number", 0, 1}}

for oss, value in pairs({[1] = "FLIR", [2] = "CLR", [3] = "ENT"}) do
    addOSSText(oss, value, FLIR_code.name)
end

for _, key in ipairs({{28, "1"}, {27, "2"}, {26, "3"}, {25, "4"}, {24, "5"}, {7, "6"}, {8, "7"}, {9, "8"}, {10, "9"}, {11, "0"}}) do
    -- the box helps to read the digit over the picture
    addOSSStrokeBox(key[1], 1.5, FLIR_code.name, nil, nil, nil, 1.4)
    addOSSText(key[1], key[2], FLIR_code.name)
end

object = addStrokeText(nil, "LASER CODE", CMFD_STRINGDEFS_DEF_X1, "LeftTop", {0.08, 0.28}, FLIR_Info.name)
object.element_params = {CMFD_BRIGHT, "FLIR_LCODE_EDIT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

object = addStrokeText(nil, "[____]", CMFD_STRINGDEFS_DEF_X15, "LeftTop", {0.08, 0.18}, FLIR_Info.name, nil, {"%s"})
object.element_params = {CMFD_BRIGHT, "FLIR_LCODE_EDIT", "FLIR_LCODE_TEXT", "FLIR_LCODE_BLINK"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"text_using_parameter", 2, 0}, {"parameter_compare_with_number", 3, 0}}

object = addStrokeText(nil, "1111-1788", CMFD_STRINGDEFS_DEF_X08, "LeftTop", {0.08, 0.04}, FLIR_Info.name)
object.element_params = {CMFD_BRIGHT, "FLIR_LCODE_EDIT"}
object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}
