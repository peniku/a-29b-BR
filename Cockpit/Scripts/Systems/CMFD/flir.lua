dofile(LockOn_Options.script_path.."FLIR/flir_config.lua")

dev:listen_command(Keys.Cage)
dev:listen_command(Keys.TDCX)
dev:listen_command(Keys.TDCY)
dev:listen_command(Keys.TDC_Depress)

local FLIR_FOV = get_param_handle("FLIR_FOV")
local FLIR_LASER_ON = get_param_handle("FLIR_LASER_ON")
local FLIR_LOS_DIST = get_param_handle("FLIR_LOS_DIST")

-- Written here, read by the CMFD and UFCP pages
local FLIR_LASER_CODE = get_param_handle("FLIR_LASER_CODE")
local FLIR_LASER_CODE_SET = get_param_handle("FLIR_LASER_CODE_SET")     -- code requested by the UFCP, 0 when idle
local FLIR_LCODE_EDIT = get_param_handle("FLIR_LCODE_EDIT")
local FLIR_LCODE_TEXT = get_param_handle("FLIR_LCODE_TEXT")
local FLIR_LCODE_BLINK = get_param_handle("FLIR_LCODE_BLINK")
local FLIR_SLEW_NAME = get_param_handle("FLIR_SLEW_NAME")
local FLIR_LASER_MSG = get_param_handle("FLIR_LASER_MSG")     -- 0 none, 1 firing, 2 refused by the turret

FLIR_LASER_CODE:set(FLIR_CONFIG.laser_code_default)
FLIR_LASER_CODE_SET:set(0)
FLIR_LASER_MSG:set(0)
FLIR_LCODE_EDIT:set(0)
FLIR_LCODE_TEXT:set("[____]")
FLIR_LCODE_BLINK:set(0)

local slew_sel = FLIR_CONFIG.slew_default
FLIR_SLEW_NAME:set(FLIR_CONFIG.slew_names[slew_sel])

-- Slew ----------------------------------------------------------------------

local slew_x, slew_y = 0, 0             -- TDC, -1 to 1
local slew_sent_x, slew_sent_y = 0, 0   -- last values given to the turret
local slew_wait = 0

local function slew_axis(value)
    local size = math.abs(value)
    local dead = FLIR_CONFIG.slew_deadzone
    if size <= dead then return 0 end
    size = math.min(1, (size - dead) / (1 - dead))
    size = math.max(FLIR_CONFIG.slew_step, math.floor(size / FLIR_CONFIG.slew_step + 0.5) * FLIR_CONFIG.slew_step)
    return value > 0 and size or -size
end

local function slew_gain()
    local fov = math.deg(FLIR_FOV:get())
    if fov <= 0 then return 1 end
    return fov * FLIR_CONFIG.slew_rates[slew_sel] / FLIR_CONFIG.slew_base
end

local function slew_stop(flir)
    if slew_sent_x ~= 0 then flir:SetCommand(slew_sent_x > 0 and flir_commands.SlewRight or flir_commands.SlewLeft, 0) end
    if slew_sent_y ~= 0 then flir:SetCommand(slew_sent_y > 0 and flir_commands.SlewUp or flir_commands.SlewDown, 0) end
    slew_sent_x, slew_sent_y = 0, 0
end

local function flir_shown(cmfdnumber)
    return get_param_handle("CMFD"..cmfdnumber.."Format"):get() == SUB_PAGE_ID.FLIR
        and get_param_handle("CMFD"..cmfdnumber.."On"):get() == 1
end

local function update_slew()
    local doi = get_param_handle("CMFDDoi"):get()
    -- The TDC release never arrives here if the DOI or the page changes meanwhile
    if (slew_x ~= 0 or slew_y ~= 0) and not ((doi == 1 or doi == 2) and flir_shown(doi)) then
        slew_x, slew_y = 0, 0
    end

    if slew_wait > 0 then slew_wait = slew_wait - update_time_step end

    local gain = slew_gain()
    local x, y = slew_x * gain, slew_y * gain
    if x == slew_sent_x and y == slew_sent_y then return end
    if slew_wait > 0 and (x ~= 0 or y ~= 0) then return end

    -- The turret only takes a new speed after a stop: while moving, a new value changes its acceleration only
    local flir = GetDevice(devices.FLIR)
    slew_stop(flir)
    if x ~= 0 then flir:SetCommand(x > 0 and flir_commands.SlewRight or flir_commands.SlewLeft, math.abs(x)) end
    if y ~= 0 then flir:SetCommand(y > 0 and flir_commands.SlewUp or flir_commands.SlewDown, math.abs(y)) end
    slew_sent_x, slew_sent_y = x, y
    slew_wait = FLIR_CONFIG.slew_period
end

-- Laser code ----------------------------------------------------------------

local code_text = ""
local code_blink = 0

local function set_laser_code(text)
    if not flir_laser_code_valid(text) then return false end
    local code = tonumber(text)
    local ok, err = pcall(function() GetDevice(devices.FLIR):set_laser_code(code) end)
    if not ok then
        log.alert("FLIR: set_laser_code failed: "..tostring(err))
        return false
    end
    FLIR_LASER_CODE:set(code)
    return true
