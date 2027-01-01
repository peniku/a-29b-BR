-- HUD page: a copy of the HUD on the CMFD (by Pipo).
-- It loads the symbols of the real HUD (HUD/Indicator/HUD_GRID.lua) and converts each one from HUD units
-- (milliradians) to the size of this page. A change in the HUD symbols shows here too: nothing to repeat.
dofile(LockOn_Options.script_path .. "CMFD/CMFD_defs.lua")
dofile(LockOn_Options.script_path .. "CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path .. "Indicator/Indicator_defs.lua")

local CMFDNumber=get_param_handle("CMFDNumber")
local CMFDNu = CMFDNumber:get()
local CMFD_BRIGHT = "CMFD"..tostring(CMFDNu).."_BRIGHT"

local page_root = create_page_root()
page_root.element_params = {"CMFD"..CMFDNu.."Format"}
page_root.controllers = {{"parameter_compare_with_number",0,SUB_PAGE_ID.HUD}}

local PREFIX   = "cmfd_hud_"               -- all the pages of a CMFD share one list of names
local SIZE     = 1 / 112                   -- page units per HUD milliradian: 112 mil from the center to the side
local CENTER_Y = 0.22
-- Limits of the picture, mil. Systems/hud.lua stops the FPM at 105 mil to the side and 136 mil up or down; at the bottom the
-- picture goes past that, or the FPM would disappear at high angle of attack.
local TOP, BOTTOM = 105, -145

-- Movements and text sizes are in metres. The HUD ones use these values of its own page, as DCS calculates them:
-- the distance to PTR-HUD-CENTER * 0.001, and the height / width of the PTR-HUD points.
local HUD_SCALE  = 0.000664
local HUD_ASPECT = 0.835
local METRES     = SIZE * GetScale() / HUD_SCALE

local LEVEL = CMFD_DEFAULT_LEVEL + 1

-- Without power in the HUD there is nothing to copy
local off = CreateElement "ceStringPoly"
off.name           = PREFIX .. "off"
off.material       = CMFD_FONT_DEF
off.stringdefs     = CMFD_STRINGDEFS_DEF_X1
off.init_pos       = {0, CENTER_Y, 0}
off.alignment      = "CenterCenter"
off.value          = "HUD OFF"
off.parent_element = page_root.name
off.element_params = {CMFD_BRIGHT, "HUD_ON"}
off.controllers    = {{"opacity_using_parameter", 0}, {"parameter_compare_with_number", 1, 0}}
AddElementObject(off)

local origin = CreateElement "ceSimple"
origin.name           = PREFIX .. "origin"
origin.parent_element = page_root.name
origin.init_pos       = {0, CENTER_Y, 0}
origin.element_params = {"HUD_ON"}
origin.controllers    = {{"parameter_compare_with_number", 0, 1}}
Add(origin)

-- The pitch ladder is longer than the page: only this window shows the symbols
local window = CreateElement "ceMeshPoly"
window.name            = PREFIX .. "window"
window.parent_element  = origin.name
window.primitivetype   = "triangles"
window.material        = CMFD_MATERIAL_DEF
window.vertices        = {{-1, TOP * SIZE}, {1, TOP * SIZE}, {1, BOTTOM * SIZE}, {-1, BOTTOM * SIZE}}
window.indices         = {0, 1, 2, 0, 2, 3}
window.isvisible       = false
window.level           = CMFD_DEFAULT_LEVEL
window.h_clip_relation = h_clip_relations.INCREASE_IF_LEVEL
window.collimated      = false
Add(window)

-- The HUD files run in their own space, so nothing of them stays in the other pages
local elements = {}
local hud = {}
setmetatable(hud, {__index = _G})
hud._G            = hud
hud.stringdefs    = {}
hud.SetScale      = function() end
hud.GetScale      = function() return HUD_SCALE end
hud.GetAspect     = function() return HUD_ASPECT end
hud.CreateElement = function(class) return {_class = class} end
hud.Add           = function(element) elements[#elements + 1] = element end
hud.dofile        = function(path)
    local chunk, message = loadfile(path)
    if not chunk then error(message) end
    setfenv(chunk, hud)
    return chunk()
end

local function points(list)
    local out = {}
    for i, p in ipairs(list) do out[i] = {p[1] * SIZE, p[2] * SIZE, p[3]} end
    return out
end

local function scaled(list, factor)
    local out = {}
    for i, v in ipairs(list) do out[i] = v * factor end
    return out
end

-- Position in the controller of the values in metres
local gains = {
    move_left_right_using_parameter        = {3},
    move_up_down_using_parameter           = {3},
    line_object_set_point_using_parameters = {5, 6},
}

local convert = {
    init_pos   = function(v) return {v[1] * SIZE, v[2] * SIZE, v[3] or 0} end,
    vertices   = points,
    radius     = function(v) return scaled(v, SIZE) end,
    width      = function(v) return v * SIZE end,
    stringdefs = function(v) return scaled(v, METRES) end,
    level      = function() return LEVEL end,
    collimated = function() return false end,
    name       = function(v) return PREFIX .. v end,
    parent_element = function(v) return PREFIX .. v end,
    material   = function(v)
        return string.find(v, "font", 1, true) and "cmfd_font_stroke_def" or CMFD_MATERIAL_DEF
    end,
    element_params = function(v)               -- brightness of this display, not of the HUD
        local out = {}
        for i, name in ipairs(v) do out[i] = name == "HUD_BRIGHT" and CMFD_BRIGHT or name end
        return out
    end,
    controllers = function(v)
        local out = {}
        for _, controller in ipairs(v) do
            -- piper_range exists only in the HUD device of avSimplest.dll
            if controller[1] ~= "piper_range" then
                local copy = {}
                for i, value in ipairs(controller) do copy[i] = value end
                for _, i in ipairs(gains[controller[1]] or {}) do copy[i] = (copy[i] or 1) * METRES end
                out[#out + 1] = copy
            end
        end
        return out
    end,
}

-- If a HUD file can not be loaded, this page stays empty and the others work
if pcall(hud.dofile, LockOn_Options.script_path .. "HUD/Indicator/HUD_GRID.lua") then
    for _, element in ipairs(elements) do
        local copy = CreateElement(element._class)
        for field, value in pairs(element) do
            if field ~= "_class" then
                if convert[field] then value = convert[field](value) end
                copy[field] = value
            end
        end
        if element.points_set then copy.scale = (element.scale or 1) * SIZE end
        if not element.parent_element or element.parent_element == "" then copy.parent_element = origin.name end
        Add(copy)
    end
end
