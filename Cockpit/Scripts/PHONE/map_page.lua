dofile(LockOn_Options.script_path .. "PHONE/charts.lua")

local MOUNT = "a29bphone"
local LIGHT = {25, 27, 29}
local SCALES = {[1] = 64, [2] = 64, [5] = 64, [10] = 64, [20] = 64, [40] = 128, [80] = 128, [160] = 256}
local MOST_TILES = 110
local AROUND = 450000
local MANY_TILES, TOO_MANY_TILES = 260, 1000
local NM, PIXELS, PITCH = 0.000539957, 1024, 1023
local REACH = 1.9

local function chart_scale(chart, range)
    local best
    for _, scale in ipairs({32, 64, 128, 256}) do
        local side = 2 * REACH * range / NM / PHONE.MAP_RADIUS / (scale * PIXELS) + 1
        if chart[scale] and side * side * 0.8 <= MOST_TILES then
            if not best or math.abs(math.log(scale / SCALES[range])) < math.abs(math.log(best / SCALES[range])) then best = scale end
        end
    end
    return best
end

local function each_tile(chart, scale, f)
    local pitch = PITCH * scale
    for _, sheet in ipairs(chart[scale]) do
        for i = 0, 63 do
            local digit = tonumber(sheet[4]:sub(math.floor(i / 4) + 1, math.floor(i / 4) + 1), 16)
            if math.floor(digit / 2 ^ (3 - i % 4)) % 2 == 1 then
                local down, right = math.floor(i / 8), i % 8
                f(string.format("%s_x%d_z%d.tif.dds", sheet[3], down, right), (8 * sheet[1] + 8 - down) * pitch, (8 * sheet[2] + right) * pitch)
            end
        end
    end
end

local function draw_chart(north)
    local chart = PHONE.CHARTS and mount_vfs_path_to_mount_point and PHONE_CHARTS[get_terrain_related_data("name") or ""]
    if not chart then return end
    if lfs and lfs.attributes then
        for _, archive in ipairs(chart.archives) do
            if not lfs.attributes(archive) then return end
        end
    end
    mount_vfs_path_to_mount_point("/textures/" .. MOUNT .. "/", chart.archives)
    local start_x, start_z = get_param_handle("PHONE_START_X"):get(), get_param_handle("PHONE_START_Z"):get()
    local materials = {}
    for range in pairs(SCALES) do
        local scale = chart_scale(chart, range)
        if scale then
            local count = 0
            each_tile(chart, scale, function() count = count + 1 end)
            local started = start_x ~= 0 or start_z ~= 0
            if count > TOO_MANY_TILES and not started then return end
            local near = count > MANY_TILES and started
            local ground = addPlaceholder(nil, {0, 0}, north)
            ground.element_params = {"PHONE_RANGE", "PHONE_CHART_RIGHT", "PHONE_CHART_UP"}
            ground.controllers = {{"parameter_compare_with_number", 0, range}, {"move_left_right_using_parameter", 1, GetScale()},
                {"move_up_down_using_parameter", 2, GetScale()}}
            local units = NM / range * PHONE.MAP_RADIUS
            local size, reach = scale * PIXELS, REACH / units
            each_tile(chart, scale, function(name, x, z)
                if near and (math.abs(x - start_x) > AROUND or math.abs(z - start_z) > AROUND) then return end
                materials[name] = materials[name] or MakeMaterial(MOUNT .. "/" .. name, {LIGHT[1], LIGHT[2], LIGHT[3], 255})
                local e = os_picture(ground.name, materials[name], z * units, x * units,
                    {{0, 0}, {size * units, 0}, {size * units, -size * units}, {0, -size * units}}, {{0, 0}, {1, 0}, {1, 1}, {0, 1}})
                e.element_params = {"PHONE_CHART_X", "PHONE_CHART_Z"}
                e.controllers = {{"parameter_in_range", 0, x - size - reach, x + reach}, {"parameter_in_range", 1, z - reach, z + size + reach}}
            end)
        end
    end
end

local function disc(parent, radius, material)
    local e = addMesh(nil, nil, nil, {0, 0}, "triangles", parent, nil, material)
    SetCircleMeshStartEnd(e, radius, 0, 0, 360)
    return e
end

local function at_point(object, point, field, shown, text_field, turn_field)
    local params = {point .. field, point .. "_DIST", point .. "_BRG", "AVIONICS_HDG"}
    local controllers = {shown, {"rotate_using_parameter", 2, -math.rad(1)}, {"move_up_down_using_parameter", 1, GetScale()},
        {"rotate_using_parameter", 2, math.rad(1)}}
    if turn_field then
        params[5] = point .. turn_field
        controllers[5] = {"rotate_using_parameter", 4, -math.rad(1)}
    else
        controllers[5] = {"rotate_using_parameter", 3, -math.rad(1)}
    end
    if text_field then
        params[5] = point .. text_field
        table.insert(controllers, 2, {"text_using_parameter", 4, 0})
    end
    object.element_params, object.controllers = params, controllers
    return object
end

