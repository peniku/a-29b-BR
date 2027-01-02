local KIND, TONE, CAP, SMALL = PHONE_OS.KIND, PHONE_OS.TONE, PHONE_OS.CAP, PHONE_OS.SMALL
local SLOTS, SKIN, GROUP = PHONE_OS.SLOTS, PHONE_OS.SKIN, PHONE_OS.GROUP
local FONTS = {
    [SKIN.PHONE] = {title = "UI", header = "UI", sub = "UI", label = "UI", value = "UI", figure = "UI", text = "UI"},
    [SKIN.SERVER] = {title = "BODY", header = "TITLE", sub = "MONO", label = "MONO", value = "MONO", figure = "TITLE", text = "BODY"},
}
local CAPITALS = PHONE_OS.CAPITALS

local PRESS_TIME, TOAST_TIME = 0.08, 4

local function clamp(value, low, high) return math.max(low, math.min(high, value)) end

function phone_cut(text, font, cap, space)
    if PHONE_OS.width(text, font, cap) <= space then return text end
    while #text > 0 and PHONE_OS.width(text .. "..", font, cap) > space do text = text:sub(1, -2) end
    return text .. ".."
end
local function styled(text, font, cap, space)
    text = tostring(text or "")
    return phone_cut(CAPITALS[font] and text:upper() or text, font, cap, space)
end
local function fitted(text, font, size, space)
    text = tostring(text or "")
    if CAPITALS[font] then text = text:upper() end
    if PHONE_OS.width(text, font, CAP[size]) <= space then return text, 0 end
    return phone_cut(text, font, SMALL[size], space), 1
end

