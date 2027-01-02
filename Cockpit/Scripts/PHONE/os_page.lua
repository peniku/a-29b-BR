local RESOURCES = LockOn_Options.script_path .. "PHONE/Resources/"
local UNIT = 0.036
local KIND, TONE, CAP, SMALL, SKIN, GROUP = PHONE_OS.KIND, PHONE_OS.TONE, PHONE_OS.CAP, PHONE_OS.SMALL, PHONE_OS.SKIN, PHONE_OS.GROUP

local RGB = {
    BG = {0, 0, 0}, INK = {225, 230, 236}, WARN = {71, 51, 11}, DARK = {1, 2, 2},
    SURFACE = {3, 3, 3}, RAISED = {7, 7, 9}, PRESSED = {11, 11, 13}, LINE = {7, 8, 9}, KEY = {5, 6, 7}, INK2 = {42, 43, 46}, INK3 = {25, 27, 29},
    ACCENT = {15, 42, 71}, ROUTE = {70, 22, 66}, DONE = {8, 57, 29}, PLANE = {44, 47, 50},
    PANEL = {1, 2, 2}, EDGE = {6, 8, 11}, TOUCHED = {5, 9, 8}, SOFT = {43, 46, 49}, FAINT = {30, 34, 37},
    GREEN = {21, 55, 36}, GREEN_TINT = {2, 5, 4}, GREEN_EDGE = {10, 19, 16}, BLUE = {18, 41, 78}, RED = {78, 20, 17},
}
local CHIMERA = not PHONE_SERVER or PHONE_SERVER.chimera
local ROUND = CHIMERA and 0.05 or 0.11
if not CHIMERA then RGB.GREEN, RGB.GREEN_EDGE, RGB.GREEN_TINT = RGB.ACCENT, {4, 11, 19}, {1, 3, 5} end
local materials, os_fonts = {}, {}
local function fill(name)
    local c = RGB[name]
    materials[name] = materials[name] or MakeMaterial(nil, {c[1], c[2], c[3], 255})
    return materials[name]
end
local function os_font(family, color)
    local key = family .. color
    if not os_fonts[key] then
        local source, c = PHONE_FONTS[family], RGB[color]
        local chars = {}
        for i, width in ipairs(source.widths) do chars[i] = {31 + i, width, 144} end
        os_fonts[key] = MakeFont({texture = RESOURCES .. source.file, size = {10, 10}, resolution = {1440, 1440}, default = {88, 144}, chars = chars},
            {c[1], c[2], c[3], 255}, "PHONE_OS_" .. key)
    end
    return os_fonts[key]
