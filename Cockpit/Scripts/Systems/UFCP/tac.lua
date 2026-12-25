-- Methods

function update_tac()
    local text = ""
    text = text .. "TAC MENU\n"
    text = text .. "1CTLN 2AVOID 3        \n"
    text = text .. "4     5      6        \n"
    text = text .. "7     8      9        \n"
    UFCP_TEXT:set(text)
end

function SetCommandTacMenu(command,value)
    if command == device_commands.UFCP_1 and value == 1 then
        ufcp_sel_format = UFCP_FORMAT_IDS.TAC_CTLN
    elseif command == device_commands.UFCP_2 and value == 1 then
        ufcp_sel_format = UFCP_FORMAT_IDS.TAC_AVOID
    end
end

-- CTLN and AVOID: points loaded from the data cartridge. UP and DOWN change the point.
-- nav.lua answers with the position (UFCP_TAC_* parameters).
local TAC_INDEX = get_param_handle("UFCP_TAC_INDEX")        -- index in nav_fyt_list, 0: none
local TAC_READY = get_param_handle("UFCP_TAC_READY")        -- index answered, negative: empty point
local TAC_LAT = get_param_handle("UFCP_TAC_LAT")
local TAC_LON = get_param_handle("UFCP_TAC_LON")
local TAC_RADIUS = get_param_handle("UFCP_TAC_RADIUS")
local TAC_BRG = get_param_handle("UFCP_TAC_BRG")
local TAC_DIST = get_param_handle("UFCP_TAC_DIST")

local tac_ctln, tac_avoid = 1, 1

local function degrees(value, width, positive, negative)
    local abs = math.abs(value)
    return string.format("%s%0" .. width .. ".0f$%05.2f'", value >= 0 and positive or negative, math.floor(abs), (abs % 1) * 60)
end

local function tac_text(title, number, index, radius)
    TAC_INDEX:set(index)
    local text = string.format("%s %2.0f^\n", title, number)
    if TAC_READY:get() ~= index then return text .. "NO DATA" end
    text = text .. "LAT  " .. degrees(TAC_LAT:get(), 2, "N ", "S ") .. "\nLON  " .. degrees(TAC_LON:get(), 3, "E", "W")
    text = text .. string.format("\nBRG %03.0f  DIST %3.0fNM", TAC_BRG:get(), TAC_DIST:get())
    if radius then text = text .. string.format("\nRADIUS %4.0fNM", TAC_RADIUS:get()) end
    return text
end

local function tac_step(number, command, value, last)
    if value == 1 and command == device_commands.UFCP_UP then return number % last + 1 end
    if value == 1 and command == device_commands.UFCP_DOWN then return (number - 2) % last + 1 end
    return number
end

function update_tac_ctln()
    UFCP_TEXT:set(tac_text("TAC CTLN", tac_ctln, 100 + tac_ctln, false))
end

function SetCommandTacCtln(command,value)
    tac_ctln = tac_step(tac_ctln, command, value, 10)
end

function update_tac_avoid()
    UFCP_TEXT:set(tac_text("TAC AVOID", tac_avoid, 110 + tac_avoid, true))
end

function SetCommandTacAvoid(command,value)
    tac_avoid = tac_step(tac_avoid, command, value, 10)
end