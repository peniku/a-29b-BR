local DLL = LockOn_Options.script_path .. "../../bin/A29B_server.dll"
local KEEP = 120
local time = os.time

local HOST = PHONE_SERVER.host
dofile(LockOn_Options.script_path.."Systems/PHONE/server_data.lua")
local function pages_of(body)
    if PHONE_SERVER.chimera then return type(body.pages) == "table" and body or nil end
    local pages = phone_server_pages(body)
    pages.name = PHONE_SERVER.name
    return pages
end
local WAITING = {en = "Connecting...", pt = "Conectando..."}
local NO_ANSWER = {en = "No answer from the server. Showing data from DCS.", pt = "O servidor não respondeu. Mostrando dados do DCS."}
local UPDATE = {en = "Update the A-29B to use this app.", pt = "Atualize o A-29B para usar este app."}
local REFUSED = {
    [401] = {text = {en = "Not available in this mission.", pt = "Não disponível nesta missão."}},
    [403] = {text = {en = "Turned off on this server.", pt = "Desligado neste servidor."}, wait = 600},
    [426] = {text = UPDATE},
}

function new_server_link(app, airfields, route)
    local function note(text)
        local pages = phone_dcs_pages(text, airfields, route)
        pages.name = PHONE_SERVER.name
        return pages
    end
    local function load(name)
        local ok, call = pcall(package.loadlib, DLL, name)
        return ok and call
    end
    local open, ask, poll = load("server_open"), load("server_ask"), load("server_poll")
    local function start() return open(HOST, PHONE_SERVER.path, PHONE_SERVER.token) end
    if not (open and ask and poll and start()) then
        app.update(note(UPDATE))
        return nil
    end

    local link = {}
    local due
    local answered
    local keep, failures = true, 0
    local function drop(text)
        answered = nil
        start()
        app.update(note(text))
    end
    app.update(note(WAITING))
    local opened = false
    function link.open()
        if not opened then opened, due = true, 0 end
    end

    local function read(status, wait, body)
        local now = time()
        local pages = status == 200 and type(body) == "table" and body.v == 1 and pages_of(body)
        if pages or status == 304 and answered then
            if pages then
                keep = body.keep == true
                app.update(pages)
            end
            answered, failures, app.stale = now, 0, false
            due = now + math.max(wait, 10) + math.random(0, 5)
            return
        end
        local refused = REFUSED[status]
        if refused then
            drop(refused.text)
            due = refused.wait and now + refused.wait
            return
        end
        failures, app.stale = failures + 1, true
        due = now + (wait > 0 and wait or math.min(60, 10 * 2 ^ (failures - 1)))
        if not answered then app.update(note(NO_ANSWER)) end
    end

    function link.tick()
        if answered and not keep and time() - answered > KEEP then
            drop(WAITING)
            due = time()
        end
        local status, wait, body = poll()
        if status then read(status, wait, body) end
        if due and time() >= due then
            due = nil
            ask()
        end
    end

    return link
end
