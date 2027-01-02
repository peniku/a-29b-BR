local DEFAULTS = LockOn_Options.script_path .. "../../Input/A-29B/keyboard/default.lua"
local PLAYER = "Config/Input/A-29B/"
local NAMES = {["="] = "Equals", [";"] = "Semicolon", ["["] = "Left bracket", ["]"] = "Right bracket", ["\\"] = "Backslash", ["`"] = "Grave"}

local keyboard, joystick = {}, {}
local found = {}

local function key_text(key)
    return NAMES[key] or (key:gsub("^JOY_", ""):gsub("^BTN_?(%d)", "BTN %1"):gsub("^BTN_", ""):gsub("_", " "))
end
local function combo_text(key, modifiers)
    local parts = {}
    for _, modifier in ipairs(modifiers or {}) do parts[#parts + 1] = key_text(modifier) end
    parts[#parts + 1] = key_text(key)
    return table.concat(parts, " + ")
end

local function read(path)
    local file = assert(io.open(path, "r"))
    local text = file:read("*a")
    file:close()
    return text
end

local function load_defaults()
    for line in read(DEFAULTS):gmatch("[^\r\n]+") do
        local name, combos = line:match("name%s*=%s*_%('(.-)'%)"), line:match("^%s*{%s*combos%s*=%s*(%b{})")
        if name and combos then
            keyboard[name] = keyboard[name] or {}
            for combo in combos:sub(2, -2):gmatch("%b{}") do
                local modifiers = {}
                for modifier in (combo:match("reformers%s*=%s*(%b{})") or ""):gmatch("'(.-)'") do modifiers[#modifiers + 1] = modifier end
                table.insert(keyboard[name], combo_text(combo:match("key%s*=%s*'(.-)'"), modifiers))
            end
        end
    end
end

local function load_changes(path, binds, device)
    local chunk = assert(loadstring(read(path)))
    setfenv(chunk, {})
    for _, change in pairs(chunk().keyDiffs or {}) do
        local list = binds[change.name] or {}
        binds[change.name] = list
        for _, combo in pairs(change.removed or {}) do
            local text = device .. combo_text(combo.key, combo.reformers)
            for i = #list, 1, -1 do if list[i] == text then table.remove(list, i) end end
        end
        for _, combo in pairs(change.added or {}) do list[#list + 1] = device .. combo_text(combo.key, combo.reformers) end
    end
end

local function try(action, ...)
    local ok, problem = pcall(action, ...)
    if not ok and log and log.info then log.info("A-29B phone: keys not read: " .. tostring(problem)) end
end
function phone_load_keys()
    keyboard, joystick, found = {}, {}, {}
    try(load_defaults)
    for folder, binds in pairs({keyboard = keyboard, joystick = joystick}) do
        pcall(function()
            local path = lfs.writedir() .. PLAYER .. folder .. "/"
            for file in lfs.dir(path) do
                if file:find("%.diff%.lua$") then
                    try(load_changes, path .. file, binds, folder == "joystick" and file:match("^%s*(%S+)") .. "  " or "")
                end
            end
        end)
    end
end

function phone_key(names)
    if not names then return nil end
    if found[names] == nil then
        found[names] = false
        for _, binds in ipairs({keyboard, joystick}) do
            local text
            for name in names:gmatch("[^|]+") do
                text = text or binds[name] and binds[name][1]
                for other, list in pairs(binds) do
                    if not text and other:sub(1, #name + 6) == name .. " else " then text = list[1] end
                end
            end
            found[names] = text and phone_text(text) or found[names]
        end
    end
    return found[names] or nil
end