local SHADOW = 0.009
local function point_text(north, point, field, shown, text_field, format, color, cap, x)
    local size = cap * 0.036 / PHONE_FONTS.UI.cap
    for _, copy in ipairs({{SHADOW, -SHADOW, "BG"}, {-SHADOW, SHADOW, "BG"}, {0, 0, color}}) do
        local place = at_point(addPlaceholder(nil, {0, 0}, north), point, field, shown)
        local text = addText(nil, "", {size, size, 0, 0}, "LeftCenter", {x + copy[1], copy[2]}, place.name, nil, {format}, os_text_font("UI", copy[3]))
        text.use_mipfilter = true
        text.element_params = {point .. text_field}
        text.controllers = {{"text_using_parameter", 0, 0}}
    end
end

local function outlined(north, point, field, shown, vertices, indices, material, grow)
    local big = {}
    for i, v in ipairs(vertices) do big[i] = {v[1] * grow, v[2] * grow} end
    for _, shape in ipairs({{big, os_material("BG")}, {vertices, material}}) do
        at_point(addMesh(nil, shape[1], indices, {0, 0}, "triangles", north, nil, shape[2]), point, field, shown)
    end
end
local function circle(radius)
    local vertices, indices = {{0, 0}}, {}
    for i = 1, 20 do
        local a = math.rad(i * 18)
        vertices[i + 1] = {radius * math.sin(a), radius * math.cos(a)}
        for _, k in ipairs({0, i, i % 20 + 1}) do indices[#indices + 1] = k end
    end
    return vertices, indices
end
local BOX = {0, 1, 2, 0, 2, 3}
local function is(value) return {"parameter_compare_with_number", 0, value} end

function draw_phone_maps(content, on_server)
    local map = addPlaceholder(nil, {0, 0}, content)
    map.element_params = {"PHONE_MAP_SHOWN"}
    map.controllers = {{"parameter_compare_with_number", 0, 1}}
    local center = addPlaceholder(nil, {0, PHONE.MAP_Y}, map.name).name
    local north = addPlaceholder(nil, {0, 0}, center)
    north.element_params = {"AVIONICS_HDG"}
    north.controllers = {{"rotate_using_parameter", 0, math.rad(1)}}
    north = north.name
    draw_chart(north)

    local EDGE, LINE = MakeMaterial(nil, {0, 0, 0, 170}), MakeMaterial(nil, {120, 125, 130, 255})
    for _, radius in ipairs({PHONE.MAP_RADIUS, PHONE.MAP_RADIUS / 2}) do
        for _, ring in ipairs({{0.011, EDGE}, {0.0045, LINE}}) do
            local e = addMesh(nil, nil, nil, {0, 0}, "triangles", center, nil, ring[2])
            SetCircleMeshStartEnd(e, radius + ring[1], radius - ring[1], 0, 360)
        end
    end
    for i = 0, 11 do
        local a, long = math.rad(i * 30), i % 3 == 0 and 0 or 0.05
        if long > 0 then
            for _, tick in ipairs({{0.012, EDGE}, {0.005, LINE}}) do
                local e = addMesh(nil, {{-tick[1], PHONE.MAP_RADIUS}, {tick[1], PHONE.MAP_RADIUS}, {tick[1], PHONE.MAP_RADIUS - long}, {-tick[1], PHONE.MAP_RADIUS - long}},
                    BOX, {0, 0}, "triangles", north, nil, tick[2])
                e.init_rot = {-math.deg(a)}
            end
        end
    end
    for i, letter in ipairs({"N", "E", "S", "W"}) do
        local a = math.rad((i - 1) * 90)
        local badge = addPlaceholder(nil, {PHONE.MAP_RADIUS * math.sin(a), PHONE.MAP_RADIUS * math.cos(a)}, north)
        badge.element_params = {"AVIONICS_HDG"}
        badge.controllers = {{"rotate_using_parameter", 0, -math.rad(1)}}
        disc(badge.name, 0.075, os_material(letter == "N" and "INK" or "BG"))
        add_os_text(badge.name, nil, letter, "UI", 0.064, letter == "N" and "BG" or "INK", "CenterCenter", 0, 0)
    end

    local a = math.rad(135)
    for _, ring in ipairs({{PHONE.MAP_RADIUS, "PHONE_SA_RANGE", 0.36}, {PHONE.MAP_RADIUS / 2, "PHONE_SA_HALF", 0.36}}) do
        local x, y = ring[1] * math.sin(a), ring[1] * math.cos(a)
        os_rounded(center, x, y, ring[3], 0.115, 0.057, "BG")
        add_os_text(center, ring[2], nil, "UI", 0.056, "INK", "CenterCenter", x, y)
    end

    local function map_font(r, g, b) return MakeFont({used_DXUnicodeFontData = "font_dejavu_lgc_sans_22_white"}, {r, g, b, 255}) end
    draw_map("PHONE", center, {
        param = "PHONE_MAP_OWN", lines = PHONE.MAP_LINES, circles = CMFD_MAP.CIRCLES, waypoints = 0, route = PHONE.MAP_ROUTE,
        text = {0.0042, 0.296 * 0.0042, 0, 0}, width = 0.022, red = map_font(255, 60, 50),
    })
    local points = addPlaceholder(nil, {0, 0}, north)
    points.element_params = {"PHONE_APP"}
    points.controllers = {{"parameter_in_range", 0, 0.5, PHONE_APP.SERVER_MAP - 0.5}}
    points = points.name
    local DISC, DISC_INDICES = circle(0.052)
    for i = 1, PHONE.MAP_AIRFIELDS do
        local field = "PHONE_MAP_AF" .. i
        outlined(points, field, "_ON", is(1), DISC, DISC_INDICES, os_material("ACCENT"), 1.25)
        at_point(addMesh(nil, {{-0.009, 0.038}, {0.009, 0.038}, {0.009, -0.038}, {-0.009, -0.038}}, BOX, {0, 0}, "triangles", points, nil, os_material("INK")),
            field, "_ON", is(1), nil, "_RUNWAY")
        point_text(points, field, "_ON", is(1), "_NAME", "%s", "INK", 0.056, 0.085)
    end
    for i = 1, PHONE.MAP_WAYPOINTS do
        local point = "PHONE_MAP_WP" .. i
        outlined(points, point, "_ON", is(1), {{0, 0.05}, {0.05, 0}, {0, -0.05}, {-0.05, 0}}, BOX, os_material("ROUTE"), 1.35)
        point_text(points, point, "_ON", is(1), "_NUMBER", "%02.0f", "INK", 0.056, 0.075)
    end

    if on_server then
        local server = addPlaceholder(nil, {0, 0}, north)
        server.element_params = {"PHONE_APP"}
        server.controllers = {{"parameter_compare_with_number", 0, PHONE_APP.SERVER_MAP}}
        server = server.name
        local ZONES = {[PHONE_POINT.BLUE] = "BLUE", [PHONE_POINT.RED] = "RED", [PHONE_POINT.NEUTRAL] = "SOFT"}
        for slot, count in pairs(PHONE_POINT_SLOTS) do
            for i = 1, count do
                local point = "PHONE_SRV_" .. slot .. i
                if slot == "ZONE" then
                    for kind, color in pairs(ZONES) do outlined(server, point, "_KIND", is(kind), DISC, DISC_INDICES, os_material(color), 1.25) end
                else
                    outlined(server, point, "_KIND", is(PHONE_POINT.TARGET), {{0, 0.075}, {0.075, 0}, {0, -0.075}, {-0.075, 0}}, BOX, os_material("WARN"), 1.25)
                    outlined(server, point, "_KIND", is(PHONE_POINT.PILOT), {{0, 0.075}, {0.07, -0.055}, {-0.07, -0.055}}, {0, 1, 2}, os_material("GREEN"), 1.3)
                end
                point_text(server, point, "_KIND", {"parameter_in_range", 0, 0.5, 9}, "_NAME", "%s", "INK", 0.056, 0.09)
            end
        end
        local ring = addMesh(nil, nil, nil, {0, 0}, "triangles", center, nil, os_material("INK"))
        SetCircleMeshStartEnd(ring, 0.112, 0.092, 0, 360)
        ring.element_params = {"PHONE_APP", "PHONE_SRV_SEL", "PHONE_SRV_SEL_X", "PHONE_SRV_SEL_Y"}
        ring.controllers = {{"parameter_compare_with_number", 0, PHONE_APP.SERVER_MAP}, {"parameter_compare_with_number", 1, 1},
            {"move_left_right_using_parameter", 2, GetScale()}, {"move_up_down_using_parameter", 3, GetScale()}}
    end

    local own = addPlaceholder(nil, {0, 0}, center)
    own.element_params = {"PHONE_OWN_ON", "PHONE_OWN_X", "PHONE_OWN_Y"}
    own.controllers = {{"parameter_compare_with_number", 0, 1}, {"move_left_right_using_parameter", 1, GetScale()},
        {"move_up_down_using_parameter", 2, GetScale()}}
    for _, shape in ipairs({{{{0, 0.15}, {0.125, -0.125}, {0, -0.065}, {-0.125, -0.125}}, "BG"}, {{{0, 0.11}, {0.085, -0.09}, {0, -0.045}, {-0.085, -0.09}}, "INK"}}) do
        addMesh(nil, shape[1], BOX, {0, 0}, "triangles", own.name, nil, os_material(shape[2]))
    end
end

function draw_map_zoom(parent, color, square)
    for side, x in pairs({[-1] = -0.8, [1] = 0.8}) do
        os_rounded(parent, x, -1.22, 0.33, 0.33, square and 0.06 or 0.165, square and "EDGE" or "BG")
        os_rounded(parent, x, -1.22, 0.30, 0.30, square and 0.05 or 0.15, square and "BG" or "RAISED")
        addFillBox(nil, 0.12, 0.022, "CenterCenter", {x, -1.22}, parent, nil, os_material(color))
        if side == 1 then addFillBox(nil, 0.022, 0.12, "CenterCenter", {x, -1.22}, parent, nil, os_material(color)) end
    end
end