end

local function code_edit(on)
    code_text = ""
    code_blink = 0
    FLIR_LCODE_EDIT:set(on and 1 or 0)
end

local code_digits = {
    [28] = "1", [27] = "2", [26] = "3", [25] = "4", [24] = "5",
    [7] = "6", [8] = "7", [9] = "8", [10] = "9", [11] = "0",
}

-- Same buttons as the number entry of the SMS and HSD formats
local function SetCommandCode(oss)
    if oss == 1 then
        code_edit(false)
    elseif oss == 2 then
        if code_text == "" then code_edit(false) else code_text = code_text:sub(1, -2) end
    elseif oss == 3 then
        if set_laser_code(code_text) then code_edit(false) else code_blink = 1 end
    elseif code_digits[oss] then
        if code_text:len() < 4 then code_text = code_text .. code_digits[oss] else code_blink = 1 end
    end
end

local function update_code()
    local request = FLIR_LASER_CODE_SET:get()
    if request ~= 0 then
        FLIR_LASER_CODE_SET:set(0)
        set_laser_code(string.format("%04.0f", request))
    end

    if FLIR_LCODE_EDIT:get() == 1 and not (flir_shown(1) or flir_shown(2)) then code_edit(false) end
    if code_blink > 0 then code_blink = code_blink - update_time_step end
    FLIR_LCODE_BLINK:set((code_blink > 0 and math.floor(code_blink * 8) % 2 == 1) and 1 or 0)
    -- Keep the brackets: DCS turns a param text like "1512" into a number, and drawing a number with "%s" crashes the game
    FLIR_LCODE_TEXT:set("[" .. code_text .. string.rep("_", 4 - code_text:len()) .. "]")
end

-- Laser message -------------------------------------------------------------

local laser_asked = -1      -- s since LASR was pressed to fire, -1 when idle

-- avSimplest.dll refuses the laser without a word when the airframe masks the turret or it has no power
local function update_laser_msg()
    local msg = 0
    if FLIR_LASER_ON:get() == 1 then
        laser_asked = -1
        msg = math.floor(get_absolute_model_time() * 4) % 4 == 3 and 0 or 1
    elseif laser_asked >= 0 then
        laser_asked = laser_asked + update_time_step
        if laser_asked > 4 then laser_asked = -1
        elseif laser_asked > 0.4 then msg = 2 end
    end
    FLIR_LASER_MSG:set(msg)
end

-- Page ----------------------------------------------------------------------

function update_flir_page()
    update_slew()
    update_code()
    update_laser_msg()
end

local function press(command)
    local flir = GetDevice(devices.FLIR)
    flir:SetCommand(command, 1)
    flir:SetCommand(command, 0)
end

local flir_oss = {
    [1] = function() press(flir_commands.WFOV) end,
    [2] = function() press(flir_commands.NFOV) end,
    [3] = function() press(flir_commands.Polarity) end,
    [4] = function() press(flir_commands.TrackBrk) end,
    [5] = function() press(flir_commands.Cage) end,
    [6] = function()
        laser_asked = FLIR_LASER_ON:get() == 1 and -1 or 0
        press(flir_commands.LaserOn)
    end,
    [13] = function() code_edit(true) end,
    [14] = function()
        slew_sel = slew_sel % #FLIR_CONFIG.slew_rates + 1
        FLIR_SLEW_NAME:set(FLIR_CONFIG.slew_names[slew_sel])
    end,
}

function SetCommandFlir(command,value, CMFD)
    if command == Keys.TDCX then
        slew_x = slew_axis(value)
        return
    elseif command == Keys.TDCY then
        slew_y = slew_axis(value)
        return
    elseif command == Keys.Cage then
        GetDevice(devices.FLIR):SetCommand(flir_commands.Cage, value)
        return
    elseif command == Keys.TDC_Depress then
        GetDevice(devices.FLIR):SetCommand(flir_commands.TrackBrk, value)
        return
    elseif command == device_commands.CMFD1ButtonGain or command == device_commands.CMFD2ButtonGain then
        if value > 0 then press(flir_commands.GainUp) elseif value < 0 then press(flir_commands.GainDown) end
        return
    end

    if value ~= 1 then return end
    local oss
    if command >= device_commands.CMFD1OSS1 and command <= device_commands.CMFD1OSS28 then
        oss = command - device_commands.CMFD1OSS1 + 1
    elseif command >= device_commands.CMFD2OSS1 and command <= device_commands.CMFD2OSS28 then
        oss = command - device_commands.CMFD2OSS1 + 1
    end

    if FLIR_LCODE_EDIT:get() == 1 then
        SetCommandCode(oss)
    elseif flir_oss[oss] and FLIR.STATUS:get() > 1 then
        flir_oss[oss]()
    end
end

local flir_status_time = 0
local flir_status_old = 0

function post_initialize_flir()
    flir_status_time = get_absolute_model_time()
    flir_status_old = FLIR.STATUS:get()
end

local Terrain = require('terrain')

