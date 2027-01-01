dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")
dofile(LockOn_Options.script_path .. "Systems/avionics_api.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_MAP_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/Indicator/MAP_draw.lua")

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
page_root.controllers = {{"parameter_compare_with_number",0,SUB_PAGE_ID.ADHSI}}
default_parent      = page_root.name


local aspect = GetAspect()

local object

local BRIGHT = "CMFD"..tostring(CMFDNu).."_BRIGHT"

-- Piece of the texture. x1, y1, x2, y2: its corners, in pixels of the 600 x 800 page;
-- cx, cy: pixel at the origin of the parent; size: scale
local function add_texture(parent, x1, y1, x2, y2, cx, cy, size)
    local mesh_poly = CreateElement "ceTexPoly"
    mesh_poly.name = create_guid_string()
    mesh_poly.parent_element = parent
    mesh_poly.init_pos = {0, 0}
    mesh_poly.material = "cmfd_tex_eicas"
    mesh_poly.primitivetype = "triangles"
    local scale = (size or 1) / 300
    local l, r, t, b = (x1 - cx) * scale, (x2 - cx) * scale, (cy - y1) * scale, (cy - y2) * scale
    mesh_poly.vertices = {{l, t}, {r, t}, {r, b}, {l, b}}
    mesh_poly.indices = default_box_indices
    mesh_poly.isvisible = true
    local u = 600 / 2048
    mesh_poly.tex_coords = {{u + x1 / 2048, y1 / 2048}, {u + x2 / 2048, y1 / 2048}, {u + x2 / 2048, y2 / 2048}, {u + x1 / 2048, y2 / 2048}}
    mesh_poly.element_params = {BRIGHT}
    mesh_poly.controllers = {{"opacity_using_parameter", 0}}
    AddElementObject2(mesh_poly)
end

-- The same, without the thick aircraft of the texture: four pieces around it
local function add_texture_around_ownship(parent, x1, y1, x2, y2, cx, cy, size)
    local l, r, t, b = 260, 338, 565, 645
    add_texture(parent, x1, y1, x2, t, cx, cy, size)
    add_texture(parent, x1, t, l, b, cx, cy, size)
    add_texture(parent, r, t, x2, b, cx, cy, size)
    add_texture(parent, x1, b, x2, y2, cx, cy, size)
end

-- The page has three views (OSS 25): split, attitude only and map only. Each one is a branch of the page.
-- The elements have no names: a name must not repeat, here or in another page.
local function add_view(id, label)
    local view = addPlaceholder(nil, {0, 0}, page_root.name)
    view.element_params = {"CMFD"..tostring(CMFDNu).."_ADHSI_VIEW"}
    view.controllers = {{"parameter_compare_with_number", 0, id}}
    default_parent = view.name
    addOSSText(25, "VIEW\n" .. label, view.name)
end

