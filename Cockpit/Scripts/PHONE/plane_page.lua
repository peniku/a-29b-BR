local PICTURE, SIDE, MIDDLE_Y = 1536, 1.62, 0.56
local PIXEL = SIDE / PICTURE
local STORE, TONE, CAP, SMALL = PHONE_PLANE.STORE, PHONE_OS.TONE, PHONE_OS.CAP, PHONE_OS.SMALL
local function at(px, py) return (px - PICTURE / 2) * PIXEL, MIDDLE_Y - (py - PICTURE / 2) * PIXEL end

local SHAPES = {
    PROP = {{600, 0}, {936, 0}, {936, 112}, {600, 112}}, ENGINE = {{680, 112}, {856, 112}, {856, 318}, {680, 318}},
    COCKPIT = {{694, 318}, {842, 318}, {842, 800}, {694, 800}}, FUSELAGE = {{690, 800}, {846, 800}, {846, 1169}, {690, 1169}},
    TAIL = {{700, 1169}, {836, 1169}, {836, 1310}, {700, 1310}}, FIN = {{750, 1230}, {786, 1230}, {792, 1392}, {744, 1392}}, RUDDER = {{742, 1392}, {794, 1392}, {794, 1536}, {742, 1536}},
    WING_L_IN = {{350, 395}, {692, 395}, {692, 684}, {350, 639}}, WING_L_MID = {{161, 395}, {350, 395}, {350, 639}, {161, 615}}, WING_L_OUT = {{0, 395}, {161, 395}, {161, 615}, {0, 594}},
    AILERON_L = {{0, 594}, {334, 637}, {334, 720}, {0, 690}}, FLAP_L = {{334, 637}, {690, 684}, {690, 770}, {334, 720}},
    STAB_L = {{440, 1300}, {746, 1300}, {746, 1403}, {440, 1403}}, ELEVATOR_L = {{440, 1403}, {742, 1403}, {742, 1480}, {440, 1480}},
}
for _, name in ipairs({"WING_%s_IN", "WING_%s_MID", "WING_%s_OUT", "AILERON_%s", "FLAP_%s", "STAB_%s", "ELEVATOR_%s"}) do
    local right = {}
    for i, point in ipairs(SHAPES[name:format("L")]) do right[i] = {PICTURE - point[1], point[2]} end
    SHAPES[name:format("R")] = right
end
local PYLONS = {{331, 541}, {442, 541}, {768, 603}, {1094, 541}, {1205, 541}}
local COUNT_Y = 800
local FLIR = {768, 250}
local WHEELS = {{768, 190}, {517, 585}, {1019, 585}}

local STORE_SHAPES = {
    [STORE.BOMB] = {{0, 105}, {13, 80}, {18, 45}, {18, 5}, {9, -55}, {24, -80}, {24, -100}},
    [STORE.MISSILE] = {{0, 130}, {7, 112}, {7, 78}, {24, 58}, {7, 58}, {7, -85}, {26, -110}, {26, -128}},
    [STORE.POD] = {{0, 92}, {16, 86}, {23, 66}, {23, -78}, {17, -90}},
    [STORE.TANK] = {{0, 170}, {15, 135}, {26, 80}, {28, 20}, {25, -60}, {14, -130}, {0, -165}},
}
STORE_SHAPES[STORE.EMPTY] = STORE_SHAPES[STORE.POD]

