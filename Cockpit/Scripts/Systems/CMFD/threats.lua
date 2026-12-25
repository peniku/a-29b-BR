-- SAM sites of the mission for the HSD, as briefed before take-off: position at the start of the mission
-- and maximum range of the type. Nothing is updated in flight.
-- Source: the mission file that DCS leaves unpacked in its temporary folder. It is used only if it has
-- our own route, which proves it is the mission being flown and gives our side. If not, no threats.

-- Launchers: DCS unit name, name on the HSD (must start with a letter), maximum range in m
local LAUNCHERS = {
    ["S_75M_Volhov"] = {"SA2", 43000}, ["5p73 s-125 ln"] = {"SA3", 18000}, ["S-200_Launcher"] = {"SA5", 255000},
    ["Kub 2P25 ln"] = {"SA6", 25000}, ["Osa 9A33 ln"] = {"SA8", 10300}, ["Strela-1 9P31"] = {"SA9", 4200},
    ["S-300PS 5P85C ln"] = {"SA10", 120000}, ["S-300PS 5P85D ln"] = {"SA10", 120000},
    ["SA-11 Buk LN 9A310M1"] = {"SA11", 50000}, ["Strela-10M3"] = {"SA13", 5000}, ["Tor 9A331"] = {"SA15", 12000},
    ["CHAP_TorM2"] = {"SA15", 16000}, ["2S6 Tunguska"] = {"SA19", 8000}, ["CHAP_PantsirS1"] = {"SA22", 20000},
    ["HQ-7_LN_SP"] = {"HQ7", 15000}, ["HQ-7_LN_P"] = {"HQ7", 15000}, ["Hawk ln"] = {"HAWK", 45000},
    ["Patriot ln"] = {"PATRIOT", 100000}, ["NASAMS_LN_B"] = {"NASAMS", 15000}, ["NASAMS_LN_C"] = {"NASAMS", 15000},
    ["CHAP_IRISTSLM_LN"] = {"IRIST", 40000}, ["Roland ADS"] = {"ROLAND", 8000}, ["rapier_fsa_launcher"] = {"RAPIER", 6800},
    ["M48 Chaparral"] = {"CHAPRL", 8500},
}
local SITE_SIZE = 5000      -- m; launchers of the same type closer than this are one site

local function list(t) return pairs(type(t) == "table" and t or {}) end

local function load_mission()
    if not lfs or not loadfile then return nil end
    local chunk = loadfile(lfs.tempdir() .. "/Mission/mission")
    if not chunk then return nil end
    local env = {}          -- the file only fills this table
    setfenv(chunk, env)
    chunk()
    return env.mission
end

-- Calls f(side, category, group) for each group of the mission
local function each_group(mission, f)
    for side, coalition in list(mission.coalition) do
        for _, country in list(coalition.country) do
            for category, groups in list(country) do
                if type(groups) == "table" then
                    for _, group in list(groups.group) do f(side, category, group) end
                end
            end
        end
    end
end

local function own_side(mission, route)
    local found
    each_group(mission, function(side, category, group)
        local points = category == "plane" and group.route and group.route.points
        if not points or #points ~= #route then return end
        for i, point in ipairs(points) do
            if math.abs(point.x - route[i].x) > 1 or math.abs(point.y - route[i].y) > 1 then return end
        end
        found = side
    end)
    return found
end

local function find_sites(mission, side)
    local sites = {}
    each_group(mission, function(other, category, group)
        if category ~= "vehicle" or other == side or other == "neutrals" then return end
        if group.hidden or group.hiddenOnMFD or group.lateActivation then return end
        for _, unit in list(group.units) do
            local launcher = LAUNCHERS[unit.type]
            if launcher then
                local site
                for _, s in ipairs(sites) do
                    if s.name == launcher[1] and math.sqrt((s.x - unit.x) ^ 2 + (s.y - unit.y) ^ 2) < SITE_SIZE then site = s break end
                end
                if not site then
                    site = {name = launcher[1], range = launcher[2], x = unit.x, y = unit.y, count = 0}
                    sites[#sites + 1] = site
                end
                -- centre of the launchers
                site.count = site.count + 1
                site.x = site.x + (unit.x - site.x) / site.count
                site.y = site.y + (unit.y - site.y) / site.count
                site.range = math.max(site.range, launcher[2])
            end
        end
    end)
    return sites
end

-- List of {name, range, x, y}, in m, empty if the mission cannot be read
function load_mission_threats()
    local ok, sites = pcall(function()
        local route = get_mission_route()
        if type(route) ~= "table" or #route == 0 then return {} end
        local mission = load_mission()
        local side = mission and own_side(mission, route)
        return side and find_sites(mission, side) or {}
    end)
    return ok and sites or {}
end