local function add_heading()
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.02, 1.22}, nil, nil, {"%03.0f`"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_HDG"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}, {"parameter_in_range", 1, -0.05, 360.05}}
    object = addStrokeText(nil, "XXX", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.02, 1.22}, nil, nil, nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_HDG"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1}}
    object = addStrokeBox(nil, 0.16, 0.084, "CenterCenter", {-0.02, 1.22}, nil, nil, CMFD_MATERIAL_WHITE)
end

-- Attitude indicator and its data. ball_y: centre; size: scale; vv_x, vv_y: vertical speed scale
local function add_attitude(ball_y, size, vv_x, vv_y)
    stroke_thickness  = 1
    stroke_fuzziness  = 0.6
    -- MODE
    object = addStrokeText(nil, "EGI", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {-0.87, 0.63}, nil, nil,nil, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.EGI}}
    object = addStrokeText(nil, "VOR", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {-0.87, 0.63})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}}
    object = addStrokeText(nil, "GPS", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {-0.87, 0.63}, nil, nil,nil, CMFD_FONT_B)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.GPS}}
    object = addStrokeText(nil, "ILS", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {-0.87, 0.63}, nil, nil,nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}}

    -- Digital Speed
    object = addStrokeText(nil, "210", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.555, 1.09}, nil, nil, {"%03.0f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_IAS"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}
    object = addStrokeBox(nil, 0.144, 0.076, "CenterCenter", {0, 0}, object.name)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- Digital Altitude
    object = addStrokeText(nil, "5960", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.615, 1.09}, nil, nil, {"%5.0f'"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ALT"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}
    object = addStrokeBox(nil, 0.24, 0.076, "CenterCenter", {-0.01, 0}, object.name)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- RALT
    object = addStrokeText(nil, "RALT", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.667, 0.34})
    object = addStrokeText(nil, "9999", CMFD_STRINGDEFS_DEF_X08, "RightCenter", {0.95, 0.34}, nil, nil, {"%03.0f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_RALT"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}, {"parameter_in_range",1,-0.05,5005}}
    object = addStrokeText(nil, "XXXX", CMFD_STRINGDEFS_DEF_X08, "RightCenter", {0.95, 0.34})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_RALT"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number",1,-1}}

    -- VV
    object = addStrokeText(nil, "VV", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {0.877, 0.7}, nil, nil,nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeBox(nil, 0.147, 0.088, "CenterCenter", {0, 0}, object.name, nil, CMFD_MATERIAL_WHITE)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_VV"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- VV scale
    local vvScale500ftStep		    = 0.05
    local vvScaleLongTickLen		= 0.05
    local vvScaleShortTickLen		= 0.025
    local UnitsPerOneFeetPerMin		= 3 * vvScale500ftStep / 20000 -- don't know why

    local VVScale_origin = addPlaceholder(nil, {vv_x, vv_y})
    VVScale_origin.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_VV"}
    VVScale_origin.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number",1,1} }

    local VVScale_origin_indicator = addPlaceholder(nil, {0.17, 0}, VVScale_origin.name)
    VVScale_origin_indicator.element_params = {"ADHSI_VV_LIM"}
    VVScale_origin_indicator.controllers = {{"move_up_down_using_parameter", 0, UnitsPerOneFeetPerMin}}

    object = addFillArrowBox(nil, 0.224, 0.064, "CenterCenter", {0, 0}, VVScale_origin_indicator.name, nil, CMFD_MATERIAL_CYAN)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeText(nil, "VV", CMFD_STRINGDEFS_DEF_X06, "CenterCenter", {0, 0}, VVScale_origin_indicator.name, nil,{" %+4.0f"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_VV"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}


    addStrokeLine(nil, vvScaleLongTickLen, {0, 0}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleLongTickLen, {0, 2*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleLongTickLen, {0, 4*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleLongTickLen, {0, -2*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleLongTickLen, {0, -4*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)

    addStrokeLine(nil, vvScaleShortTickLen, {0, vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleShortTickLen, {0, 3*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleShortTickLen, {0, -vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)
    addStrokeLine(nil, vvScaleShortTickLen, {0, -3*vvScale500ftStep}, -90, VVScale_origin.name, nil, nil, nil, nil, CMFD_MATERIAL_WHITE)

    addStrokeText(nil, "0", CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.01, 0}, VVScale_origin.name, nil, nil, CMFD_FONT_W)
    addStrokeText(nil, "1", CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.01, 2*vvScale500ftStep}, VVScale_origin.name, nil, nil, CMFD_FONT_W)
    addStrokeText(nil, "2", CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.01, 4*vvScale500ftStep}, VVScale_origin.name, nil, nil, CMFD_FONT_W)
    addStrokeText(nil, "-1", CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.01, -2*vvScale500ftStep}, VVScale_origin.name, nil, nil, CMFD_FONT_W)
    addStrokeText(nil, "-2", CMFD_STRINGDEFS_DEF_X07, "RightCenter", {-0.01, -4*vvScale500ftStep}, VVScale_origin.name, nil, nil, CMFD_FONT_W)


    -- DA
    object = addStrokeText(nil, "DA", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.735, 0.965}, nil, nil,{"DA %5.0f"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "UFCP_DA"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}

    -- DH
    object = addStrokeText(nil, "DA", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.735, 0.21}, nil, nil,{"DH %5.0f"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "UFCP_DH"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}


    -- Digital Heading
    add_heading()


    -- AP
    object = addStrokeText(nil, "AP", CMFD_STRINGDEFS_DEF_X1, "CenterCenter", {-0.865, 0.858})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP ROL
    object = addStrokeText(nil, "ROL", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.552, 1.226})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_ROL"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP HDG
    object = addStrokeText(nil, "HDG", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.552, 1.226})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_HDG"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP PIT
    object = addStrokeText(nil, "PIT", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.563, 1.226})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_PIT"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP ALT
    object = addStrokeText(nil, "ALT", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.563, 1.226})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_ALT"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP NAV
    object = addStrokeText(nil, "NAV", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.714, 1.226}, nil, nil, nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_NAV"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP LOC
    object = addStrokeText(nil, "LOC", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.714, 1.226}, nil, nil, nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_LOC"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP GS
    object = addStrokeText(nil, "GS", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.715, 1.226}, nil, nil, nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_AP_GS"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- AP BCN
    object = addStrokeText(nil, "BCN", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.785, 0.251})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_BCN"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    object = addStrokeCircle(nil,0.05 , {-0.62, 0.245})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_BCN"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    object = addStrokeText(nil, "H", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.62, 0.245})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_BCN_H"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    object = addStrokeText(nil, "L", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.62, 0.245})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_BCN_L"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}

    -- Attitude indicator
    -- Pitch Ladder (PL)
    local PL_pitch_line_width			= 0.2 * size
    local PL_pitch_line_step			= 0.015 * size

    local AD_origin = addPlaceholder(nil, {-0.02, ball_y})

    object = addStrokeCircleBox(nil, 0.52 * size, {0,-0.1 * size}, AD_origin.name, nil, {math.rad(45),math.rad(135)}, nil, nil, nil, CMFD_MATERIAL_WHITE)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object.h_clip_relation = h_clip_relations.REWRITE_LEVEL


    object = addMeshCircleBox(nil, 0.519 * size , {0,-0.1 * size}, AD_origin.name, nil, {math.rad(45),math.rad(135)}, nil, nil, nil, CMFD_MATERIAL_WHITE)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object.isvisible = false
    object.h_clip_relation = h_clip_relations.INCREASE_IF_LEVEL

    local PL_origin = addPlaceholder(nil, {0, 0}, AD_origin.name)
    PL_origin.element_params = {"ADHSI_ROLL", "ADHSI_PITCH"}
    PL_origin.controllers = {{"rotate_using_parameter",0, 1 }, {"move_up_down_using_parameter",1,-PL_pitch_line_step*4.15} }

    -- Ground and sky: opaque, one of each for each step of the BRT rocker. SYM does not change them.
    for step = 0, CMFD_BRT_STEPS do
        for side, material in pairs({[-1] = CMFD_MATERIAL_GRND, [1] = CMFD_MATERIAL_SKY}) do
            object = addFillBox(nil, 6*PL_pitch_line_width, 120 * PL_pitch_line_step, "CenterCenter", {0, side*60*PL_pitch_line_step}, PL_origin.name, nil, cmfd_dimmed_material(material, step))
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRT_STEP"}
            object.controllers = {{"parameter_compare_with_number", 0, step}}
            setClipLevel(object, 1)
        end
    end

    -- The black marks lie on the sky and the ground, which only follow BRT: they only follow SYM, to keep their contrast
    local function set_mark(mark, material)
        setClipLevel(mark, 1)
        if material == "CMFD_IND_BLACK" then mark.element_params = {"CMFD"..tostring(CMFDNu).."_SYM"} end
    end

    -- -85 to +85 degrees
    local counterBegin = -110
    local counterEnd   = -counterBegin
    for i = counterBegin, counterEnd, 5 do
        local material = "CMFD_IND_WHITE" 
        local font = CMFD_FONT_W
        if i <  0 then 
            material = "CMFD_IND_BLACK"
            font = CMFD_FONT_K
        end
    if i % 10 == 5 then 
            object = addStrokeLine(nil, PL_pitch_line_width/2, {-PL_pitch_line_width/4, i * PL_pitch_line_step},  -90, PL_origin.name, nil, nil, nil, nil, material)
            set_mark(object, material)
        else 
            if i ~= 0 and i ~= 90 and i ~= -90 then 
                local text = math.abs(i)
                if text > 90 then text = 90 - text % 90 end
                object = addStrokeLine(nil, PL_pitch_line_width, {-PL_pitch_line_width/2, i * PL_pitch_line_step},  -90, PL_origin.name, nil, nil, nil, nil, material) 	
                set_mark(object, material)
                object = addStrokeText(nil, text, CMFD_STRINGDEFS_DEF_X07, "CenterCenter", {-PL_pitch_line_width / 1.4, i * PL_pitch_line_step}, PL_origin.name, nil, "%2.0f", font)
                set_mark(object, material)
                if i > 90 or i < -90 then object.init_rot = {180} end
                object = addStrokeText(nil, text, CMFD_STRINGDEFS_DEF_X07, "CenterCenter", {PL_pitch_line_width / 1.4, i * PL_pitch_line_step}, PL_origin.name, nil, "%2.0f", font)
                set_mark(object, material)
                if i > 90 or i < -90 then object.init_rot = {180} end
            elseif i == 0 then 
                object = addStrokeLine(nil, 6 * PL_pitch_line_width, {-PL_pitch_line_width*3, i * PL_pitch_line_step},  -90, PL_origin.name, nil, nil, nil, nil, material) 	
                set_mark(object, material)
            end
        end
    end
    object = addStrokeCircle(nil, 2 * PL_pitch_line_step, {0, -90 * PL_pitch_line_step}, PL_origin.name, nil, nil, nil, nil, nil,  CMFD_MATERIAL_DARK)
    set_mark(object, "CMFD_IND_BLACK")


    -- Roll indicator
    local ADHSI_AD_RI_Scale_origin = addPlaceholder(nil, {0,-0.1 * size}, AD_origin.name)
    ADHSI_AD_RI_Scale_origin.element_params = {"ADHSI_ROLL"}
    ADHSI_AD_RI_Scale_origin.controllers = {{"rotate_using_parameter",0, 1 }}
    object = addFillBox(nil, 0.02, 0.08, "CenterCenter", {0, 0.51 * size}, ADHSI_AD_RI_Scale_origin.name, nil, "CMFD_IND_BLACK")
    object.vertices = {{-0.01, 0}, {0.01, 0}, {0,-0.06}}
    object.indices = {0, 1, 2}
    set_mark(object, "CMFD_IND_BLACK")
    local angles = {10, 20, 30, 45, 60}
    local tracewidth
    for i=1, #angles do
        local angle = angles[i]
        if angle == 30 or angle == 60 then tracewidth = 0.08 else tracewidth = 0.04 end
        object = addStrokeLine(nil, tracewidth, {0.51 * size * math.cos(math.rad(angle+90)), 0.51 * size * math.sin(math.rad(angle+90))}, 180+angle,  ADHSI_AD_RI_Scale_origin.name,nil, nil, nil, nil, "CMFD_IND_BLACK")
        set_mark(object, "CMFD_IND_BLACK")
        object = addStrokeLine(nil, tracewidth, {0.51 * size * math.cos(math.rad(-angle+90)), 0.51 * size * math.sin(math.rad(-angle+90))}, 180-angle,  ADHSI_AD_RI_Scale_origin.name,nil, nil, nil, nil, "CMFD_IND_BLACK")
        set_mark(object, "CMFD_IND_BLACK")

    end



    -- TURN RATE
    object = addMesh(nil, nil, nil, {-0.02 - 0.01 * size, ball_y - 1.15 * size}, "triangles", nil , nil, "CMFD_IND_WHITE")
    SetCircleMeshStartEnd(object, 0.61 * size, 0.58 * size, 90-7.5/2, 7.5)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_TURN_RATE", "ADHSI_TURN_RATE_ON"}
    object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 1, 1}, {"parameter_compare_with_number", 2, 1}}



