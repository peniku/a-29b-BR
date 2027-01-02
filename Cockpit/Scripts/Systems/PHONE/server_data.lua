local MAX_MISSIONS, MAX_EVENTS = 40, 10
local SIDES = {blue = true, red = true, neutral = true}

local function list(value) return type(value) == "table" and value or {} end
local function number(value) return type(value) == "number" and value >= 0 and value < 1e10 and math.floor(value) or nil end
local function both(en, pt) return {en = en, pt = pt} end
local function item(title, value, open) return value and {kind = "item", title = title, value = value, open = open} end
local function from_now(at)
    local minutes = number(at) and math.ceil((at - os.time()) / 60)
    if not minutes or minutes < 0 then return nil end
    if minutes >= 2880 then return string.format("%d d", minutes / 1440) end
    return minutes >= 60 and string.format("%d h %02d", minutes / 60, minutes % 60) or minutes .. " min"
end

function phone_dcs_pages(text, airfields, route)
    local pages, apps, points, plan = {}, {}, {}, {}
    local home = {{kind = "text", text = text}}
    for i, one in ipairs(route) do
        local id = "wp" .. i
        pages[id] = {title = one.name, sub = both("Flight plan", "Plano de voo"), point = one, waypoint = i}
        plan[i] = {kind = "item", title = one.name, open = id}
        points[i] = {kind = "target", name = one.name, lat = one.lat, lon = one.lon, open = id}
        if i <= 3 then home[#home + 1] = plan[i] end
    end
    for _, field in ipairs(airfields) do points[#points + 1] = {kind = "neutral", name = field.name, lat = field.lat, lon = field.lon} end
    if #points > 0 then
        pages.map = {title = both("Map", "Mapa"), map = points}
        apps[1] = {icon = "map", name = pages.map.title, open = "map"}
    end
    if #plan > 0 then
        pages.plan = {title = both("Flight plan", "Plano de voo"), blocks = plan}
        apps[#apps + 1] = {icon = "marks", name = both("Plan", "Plano"), open = "plan"}
    end
    return {home = home, apps = apps, pages = pages}
end

function phone_server_pages(data)
    local pages, apps, home, points = {}, {}, {}, {}
    local function add(blocks, block) if block then blocks[#blocks + 1] = block end end
    local function add_tab(icon, name, page)
        page.title = name
        pages[icon] = page
        apps[#apps + 1] = {icon = icon, name = name, open = icon}
    end

    local function read(source, most, id, facts)
        local cards = {}
        for i, one in ipairs(list(source)) do
            if i > most then break end
            one = list(one)
            local blocks, value = facts(one, id .. i)
            if one.text then
                add(blocks, {kind = "heading", text = both("Details", "Detalhes")})
                add(blocks, {kind = "text", text = one.text})
            end
            pages[id .. i] = {title = one.name, blocks = blocks, point = one}
            cards[i] = {kind = "item", title = one.name, value = value, open = id .. i}
        end
        return cards
    end
    local missions = read(data.missions, MAX_MISSIONS, "mission", function(one, id)
        points[#points + 1] = {kind = "target", name = one.name, lat = one.lat, lon = one.lon, open = id}
        return {item(both("Reward", "Recompensa"), one.reward)}, one.reward
    end)
    local events = read(data.events, MAX_EVENTS, "event", function(one)
        local starts = from_now(one.starts) or number(one.starts) and both("Started", "Começou")
        return {item(both("Starts in", "Começa em"), starts)}, starts
    end)

    local count = {blue = 0, red = 0}
    for _, zone in ipairs(list(data.zones)) do
        zone = list(zone)
        local side = SIDES[zone.side] and zone.side or "neutral"
        if count[side] then count[side] = count[side] + 1 end
        points[#points + 1] = {kind = side, name = zone.name, lat = zone.lat, lon = zone.lon}
    end

    if count.blue + count.red > 0 then
        add(home, {kind = "pair", left = {title = both("Blue zones", "Zonas azuis"), value = count.blue, tone = "blue"},
            right = {title = both("Red zones", "Zonas vermelhas"), value = count.red, tone = "red"}})
    end
    for i = 1, 3 do add(home, missions[i]) end
    add(home, events[1])
    add(home, item(both("Restart in", "Reinício em"), from_now(data.restart)))

    if #points > 0 then add_tab("map", both("Map", "Mapa"), {map = points}) end
    if #missions > 0 then add_tab("missions", both("Missions", "Missões"), {blocks = missions}) end
    if #events > 0 then add_tab("events", both("Events", "Eventos"), {blocks = events}) end
    if type(data.pilot) == "table" then
        local blocks = {}
        add(blocks, item(both("Name", "Nome"), data.pilot.name))
        add(blocks, item(both("Rank", "Patente"), data.pilot.rank))
        add(blocks, item(both("Credits", "Créditos"), data.pilot.credits))
        if #blocks > 0 then add_tab("pilot", both("Pilot", "Piloto"), {blocks = blocks}) end
    end

    local players, most = number(data.players), number(data.max_players)
    local online = players and (most and players .. " / " .. most or tostring(players))
    return {mode = "server", live = online and both(online .. " online", online .. " online"), home = home, apps = apps, pages = pages}
end
