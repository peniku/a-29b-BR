local Terrain = require('terrain')

local NM = 0.000539957
local KIND, TONE, STYLE, CAP = PHONE_OS.KIND, PHONE_OS.TONE, PHONE_OS.TEXT_STYLE, PHONE_OS.CAP
local SLOTS, TABS, SKIN = PHONE_OS.SERVER_SLOTS, PHONE_OS.TABS, PHONE_OS.SKIN
local MAX_BLOCKS, MAX_TEXT, MAX_POINTS = 60, 900, 200
local NAME_LENGTH = 12
local TOUCH_REACH = 0.3

local time = os.time
local cut, tr = phone_cut, phone_tr
local function clamp(value, low, high) return math.max(low, math.min(high, value)) end
local function list(value) return type(value) == "table" and value or {} end
local function clean(value, length)
    if type(value) == "table" then value = value[phone_language()] or value.en end
    if type(value) ~= "string" and type(value) ~= "number" then return nil end
    return phone_text(tostring(value):sub(1, (length or 40) * 2)):sub(1, length or 40)
end

local function to_metres(lat, lon)
    if type(lat) ~= "number" or type(lon) ~= "number" or math.abs(lat) > 90 or math.abs(lon) > 180 then return nil end
    local ok, x, y = pcall(Terrain.convertLatLonToMeters, lat, lon)
    if ok and x and y then return x, y end
end

