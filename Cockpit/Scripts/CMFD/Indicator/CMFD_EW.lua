dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")

local CMFDNumber=get_param_handle("CMFDNumber")
local CMFDNu = CMFDNumber:get()

local page_root = create_page_root()
page_root.element_params = {"CMFD"..CMFDNu.."Format"}
page_root.controllers = {{"parameter_compare_with_number",0,SUB_PAGE_ID.EW}}


local BRIGHT = "CMFD"..tostring(CMFDNu).."_BRIGHT"
local EW_CONTACTS = 10          -- also in Systems/CMFD/ew.lua
local EW_CENTER = {0, 0.45, 0}
local EW_RADIUS = 0.62

local function ew_text(name, stringdef, pos, params, controllers, value, align, format)
    local e = CreateElement "ceStringPoly"
    e.name = name
    e.material = CMFD_FONT_DEF
    e.stringdefs = stringdef
    e.init_pos = pos
    e.alignment = align or "CenterCenter"
    e.formats = {format or "%s"}
    e.value = value
    e.parent_element = page_root.name
    e.element_params = params
    e.controllers = controllers
    AddToUpper(e)
end

-- Outer and inner rings drawn with dots, and the aircraft at the centre
for ring = 1, 2 do
    for step = 0, 23 do
        local a, r = math.rad(step * 15), EW_RADIUS * (ring == 1 and 1 or 0.5)
        ew_text("ew_ring_"..ring.."_"..step, step % 6 == 0 and CMFD_STRINGDEFS_DEF_X08 or CMFD_STRINGDEFS_DEF_X05,
            {EW_CENTER[1] + r * math.sin(a), EW_CENTER[2] + r * math.cos(a), 0}, {BRIGHT}, {{"opacity_using_parameter", 0}}, step % 6 == 0 and "+" or ".")
    end
end
ew_text("ew_own", CMFD_STRINGDEFS_DEF_X1, EW_CENTER, {BRIGHT}, {{"opacity_using_parameter", 0}}, "+")
ew_text("ew_status", CMFD_STRINGDEFS_DEF_X08, {0, -0.32, 0}, {BRIGHT, "EW_STATUS"},
    {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}})

ew_text("ew_range", CMFD_STRINGDEFS_DEF_X08, {CMFD_FONT_UD1_X, H2W_SCALE, 0}, {BRIGHT, "EW_RANGE"},
    {{"opacity_using_parameter", 0}, {"text_using_parameter", 1, 0}}, nil, "CenterTop", "RNG\n%s")

for i = 1, EW_CONTACTS do
    ew_text("ew_contact_"..i, CMFD_STRINGDEFS_DEF_X08, EW_CENTER, {BRIGHT, "EW_"..i.."_RADIUS", "EW_"..i.."_AZ", "EW_"..i.."_TEXT"},
        {{"opacity_using_parameter", 0}, {"text_using_parameter", 3, 0}, {"parameter_in_range", 1, 0.01, 2},
         {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, EW_RADIUS * GetScale()}, {"rotate_using_parameter", 2, math.rad(1)}})
end
