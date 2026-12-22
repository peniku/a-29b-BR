-- Digital clock face. The logic is in Systems/clock.lua, the textures come from
-- Dev/clock_v1/build_clock_textures.py (keep the layout numbers below in sync).
dofile(LockOn_Options.common_script_path.."elements_defs.lua")

SetScale(FOV) -- 1.0 = CENTER_CLK to RIGHT_CLK (17.5 mm); the visible glass radius is 1.05

local LEVEL       = 7
local FACE_RADIUS = 1.05
local RESOURCES   = LockOn_Options.script_path.."CLOCK/Resources/"

local face_material  = MakeMaterial(RESOURCES.."a29b_clock_face.png",  {255, 255, 255, 255})
local glyph_material = MakeMaterial(RESOURCES.."a29b_clock_glyphs.png", {255, 255, 255, 255})

-- Circular stencil, so nothing is drawn over the bezel
local mask = CreateElement "ceMeshPoly"
mask.name            = "clock_mask"
mask.material        = MakeMaterial(nil, {0, 0, 0, 255})
mask.primitivetype   = "triangles"
-- Fill plain tables first: elements are C++ objects and reading mask.vertices
-- returns a copy, so appending to it in place is silently lost
local SIDES = 48
local vertices, indices = {{0, 0}}, {}
for i = 0, SIDES - 1 do
    local a = 2 * math.pi * i / SIDES
    vertices[#vertices + 1] = {FACE_RADIUS * math.sin(a), FACE_RADIUS * math.cos(a)}
    indices[#indices + 1] = 0
    indices[#indices + 1] = i + 1
    indices[#indices + 1] = (i + 1) % SIDES + 1
end
mask.vertices        = vertices
mask.indices         = indices
mask.level           = LEVEL
mask.h_clip_relation = h_clip_relations.REWRITE_LEVEL
mask.blend_mode      = blend_mode.IBM_NO_WRITECOLOR
mask.isvisible       = true
mask.collimated      = false
Add(mask)

-- Textured box centred on x, y. u0..v1 are texture fractions. off_y moves the
-- geometry away from the element origin (used to rotate the seconds marker).
local function add_box(name, material, x, y, w, h, u0, v0, u1, v1, params, controllers, off_y)
    local o = off_y or 0
    local e = CreateElement "ceTexPoly"
    e.name            = name
    e.material        = material
    e.init_pos        = {x, y}
    e.vertices        = {{-w/2, o + h/2}, {w/2, o + h/2}, {w/2, o - h/2}, {-w/2, o - h/2}}
    e.indices         = {0, 1, 2, 0, 2, 3}
    e.tex_coords      = {{u0, v0}, {u1, v0}, {u1, v1}, {u0, v1}}
    e.element_params  = params
    e.controllers     = controllers
    e.level           = LEVEL
    e.h_clip_relation = h_clip_relations.COMPARE
    e.blend_mode      = blend_mode.IBM_REGULAR
    e.additive_alpha  = false
    e.use_mipfilter   = true
    e.collimated      = false
    Add(e)
end

local BRIGHT = {"opacity_using_parameter", 0}

add_box("clock_face", face_material, 0, 0, 2 * FACE_RADIUS, 2 * FACE_RADIUS, 0, 0, 1, 1, {"CLOCK_BRIGHT"}, {BRIGHT})

-- Glyph atlas: 8 x 2 cells: 0-7 / 8, 9, colon, E, T, C, marker
local function cell(index)
    local col, row = index % 8, math.floor(index / 8)
    return col / 8, row / 2, (col + 1) / 8, (row + 1) / 2
end

local function add_glyph(name, index, x, y, w, h, params, controllers, off_y)
    local u0, v0, u1, v1 = cell(index)
    add_box(name, glyph_material, x, y, w, h, u0, v0, u1, v1, params, controllers, off_y)
end

-- digit cells: x, y, width, height
local DIGITS = {
    {-0.350,  0.245, 0.21, 0.42},
    {-0.155,  0.245, 0.21, 0.42},
    { 0.155,  0.245, 0.21, 0.42},
    { 0.350,  0.245, 0.21, 0.42},
    {-0.100, -0.150, 0.20, 0.40},
    { 0.100, -0.150, 0.20, 0.40},
}
for i, d in ipairs(DIGITS) do
    for n = 0, 9 do
        add_glyph("clock_d"..i.."_"..n, n, d[1], d[2], d[3], d[4],
            {"CLOCK_BRIGHT", "CLOCK_D"..i}, {BRIGHT, {"parameter_in_range", 1, n - 0.5, n + 0.5}})
    end
end

add_glyph("clock_colon", 10, 0, 0.245, 0.21, 0.42, {"CLOCK_BRIGHT", "CLOCK_COLON"}, {BRIGHT, {"parameter_in_range", 1, 0.5, 1.5}})
add_glyph("clock_ann_e", 11, -0.150, -0.455, 0.14, 0.28, {"CLOCK_BRIGHT", "CLOCK_ANN_ET"}, {BRIGHT, {"parameter_in_range", 1, 0.5, 1.5}})
add_glyph("clock_ann_t", 12,  0.000, -0.455, 0.14, 0.28, {"CLOCK_BRIGHT", "CLOCK_ANN_ET"}, {BRIGHT, {"parameter_in_range", 1, 0.5, 1.5}})
add_glyph("clock_ann_c", 13,  0.150, -0.455, 0.14, 0.28, {"CLOCK_BRIGHT", "CLOCK_ANN_C"},  {BRIGHT, {"parameter_in_range", 1, 0.5, 1.5}})

-- Seconds marker: one of the 60 ring segments, clockwise from 60
add_glyph("clock_tick", 14, 0, 0, 0.15, 0.30, {"CLOCK_BRIGHT", "CLOCK_TICK"},
    {BRIGHT, {"rotate_using_parameter", 1, -2 * math.pi / 60}}, 0.73)