local function wrap(text)
    local lines, line = {}, ""
    for word in text:gmatch("%S+") do
        local longer = line == "" and word or line .. " " .. word
        if line ~= "" and PHONE_OS.width(longer, "BODY", CAP.TEXT) > 1.84 then
            lines[#lines + 1] = line
            line = word
        else
            line = longer
        end
    end
    lines[#lines + 1] = line
    return lines
end

local function tone_of(value) return type(value) == "string" and TONE[value:upper()] or TONE.NORMAL end

local function read_block(source)
    source = list(source)
    local kind = source.kind
    local open = type(source.open) == "string" and source.open or nil
    if kind == "item" then
        return {kind = KIND.ITEM, title = clean(source.title) or "", detail = clean(source.detail, 60), value = clean(source.value), tone = tone_of(source.tone), open = open}
    elseif kind == "pair" then
        local left, right = list(source.left), list(source.right)
        return {kind = KIND.PAIR, clean(left.title) or "", clean(left.value) or "", clean(right.title) or "", clean(right.value) or "", tone_of(left.tone), tone_of(right.tone)}
    elseif kind == "hero" then
        return {kind = KIND.HERO, title = clean(source.title) or "", value = clean(source.value) or "", detail = clean(source.detail, 60), tone = tone_of(source.tone),
            open = open, progress = type(source.progress) == "number" and clamp(source.progress, 0, 1) or nil}
    elseif kind == "text" or kind == "heading" then
        return {kind = KIND.TEXT, text = clean(source.text, MAX_TEXT) or "", heading = kind == "heading"}
    end
end

local function cells_of(blocks, first)
    local cells, lines = {}, {}
    local function end_text()
        for i = 1, #lines, 2 do cells[#cells + 1] = {kind = KIND.TEXT, lines[i], lines[i + 1] or {" ", STYLE.NORMAL}} end
        lines = {}
    end
    for i, block in ipairs(blocks) do
        if block.kind == KIND.TEXT then
            if block.heading then
                end_text()
                lines[1] = {cut(PHONE_OS.CAPITALS.MONO and block.text:upper() or block.text, "MONO", CAP.LABEL, 1.84), STYLE.HEADING}
            else
                for _, line in ipairs(wrap(block.text)) do lines[#lines + 1] = {line, STYLE.NORMAL} end
            end
        else
            end_text()
            if block.kind == KIND.HERO and (i > 1 or first) then
                block = {kind = KIND.ITEM, title = block.title, detail = block.detail, value = block.value, tone = block.tone, open = block.open}
            end
            cells[#cells + 1] = block
            if block.kind == KIND.HERO then cells[#cells + 1] = false end
        end
    end
    end_text()
    return cells
end

local function read_blocks(source)
    local blocks = {}
    for i, block in ipairs(list(source)) do
        if i > MAX_BLOCKS then break end
        blocks[#blocks + 1] = read_block(block)
    end
    return blocks
end
local function read_page(source)
    local page = {title = clean(source.title) or "", sub = clean(source.sub, 60)}
    local point = list(source.point)
    local x, y = to_metres(point.lat, point.lon)
    if x then
        page.point = {x = x, y = y}
        page.mark = type(source.waypoint) == "number" and {number = source.waypoint} or nil
    end
    page.cells = cells_of(read_blocks(source.blocks), x ~= nil)
    if type(source.map) == "table" then
        page.map = {}
        for i, item in ipairs(source.map) do
            if i > MAX_POINTS then break end
            item = list(item)
            local px, py = to_metres(item.lat, item.lon)
            local kind = type(item.kind) == "string" and PHONE_POINT[item.kind:upper()]
            if px and kind then
                page.map[#page.map + 1] = {kind = kind, name = clean(item.name, NAME_LENGTH) or "", x = px, y = py,
                    open = type(item.open) == "string" and item.open or nil}
            end
        end
    end
    return page
end

function new_server_app(os, phone)
    local app = {}
    local put, put_text = phone.put, os.put_text
    local source, pages
    local stack = {}
    local tabs = {}
    local raw_source
    local marks = {}
    local function place(point) return point.x .. " " .. point.y end
    local map_near, map_sel

    local function current() return stack[#stack] end
    local function view_of(id, page, view)
        view = view or {id = id}
        view.page, view.cells, view.acts, view.tabs = page, page.cells, tabs, true
        return view
    end
    local function push(id, page)
        stack[#stack + 1] = view_of(id, page)
        map_sel = nil
        phone.show_app()
        os.new_page()
    end
    local function open_page(id, page)
        page = page or pages[id]
        if page then push(id, page) end
    end

    local seen = {}
    local function use(raw)
        pages, tabs = {}, {}
        raw_source = raw
        for id, page in pairs(raw.pages) do
            if type(id) == "string" and type(page) == "table" then pages[id] = read_page(page) end
        end
        source = {name = clean(raw.name) or "Server", mode = raw.mode == "mission" and 2 or raw.mode == "server" and 1 or nil}
        put_text("PHONE_SRV_LETTER", source.name:match("%a") and source.name:match("%a"):upper())
        local first, second = source.name:match("^(%S+)%s+(.+)$")
        local home = {title = source.name, cells = {{kind = KIND.BANNER, title = first or source.name, second = second, detail = clean(raw.status, 60), live = clean(raw.live, 40)}, false}}
        for _, cell in ipairs(cells_of(read_blocks(raw.home), false)) do home.cells[#home.cells + 1] = cell end
        pages.home = home
        for _, page in pairs(pages) do
            for _, card in ipairs(page.cells) do
                local open = card and card.open
                if open and pages[open] then card.act = function() open_page(open) end end
            end
        end
        local function add_tab(icon, name, open)
            local number = #tabs + 1
            tabs[number] = function() app.open_tab(number) end
            source[number] = open
            put("PHONE_SRV_T" .. number .. "_ICON", icon)
            put_text("PHONE_SRV_T" .. number .. "_NAME", cut(name, "BODY", CAP.TAB, 0.31))
        end
        add_tab(PHONE_OS.ICONS.home, tr("Home"), "home")
        for _, icon in ipairs(list(raw.apps)) do
            icon = list(icon)
            if #tabs < TABS and pages[icon.open] then add_tab(PHONE_OS.ICONS[icon.icon] or PHONE_OS.ICONS.server, clean(icon.name, 14) or "", icon.open) end
        end
        for i = 1, TABS do
            if i > #tabs then put("PHONE_SRV_T" .. i .. "_ICON", 0) end
            put("PHONE_SRV_T" .. i .. "_X", i <= #tabs and ((i - 0.5) / #tabs - 0.5) * 1.96 or 0)
        end
        for _, notice in ipairs(list(raw.notices)) do
            notice = list(notice)
            local last = notice["until"]
            if not source.notice and type(last) == "number" and last > time() and notice.id and not seen[notice.id] then
                source.notice = {id = notice.id, title = clean(notice.title) or "", text = clean(notice.text, 60), open = notice.open}
            end
        end
    end
    local function show_tab(number)
        for i = 1, TABS do put("PHONE_SRV_T" .. i .. "_ACTIVE", i == number and 1 or 0) end
    end
    function app.update(raw)
        local old, number = stack, 1
        use(raw)
        stack = {{id = "home"}}
        for i, view in ipairs(old) do
            local page = pages[view.id]
            if not page or page.title ~= view.page.title then break end
            view.main = nil
            stack[i] = view
        end
        for _, view in ipairs(stack) do view_of(view.id, pages[view.id], view) end
        for i = 1, #tabs do if source[i] == stack[1].id then number = i end end
        show_tab(number)
        map_sel = nil
    end
    function app.translate() app.update(raw_source) end

    function app.name() return source.name:match("%S+") or source.name end

    function app.open_tab(number)
        if not source[number] then return end
        show_tab(number)
        stack = {}
        push(source[number], pages[source[number]])
    end
    function app.open() app.open_tab(1) end
    function app.notify()
        local notice = source and source.notice
        if not notice then return end
        source.notice, seen[notice.id] = nil, true
        put("PHONE_SRV_NEW", 1)
        local rest = "  |  " .. notice.title
        os.toast(cut(source.name, "UI", CAP.LABEL, 1.45 - PHONE_OS.width(rest, "UI", CAP.LABEL)) .. rest, notice.text, pages[notice.open] and function()
            put("PHONE_SRV_NEW", 0)
            app.open()
            open_page(notice.open)
        end)
    end

    function app.back()
        if #stack <= 1 then return false end
        stack[#stack] = nil
        map_sel = nil
        os.new_page()
        return true
    end
    function app.is_map() return current().page.map ~= nil end

    function app.tick()
        for _, mark in pairs(marks) do
            if mark.saving and phone.saved() then
                mark.saving = nil
                phone.steer(mark.number)
                os.toast(tr("Waypoint set"), string.format(tr("Flying to WP %02d"), mark.number))
            end
        end
    end
    local function bearing_distance(point)
        local x, y = phone.position()
        local dx, dy = point.x - x, point.y - y
        return math.floor(math.deg(math.atan2(dy, dx)) + 0.5) % 360, math.sqrt(dx * dx + dy * dy)
    end

    local function fly_to(view)
        local point = view.page.point
        if not point then return end
        local mark = view.page.mark or marks[place(point)]
        if mark then
            phone.steer(mark.number)
            os.toast("Waypoint", string.format(tr("Flying to WP %02d"), mark.number))
            return
        end
        local number = phone.free_waypoint()
        if phone.save(number, point.x, point.y) then marks[place(point)] = {number = number, saving = true} end
    end

    local function point_cards(view)
        local bearing, distance = bearing_distance(view.page.point)
        local speed = phone.speed()
        local mark = view.page.mark or marks[place(view.page.point)]
        local time = speed > 20 and string.format("  |  %.0f min", distance / speed / 60) or ""
        local active = mark and not mark.saving and phone.active_waypoint() == mark.number
        local cells = {{kind = KIND.HERO, title = tr("Distance"), value = phone_distance(distance), detail = string.format(tr("Bearing %03d`"), bearing) .. time,
                arrow = bearing - phone.heading()}, false,
            {kind = active and KIND.DONE or KIND.ACTION, act = function() fly_to(view) end,
                title = mark and tr(mark.saving and "Saving WP %02d" or active and "Flying to WP %02d" or "Fly to WP %02d"):format(mark.number)
                    or string.format("%s  |  WP %02d", tr("Fly there"), phone.free_waypoint())}}
        for _, card in ipairs(view.page.cells) do cells[#cells + 1] = card end
        return cells
    end

    local function show_map(page, range)
        local scale, heading = NM / range * PHONE.MAP_RADIUS, phone.heading()
        local near = {}
        for _, point in ipairs(page.map) do
            local bearing, distance = bearing_distance(point)
            local a = math.rad(bearing - heading)
            near[#near + 1] = {point = point, bearing = bearing, distance = distance, x = distance * scale * math.sin(a), y = distance * scale * math.cos(a)}
        end
        table.sort(near, function(a, b) return a.distance < b.distance end)
        map_near = {}
        local used, card = {ZONE = 0, MARK = 0}, near[1]
        for _, item in ipairs(near) do
            if item.point == map_sel then card = item end
            local slot = item.point.kind <= PHONE_POINT.LAST_ZONE and "ZONE" or "MARK"
            if used[slot] < PHONE_POINT_SLOTS[slot] and item.distance * scale < PHONE.MAP_EDGE - 0.05 then
                used[slot] = used[slot] + 1
                map_near[#map_near + 1] = item
                local prefix = "PHONE_SRV_" .. slot .. used[slot]
                put(prefix .. "_KIND", item.point.kind)
                put_text(prefix .. "_NAME", item.point.name)
                put(prefix .. "_DIST", item.distance * scale)
                put(prefix .. "_BRG", item.bearing)
            end
        end
        for slot, count in pairs(PHONE_POINT_SLOTS) do
            for i = used[slot] + 1, count do put("PHONE_SRV_" .. slot .. i .. "_KIND", 0) end
        end
        local visible = card and math.abs(card.x) < 0.98 and card.y > -1.2 and card.y < 1.15
        put("PHONE_SRV_SEL", visible and 1 or 0)
        if visible then
            put("PHONE_SRV_SEL_X", card.x)
            put("PHONE_SRV_SEL_Y", card.y)
        end
        if not card then return {kind = KIND.ITEM, title = tr("Nothing on this map"), tone = TONE.NORMAL} end
        local tones = {[PHONE_POINT.BLUE] = TONE.BLUE, [PHONE_POINT.RED] = TONE.RED, [PHONE_POINT.TARGET] = TONE.WARN, [PHONE_POINT.PILOT] = TONE.GREEN}
        return {kind = KIND.ITEM, title = card.point.name, detail = tr(card.point == map_sel and "Touched" or "Nearest"), tone = tones[card.point.kind] or TONE.NORMAL,
            value = string.format("%03d` %.0f NM", card.bearing, card.distance * NM), act = function()
                if card.point.open and pages[card.point.open] then return open_page(card.point.open) end
                open_page("map " .. card.point.name, {title = card.point.name, sub = tr("Map point"), cells = {}, point = {x = card.point.x, y = card.point.y}})
            end}
    end

    function app.show(range)
        local view = current()
        local page = view.page
        local status = source.mode and not app.stale and {source.mode, tr(source.mode == 2 and "Mission" or "Live")} or nil
        local back = #stack > 1
        if page.map then
            os.header(SKIN.SERVER, page.title, tr("Touch a point"), back, status)
            view.cells = {show_map(page, range)}
            return os.show(view)
        end
        local banner = view.cells[view.first or 1]
        if banner and banner.kind == KIND.BANNER then
            os.header(SKIN.SERVER, "", nil, false, status)
        else
            os.header(SKIN.SERVER, page.title, page.sub, back, status)
        end
        if page.point then
            view.cells, view.main = point_cards(view), 3
        end
        for _, card in ipairs(page.cells) do
            local point = card and card.kind == KIND.ITEM and card.open and pages[card.open] and pages[card.open].point
            if point and (card.away or not card.detail) then
                local bearing, distance = bearing_distance(point)
                card.away, card.detail = true, string.format("%03d`  %.0f NM", bearing, distance * NM)
            end
        end
        os.show(view)
    end

    function app.touch(row, column, x, y)
        local slot = math.floor(row / 2)
        if not app.is_map() or slot <= 1 or slot > SLOTS then return os.touch(row, column) end
        if slot == SLOTS then
            if column == 1 or column == 6 then phone.zoom(column == 1 and 1 or -1) end
            return
        end
        local best, best_distance = nil, TOUCH_REACH
        for _, item in ipairs(map_near or {}) do
            local distance = math.sqrt((item.x - x) ^ 2 + (item.y - y) ^ 2)
            if distance < best_distance then best, best_distance = item, distance end
        end
        map_sel = best and best.point
    end
    function app.select()
        if app.is_map() then current().main = 1 end
        os.select()
    end

    for _, name in ipairs({"NEW", "SEL", "SEL_X", "SEL_Y"}) do put("PHONE_SRV_" .. name, 0) end
    for i = 1, TABS do
        for _, name in ipairs({"_ICON", "_X", "_ACTIVE"}) do put("PHONE_SRV_T" .. i .. name, 0) end
        put_text("PHONE_SRV_T" .. i .. "_NAME", nil)
    end
    for kind, count in pairs(PHONE_POINT_SLOTS) do
        for i = 1, count do
            local prefix = "PHONE_SRV_" .. kind .. i
            for _, name in ipairs({"_KIND", "_DIST", "_BRG"}) do put(prefix .. name, 0) end
            put_text(prefix .. "_NAME", "-")
        end
    end

    return app
end
