local KIND, TONE, STYLE = PHONE_OS.KIND, PHONE_OS.TONE, PHONE_OS.TEXT_STYLE
local STORE = PHONE_PLANE.STORE
local PAGE = {ENGINE = 1, FUEL = 2, WEAPONS = 3, SYSTEMS = 4}
local FIRST_CARD = 5

local M_NM = 0.000539957
local EMPTY_MASS, HEAVY = 3356, 300
local DAMAGED, LOST = 0.05, 0.95

local PARTS = {
    {"Left wing", "WING_L_IN", {225}, falls = true, takes = {"WING_L_MID", "WING_L_OUT", "AILERON_L", "FLAP_L"}},
    {"Left wing, middle", "WING_L_MID", {224}, falls = true, takes = {"WING_L_OUT", "AILERON_L"}},
    {"Left wing tip", "WING_L_OUT", {223}, falls = true, takes = {"AILERON_L"}},
    {"Left aileron", "AILERON_L", {226}, falls = true}, {"Left flap", "FLAP_L", {227}, falls = true},
    {"Right wing", "WING_R_IN", {215}, falls = true, takes = {"WING_R_MID", "WING_R_OUT", "AILERON_R", "FLAP_R"}},
    {"Right wing, middle", "WING_R_MID", {214}, falls = true, takes = {"WING_R_OUT", "AILERON_R"}},
    {"Right wing tip", "WING_R_OUT", {213}, falls = true, takes = {"AILERON_R"}},
    {"Right aileron", "AILERON_R", {216}, falls = true}, {"Right flap", "FLAP_R", {217}, falls = true},
    {"Nose", "ENGINE", {146, 149, 150}}, {"Cockpit", "COCKPIT", {65, 298, 299}}, {"Fuselage", "FUSELAGE", {153, 154}},
    {"Tail", "TAIL", {81}, falls = true, takes = {"FIN", "RUDDER", "STAB_L", "STAB_R", "ELEVATOR_L", "ELEVATOR_R"}}, {"Tail cone", "TAIL", {157, 158}},
    {"Fin", "FIN", {244}, falls = true, takes = {"RUDDER"}}, {"Rudder", "RUDDER", {248}, falls = true},
    {"Left stabilizer", "STAB_L", {235}, falls = true, takes = {"ELEVATOR_L"}}, {"Right stabilizer", "STAB_R", {233}, falls = true, takes = {"ELEVATOR_R"}},
    {"Left elevator", "ELEVATOR_L", {239}, falls = true}, {"Right elevator", "ELEVATOR_R", {237}, falls = true},
    {"Nose wheel", nil, {134}}, {"Left wheel", nil, {136}}, {"Right wheel", nil, {135}},
}
local FAILURES = {
    {"Engine fire", "EFM_ENG_FIRE", 0.5, {"ENGINE"}}, {"Engine damaged", "EFM_ENG_DAMAGE", 0.15, {"ENGINE"}}, {"Propeller damaged", "EFM_PROP_DAMAGE", 0.05, {"PROP"}},
    {"Fuel leak", "EFM_FUEL_LEAK", 0.5, {}}, {"Hydraulics failed", "EFM_FAIL_HYD", 0.5, {}}, {"Autopilot failed", "EFM_FAIL_AP", 0.5, {}},
    {"Landing gear damaged", "EFM_GEAR_DAMAGED", 0.5, {}}, {"Flaps jammed", "EFM_FLAPS_JAMMED", 0.5, {"FLAP_L", "FLAP_R"}},
    {"Wing structure damaged", "EFM_WING_DAMAGED", 0.5, {"WING_L_IN", "WING_R_IN"}},
}
local STATIONS = {"Left, outer", "Left, inner", "Centre", "Right, inner", "Right, outer"}
local STORES = {
    AIM9P = {"AIM-9P", STORE.MISSILE}, AIM9L = {"AIM-9L", STORE.MISSILE}, AIM9P5 = {"AIM-9P5", STORE.MISSILE}, AIM9M = {"AIM-9M", STORE.MISSILE}, AIM9X = {"AIM-9X", STORE.MISSILE},
    MAA1B = {"MAA-1B", STORE.MISSILE}, AGM114 = {"AGM-114K", STORE.MISSILE}, TANK = {"Fuel tank", STORE.TANK},
    LAU61 = {"LAU-61", STORE.POD}, LAU61R = {"LAU-61", STORE.POD}, LAU68 = {"LAU-68", STORE.POD}, AGR20 = {"APKWS M151", STORE.POD}, AGR20M = {"APKWS M282", STORE.POD},
    GBU12 = {"GBU-12", STORE.BOMB}, GBU16 = {"GBU-16", STORE.BOMB}, GBU49 = {"GBU-49", STORE.BOMB}, M117 = {"M-117", STORE.BOMB}, MK81 = {"Mk-81", STORE.BOMB}, MK82 = {"Mk-82", STORE.BOMB},
    MK82SE = {"Mk-82 SE", STORE.BOMB}, MK20RE = {"Mk-20", STORE.BOMB}, CBU97 = {"CBU-97", STORE.BOMB}, CBU105 = {"CBU-105", STORE.BOMB},
}