FLIR = {
    STATUS = get_param_handle("FLIR_STATUS"),
    POLARITY = get_param_handle("FLIR_POL"),
    MODE = get_param_handle("FLIR_MODE"),
    TRACKING = get_param_handle("FLIR_TRK"),
    CAGED = get_param_handle("FLIR_CAGED"),
    ZOOM = get_param_handle("FLIR_ZOOM"),
    TGT_LAT = get_param_handle("FLIR_TGT_LAT"),
    TGT_LON = get_param_handle("FLIR_TGT_LON"),
    TGT_ALT = get_param_handle("FLIR_TGT_ALT"),
    TGT_AVALILABLE = get_param_handle("FLIR_TGT_AVAILABLE"),
}


function text_from_lua_function_flir (number)
    if number == CMFD_TEXT.FLIR_COORDS then
        local lat_m, alt_m, lon_m = sensor_data.getSelfCoordinates()
        local lat, lon = Terrain.convertMetersToLatLon(lat_m, lon_m)
        local text = "LAT " ..  (lat>=0 and "N" or "S") .. string.format(" %02.0f`%04.2f\' ", math.floor(lat), (lat % 1) * 60)
        text = text .. "LON " ..  (lon>=0 and "E" or "W") .. string.format(" %03.0f`%04.2f\' ", math.floor(lon), (lon % 1) * 60)
        return text
    elseif number == CMFD_TEXT.FLIR_FILTER_STATUS then
        return "HI/HI/EN"
    elseif number == CMFD_TEXT.FLIR_SYMBOLOGY then
        return "DAY"
    elseif number == CMFD_TEXT.FLIR_GAIN then
        return "AGN"
    elseif number == CMFD_TEXT.FLIR_SCENE then
        return "MOD"
    elseif number == CMFD_TEXT.FLIR_TRACKER then
        local mode = FLIR.MODE:get();
        if mode == 3 then return "TRK/T"
        elseif mode == 4 then return "TRK/C"
        elseif mode == 5 then return "TRK"
        else return ""
        end
    elseif number == CMFD_TEXT.FLIR_CURRENT_MODE then
        local tracking = FLIR.TRACKING:get()
        local status = FLIR.STATUS:get()
        local caged = FLIR.CAGED:get();
        local mode = FLIR.MODE:get();

        if status > 1 and status < 4 then return "INIT"
        elseif caged == 1 then return "CAGED"
        elseif mode == 5 then return "TRK"
        elseif mode == 6 then return "HDHLD"
        elseif mode == 2 then return "INRPT"
        elseif tracking == 1 then return "AREA"
        elseif tracking == 2 then return "POINT"
        end
        return ""
    elseif number == CMFD_TEXT.FLIR_FOV then
        local zoom = FLIR.ZOOM:get()
        if zoom < 1/5 then return "WIDE"
        elseif zoom < 2/5 then return "2XWIDE"
        elseif zoom < 3/5 then return "MED"
        elseif zoom < 4/5 then return "2XMED"
        elseif zoom < 5/5 then return "NRW"
        else return "2XNRW" end
    elseif number == CMFD_TEXT.FLIR_FREEZE then
        return ""
    elseif number == CMFD_TEXT.FLIR_POLARITY then
        local pol = FLIR.POLARITY:get()
        if pol == 0 then return ""
        elseif pol == 1 then return "BLK"
        else return "WHT" end
    elseif number == CMFD_TEXT.FLIR_STATUS then
        local status = FLIR.STATUS:get()
        if flir_status_old ~= status and status == 5 then
            flir_status_time = get_absolute_model_time()
        end
        flir_status_old = status
        if status < 5 then
            return "BIT"
        elseif status == 5 and (get_absolute_model_time()-flir_status_time) < 5 then
            return "RDY"
        else
            return ""
        end
    elseif number == CMFD_TEXT.FLIR_TARGET then
        if FLIR.TGT_AVALILABLE:get() ~= 0 then
            local lat = FLIR.TGT_LAT:get()
            local lon = FLIR.TGT_LON:get()
            local alt = FLIR.TGT_ALT:get()
            lat, lon = Terrain.convertMetersToLatLon(lat, lon)
            alt = alt * 3.28084
            return string.format("TARGET\n%s  %02.0f`%05.2f'\n%s %03.0f`%05.2f'\n%-5.0f FT",
                lat >= 0 and "N" or "S",
                math.floor(lat),
                (lat % 1) * 60,
                lon >= 0 and "E" or "W",
                math.floor(lon),
                (lon % 1) * 60,
                alt
            )
        else
            return "TARGET\nX  XX`XX.XX'\nX XXX`XX.XX'\n    X FT"
        end
    elseif number == CMFD_TEXT.FLIR_LASER then
        local dist = FLIR_LOS_DIST:get()
        return dist > 0 and string.format("SR %.1f NM", dist / 1852) or ""
    elseif number == CMFD_TEXT.FLIR_WPN_CODE then
        if not FLIR_CONFIG.weapon_code_linked and FLIR_LASER_CODE:get() ~= FLIR_CONFIG.weapon_code then
            return string.format("WPN %d", FLIR_CONFIG.weapon_code)
        end
        return ""
    end

    return nil
end