end
local function only(e, when, param)
    local params, controllers = {param}, {}
    for _, condition in ipairs(when or {}) do
        params[#params + 1] = condition[1]
        controllers[#controllers + 1] = {"parameter_compare_with_number", #params - 1, condition[2]}
    end
    if param then controllers[#controllers + 1] = {"text_using_parameter", 0, 0} end
    if #params > 0 then e.element_params, e.controllers = params, controllers end
    return e
end

function add_os_text(parent, param, value, family, cap, color, align, x, y, when)
    local s = cap * UNIT / PHONE_FONTS[family].cap
    local e = addText(nil, value or "", {s, s, 0, 0}, align, {x, y}, parent, nil, param and {"%s"}, os_font(family, color))
    e.use_mipfilter = true
    return only(e, when, param)
end
local text = add_os_text

local function group(parent, x, y, when)
    return only(addPlaceholder(nil, {x, y}, parent), when).name
end
local function moving(parent, param, direction, x, y)
    local e = addPlaceholder(nil, {x or 0, y or 0}, parent)
    e.element_params = {param}
    e.controllers = {{direction == "x" and "move_left_right_using_parameter" or "move_up_down_using_parameter", 0, GetScale()}}
    return e.name
end

local function rounded(parent, x, y, w, h, r, color, when)
    local vertices, indices = {{0, 0}}, {}
    for i, corner in ipairs({{1, 1}, {1, -1}, {-1, -1}, {-1, 1}}) do
        for step = 0, 4 do
            local a = math.rad((i - 1) * 90 + step * 22.5)
            vertices[#vertices + 1] = {corner[1] * (w / 2 - r) + r * math.sin(a), corner[2] * (h / 2 - r) + r * math.cos(a)}
        end
    end
    for i = 1, #vertices - 1 do
        for _, k in ipairs({0, i, i % (#vertices - 1) + 1}) do indices[#indices + 1] = k end
    end
    return only(addMesh(nil, vertices, indices, {x, y}, "triangles", parent, nil, fill(color)), when)
end
local function box(parent, x, y, w, h, color, when)
    return only(addFillBox(nil, w, h, "CenterCenter", {x, y}, parent, nil, fill(color)), when)
end
local function ring(parent, x, y, outer, inner, color, when)
    local e = addMesh(nil, nil, nil, {x, y}, "triangles", parent, nil, fill(color))
    SetCircleMeshStartEnd(e, outer, inner, 0, 360)
    return only(e, when)
end
local function chevron(parent, x, y, color, size, side, when)
    local s, t, d = size, size * 0.42, side or 1
    return only(addMesh(nil, {{-s * 0.5 * d, s}, {(-s * 0.5 + t) * d, s}, {(s * 0.5 + t * 0.5) * d, 0}, {(s * 0.5 - t * 0.5) * d, 0}, {-s * 0.5 * d, -s}, {(-s * 0.5 + t) * d, -s}},
        {0, 1, 2, 0, 2, 3, 3, 2, 5, 3, 5, 4}, {x, y}, "triangles", parent, nil, fill(color)), when)
end
local function chevron_down(parent, x, y, color, size, side, when)
    local s, t, d = size, size * 0.42, side
    return only(addMesh(nil, {{-s, s * 0.5 * d}, {-s, (s * 0.5 - t) * d}, {0, (-s * 0.5 - t * 0.5) * d}, {0, (-s * 0.5 + t * 0.5) * d}, {s, s * 0.5 * d}, {s, (s * 0.5 - t) * d}},
        {0, 1, 2, 0, 2, 3, 3, 2, 5, 3, 5, 4}, {x, y}, "triangles", parent, nil, fill(color)), when)
end

local function toned(colors, parent, param, tone, family, cap, align, x, y, when)
    for number, color in pairs(colors) do
        local all = {{tone, number}}
        for _, condition in ipairs(when or {}) do all[#all + 1] = condition end
        text(parent, param, nil, family, cap, color, align, x, y, all)
    end
end
local function sizes(size, size_param) return {{CAP[size], {{size_param, 0}}}, {SMALL[size], {{size_param, 1}}}} end
local PHONE_TONES = {[TONE.NORMAL] = "INK2", [TONE.GREEN] = "DONE", [TONE.WARN] = "WARN", [TONE.RED] = "RED"}
local SERVER_TONES = {[TONE.NORMAL] = "INK", [TONE.GREEN] = CHIMERA and "GREEN" or "DONE", [TONE.WARN] = "WARN", [TONE.BLUE] = "BLUE", [TONE.RED] = "RED"}

function os_picture(parent, material, x, y, vertices, places)
    local e = CreateElement "ceTexPoly"
    e.name = create_guid_string()
    e.parent_element = parent
    e.material = material
    e.init_pos = {x, y}
    e.primitivetype = "triangles"
    e.vertices, e.tex_coords, e.indices = vertices, places, {0, 1, 2, 0, 2, 3}
    e.level = DEFAULT_LEVEL
    e.h_clip_relation = h_clip_relations.COMPARE
    e.blend_mode = blend_mode.IBM_REGULAR
    e.additive_alpha = false
    e.use_mipfilter = true
    e.collimated = false
    e.isvisible = true
    Add(e)
    return e
end
local function add_picture(parent, material, x, y, w, h, u0, v0, u1, v1)
    return os_picture(parent, material, x, y, {{-w / 2, h / 2}, {w / 2, h / 2}, {w / 2, -h / 2}, {-w / 2, -h / 2}}, {{u0, v0}, {u1, v0}, {u1, v1}, {u0, v1}})
end
local function griffin(parent, x, y, size, light)
    return add_picture(parent, MakeMaterial(RESOURCES .. "a29b_phone_chimera.png", {light or 255, light or 255, light or 255, 255}), x, y, size, size, 0, 0, 1, 1)
end
local ICON = 32
local function read_icon(icon)
    if type(icon) ~= "table" or type(icon.colors) ~= "table" or #icon ~= ICON then return nil end
    local parts, meshes, above = {}, {}, {}
    for y, line in ipairs(icon) do
        if type(line) ~= "string" or #line ~= ICON then return nil end
        local x, runs = 1, {}
        while x <= ICON do
            local letter = line:sub(x, x)
            local last = x
            while last < ICON and line:sub(last + 1, last + 1) == letter do last = last + 1 end
            if letter ~= "." then
                local part = parts[letter]
                if not part then
                    local color, dark = icon.colors[letter], {}
                    if type(color) ~= "table" or #meshes == 16 then return nil end
                    for i = 1, 3 do
                        local value = color[i]
                        if type(value) ~= "number" or not (value >= 0 and value <= 255) then return nil end
                        dark[i] = value * 0.28
                    end
                    part = {color = dark, vertices = {}, indices = {}}
                    parts[letter], meshes[#meshes + 1] = part, part
                end
                local key = letter .. x .. "-" .. last
                local bottom, first = 0.5 - y / ICON, above[key]
                local v = part.vertices
                if first then
                    v[first + 3][2], v[first + 4][2] = bottom, bottom
                else
                    first = #v
                    local left, right, top = (x - 1) / ICON - 0.5, last / ICON - 0.5, bottom + 1 / ICON
                    for _, corner in ipairs({{left, top}, {right, top}, {right, bottom}, {left, bottom}}) do v[#v + 1] = corner end
                    for _, k in ipairs({0, 1, 2, 0, 2, 3}) do part.indices[#part.indices + 1] = first + k end
                end
                runs[key] = first
            end
            x = last + 1
        end
        above = runs
    end
    return #meshes > 0 and meshes or nil
end
local server_icon = not CHIMERA and read_icon(PHONE_SERVER.icon)
for _, part in ipairs(server_icon or {}) do part.material = MakeMaterial(nil, {part.color[1], part.color[2], part.color[3], 255}) end
local function emblem(parent, x, y, size)
    if CHIMERA then return griffin(parent, x, y, size) end
    if server_icon then
        for _, part in ipairs(server_icon) do
            local vertices = {}
            for i, v in ipairs(part.vertices) do vertices[i] = {v[1] * size * 0.9, v[2] * size * 0.9} end
            addMesh(nil, vertices, part.indices, {x, y}, "triangles", parent, nil, part.material)
        end
        return
    end
    rounded(parent, x, y, size * 0.9, size * 0.9, size * 0.25, "GREEN_EDGE")
    text(parent, "PHONE_SRV_LETTER", nil, "UI", size * 0.42, "INK", "CenterCenter", x, y)
end
local function direction(parent, x, y, r, disc, color, slot)
    local e = group(parent, x, y, {{slot .. "_ARROW_ON", 1}})
    rounded(e, 0, 0, r * 2, r * 2, r, disc)
    local arrow = addMesh(nil, {{0, r * 0.62}, {r * 0.46, -r * 0.5}, {0, -r * 0.24}, {-r * 0.46, -r * 0.5}}, {0, 1, 2, 0, 2, 3}, {0, 0}, "triangles", e, nil, fill(color))
    arrow.element_params = {slot .. "_ARROW"}
    arrow.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}}
end
local function segments(parent, x, y, width, height, param, back, front)
    local step = width / PHONE_OS.SEGMENTS
    for i = 1, PHONE_OS.SEGMENTS do
        local at = x + (i - 0.5) * step
        box(parent, at, y, step * 0.8, height, back)
        local lit = box(parent, at, y, step * 0.8, height, front)
        lit.element_params = {param}
        lit.controllers = {{"parameter_in_range", 0, i - 0.5, 1000}}
    end
end

local function phone_card(slide, i, p)
    local item = group(slide, 0, 0, {{p .. "_KIND", KIND.ITEM}})
    rounded(item, 0, 0, 1.88, 0.4, 0.11, "SURFACE")
    for _, place in ipairs({GROUP.MIDDLE, GROUP.LAST}) do box(item, 0, 0.1, 1.88, 0.2, "SURFACE", {{p .. "_GROUP", place}}) end
    for _, place in ipairs({GROUP.FIRST, GROUP.MIDDLE}) do box(item, 0, -0.1, 1.88, 0.2, "SURFACE", {{p .. "_GROUP", place}}) end
    rounded(item, 0, 0, 1.82, 0.35, 0.08, "PRESSED", {{"PHONE_OS_PRESS", i}})
    rounded(item, 0, 0, 1.84, 0.36, 0.09, "ACCENT", {{"PHONE_OS_SEL", i}})
    rounded(item, 0, 0, 1.81, 0.33, 0.075, "RAISED", {{"PHONE_OS_SEL", i}})
    for _, place in ipairs({GROUP.FIRST, GROUP.MIDDLE}) do box(item, 0.05, -0.197, 1.72, 0.006, "LINE", {{p .. "_GROUP", place}}) end
    ring(item, -0.79, 0, 0.075, 0.062, "INK3", {{p .. "_CHECK", 1}})
    rounded(item, -0.79, 0, 0.15, 0.15, 0.075, "DONE", {{p .. "_CHECK", 2}})
    only(addMesh(nil, {{-0.04, 0.004}, {-0.022, 0.022}, {-0.008, 0.008}, {0.032, 0.04}, {0.044, 0.024}, {-0.008, -0.03}}, {0, 1, 5, 1, 2, 5, 2, 3, 5, 3, 4, 5}, {-0.79, -0.004},
        "triangles", item, nil, fill("BG")), {{p .. "_CHECK", 2}})
    text(moving(item, p .. "_TX", "x"), p .. "_T", nil, "UI", CAP.BODY, "INK", "LeftCenter", -0.84, 0)
    local two = moving(item, p .. "_TX", "x")
    text(two, p .. "_A", nil, "UI", CAP.BODY, "INK", "LeftCenter", -0.84, 0.075)
    toned(PHONE_TONES, two, p .. "_B", p .. "_TC", "UI", CAP.LABEL + 0.006, "LeftCenter", -0.84, -0.085)
    local right = moving(item, p .. "_VX", "x")
    toned(PHONE_TONES, moving(right, p .. "_VY", "y"), p .. "_C", p .. "_TC", "UI", CAP.VALUE, "RightCenter", 0.76, 0)
    text(right, p .. "_D", nil, "UI", CAP.LABEL, "ACCENT", "RightCenter", 0.76, -0.085)
    chevron(item, 0.835, 0, "INK3", 0.042, 1, {{p .. "_OPEN", 1}})
    text(slide, p .. "_B", nil, "UI", CAP.LABEL, "INK2", "LeftCenter", -0.84, -0.11, {{p .. "_KIND", KIND.TEXT}})
end
local function phone_slider(slide, i, p)
    local slider = group(slide, 0, 0, {{p .. "_KIND", KIND.SLIDER}})
    rounded(slider, 0, 0, 1.88, 0.4, 0.11, "SURFACE")
    rounded(slider, 0, 0, 1.84, 0.36, 0.09, "ACCENT", {{"PHONE_OS_SEL", i}})
    rounded(slider, 0, 0, 1.81, 0.33, 0.075, "SURFACE", {{"PHONE_OS_SEL", i}})
    for _, x in ipairs({-0.74, 0.74}) do
        rounded(slider, x, 0, 0.26, 0.26, 0.13, "RAISED")
        box(slider, x, 0, 0.11, 0.02, "INK")
    end
    box(slider, 0.74, 0, 0.02, 0.11, "INK")
    segments(slider, -0.54, 0, 1.08, 0.07, "PHONE_OS_BAR", "PRESSED", "INK")
end
local function phone_hero(hero, i, p)
    rounded(hero, 0, 0, 1.88, 0.74, 0.14, "SURFACE")
    rounded(hero, 0, 0, 1.88, 0.74, 0.14, "RAISED", {{"PHONE_OS_SEL", i}})
    rounded(hero, 0, 0, 1.88, 0.74, 0.14, "PRESSED", {{"PHONE_OS_PRESS", i}})
    text(hero, p .. "_A", nil, "UI", CAP.LABEL, "INK2", "LeftCenter", -0.82, 0.24)
    for _, size in ipairs(sizes("HERO", p .. "_CS")) do text(hero, p .. "_C", nil, "UI", size[1], "INK", "LeftCenter", -0.825, 0.02, size[2]) end
    text(hero, p .. "_B", nil, "UI", CAP.TEXT, "INK2", "LeftCenter", -0.82, -0.22)
    direction(hero, 0.68, 0.06, 0.17, "RAISED", "ACCENT", p)
end

local function panel(parent, x, y, w, h, id)
    if id then rounded(parent, x, y, w + 0.03, h + 0.03, ROUND + 0.015, "GREEN", {{"PHONE_OS_SEL", id}}) end
    rounded(parent, x, y, w, h, ROUND, "EDGE")
    rounded(parent, x, y, w - 0.014, h - 0.014, ROUND - 0.007, "BG")
    rounded(parent, x, y, w - 0.014, h - 0.014, ROUND - 0.007, "PANEL")
    if id then rounded(parent, x, y, w - 0.014, h - 0.014, ROUND - 0.007, "TOUCHED", {{"PHONE_OS_PRESS", id}}) end
end
local function server_card(slide, i, p)
    local item = group(slide, 0, 0, {{p .. "_KIND", KIND.ITEM}})
    panel(item, 0, 0, 1.92, 0.36, i)
    for number, color in pairs(SERVER_TONES) do
        if number ~= TONE.NORMAL then box(item, -0.935, 0, 0.022, 0.2, color, {{p .. "_TC", number}}) end
    end
    for _, size in ipairs(sizes("BODY", p .. "_TS")) do
        text(item, p .. "_T", nil, "BODY", size[1], "INK", "LeftCenter", -0.86, 0, size[2])
        text(item, p .. "_A", nil, "BODY", size[1], "INK", "LeftCenter", -0.86, 0.065, size[2])
    end
    text(item, p .. "_B", nil, "MONO", CAP.LABEL, "FAINT", "LeftCenter", -0.86, -0.085)
    toned(SERVER_TONES, moving(moving(item, p .. "_VX", "x"), p .. "_VY", "y"), p .. "_C", p .. "_TC", "MONO", CAP.VALUE, "RightCenter", 0.78, 0)
    toned(SERVER_TONES, moving(item, p .. "_VX", "x"), p .. "_D", p .. "_TC", "MONO", CAP.LABEL, "RightCenter", 0.78, -0.085)
    chevron(item, 0.855, 0, "FAINT", 0.036, 1, {{p .. "_OPEN", 1}})
    local pair = group(slide, 0, 0, {{p .. "_KIND", KIND.PAIR}})
    panel(pair, 0, 0, 1.92, 0.39)
    box(pair, 0, 0, 0.007, 0.376, "EDGE")
    for side, x in ipairs({-0.86, 0.1}) do
        local figure = p .. (side == 1 and "_C" or "_D")
        for _, size in ipairs(sizes("FIGURE", figure .. "S")) do
            toned(SERVER_TONES, pair, figure, p .. (side == 1 and "_TC" or "_TD"), "TITLE", size[1], "LeftCenter", x, 0.055, size[2])
        end
        text(pair, p .. (side == 1 and "_A" or "_B"), nil, "BODY", CAP.LABEL, "FAINT", "LeftCenter", x, -0.1)
    end
    local paragraph = group(slide, 0, 0, {{p .. "_KIND", KIND.TEXT}})
    for line, y in ipairs({0.1, -0.1}) do
        local name = p .. (line == 1 and "_A" or "_B")
        text(paragraph, name, nil, "BODY", CAP.TEXT, "SOFT", "LeftCenter", -0.92, y, {{name .. "S", PHONE_OS.TEXT_STYLE.NORMAL}})
        text(paragraph, name, nil, "MONO", CAP.LABEL, "GREEN", "LeftCenter", -0.92, y - 0.02, {{name .. "S", PHONE_OS.TEXT_STYLE.HEADING}})
    end
    local action = group(slide, 0, 0, {{p .. "_KIND", KIND.ACTION}})
    rounded(action, 0, 0, 1.956, 0.376, 0.065, "INK", {{"PHONE_OS_SEL", i}})
    rounded(action, 0, 0, 1.92, 0.34, 0.05, "GREEN")
    rounded(action, 0, 0, 1.87, 0.31, 0.045, "SOFT", {{"PHONE_OS_PRESS", i}})
    text(action, p .. "_A", nil, "BODY", 0.1, "BG", "CenterCenter", 0, 0)
    local done = group(slide, 0, 0, {{p .. "_KIND", KIND.DONE}})
    rounded(done, 0, 0, 1.92, 0.34, 0.05, "GREEN")
    rounded(done, 0, 0, 1.9, 0.32, 0.042, "BG")
    rounded(done, 0, 0, 1.9, 0.32, 0.042, "GREEN_TINT")
    text(done, p .. "_A", nil, "BODY", 0.1, "GREEN", "CenterCenter", 0, 0)
end
local function server_hero(hero, i, p)
    panel(hero, 0, 0, 1.92, 0.76, i)
    text(hero, p .. "_A", nil, "MONO", CAP.LABEL, "GREEN", "LeftCenter", -0.86, 0.27)
    for _, size in ipairs(sizes("HERO", p .. "_CS")) do toned(SERVER_TONES, hero, p .. "_C", p .. "_TC", "TITLE", size[1], "LeftCenter", -0.86, 0.04, size[2]) end
    text(hero, p .. "_B", nil, "BODY", CAP.TEXT, "SOFT", "LeftCenter", -0.86, -0.19)
    chevron(hero, 0.855, 0.27, "FAINT", 0.036, 1, {{p .. "_OPEN", 1}})
    direction(hero, 0.7, 0.07, 0.17, "GREEN_TINT", "GREEN", p)
    segments(group(hero, 0, 0, {{"PHONE_OS_BAR_ON", 1}}), -0.86, -0.3, 1.72, 0.028, "PHONE_OS_BAR", "EDGE", "GREEN")
end
local function server_banner(slide, p)
    local banner = group(slide, 0, -0.2, {{p .. "_KIND", KIND.BANNER}})
    emblem(banner, 0.53, 0.26, 0.88)
    text(banner, p .. "_A", nil, "MONO", CAP.LABEL, "FAINT", "LeftCenter", -0.92, 0.66)
    for _, size in ipairs(sizes("BANNER", p .. "_CS")) do
        text(banner, p .. "_C", nil, "TITLE", size[1], "INK", "LeftCenter", -0.92, 0.42, size[2])
        text(banner, p .. "_D", nil, "TITLE", size[1], "INK", "LeftCenter", -0.92, 0.42 - size[1] * 1.35, size[2])
    end
    rounded(banner, -0.895, -0.1, 0.05, 0.05, 0.025, "GREEN", {{p .. "_CHECK", 1}})
    text(banner, p .. "_B", nil, "BODY", CAP.TEXT, "INK", "LeftCenter", -0.84, -0.1)
end

function draw_os_background(root) box(root, 0, 0, 2.04, 4.24, "BG") end

local looks
function draw_os_pages(root, on_server)
    looks = on_server and {SKIN.PHONE, SKIN.SERVER} or {SKIN.PHONE}
    local os = group(root, 0, 0, {{"PHONE_OS_SLOTS", 1}})
    for _, skin in ipairs(looks) do
        local look = group(os, 0, 0, {{"PHONE_OS_SKIN", skin}})
        for i = 1, PHONE_OS.SLOTS do
            local p = "PHONE_OS_S" .. i
            local slide = group(look, 0, PHONE_OS.slot_y(i));
            (skin == SKIN.PHONE and phone_card or server_card)(slide, i, p)
            if i <= PHONE_OS.HEROES then
                (skin == SKIN.PHONE and phone_hero or server_hero)(group(slide, 0, -0.2, {{p .. "_KIND", KIND.HERO}}), i, p)
            end
            if i == 1 and skin == SKIN.SERVER then server_banner(slide, p) end
            if i == 2 and skin == SKIN.PHONE then phone_slider(slide, i, p) end
        end
    end
    local ICONS = MakeMaterial(RESOURCES .. "a29b_phone_icons.png", {255, 255, 255, 255})
    local icons = group(os, 0, 0, {{"PHONE_OS_GRID", 1}})
    for i = 1, PHONE_OS.TILES do
        local line, shown = math.floor((i - 1) / 3), "PHONE_OS_ICON" .. i
        local tile = addPlaceholder(nil, {((i - 1) % 3 - 1) * 0.64, 1.48 - (PHONE_OS.TILE_ROW - 1 + (line + 0.5) * PHONE_OS.TILE_ROWS - 0.5) * 0.2}, icons)
        tile.element_params = {shown}
        tile.controllers = {{"parameter_in_range", 0, 0.5, 99}}
        tile = tile.name
        rounded(tile, 0, 0.07, 0.57, 0.57, 0.17, "ACCENT", {{"PHONE_OS_SEL", PHONE_OS.PRESS + i}})
        if i < PHONE_OS.TILES then
            local number = i - 1
            local u, v = number % 4 / 4, math.floor(number / 4) / 2
            add_picture(tile, ICONS, 0, 0.07, 0.5, 0.5, u, v, u + 0.25, v + 0.5)
        else
            rounded(tile, 0, 0.07, 0.484, 0.484, 0.14, on_server and "GREEN_EDGE" or "LINE")
            rounded(tile, 0, 0.07, 0.468, 0.468, 0.132, "BG")
            if on_server then
                emblem(tile, 0, 0.075, 0.42)
                rounded(tile, 0.215, 0.285, 0.13, 0.13, 0.065, "BG", {{"PHONE_SRV_NEW", 1}})
                rounded(tile, 0.215, 0.285, 0.095, 0.095, 0.0475, "RED", {{"PHONE_SRV_NEW", 1}})
            else
                griffin(tile, 0, 0.075, 0.42, 60)
            end
        end
        rounded(tile, 0, 0.07, 0.5, 0.5, 0.15, "PRESSED", {{"PHONE_OS_PRESS", PHONE_OS.PRESS + i}})
        text(tile, shown .. "_NAME", nil, "UI", CAP.TILE, (on_server or i < PHONE_OS.TILES) and "INK" or "INK2", "CenterCenter", 0, -0.26)
    end
    only(box(os, 0, 1.75, 2.04, 0.75, "BG"), {{"PHONE_OS_COVER", 1}})
    box(os, 0, -1.965, 2.04, 0.28, "BG")
    for _, skin in ipairs(looks) do
        local server = skin == SKIN.SERVER
        local y = PHONE_OS.slot_y(server and PHONE_OS.SERVER_SLOTS or PHONE_OS.SLOTS)
        local bar = group(os, 0, y, {{"PHONE_OS_MORE", 1}, {"PHONE_OS_SKIN", skin}})
        box(bar, 0, -0.02, 2.04, 0.44, "BG")
        for side, param in ipairs({"PHONE_OS_UP", "PHONE_OS_DOWN"}) do
            local x, up = side == 1 and -0.6 or 0.6, side == 1 and -1 or 1
            rounded(bar, x, 0, 0.62, 0.3, server and 0.05 or 0.15, server and "EDGE" or "SURFACE")
            if server then rounded(bar, x, 0, 0.606, 0.286, 0.043, "BG") end
            rounded(bar, x, 0, 0.62, 0.3, server and 0.05 or 0.15, server and "TOUCHED" or "PRESSED", {{"PHONE_OS_KEY", 4 + side}})
            chevron_down(bar, x, 0, server and "EDGE" or "RAISED", 0.06, up, {{param, 0}})
            chevron_down(bar, x, 0, server and "GREEN" or "ACCENT", 0.06, up, {{param, 1}})
        end
        text(bar, "PHONE_OS_COUNT", nil, server and "MONO" or "UI", CAP.LABEL, server and "SOFT" or "INK2", "CenterCenter", 0, 0)
    end
end

function draw_os_title(root)
    for _, skin in ipairs(looks) do
        local server = skin == SKIN.SERVER
        local look = group(root, 0, 0, {{"PHONE_OS_SKIN", skin}})
        local back = group(look, -0.82, 1.56, {{"PHONE_OS_BACK", 1}})
        rounded(back, 0, 0, 0.24, 0.24, server and 0.05 or 0.12, server and "EDGE" or "SURFACE")
        if server then rounded(back, 0, 0, 0.226, 0.226, 0.043, "BG") end
        rounded(back, 0, 0, 0.24, 0.24, server and 0.05 or 0.12, server and "TOUCHED" or "PRESSED", {{"PHONE_OS_KEY", 1}})
        chevron(back, -0.008, 0, server and "GREEN" or "ACCENT", 0.058, -1)
        local title = moving(look, "PHONE_OS_TX", "x")
        local one = group(title, 0, 0, {{"PHONE_OS_SUB_ON", 0}})
        local two = group(title, 0, 0, {{"PHONE_OS_SUB_ON", 1}})
        for _, size in ipairs(sizes("HEADER", "PHONE_OS_TITLE_S")) do
            text(one, "PHONE_OS_TITLE", nil, server and "TITLE" or "UI", size[1], "INK", "LeftCenter", -0.92, 1.56, size[2])
            text(two, "PHONE_OS_TITLE", nil, server and "TITLE" or "UI", size[1], "INK", "LeftCenter", -0.92, 1.63, size[2])
        end
        text(two, "PHONE_OS_SUB", nil, server and "MONO" or "UI", CAP.LABEL, server and "FAINT" or "INK2", "LeftCenter", -0.92, 1.46)
    end
end

local function draw_tabs(root)
    local GLYPHS = {}
    for _, color in ipairs({"FAINT", "GREEN"}) do GLYPHS[color] = os_picture_material("a29b_phone_os_icons.png", color) end
    local tabs = group(root, 0, 0, {{"PHONE_OS_SKIN", SKIN.SERVER}})
    box(tabs, 0, -1.65, 2.04, 0.46, "BG")
    box(tabs, 0, -1.425, 2.04, 0.007, "EDGE")
    for i = 1, PHONE_OS.TABS do
        local icon = "PHONE_SRV_T" .. i .. "_ICON"
        local tab = addPlaceholder(nil, {0, -1.62}, tabs)
        tab.element_params = {icon, "PHONE_SRV_T" .. i .. "_X"}
        tab.controllers = {{"parameter_in_range", 0, 0.5, 99}, {"move_left_right_using_parameter", 1, GetScale()}}
        tab = tab.name
        rounded(tab, 0, 0, 0.31, 0.34, 0.05, "GREEN_EDGE", {{"PHONE_OS_SEL", PHONE_OS.PRESS + i}})
        rounded(tab, 0, 0, 0.31, 0.34, 0.05, "TOUCHED", {{"PHONE_OS_PRESS", PHONE_OS.PRESS + i}})
        for state, color in pairs({[0] = "FAINT", [1] = "GREEN"}) do
            local look = group(tab, 0, 0, {{"PHONE_SRV_T" .. i .. "_ACTIVE", state}})
            for number = 1, PHONE_OS.ICON_COUNT do
                local u, v = (number - 1) % 4 / 4, math.floor((number - 1) / 4) / 3
                only(add_picture(look, GLYPHS[color], 0, 0.05, 0.2, 0.2, u, v, u + 0.25, v + 1 / 3), {{icon, number}})
            end
            text(look, "PHONE_SRV_T" .. i .. "_NAME", nil, "BODY", CAP.TAB, state == 1 and "GREEN" or "SOFT", "CenterCenter", 0, -0.115)
        end
    end
end

function draw_os_frame(root)
    local os, on_server = root, #looks > 1
    if on_server then draw_tabs(root) end
    ring(os, 0, 2.0, 0.045, 0, "DARK")
    for _, skin in ipairs(looks) do
        local look, font = group(os, 0, 0, {{"PHONE_OS_SKIN", skin}}), skin == SKIN.SERVER and "MONO" or "UI"
        text(look, "PHONE_CLOCK", nil, font, 0.068, "INK", "LeftCenter", -0.88, 1.98)
        if skin == SKIN.PHONE then
            rounded(look, 0.8, 1.98, 0.16, 0.08, 0.026, "INK2")
            rounded(look, 0.8, 1.98, 0.142, 0.062, 0.018, "BG")
            rounded(look, 0.79, 1.98, 0.108, 0.044, 0.01, "INK")
            box(look, 0.889, 1.98, 0.01, 0.03, "INK2")
        end
    end
    for mode, color in ipairs(on_server and {"GREEN", "WARN"} or {}) do
        local when = {{"PHONE_OS_MODE", mode}}
        text(os, "PHONE_OS_STATUS", nil, "MONO", 0.062, color, "RightCenter", 0.88, 1.98, when)
        local dot = moving(os, "PHONE_OS_STATUS_X", "x", 0, 1.98)
        rounded(dot, 0, 0, 0.05, 0.05, 0.025, color, when)
    end
    rounded(os, 0, -1.98, 0.7, 0.036, 0.018, "INK")
    rounded(os, 0, -1.98, 0.7, 0.036, 0.018, "ACCENT", {{"PHONE_OS_KEY", 2}})
    if not on_server then return end
    local toast = group(os, 0, 1.62, {{"PHONE_OS_TOAST", 1}})
    rounded(toast, 0, 0, 1.94, 0.46, 0.13, "BG")
    rounded(toast, 0, 0, 1.9, 0.42, 0.12, "RAISED")
    rounded(toast, -0.77, 0, 0.26, 0.26, 0.075, "BG")
    emblem(toast, -0.77, 0.003, 0.23)
    text(toast, "PHONE_OS_TOAST_A", nil, "UI", CAP.LABEL, "INK2", "LeftCenter", -0.58, 0.08)
    for _, size in ipairs(sizes("BODY", "PHONE_OS_TOAST_S")) do text(toast, "PHONE_OS_TOAST_B", nil, "UI", size[1], "INK", "LeftCenter", -0.58, -0.065, size[2]) end
end

function draw_os_dimmer(root)
    local dimmer = box(root, 0, 0, 2.04, 4.24, "BG")
    dimmer.element_params = {"PHONE_DIM"}
    dimmer.controllers = {{"opacity_using_parameter", 0}}
end

function draw_no_server(app)
    local function line(i, y, color, size) text(app, "PHONE_NO_SERVER" .. i, nil, "UI", size or CAP.TEXT, color, "LeftCenter", -0.88, y) end
    line(1, 1.12, "INK", CAP.BODY)
    line(2, 0.84, "INK2")
    line(3, 0.68, "INK2")
    line(4, 0.4, "INK")
    line(5, 0.24, "INK")
    text(app, nil, "discord.gg/4BHUXV7B5c", "UI", CAP.TEXT, "ACCENT", "LeftCenter", -0.88, 0.06)
    rounded(app, 0, -0.78, 1.88, 1.18, 0.14, "SURFACE")
    text(app, "PHONE_NO_SERVER6", nil, "UI", CAP.LABEL, "INK2", "LeftCenter", -0.76, -0.34)
    griffin(app, -0.47, -0.85, 0.68)
    text(app, nil, "CHIMERA", "TITLE", 0.14, "INK", "LeftCenter", -0.08, -0.67)
    text(app, "PHONE_NO_SERVER7", nil, "UI", CAP.LABEL, "INK", "LeftCenter", -0.08, -0.87)
    text(app, nil, "chimeradcs.com", "UI", CAP.LABEL, "GREEN", "LeftCenter", -0.08, -1.03)
end

function os_material(name) return fill(name) end
function os_picture_material(file, name) return MakeMaterial(RESOURCES .. file, {RGB[name][1], RGB[name][2], RGB[name][3], 255}) end
os_rounded, os_group, os_only = rounded, group, only
os_chevron, os_chevron_down = chevron, chevron_down
os_text_font = os_font