function new_phone_plane(os, tools)
    local plane, put, put_text, sensors, tr = {}, tools.put, os.put_text, tools.sensors, phone_tr
    local handles = {}
    local function value(name)
        handles[name] = handles[name] or get_param_handle(name)
        return handles[name]:get()
    end
    local function argument(number) return get_aircraft_draw_argument_value(number) end
    local function item(title, text, tone) return {kind = KIND.ITEM, title = tr(title), value = text, tone = tone} end
    local function heading(text) return {kind = KIND.TEXT, {" ", STYLE.NORMAL}, {tr(text), STYLE.HEADING}} end
    local function kg(amount) return string.format("%.0f kg", amount) end
    local function kt(speed) return string.format("%.0f kt", speed) end
    local function on_off(on) return tr(on and "On" or "Off"), on and TONE.GREEN or nil end

    local function faults()
        local list, marks, gone = {}, {}, {}
        local function mark(part, state) if part then marks[part] = math.max(marks[part] or 0, state) end end
        for _, failure in ipairs(FAILURES) do
            if value(failure[2]) > failure[3] then
                list[#list + 1] = {failure[1], nil, TONE.RED}
                for _, part in ipairs(failure[4]) do mark(part, 2) end
            end
        end
        for _, part in ipairs(PARTS) do
            local worst = 0
            for _, number in ipairs(part[3]) do worst = math.max(worst, argument(number)) end
            local lost = part.falls and worst > LOST
            if lost then for _, name in ipairs(part.takes or {}) do gone[name] = true end end
            if gone[part[2]] then
                mark(part[2], 2)
            elseif worst > DAMAGED then
                mark(part[2], lost and 2 or 1)
                list[#list + 1] = {part[1], tr(lost and "Lost" or "Damaged"), lost and TONE.RED or TONE.WARN}
            end
        end
        return list, marks
    end

    local burn
    local function engine_off() return value("EICAS_NG") < 20 end
    local function eicas_tone(name)
        local color = value(name .. "_COR")
        return not engine_off() and (color == 2 and TONE.RED or color == 1 and TONE.WARN) or nil
    end
    local function fuel()
        local total, outside = math.max(sensors.getTotalFuelWeight(), 0), math.max(value("EFM_FUEL_EXT"), 0)
        local kept = value("EFM_FUEL_XFR_OFF") == 1 and outside > 1
        local inside = math.max(total - outside, 0)
        local lasts = burn and burn > 0.005 and not engine_off() and (kept and inside or total) / burn or nil
        local tone = inside <= 125 and TONE.RED or total <= value("UFCP_FUEL_BINGO") and TONE.WARN or nil
        return {total = total, inside = inside, outside = outside, kept = kept, lasts = lasts, tone = tone}
    end
    local function span(seconds)
        local minutes = math.min(math.floor(seconds / 60), 5999)
        return string.format("%dh%02d", math.floor(minutes / 60), minutes % 60)
    end

    local function engine_cells()
        if engine_off() then
            return {item("Engine", tr("Off")), item("T5", string.format("%.0f `C", value("EICAS_T5"))), item("Outside air", string.format("%.0f `C", value("EICAS_OAT")))}
        end
        local function row(title, format, name) return item(title, string.format(format, value(name)), eicas_tone(name)) end
        return {
            row("Torque", "%.0f %%", "EICAS_TQ"), row("T5", "%.0f `C", "EICAS_T5"), row("Gas generator, Ng", "%.1f %%", "EICAS_NG"), row("Propeller, Np", "%.0f %%", "EICAS_NP"),
            row("Oil pressure", "%.0f PSI", "EICAS_OIL_PRESS"), row("Oil temperature", "%.0f `C", "EICAS_OIL_TEMP"), item("Fuel flow", string.format("%.0f kg/h", value("EICAS_FUEL_FLOW"))),
            item("Reverse", on_off(value("EFM_PROP_REVERSE") > 0.5)), item("Outside air", string.format("%.0f `C", value("EICAS_OAT"))),
        }
    end

    local function fuel_cells()
        local now, mass, bingo = fuel(), value("EFM_MASS"), value("UFCP_FUEL_BINGO")
        local speed = tools.speed()
        local detail = now.lasts and string.format(tr("Lasts %s"), span(now.lasts)) or tr("Engine off")
        if now.lasts and speed > 30 then detail = detail .. string.format("  |  %.0f NM", now.lasts * speed * M_NM) end
        local cells = {{kind = KIND.HERO, title = tr("Fuel on board"), value = kg(now.total), detail = detail}, false, item("Internal tanks", kg(now.inside), now.inside <= 125 and TONE.RED or nil)}
        if now.outside > 1 then cells[#cells + 1] = item("External tanks", now.kept and string.format(tr("%s, transfer off"), kg(now.outside)) or kg(now.outside), now.kept and TONE.WARN or nil) end
        cells[#cells + 1] = item("Joker", kg(value("EICAS_FUEL_JOKER")), now.total <= value("EICAS_FUEL_JOKER") and TONE.WARN or nil)
        cells[#cells + 1] = item("Bingo", kg(bingo), now.total <= bingo and TONE.WARN or nil)
        if mass < 1 then return cells end
        local stores = math.max(mass - EMPTY_MASS - now.inside, 0)
        local heavy, load = stores > HEAVY, value("EFM_G_LOAD")
        local over = load > (heavy and 5.5 or 7) or load < (heavy and -2.5 or -3.5)
        local k = math.sqrt(math.max(mass, 2500) / 4000)
        for _, cell in ipairs({
            heading("Weight"), item("Aircraft", kg(mass)), item("Stores and crew", kg(stores)),
            item("G limit", heavy and "+5.5 / -2.5" or "+7.0 / -3.5"), item("G now", string.format("%.1f G", load), over and TONE.RED or nil),
            heading("Speeds at this weight"), item("Rotate", kt(90.9 * k)), item("Approach", kt(112.4 * k)), item("Touchdown", kt(107.5 * k)),
            item("Stall, flaps up", kt(98.7 * k)), item("Stall, flaps down", kt(93.7 * k)),
        }) do cells[#cells + 1] = cell end
        return cells
    end

    local function store(station)
        local count, code = tostring(value("WPN_POS_" .. station .. "_TEXT")):match("^(%d*)(%a.*)$")
        if not code then return nil end
        local known = STORES[code] or {code == "NONAME" and "Other" or code, STORE.BOMB}
        count = tonumber(count) or 1
        return {name = tr(known[1]), look = count == 0 and STORE.EMPTY or known[2], count = count, many = count ~= 1}
    end
    local function selected() return value("WPN_AA_SEL") > 0 and value("WPN_AA_SEL") or value("WPN_AG_SEL") end
    local function master_arm()
        local state = value("WPN_MASS")
        return tr(state == 1 and "Armed" or state == -1 and "Simulation" or "Safe"), state == 1 and TONE.WARN or nil
    end
    local function weapon_cells()
        local cells = {item("Master arm", master_arm()), item("Late arm", tr(value("WPN_LATEARM") == 1 and "On" or "Safe"), value("WPN_LATEARM") == 1 and TONE.WARN or nil), heading("Stations")}
        for i, name in ipairs(STATIONS) do
            local load = store(i)
            local text = load and load.name .. (load.many and " x" .. load.count or "") or tr("Empty")
            cells[#cells + 1] = item(name, text, load and selected() == i and TONE.GREEN or nil)
        end
        local function left(title, count, low) return item(title, string.format("%.0f", count), count <= 0 and TONE.RED or count <= low and TONE.WARN or nil) end
        for _, cell in ipairs({
            item("FLIR", tr(store(6) and "Fitted" or "Not fitted")), heading("Rounds left"), left("Left gun", value("WPN_GUNS_L"), 50), left("Right gun", value("WPN_GUNS_R"), 50),
            left("Flares", value("WPN_FLARES"), 10), left("Chaff", value("WPN_CHAFF"), 10), heading("Laser"), item("Code", string.format("%04.0f", value("FLIR_LASER_CODE"))),
        }) do cells[#cells + 1] = cell end
        return cells
    end

    local strobe_seen = -10
    local function strobe()
        local now = get_absolute_model_time()
        if argument(83) > 0 then strobe_seen = now end
        return now - strobe_seen < 1
    end
    local GEAR = {0, 5, 3}
    local function gear()
        local down, up = true, true
        for _, number in ipairs(GEAR) do
            down, up = down and argument(number) > 0.95, up and argument(number) < 0.05
        end
        return down and "Down" or up and "Up" or "Moving", down and TONE.GREEN or not up and TONE.WARN or nil
    end
    local function position(title, number, closed, opened, tone)
        local at = argument(number)
        return item(title, at < 0.03 and tr(closed) or at > 0.85 and tr(opened) or string.format("%.0f %%", at * 100), at >= 0.03 and tone or nil)
    end
    local function system_cells()
        local cells = {}
        for _, fault in ipairs(faults()) do cells[#cells + 1] = item(fault[1], fault[2] or tr("Fault"), fault[3]) end
        if #cells == 0 then cells[1] = item("Faults", tr("None"), TONE.GREEN) end
        local state, tone = gear()
        for _, cell in ipairs({
            heading("Position"), item("Landing gear", tr(state), tone), position("Flaps", 9, "Up", "Down"), position("Airbrake", 21, "Closed", "Open", TONE.WARN), position("Canopy", 38, "Closed", "Open", TONE.WARN),
            heading("Power and cabin"), item("Hydraulics", string.format("%.0f PSI", value("EICAS_HYD")), eicas_tone("EICAS_HYD")), item("Battery", string.format("%.1f V", value("EICAS_BAT_VOLT"))),
            item("Main bus", on_off(value("ELEC_MAIN_BAR_OK") == 1)), item("Cabin altitude", string.format("%.0f ft", value("EICAS_CAB_PRESS")), eicas_tone("EICAS_CAB_PRESS")),
            heading("Lights"), item("Navigation", on_off(argument(49) > 0)), item("Strobe", on_off(strobe())), item("Beacon", on_off(argument(200) > 0)),
            item("Landing", on_off(argument(51) > 0)), item("Taxi", on_off(argument(208) > 0)),
        }) do cells[#cells + 1] = cell end
        return cells
    end

    local PAGES = {{"Engine", engine_cells}, {"Fuel and weight", fuel_cells}, {"Weapons", weapon_cells}, {"Systems", system_cells}}
    function plane.title(page) return tr(PAGES[page][1]) end
    function plane.status()
        local count = #(faults())
        return count == 0 and tr("No faults") or count == 1 and tr("1 fault") or string.format(tr("%d faults"), count)
    end
    function plane.cells(page, open)
        if page then return PAGES[page][2]() end
        local cells = {}
        for i = 1, FIRST_CARD - 1 do cells[i] = false end
        local list = faults()
        local fire, limit = value("EFM_ENG_FIRE") > 0.5, value("EFM_ENG_LIMIT_WARN") > 0.5
        local arm, arm_tone = master_arm()
        local short = {
            {fire and tr("Fire") or engine_off() and tr("Off") or limit and tr("At the limit") or string.format("Ng %.0f %%", value("EICAS_NG")), fire and TONE.RED or limit and TONE.WARN or nil},
            {value("EFM_MASS") > 1 and kg(value("EFM_MASS")) or ""}, {arm, arm_tone},
            {#list == 0 and "OK" or plane.status(), #list == 0 and TONE.GREEN or list[1][3]},
        }
        for i, one in ipairs(short) do
            cells[#cells + 1] = {kind = KIND.ITEM, title = plane.title(i), value = one[1], tone = one[2], act = function() open(i) end}
        end
        return cells
    end
    function plane.place(row, column)
        if row > 9 then return nil end
        local middle, page = column == 3 or column == 4, PAGE.SYSTEMS
        if row == 4 or row == 5 then page = middle and PAGE.SYSTEMS or PAGE.WEAPONS
        elseif row < 4 then page = middle and PAGE.ENGINE or PAGE.FUEL
        elseif not middle then page = PAGE.ENGINE end
        return FIRST_CARD - 1 + page
    end

    function plane.draw(shown)
        if not shown then return put("PHONE_PL_ON", 0) end
        local list, marks = faults()
        local open = argument(38) > 0.03
        for _, name in ipairs(PHONE_PLANE.ZONES) do put("PHONE_PL_" .. name, marks[name] or name == "COCKPIT" and open and 1 or 0) end
        put("PHONE_PL_FLAPS", argument(9) > 0.1 and 1 or 0)
        local broken = value("EFM_GEAR_DAMAGED") > 0.5
        for i, number in ipairs(GEAR) do
            local at = argument(number)
            put("PHONE_PL_GEAR" .. i, broken and 3 or at > 0.95 and 1 or at > 0.05 and 2 or 0)
        end
        put("PHONE_PL_NAV", argument(49) > 0 and 1 or 0)
        put("PHONE_PL_STROBE", argument(83) > 0 and 1 or 0)
        put("PHONE_PL_FLIR", store(6) and 1 or 0)
        for i = 1, #STATIONS do
            local p, load = "PHONE_PL_S" .. i, store(i)
            put(p .. "_LOOK", load and load.look or 0)
            put(p .. "_SEL", load and selected() == i and 1 or 0)
            put_text(p .. "_COUNT", load and load.many and load.count or nil)
        end
        local now, off = fuel(), engine_off()
        for i, figure in ipairs({
            {"Fuel", kg(now.total), now.tone}, {"Lasts", now.lasts and span(now.lasts) or "-", now.lasts and now.tone or nil},
            {"Torque", off and "-" or string.format("%.0f %%", value("EICAS_TQ")), eicas_tone("EICAS_TQ")}, {"T5", string.format("%.0f `C", value("EICAS_T5")), eicas_tone("EICAS_T5")},
        }) do
            put_text("PHONE_PL_F" .. i .. "_NAME", tr(figure[1]))
            put_text("PHONE_PL_F" .. i, figure[2])
            put("PHONE_PL_F" .. i .. "_TONE", figure[3] or TONE.NORMAL)
        end
        put("PHONE_PL_ON", 1)
    end

    function plane.tick()
        local flow = math.max(sensors.getEngineLeftFuelConsumption(), 0)
        burn = burn and burn + (flow - burn) * 0.05 or flow
    end

    for _, name in ipairs(PHONE_PLANE.ZONES) do put("PHONE_PL_" .. name, 0) end
    for _, name in ipairs({"ON", "FLAPS", "GEAR1", "GEAR2", "GEAR3", "NAV", "STROBE", "FLIR"}) do put("PHONE_PL_" .. name, 0) end
    for i = 1, #STATIONS do
        put("PHONE_PL_S" .. i .. "_LOOK", 0)
        put("PHONE_PL_S" .. i .. "_SEL", 0)
        put_text("PHONE_PL_S" .. i .. "_COUNT", nil)
    end
    for i = 1, 4 do
        put_text("PHONE_PL_F" .. i .. "_NAME", nil)
        put_text("PHONE_PL_F" .. i, nil)
        put("PHONE_PL_F" .. i .. "_TONE", TONE.NORMAL)
    end
    return plane
end