function new_phone_os(put)
    local os = {}
    local pending
    local key_flash = 0
    local toast
    local view
    local skin, fonts = SKIN.PHONE, FONTS[SKIN.PHONE]
    local rows = SLOTS

    local function put_text(name, text)
        text = tostring(text or "")
        if text == "" then text = " " elseif not text:find("%a") then text = text .. "~" end
        put(name, text)
    end
    os.put_text = put_text
    local function put_fitted(name, size_name, ...)
        local text, small = fitted(...)
        put_text(name, text)
        put(size_name, small)
    end

    function os.new_page()
        pending = nil
        put("PHONE_OS_PRESS", 0)
    end

    function os.toast(title, text, act)
        put_text("PHONE_OS_TOAST_A", phone_cut(title, "UI", CAP.LABEL, 1.45))
        put_fitted("PHONE_OS_TOAST_B", "PHONE_OS_TOAST_S", text, "UI", "BODY", 1.45)
        put("PHONE_OS_TOAST", 1)
        toast = {left = TOAST_TIME, act = act}
    end
    local function end_toast()
        toast = nil
        put("PHONE_OS_TOAST", 0)
    end

    function os.tick(dt)
        local again = false
        if key_flash > 0 then
            key_flash = key_flash - dt
            if key_flash <= 0 then put("PHONE_OS_KEY", 0) end
        end
        if pending then
            pending.left = pending.left - dt
            if pending.left <= 0 then
                local act = pending.act
                pending = nil
                put("PHONE_OS_PRESS", 0)
                act()
                again = true
            end
        end
        if toast then
            toast.left = toast.left - dt
            if toast.left <= 0 then end_toast() end
        end
        return again
    end

    function os.header(new_skin, title, sub, back, status)
        skin, fonts = new_skin, FONTS[new_skin]
        put("PHONE_OS_SKIN", skin)
        local space = back and 1.56 or 1.84
        put_fitted("PHONE_OS_TITLE", "PHONE_OS_TITLE_S", title, fonts.header, "HEADER", space)
        put_text("PHONE_OS_SUB", styled(sub, fonts.sub, CAP.LABEL, space))
        put("PHONE_OS_SUB_ON", sub and 1 or 0)
        put("PHONE_OS_BACK", back and 1 or 0)
        put("PHONE_OS_TX", back and 0.28 or 0)
        put("PHONE_OS_MODE", status and status[1] or 0)
        if status then
            local text = styled(status[2], "MONO", 0.062, 0.7)
            put_text("PHONE_OS_STATUS", text)
            put("PHONE_OS_STATUS_X", 0.88 - PHONE_OS.width(text, "MONO", 0.062) - 0.06)
        end
    end

    local function in_list(card) return card and card.kind == KIND.ITEM end
    local function put_card(i, card, before, after)
        local p = "PHONE_OS_S" .. i
        put(p .. "_KIND", card and card.kind or 0)
        if not card then return end
        local kind = card.kind
        put(p .. "_CHECK", card.check or 0)
        put(p .. "_TC", card.tone or TONE.NORMAL)
        put(p .. "_OPEN", card.act and not card.check and 1 or 0)
        put(p .. "_ARROW_ON", card.arrow and 1 or 0)
        if card.arrow then put(p .. "_ARROW", card.arrow) end
        if kind == KIND.ITEM then
            local arrow, check = card.act and not card.check, card.check and 0.17 or 0
            local value, below = styled(card.value, fonts.value, CAP.VALUE, 1.1), card.detail
            local full = (arrow and 1.54 or 1.6) - check
            local space = full - PHONE_OS.width(value, fonts.value, CAP.VALUE)
            local tight = card.value and (value:sub(-2) == ".." or PHONE_OS.width(card.title, fonts.title, skin == SKIN.SERVER and SMALL.BODY or CAP.BODY) > space)
            local corner = ""
            if skin == SKIN.PHONE then
                below = (tight or card.under) and card.value or nil
                if below then value, space = "", full end
                if card.key then
                    local room = full - (below and PHONE_OS.width(below, fonts.label, CAP.LABEL) + 0.14 or 0)
                    local fits = PHONE_OS.width(card.key, fonts.label, CAP.LABEL) <= room
                    corner = phone_cut(fits and card.key or card.key:gsub("^.*  ", ""), fonts.label, CAP.LABEL, room)
                    below = below or " "
                end
            elseif tight then
                local other = below and PHONE_OS.width(below:upper(), fonts.label, CAP.LABEL) + 0.06 or 0
                corner, value, space = styled(card.value, fonts.label, CAP.LABEL, math.max(1.1, full - other)), "", full
                below = below or " "
            end
            local title, small = styled(card.title, fonts.title, CAP.BODY, space), 0
            if skin == SKIN.SERVER then title, small = fitted(card.title, fonts.title, "BODY", space) end
            put(p .. "_TS", small)
            put_text(p .. "_T", not below and title)
            put_text(p .. "_A", below and title)
            put_text(p .. "_B", below and styled(below, fonts.label, CAP.LABEL, full - (corner ~= "" and PHONE_OS.width(corner, fonts.label, CAP.LABEL) + 0.06 or 0)))
            put_text(p .. "_C", value)
            put_text(p .. "_D", corner)
            put(p .. "_VY", below and (skin == SKIN.SERVER and 0.065 or 0.075) or 0)
            put(p .. "_VX", arrow and 0 or 0.08)
            put(p .. "_TX", check)
            put(p .. "_GROUP", in_list(before) and (in_list(after) and GROUP.MIDDLE or GROUP.LAST) or in_list(after) and GROUP.FIRST or GROUP.ONE)
        elseif kind == KIND.PAIR then
            put_text(p .. "_A", styled(card[1], "BODY", CAP.LABEL, 0.84))
            put_fitted(p .. "_C", p .. "_CS", card[2], "TITLE", "FIGURE", 0.82)
            put_text(p .. "_B", styled(card[3], "BODY", CAP.LABEL, 0.84))
            put_fitted(p .. "_D", p .. "_DS", card[4], "TITLE", "FIGURE", 0.82)
            put(p .. "_TC", card[5])
            put(p .. "_TD", card[6])
        elseif kind == KIND.HERO then
            put_text(p .. "_A", styled(card.title, fonts.label, CAP.LABEL, 1.5))
            put_fitted(p .. "_C", p .. "_CS", card.value, fonts.figure, "HERO", card.arrow and 1.3 or 1.72)
            put_text(p .. "_B", styled(card.detail, fonts.text, CAP.TEXT, 1.72))
            put("PHONE_OS_BAR_ON", card.progress and 1 or 0)
            if card.progress then put("PHONE_OS_BAR", card.progress * PHONE_OS.SEGMENTS) end
        elseif kind == KIND.BANNER then
            put(p .. "_CHECK", card.live and 1 or 0)
            put_text(p .. "_A", styled(card.detail, "MONO", CAP.LABEL, 1.2))
            local small = math.max(select(2, fitted(card.title, "TITLE", "BANNER", 1.05)), (select(2, fitted(card.second, "TITLE", "BANNER", 1.05))))
            for name, text in pairs({_C = card.title, _D = card.second or ""}) do
                put_text(p .. name, styled(text, "TITLE", small == 1 and SMALL.BANNER or CAP.BANNER, 1.05))
            end
            put(p .. "_CS", small)
            put_text(p .. "_B", styled(card.live, "BODY", CAP.TEXT, 1.1))
        elseif kind == KIND.SLIDER then
            put("PHONE_OS_BAR", card.progress * PHONE_OS.SEGMENTS)
        elseif kind == KIND.TEXT then
            put_text(p .. "_A", card[1][1])
            put(p .. "_AS", card[1][2])
            put_text(p .. "_B", card[2][1])
            put(p .. "_BS", card[2][2])
        else
            put_text(p .. "_A", card.title)
        end
    end

    local function last_first() return math.max(1, #view.cells - rows + 1) end
    local function set_first(first, direction)
        first = clamp(first, 1, last_first())
        while view.cells[first] == false and first > 1 and first < last_first() do first = first + direction end
        if view.cells[first] == false and first > 1 then first = first - 1 end
        view.first = first
    end

    function os.show(new_view, grid)
        view = new_view
        local cells = view.cells
        local space = view.tabs and PHONE_OS.SERVER_SLOTS or SLOTS
        local long = #cells > space
        rows = long and space - 1 or space
        set_first(view.first or 1, 1)
        put("PHONE_OS_SLOTS", 1)
        put("PHONE_OS_GRID", grid and 1 or 0)
        for i = 1, SLOTS do
            local at = view.first + i - 1
            local card = i <= rows and cells[at]
            if card and i == rows and (card.kind == KIND.HERO or card.kind == KIND.BANNER) then card = false end
            put_card(i, card, i > 1 and cells[at - 1], i < rows and cells[at + 1])
        end
        put("PHONE_OS_COVER", cells[view.first] and cells[view.first].kind == KIND.BANNER and 0 or 1)
        local sel = view.sel or 0
        put("PHONE_OS_SEL", sel > PHONE_OS.PRESS and sel or sel >= view.first and sel < view.first + rows and sel - view.first + 1 or 0)
        put("PHONE_OS_MORE", long and 1 or 0)
        put("PHONE_OS_UP", view.first > 1 and 1 or 0)
        put("PHONE_OS_DOWN", view.first < last_first() and 1 or 0)
        put_text("PHONE_OS_COUNT", long and string.format(phone_tr("%d-%d of %d"), view.first, math.min(#cells, view.first + rows - 1), #cells))
    end
    function os.hide()
        view = nil
        put("PHONE_OS_SLOTS", 0)
    end
    function os.scroll(step)
        if not view then return end
        set_first((view.first or 1) + step, step > 0 and 1 or -1)
    end

    function os.busy() return pending ~= nil end
    function os.flash_key(number)
        put("PHONE_OS_KEY", number)
        key_flash = PRESS_TIME * 1.5
    end
    local function press(id, act)
        put("PHONE_OS_PRESS", id)
        pending = {left = PRESS_TIME, act = act}
    end

    function os.touch_toast(row)
        if not toast or row > 1 then return false end
        local act = toast.act
        end_toast()
        if act then act() end
        return true
    end

    function os.touch(row, column)
        view.sel = nil
        local slot = view.place and view.place(row, column) or math.floor(row / 2)
        if view.tabs and slot == SLOTS then
            local tab = math.floor((column - 0.5) / PHONE.COLUMNS * #view.acts) + 1
            press(PHONE_OS.PRESS + tab, view.acts[tab])
            return
        elseif view.acts and not view.tabs and row >= PHONE_OS.TILE_ROW then
            local i = math.floor((row - PHONE_OS.TILE_ROW) / PHONE_OS.TILE_ROWS) * 3 + math.ceil(column / 2)
            if view.acts[i] then press(PHONE_OS.PRESS + i, view.acts[i]) end
            return
        elseif #view.cells > rows and slot == rows + 1 then
            if column ~= 3 and column ~= 4 then
                local down = column > 3
                os.flash_key(down and 6 or 5)
                os.scroll(down and rows - 1 or 1 - rows)
            end
            return
        elseif slot < 1 or slot > rows then
            return
        end
        local at = view.first + slot - 1
        local card = view.cells[at]
        if card == false and slot > 1 then
            slot, card = slot - 1, view.cells[at - 1]
        end
        if card and card.step then
            press(slot, function() card.step(column > PHONE.COLUMNS / 2 and 1 or -1) end)
        elseif card and card.act then
            press(slot, card.act)
        end
    end

    function os.move(direction)
        if not view then return end
        local cells, choices, at = view.cells, {}, nil
        for i = 1, #cells do if cells[i] and cells[i].act then choices[#choices + 1] = i end end
        for i = 1, PHONE_OS.TILES do if view.acts and view.acts[i] then choices[#choices + 1] = PHONE_OS.PRESS + i end end
        for i, choice in ipairs(choices) do if choice == view.sel then at = i end end
        local choice = at and choices[at + direction] or not at and direction > 0 and choices[1]
        if not choice and view.acts then choice = choices[direction > 0 and 1 or #choices] end
        if not choice then return os.scroll(direction) end
        view.sel = choice
        if choice > PHONE_OS.PRESS then return end
        if choice < view.first then os.scroll(choice - view.first) elseif choice > view.first + rows - 1 then os.scroll(choice - view.first - rows + 1) end
    end

    function os.select()
        if not view then return end
        local sel = view.sel or view.main or 0
        local act = sel > PHONE_OS.PRESS and view.acts[sel - PHONE_OS.PRESS] or view.cells[sel] and view.cells[sel].act
        if act then act() end
    end

    for _, name in ipairs({"SLOTS", "GRID", "SEL", "PRESS", "KEY", "UP", "DOWN", "MORE", "MODE", "BAR", "BAR_ON", "TOAST",
        "SKIN", "SUB_ON", "BACK", "TX", "TITLE_S", "TOAST_S", "STATUS_X", "COVER"}) do
        put("PHONE_OS_" .. name, 0)
    end
    for _, name in ipairs({"TITLE", "SUB", "COUNT", "STATUS", "TOAST_A", "TOAST_B"}) do put_text("PHONE_OS_" .. name, nil) end
    for i = 1, SLOTS do
        local p = "PHONE_OS_S" .. i
        for _, name in ipairs({"_KIND", "_TC", "_TD", "_AS", "_BS", "_OPEN", "_VX", "_VY", "_CS", "_DS", "_TS", "_TX", "_CHECK", "_GROUP", "_ARROW", "_ARROW_ON"}) do put(p .. name, 0) end
        for _, name in ipairs({"_T", "_A", "_B", "_C", "_D"}) do put_text(p .. name, nil) end
    end

    return os
end