end

-- Horizontal situation. hsi_y: centre; HSI_radius: compass rose; data_y: height of the navigation data
local function add_situation(hsi_y, HSI_radius, data_y)
    local size = HSI_radius / CMFD_MAP.SPLIT_RADIUS
    ------------------- HSI
    stroke_thickness  = 0.25 --0.25
    stroke_fuzziness  = 0.3
    local HSI_tick_lenght = 0.035

    local HSI_Origin = addPlaceholder(nil, {-0.0026, hsi_y})
    local HSI_Origin_Rot = addPlaceholder(nil, {0,0}, HSI_Origin.name)
    HSI_Origin_Rot.element_params = {"AVIONICS_HDG"}
    HSI_Origin_Rot.controllers = {{"rotate_using_parameter", 0, math.rad(1)}}

    for i = 0, 350, 10 do
        if i % 30 ~= 0 then
            object = addStrokeLine(nil, HSI_tick_lenght, {HSI_radius * math.sin(math.rad(i)), HSI_radius * math.cos(math.rad(i))}, -i, HSI_Origin_Rot.name, nil, nil, nil, nil, "CMFD_IND_WHITE")
        else
            local text
            if i == 0 then text = "N"
            elseif i == 90 then text = "E"
            elseif i == 180 then text = "S"
            elseif i == 270 then text = "W"
            else text = string.format("%02.0f", i/10)
            end
            object = addStrokeText(nil, text, CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {(HSI_radius+HSI_tick_lenght/2) * math.sin(math.rad(i)), (HSI_radius+HSI_tick_lenght/2) * math.cos(math.rad(i))}, HSI_Origin_Rot.name, nil, {"%s"},CMFD_FONT_W)
            object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_HDG"}
            object.controllers = {{"opacity_using_parameter", 0}, {"rotate_using_parameter", 1, -math.rad(1)}}
        end
    end
    -- COURSE BOX
    stroke_thickness  = 0.5 --0.25
    stroke_fuzziness  = 0.6
    object = addStrokeBox(nil, 0.1755, 0.1855, "CenterCenter", {0.64, -0.95})
    object = addStrokeText(nil, "CRS\n057`", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0,0}, object.name, nil, {"CRS\n%03.0f`"},CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_COURSE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}

    -- DTK
    object = addStrokeText(nil, "DTK\n270`\n27.5", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.892,-0.95}, nil, nil, {"DTK\n%03.0f`\n", "%2.1f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_DTK_HDG", "ADHSI_DTK_DIST"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range",1 , -0.05, 360.05}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 2, 1}}

    object = addStrokeText(nil, "DTK\nXXX`\nX.X", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.892,-0.95})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_DTK_HDG", "ADHSI_DTK_DIST"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1} }

    object = addStrokeBox(nil, 0.1755, 0.1855, "CenterCenter", {0.892,-0.95})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}


    -- RAD SEL
    object = addStrokeText(nil, "RAD\n20", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.877, -0.560}, nil, nil, {"RAD\n%3.0f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_RAD_SEL"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}

    -- HDG SEL
    object = addStrokeText(nil, "HDG\n057", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {0.895, -0.560}, nil, nil, {"HDG\n%03.0f"},CMFD_FONT_CYAN)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_HDG_SEL"}
    object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_HDG_SEL_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_HDG_SEL_Origin.element_params = {"ADHSI_HDG_SEL"}
    HSI_HDG_SEL_Origin.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}}
    object = addStrokeBox(nil, 0.06, 0.045, "CenterCenter", {0,HSI_radius + 3* HSI_tick_lenght}, HSI_HDG_SEL_Origin.name, nil, "CMFD_IND_CYAN")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeLine(nil, 0.045, {0, -0.0225} , 0 , object.name, nil, nil, nil, nil, "CMFD_IND_CYAN")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- VOR Arrouw
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_VOR_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_VOR_Origin.element_params = {"ADHSI_VOR_HDG", "AVIONICS_ANS_MODE"}
    HSI_VOR_Origin.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}, {"parameter_in_range",0,-0.05, 360.05}, {"parameter_in_range", 1, AVIONICS_ANS_MODE_IDS.EGI - 0.05, AVIONICS_ANS_MODE_IDS.GPS + 0.05}}
    object = addStrokeBox(nil, 0.02, 0.04, "CenterCenter", {0,-HSI_radius + 2* HSI_tick_lenght}, HSI_VOR_Origin.name)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeBox(nil, 0.03, 0.03, "CenterCenter", {0,HSI_radius - 2* HSI_tick_lenght}, HSI_VOR_Origin.name)
    object.init_rot = {45}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- VOR No Signal
    local HSI_VOR_RED_Origin = addPlaceholder(nil, {0,0}, HSI_Origin.name)
    HSI_VOR_RED_Origin.element_params = {"ADHSI_VOR_HDG", "AVIONICS_ANS_MODE"}
    HSI_VOR_RED_Origin.controllers = {{"parameter_compare_with_number",0, -1}, {"parameter_in_range", 1, AVIONICS_ANS_MODE_IDS.EGI - 0.05, AVIONICS_ANS_MODE_IDS.GPS + 0.05}}
    HSI_VOR_RED_Origin.init_rot = {-90}
    object = addStrokeBox(nil, 0.02, 0.04, "CenterCenter", {0,-HSI_radius + 2* HSI_tick_lenght}, HSI_VOR_RED_Origin.name, nil, "CMFD_IND_RED")
    object = addStrokeBox(nil, 0.03, 0.03, "CenterCenter", {0,HSI_radius - 2* HSI_tick_lenght}, HSI_VOR_RED_Origin.name, nil,  "CMFD_IND_RED")
    object.init_rot = {45}


    -- VOR DATA Indicator
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y}, nil, nil, {"VOR\n", "%03.0f`\n", "%2.1f\n", "%02.0f:", "%02.0f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_VOR_HDG", "ADHSI_VOR_DIST", "ADHSI_VOR_MIN", "ADHSI_VOR_SEC", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 360.05}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 1, 1}, {"text_using_parameter", 2, 2}, {"text_using_parameter", 3, 3}, {"text_using_parameter", 4, 4}, {"parameter_in_range", 5, AVIONICS_ANS_MODE_IDS.EGI - 0.05, AVIONICS_ANS_MODE_IDS.VOR + 0.05}}

    object = addStrokeText(nil, "VOR\nXXX`\nX.X\nXX:XX", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_VOR_HDG", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1},  {"parameter_in_range", 2, AVIONICS_ANS_MODE_IDS.EGI - 0.05, AVIONICS_ANS_MODE_IDS.VOR + 0.05}}

    -- GPS Arrow
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_GPS_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_GPS_Origin.element_params = {"ADHSI_GPS_HDG", "AVIONICS_ANS_MODE"}
    HSI_GPS_Origin.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}, {"parameter_in_range",0 , -0.05, 360.05}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.GPS}}
    object = addStrokeBox(nil, 0.02, 0.04, "CenterCenter", {0,-HSI_radius + 2* HSI_tick_lenght}, HSI_GPS_Origin.name, nil, "CMFD_IND_BLUE")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeBox(nil, 0.03, 0.03, "CenterCenter", {0,HSI_radius - 2* HSI_tick_lenght}, HSI_GPS_Origin.name, nil, "CMFD_IND_BLUE")
    object.init_rot = {45}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- GPS DATA Indicator
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y}, nil, nil, {"GPS\n", "%03.0f`\n", "%2.1f\n", "%02.0f:", "%02.0f"}, CMFD_FONT_B)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_GPS_HDG", "ADHSI_GPS_DIST", "ADHSI_GPS_MIN", "ADHSI_GPS_SEC", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 360.05}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 1, 1}, {"text_using_parameter", 2, 2}, {"text_using_parameter", 3, 3}, {"text_using_parameter", 4, 4}, {"parameter_compare_with_number", 5, AVIONICS_ANS_MODE_IDS.GPS}}
    object = addStrokeText(nil, "GPS\nXXX`\nX.XX\nXX:XX", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y}, nil, nil, nil, CMFD_FONT_B)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_GPS_HDG", "ADHSI_GPS_DIST", "ADHSI_GPS_MIN", "ADHSI_GPS_SEC", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1}, {"text_using_parameter", 1, 0}, {"text_using_parameter", 1, 1}, {"text_using_parameter", 2, 2}, {"text_using_parameter", 3, 3}, {"text_using_parameter", 4, 4}, {"parameter_compare_with_number", 5, AVIONICS_ANS_MODE_IDS.GPS}}


    -- COURSE Arrouw
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_COURSE_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_COURSE_Origin.element_params = {"ADHSI_COURSE"}
    HSI_COURSE_Origin.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}, {"parameter_in_range",0,-0.05, 360.05}}
    object = addFillBox(nil, 0.02, 0.12, "CenterCenter", {0,-0.37 * size}, HSI_COURSE_Origin.name, nil, "CMFD_IND_WHITE")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addFillBox(nil, 0.02, 0.12, "CenterCenter", {0,0.37 * size}, HSI_COURSE_Origin.name, nil, "CMFD_IND_WHITE")
    object.vertices = {{0,0.06}, {0.03, 0.01}, {0.01, 0.018}, {0.01,-0.06}, {-0.01, -0.06}, {-0.01, 0.018}, {-0.03, 0.01}}
    object.indices = {0, 1, 2,  0, 2, 3,  0, 3, 4,  0,4,5, 0,5,6}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addFillBox(nil, 0.02, 0.12, "CenterCenter", {0,0.2 * size}, HSI_COURSE_Origin.name, nil, "CMFD_IND_WHITE")
    object.vertices = {{0,0.06}, {0.03, -0.07}, {-0.03, -0.07}}
    object.indices = {0, 1, 2}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_COURSE_TO"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}
    object = addFillBox(nil, 0.02, 0.12, "CenterCenter", {0,-0.2 * size}, HSI_COURSE_Origin.name, nil, "CMFD_IND_WHITE")
    object.vertices = {{0,0.06}, {0.03, -0.07}, {-0.03, -0.07}}
    object.indices = {0, 1, 2}
    object.init_rot = {180}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_COURSE_TO"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1}}
    -- CDI
    object = addFillBox(nil, 0.02, 0.6 * size, "CenterCenter", {0,0}, HSI_COURSE_Origin.name, nil, "CMFD_IND_WHITE")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_CDI_SHOW", "ADHSI_CDI", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"move_left_right_using_parameter", 2, 1},
                            {"change_color_when_parameter_equal_to_number", 3, AVIONICS_ANS_MODE_IDS.EGI, 1,0,1},
                            {"change_color_when_parameter_equal_to_number", 3, AVIONICS_ANS_MODE_IDS.VOR, 0,1,0},
                            {"change_color_when_parameter_equal_to_number", 3, AVIONICS_ANS_MODE_IDS.GPS, 0,0,1},
                         }

    stroke_thickness  = 0.5 --0.25
    stroke_fuzziness  = 0.6

    object = addStrokeText(nil, "CDI", CMFD_STRINGDEFS_DEF_X08, "CenterCenter", {-0.877,-0.95})
    object = addStrokeBox(nil, 0.12, 0.07, "CenterCenter", {0,0}, object.name)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_CDI_SHOW"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}}


    -- FYT DTK Arrow
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_FYT_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_FYT_Origin.element_params = {"CMFD_NAV_FYT_VALID", "CMFD_NAV_FYT_DTK_BRG", "AVIONICS_ANS_MODE"}
    HSI_FYT_Origin.controllers = {{"rotate_using_parameter", 1, -math.rad(1)}, {"parameter_compare_with_number", 0, 1}, {"parameter_in_range", 2, AVIONICS_ANS_MODE_IDS.EGI-0.05, AVIONICS_ANS_MODE_IDS.GPS + 0.05}}
    object = addStrokeBox(nil, 0.03, 0.05, "CenterCenter", {0,-HSI_radius - 2.3* HSI_tick_lenght}, HSI_FYT_Origin.name, nil, "CMFD_IND_MAGENTA")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}
    object = addStrokeBox(nil, 0.02, 0.12, "CenterCenter", {0,HSI_radius + 2.3* HSI_tick_lenght}, HSI_FYT_Origin.name, nil, "CMFD_IND_MAGENTA")
    object.vertices = {{0,0.07}, {0.035, 0.02}, {0.015, 0.02}, {0.015,0}, {-0.015, 0}, {-0.015, 0.02}, {-0.035, 0.02}}
    object.indices = {0,1, 1,2, 2,3, 3,4, 4,5, 5,6, 6,0}
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT"}
    object.controllers = {{"opacity_using_parameter", 0}}

    -- FYT Point

    -- Outer purple circle outline
    object = addStrokeCircle(nil, 0.03, {0,0}, HSI_FYT_Origin.name, nil, nil, 0.5, 0.5, false, "CMFD_IND_MAGENTA")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_FYT_DTK_DIST"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 1.299999}, {"move_up_down_using_parameter", 1, GetScale() * HSI_radius}}
    object.thickness = 0.01

    -- Inner purple circle fill
    object = addMesh(nil, nil, nil, {0,0}, "triangles", HSI_FYT_Origin.name, nil, "CMFD_IND_MAGENTA")
    object = SetMeshCircle(object, 0.02, 10)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_FYT_DTK_DIST"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 1.299999}, {"move_up_down_using_parameter", 1, GetScale() * HSI_radius}}

    -- No DTK text
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0,0}, HSI_FYT_Origin.name, nil, {" %02.0f"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT", "CMFD_NAV_FYT_DTK_BRG", "AVIONICS_HDG", "ADHSI_FYT_DTK_DIST", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 5, 0}, {"text_using_parameter", 1, 0}, {"move_up_down_using_parameter", 4, GetScale() * HSI_radius}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)}, }

    -- DTK text
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0,0}, HSI_FYT_Origin.name, nil, {" D"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT", "CMFD_NAV_FYT_DTK_BRG", "AVIONICS_HDG", "ADHSI_FYT_DTK_DIST", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 5, 1}, {"text_using_parameter", 1, 0}, {"move_up_down_using_parameter", 4, GetScale() * HSI_radius}, {"rotate_using_parameter", 2, math.rad(1)}, {"rotate_using_parameter", 3, -math.rad(1)}, }

    object = addStrokeCircle(nil, 0.02, {0, 1.3 * HSI_radius}, HSI_FYT_Origin.name, nil, nil, 0.5, 0.5, true, "CMFD_IND_MAGENTA")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_FYT_DTK_DIST"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, 1.299999, 10}}
    object.thickness = 0.05

    -- FYT DATA
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0.412,data_y}, nil, nil, {"FT %02.0f\n", "%03.0f`\n", "%2.1f\n", "%02.0f:", "%02.0f"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT_VALID", "CMFD_NAV_FYT", "CMFD_NAV_FYT_DTK_BRG_TEXT", "CMFD_NAV_FYT_DTK_DIST", "CMFD_NAV_FYT_DTK_MINS", "CMFD_NAV_FYT_DTK_SECS", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 7, 0}, {"text_using_parameter", 2, 0}, {"text_using_parameter", 3, 1}, {"text_using_parameter", 4, 2}, {"text_using_parameter", 5, 3}, {"text_using_parameter", 6, 4}}
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0.412,data_y}, nil, nil, {"FT %02.0f\nXXX`\nX.X\nXX:XX"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT_VALID", "CMFD_NAV_FYT", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -0}, {"parameter_compare_with_number", 3, 0}, {"text_using_parameter", 2, 0}}

    -- DTK DATA
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0.412,data_y}, nil, nil, {"D- %02.0f\n","%03.0f`\n", "%2.1f\n", "%02.0f:", "%02.0f"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT_VALID", "CMFD_NAV_FYT", "CMFD_NAV_FYT_DTK_BRG_TEXT", "CMFD_NAV_FYT_DTK_DIST", "CMFD_NAV_FYT_DTK_MINS", "CMFD_NAV_FYT_DTK_SECS", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 1}, {"parameter_compare_with_number", 7, 1}, {"text_using_parameter", 2, 0}, {"text_using_parameter", 3, 1}, {"text_using_parameter", 4, 2}, {"text_using_parameter", 5, 3}, {"text_using_parameter", 6, 4}}
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {0.412,data_y}, nil, nil, {"D- %02.0f\nXXX`\nX.X\nXX:XX"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "CMFD_NAV_FYT_VALID", "CMFD_NAV_FYT", "ADHSI_DTK"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 0}, {"parameter_compare_with_number", 3, 1}, {"text_using_parameter", 2, 0}}


    -- ADF
    stroke_thickness  = 1.5 --0.25
    stroke_fuzziness  = 0.6
    local HSI_ADF_Origin = addPlaceholder(nil, {0,0}, HSI_Origin_Rot.name)
    HSI_ADF_Origin.element_params = {"ADHSI_ADF_HDG"}
    HSI_ADF_Origin.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}, {"parameter_in_range",0 , -0.05, 360.05}}
    object = addStrokeBox(nil, 0.025, 0.045, "CenterCenter", {0,-HSI_radius - 2.3* HSI_tick_lenght}, HSI_ADF_Origin.name, nil, "CMFD_IND_YELLOW")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}}
    object = addStrokeText(nil, "A", CMFD_STRINGDEFS_DEF_X1 , "CenterCenter", {0,HSI_radius + 2.3* HSI_tick_lenght}, HSI_ADF_Origin.name, nil, nil, CMFD_FONT_Y)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}}
    object = addStrokeBox(nil, 0.025, 0.045, "CenterCenter", {0,-HSI_radius - 2.3* HSI_tick_lenght}, HSI_ADF_Origin.name, nil, "CMFD_IND_YELLOW")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}}
    object = addStrokeText(nil, "A", CMFD_STRINGDEFS_DEF_X1 , "CenterCenter", {0,HSI_radius + 2.3* HSI_tick_lenght}, HSI_ADF_Origin.name, nil, nil, CMFD_FONT_Y)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}}
    -- object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.25, data_y}, nil, nil, {"ADF\n%03.0f`\n\n"}, CMFD_FONT_Y)
    -- object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "ADHSI_ADF_HDG", "AVIONICS_ANS_MODE"}
    -- object.controllers = {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}, {"parameter_in_range",1 , -0.05, 360.05}, {"change_color_when_parameter_equal_to_number", 2, AVIONICS_ANS_MODE_IDS.GPS, 0, 0, 0, 0}, {"parameter_in_range", 2, AVIONICS_ANS_MODE_IDS.VOR-0.05, AVIONICS_ANS_MODE_IDS.ILS+0.05}}

    -- ADF No Signal
    local HSI_ADF_RED_Origin = addPlaceholder(nil, {0,0}, HSI_Origin.name)
    HSI_ADF_RED_Origin.element_params = {"ADHSI_ADF_HDG"}
    HSI_ADF_RED_Origin.controllers = {{"parameter_compare_with_number",0, -1}}
    HSI_ADF_RED_Origin.init_rot = {-90}
    object = addStrokeBox(nil, 0.025, 0.045, "CenterCenter", {0,-HSI_radius - 2.3* HSI_tick_lenght}, HSI_ADF_RED_Origin.name, nil, "CMFD_IND_RED")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}}
    object = addStrokeText(nil, "A", CMFD_STRINGDEFS_DEF_X1 , "CenterCenter", {0,HSI_radius + 2.3* HSI_tick_lenght}, HSI_ADF_RED_Origin.name, nil, nil, CMFD_FONT_R)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}}
    object = addStrokeBox(nil, 0.025, 0.045, "CenterCenter", {0,-HSI_radius - 2.3* HSI_tick_lenght}, HSI_ADF_RED_Origin.name, nil, "CMFD_IND_RED")
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}}
    object = addStrokeText(nil, "A", CMFD_STRINGDEFS_DEF_X1 , "CenterCenter", {0,HSI_radius + 2.3* HSI_tick_lenght}, HSI_ADF_RED_Origin.name, nil, nil, CMFD_FONT_R)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}}


    -- MODE
    object = addStrokeText(nil, "EGI", CMFD_STRINGDEFS_DEF_X07, "LeftCenter", {-0.965, data_y}, nil, nil,{"EGI\n%02.0f"}, CMFD_FONT_MAGENTA)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE", "ADHSI_FYT_DTK_NUMBER"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.EGI}, {"text_using_parameter", 2,0}}
    object = addStrokeText(nil, "VOR", CMFD_STRINGDEFS_DEF_X07, "LeftCenter", {-0.965, data_y}, nil, nil, {"VOR\n%06.2f"})
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE", "ADHSI_VOR_FREQ"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.VOR}, {"text_using_parameter", 2,0}}
    object = addStrokeText(nil, "GPS", CMFD_STRINGDEFS_DEF_X07, "LeftCenter", {-0.965, data_y}, nil, nil,{"GPS\n%s"}, CMFD_FONT_B)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE", "ADHSI_GPS_NAME"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.GPS}, {"text_using_parameter", 2,0}}
    object = addStrokeText(nil, "ILS", CMFD_STRINGDEFS_DEF_X07, "LeftCenter", {-0.965, data_y}, nil, nil,{"ILS\n%06.2f"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT", "AVIONICS_ANS_MODE", "ADHSI_ILS_FREQ"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, AVIONICS_ANS_MODE_IDS.ILS}, {"text_using_parameter", 2,0}}

    stroke_thickness, stroke_fuzziness = 0.5, 0.5
    add_ownship(HSI_Origin.name)

    -- DME DATA Indicator
    object = addStrokeText(nil, "", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y}, nil, nil, {"DME\n%2.1f\n", "%02.0f:", "%02.0f\n"}, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_VOR_HDG", "ADHSI_VOR_DIST", "ADHSI_VOR_MIN", "ADHSI_VOR_SEC", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_in_range", 1, -0.05, 360.05}, {"parameter_compare_with_number", 5, AVIONICS_ANS_MODE_IDS.ILS}, {"text_using_parameter", 2, 0}, {"text_using_parameter", 3, 1}, {"text_using_parameter", 4, 2}}
    object = addStrokeText(nil, "DME\nX.X\nXX:XX\n", CMFD_STRINGDEFS_DEF_X08, "LeftCenter", {-0.6, data_y}, nil, nil, nil, CMFD_FONT_W)
    object.element_params = {"CMFD"..tostring(CMFDNu).."_BRIGHT",  "ADHSI_VOR_HDG", "AVIONICS_ANS_MODE"}
    object.controllers = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, -1},  {"parameter_compare_with_number", 2, AVIONICS_ANS_MODE_IDS.ILS}}