function draw_phone_plane(content)
    local root = os_group(content, 0, 0, {{"PHONE_PL_ON", 1}})
    local function piece(shape, color, when)
        local vertices, places = {}, {}
        for i, point in ipairs(shape) do
            vertices[i] = {at(point[1], point[2])}
            places[i] = {point[1] / PICTURE, point[2] / PICTURE}
        end
        os_only(os_picture(root, os_picture_material("a29b_phone_plane.png", color), 0, 0, vertices, places), when)
    end
    piece({{0, 0}, {PICTURE, 0}, {PICTURE, PICTURE}, {0, PICTURE}}, "PLANE")
    for _, name in ipairs({"FLAP_L", "FLAP_R"}) do piece(SHAPES[name], "ACCENT", {{"PHONE_PL_FLAPS", 1}}) end
    for _, name in ipairs(PHONE_PLANE.ZONES) do
        piece(SHAPES[name], "WARN", {{"PHONE_PL_" .. name, 1}})
        piece(SHAPES[name], "RED", {{"PHONE_PL_" .. name, 2}})
    end

    for i, wheel in ipairs(WHEELS) do
        local x, y = at(wheel[1], wheel[2])
        for state, color in ipairs({"DONE", "WARN", "RED"}) do
            local when = {{"PHONE_PL_GEAR" .. i, state}}
            os_rounded(root, x, y, 0.05, 0.088, 0.024, "BG", when)
            os_rounded(root, x, y, 0.034, 0.072, 0.016, color, when)
        end
    end

    local function store_shape(parent, look, edge, color, when)
        local vertices, indices = {}, {}
        for i, point in ipairs(STORE_SHAPES[look]) do
            local x, y = (point[1] + edge) * PIXEL, (point[2] + (point[2] > 0 and edge or -edge)) * PIXEL
            vertices[2 * i - 1], vertices[2 * i] = {-x, y}, {x, y}
            if i > 1 then
                for _, k in ipairs({2 * i - 4, 2 * i - 3, 2 * i - 1, 2 * i - 4, 2 * i - 1, 2 * i - 2}) do indices[#indices + 1] = k end
            end
        end
        os_only(addMesh(nil, vertices, indices, {0, 0}, "triangles", parent, nil, os_material(color)), when)
    end
    for i, pylon in ipairs(PYLONS) do
        local p = "PHONE_PL_S" .. i
        local x, y = at(pylon[1], pylon[2])
        local place = os_group(root, x, y)
        for look in pairs(STORE_SHAPES) do
            store_shape(place, look, 9, "BG", {{p .. "_LOOK", look}})
            store_shape(place, look, 0, look == STORE.EMPTY and "INK3" or "INK", {{p .. "_LOOK", look}, {p .. "_SEL", 0}})
            store_shape(place, look, 0, "ACCENT", {{p .. "_LOOK", look}, {p .. "_SEL", 1}})
        end
        local _, count_y = at(0, COUNT_Y)
        add_os_text(root, p .. "_COUNT", nil, "UI", 0.056, "INK", "CenterCenter", x, count_y)
    end
    local x, y = at(FLIR[1], FLIR[2])
    local flir = {{"PHONE_PL_FLIR", 1}}
    os_rounded(root, x, y, 0.082, 0.082, 0.041, "BG", flir)
    os_rounded(root, x, y, 0.064, 0.064, 0.032, "INK", flir)
    os_rounded(root, x, y, 0.03, 0.03, 0.015, "BG", flir)

    for side, color in pairs({[22] = "RED", [1514] = "DONE"}) do
        x, y = at(side, 512)
        os_rounded(root, x, y, 0.07, 0.07, 0.035, "INK", {{"PHONE_PL_STROBE", 1}})
        os_rounded(root, x, y, 0.042, 0.042, 0.021, color, {{"PHONE_PL_NAV", 1}})
    end

    for i, place in ipairs({{-0.92, 1.2, "Left"}, {0.92, 1.2, "Right"}, {-0.92, 0.06, "Left"}, {0.92, 0.06, "Right"}}) do
        local p, align = "PHONE_PL_F" .. i, place[3] .. "Center"
        add_os_text(root, p .. "_NAME", nil, "UI", CAP.LABEL, "INK2", align, place[1], place[2] + 0.07)
        for tone, color in pairs({[TONE.NORMAL] = "INK", [TONE.WARN] = "WARN", [TONE.RED] = "RED"}) do
            add_os_text(root, p, nil, "UI", CAP.FIGURE, color, align, place[1], place[2] - 0.075, {{p .. "_TONE", tone}})
        end
    end
end