end

add_view(ADHSI_VIEW_IDS.SPLIT, "SPLIT")
add_attitude(0.7, 1, 0.45, 0.665)
add_situation(CMFD_MAP.SPLIT_Y, CMFD_MAP.SPLIT_RADIUS, -0.086)
add_texture_around_ownship(default_parent, 0, 0, 600, 800, 300, 400)

add_view(ADHSI_VIEW_IDS.ADI, "ADI")
add_attitude(0.195, 1.45, 0.66, -0.3)
add_texture(addPlaceholder(nil, {-0.02, 0.195}).name, 205, 70, 378, 370, 294, 190, 1.45)

add_view(ADHSI_VIEW_IDS.HSI, "HSI")
add_heading()
add_situation(CMFD_MAP.HSI_Y, CMFD_MAP.HSI_RADIUS, 1.0)
add_texture_around_ownship(addPlaceholder(nil, {-0.0026, CMFD_MAP.HSI_Y}).name, 135, 420, 465, 752, 299, 586, CMFD_MAP.HSI_RADIUS / CMFD_MAP.SPLIT_RADIUS)
add_texture(default_parent, 15, 510, 60, 625, 300, 400)         -- arrows of RAD and HDG
add_texture(default_parent, 545, 510, 592, 625, 300, 400)
