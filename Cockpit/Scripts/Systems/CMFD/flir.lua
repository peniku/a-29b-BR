dofile(LockOn_Options.script_path.."FLIR/flir_config.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/crew_flir.lua")

dev:listen_command(Keys.Cage)
dev:listen_command(Keys.TDCX)
dev:listen_command(Keys.TDCY)
dev:listen_command(Keys.TDC_Depress)

local FLIR_FOV = get_param_handle("FLIR_FOV")
local FLIR_LASER_ON = get_param_handle("FLIR_LASER_ON")
local FLIR_LASER_ANY = get_param_handle("FLIR_LASER_ANY")     -- crew_flir.lua
local FLIR_LOS_DIST = get_param_handle("FLIR_LOS_DIST")

-- Written here, read by the CMFD and UFCP pages
local FLIR_LASER_CODE = get_param_handle("FLIR_LASER_CODE")
local FLIR_LASER_CODE_SET = get_param_handle("FLIR_LASER_CODE_SET")     -- code requested by the UFCP, 0 when idle
local FLIR_LCODE_EDIT = get_param_handle("FLIR_LCODE_EDIT")
local FLIR_LCODE_TEXT = get_param_handle("FLIR_LCODE_TEXT")
local FLIR_LCODE_BLINK = get_param_handle("FLIR_LCODE_BLINK")
local FLIR_SLEW_NAME = get_param_handle("FLIR_SLEW_NAME")
local FLIR_LASER_MSG = get_param_handle("FLIR_LASER_MSG")     -- LASER_MSG, below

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
local slew_value = {}                   -- last value of each TDC command
local slew_by_axis = false              -- the pilot has a TDC axis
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

-- The TDC buttons send 0 or 1 through the same commands as the axes. The Input files keep the value 1 because DCS drops
-- the buttons assigned by the pilot when it changes there.
local function slew_input(command, value)
    local size = math.abs(value)
    if size > 0 and size < 1 then slew_by_axis = true end
    local button = size == 1 and not slew_by_axis and math.abs(slew_value[command] or 0) % 1 == 0
    slew_value[command] = value
    return slew_axis(button and value * FLIR_CONFIG.slew_button or value)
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
    return get_param_handle("CMFD"..cmfdnumber.."Page"):get() == SUB_PAGE_ID.FLIR
        and get_param_handle("CMFD"..cmfdnumber.."On"):get() == 1
end

local function update_slew(busy)
    local doi = get_param_handle("CMFDDoi"):get()
    -- The TDC release never arrives here if the DOI or the page changes meanwhile
    if (slew_x ~= 0 or slew_y ~= 0) and not (doi >= 1 and flir_shown(doi)) then
        slew_x, slew_y = 0, 0
    end

    if slew_wait > 0 then slew_wait = slew_wait - update_time_step end
    if busy then return end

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

    if FLIR_LCODE_EDIT:get() == 1 and not (flir_shown(1) or flir_shown(2) or flir_shown(3) or flir_shown(4)) then code_edit(false) end
    if code_blink > 0 then code_blink = code_blink - update_time_step end
    FLIR_LCODE_BLINK:set((code_blink > 0 and math.floor(code_blink * 8) % 2 == 1) and 1 or 0)
    -- Keep the brackets: DCS turns a param text like "1512" into a number, and drawing a number with "%s" crashes the game
    FLIR_LCODE_TEXT:set("[" .. code_text .. string.rep("_", 4 - code_text:len()) .. "]")
end

-- Laser message -------------------------------------------------------------

local function press(command, value)
    local flir = GetDevice(devices.FLIR)
    flir:SetCommand(command, value or 1)
    flir:SetCommand(command, 0)
end

-- FLIR_LASER_MSG, same order as the texts in CMFD_FLIR.lua
local LASER_MSG = {NONE = 0, FIRING = 1, NOT_READY = 2, FAILED = 3, REFUSED = 4, OFF_CAGE = 5, OFF_LOOK = 6, STOPPED = 7}
local LASER_MSG_TIME = 4

local laser_asked = -1      -- s since LASR was pressed to fire, -1 when idle
local laser_was_on = false
local laser_off_time = 0    -- s since the laser went off
local laser_off_msg         -- why it is going off, nil when nobody asked for it
local laser_warning, laser_warning_time = LASER_MSG.NONE, 0

local function laser_warn(msg)
    laser_warning, laser_warning_time = msg, msg == LASER_MSG.NONE and 0 or LASER_MSG_TIME
end

-- What the FLIR itself says: 1 to 3 cooling down, 4 damaged, 5 ready
local function laser_fault(other)
    local status = FLIR.STATUS:get()
    if status == 4 then return LASER_MSG.FAILED end
    if status ~= 5 then return LASER_MSG.NOT_READY end
    return other
end

-- avSimplest.dll refuses or stops the laser without a word
local function update_laser_msg()
    if laser_warning_time > 0 then
        laser_warning_time = laser_warning_time - update_time_step
        if laser_warning_time <= 0 then laser_warn(LASER_MSG.NONE) end
    end

    if FLIR_LASER_ON:get() == 1 then
        laser_asked = -1
        laser_was_on, laser_off_time = true, 0
        laser_warn(LASER_MSG.NONE)
    end
    if FLIR_LASER_ANY:get() == 1 then       -- this laser or the one of the other player
        FLIR_LASER_MSG:set(math.floor(get_absolute_model_time() * 4) % 4 == 3 and LASER_MSG.NONE or LASER_MSG.FIRING)
        if FLIR_LASER_ON:get() ~= 1 then laser_was_on, laser_asked = false, -1 end
        return
    end

    if laser_was_on then
        -- The other parameters may arrive a little later than FLIR_LASER_ON
        laser_off_time = laser_off_time + update_time_step
        if laser_off_time > 0.1 then
            laser_warn(laser_off_msg or laser_fault(FLIR.CAGED:get() == 1 and LASER_MSG.OFF_CAGE or LASER_MSG.STOPPED))
            laser_was_on, laser_off_msg = false, nil
        end
    elseif laser_asked >= 0 then
        laser_asked = laser_asked + update_time_step
        if laser_asked > 0.4 then
            laser_asked = -1
            laser_warn(laser_fault(LASER_MSG.REFUSED))
        end
    end
    FLIR_LASER_MSG:set(laser_warning)
end

-- LASR button. The turret keeps the laser on for at least 1 s, so the reason waits for it to go off.
local function laser_button()
    laser_warn(LASER_MSG.NONE)
    if crew_flir_laser_button() then return end
    if FLIR_LASER_ON:get() == 1 then
        laser_asked, laser_off_msg = -1, LASER_MSG.NONE
    else
        laser_asked, laser_off_msg = 0, nil
    end
    press(flir_commands.LaserOn)
end

-- Look at a point ------------------------------------------------------------
-- avSimplest.dll points the turret at FLIR_LOOK_LAT/LON/ALT in every frame while FLIR_LOOK_MODE is 1 or 2, and at
-- FLIR_LOOK_AZ/EL while it is 3. Going back to 0 is not enough to free it: the turret stays slaved to the last point, and
-- slewing does nothing, until a track command changes its mode. So only this file writes FLIR_LOOK_MODE, and every look
-- ends in look_release(), which also locks the ground.

local FLIR_LOOK_MODE = get_param_handle("FLIR_LOOK_MODE")
local FLIR_LOOK_REQ = get_param_handle("FLIR_LOOK_REQ")         -- asked by the UFCP: -1 idle, 0 stop, 1 LOOK, 2 WPT, 3 AZ/EL
local FLIR_LOOK_ON = get_param_handle("FLIR_LOOK_ON")           -- what is being done now, same numbers
local FLIR_LOOK_MSG = get_param_handle("FLIR_LOOK_MSG")
local FLIR_LOOK_WPT = get_param_handle("FLIR_LOOK_WPT")
local FLIR_LOOK_WPT_SET = get_param_handle("FLIR_LOOK_WPT_SET")
local FLIR_LOOK_LAT = get_param_handle("FLIR_LOOK_LAT")
local FLIR_LOOK_LON = get_param_handle("FLIR_LOOK_LON")
local FLIR_LOOK_ALT = get_param_handle("FLIR_LOOK_ALT")
local FLIR_AZ = get_param_handle("FLIR_AZ")
local FLIR_EL = get_param_handle("FLIR_EL")
local NAV_FYT = get_param_handle("CMFD_NAV_FYT")
local NAV_FYT_VALID = get_param_handle("CMFD_NAV_FYT_VALID")

FLIR_LOOK_MODE:set(0)
FLIR_LOOK_REQ:set(-1)
FLIR_LOOK_ON:set(0)
FLIR_LOOK_MSG:set(0)

local LOOK_MSG = {NONE = 0, NO_WPT = 1, NOT_SEEN = 2, NOT_READY = 3}
local TURRET_READY = 5
local TURRET_SLAVED = 2     -- FLIR_MODE while the turret follows a point

local look = {step = "idle", mode = 0, time = 0, steady = 0, error = 0, tries = 0, after = nil, msg_time = 0}

local function look_message(msg)
    FLIR_LOOK_MSG:set(msg)
    look.msg_time = 3
end

local function look_step(step)
    look.step, look.time, look.steady = step, 0, 0
end

-- Ends the look and locks the ground where the turret points. "after": command to press when the turret is free again.
local function look_release(after)
    FLIR_LOOK_MODE:set(0)
    FLIR_LOOK_ON:set(0)
    look.after = after
    look.tries = 0
    look_step("release")
end

-- The pilot took over: true if the command has to wait for the release
local function look_cancel(after)
    if look.step == "idle" then return false end
    if look.step == "release" then look.after = after or look.after else look_release(after) end
    return true
end

local function look_start(mode, waypoint)
    crew_flir_take()
    if FLIR.STATUS:get() ~= TURRET_READY then return look_message(LOOK_MSG.NOT_READY) end
    slew_stop(GetDevice(devices.FLIR))
    if FLIR_LASER_ON:get() == 1 then
        laser_asked, laser_off_msg = -1, LASER_MSG.OFF_LOOK
        crew_flir_laser_button()
        press(flir_commands.LaserOn)
    end
    if FLIR.CAGED:get() == 1 then press(flir_commands.Cage) end
    -- nav.lua fills the point after this file runs, also when the waypoint was edited since the last look
    if mode ~= 3 then FLIR_LOOK_WPT_SET:set(waypoint) end
    look.mode = mode
    FLIR_LOOK_MODE:set(0)
    FLIR_LOOK_ON:set(mode)
    FLIR_LOOK_MSG:set(0)
    look_step("prepare")
end

-- WPT button of the page and key "FLIR to Waypoint"
function flir_look_waypoint()
    crew_flir_take()
    if look_cancel() then return end
    if NAV_FYT_VALID:get() ~= 1 then return look_message(LOOK_MSG.NO_WPT) end
    look_start(2, NAV_FYT:get())
end

-- Angle in degrees between the line of sight and the point
local function look_error()
    local x, y, z = sensor_data.getSelfCoordinates()
    local north, up, east = FLIR_LOOK_LAT:get() - x, FLIR_LOOK_ALT:get() - y, FLIR_LOOK_LON:get() - z
    local distance = math.sqrt(north * north + up * up + east * east)
    if distance < 1 then return 0 end
    local heading, pitch, roll = -sensor_data.getHeading(), sensor_data.getPitch(), sensor_data.getRoll()
    local ahead = north * math.cos(heading) + east * math.sin(heading)
    local right = east * math.cos(heading) - north * math.sin(heading)
    local forward = ahead * math.cos(pitch) + up * math.sin(pitch)
    local above = up * math.cos(pitch) - ahead * math.sin(pitch)
    right, above = right * math.cos(roll) - above * math.sin(roll), right * math.sin(roll) + above * math.cos(roll)

    local az, el = FLIR_AZ:get(), FLIR_EL:get()
    -- Left and right are not told apart: the sign of the turret azimuth was never measured
    local cosine = (math.cos(el) * math.cos(az) * forward + math.sin(el) * above + math.abs(math.cos(el) * math.sin(az) * right)) / distance
    return math.deg(math.acos(math.max(-1, math.min(1, cosine))))
end

local function update_look()
    local request = FLIR_LOOK_REQ:get()
    if request ~= -1 then
        FLIR_LOOK_REQ:set(-1)
        crew_flir_take()
        if request == 0 then look_cancel() else look_start(request, FLIR_LOOK_WPT:get()) end
    end

    if look.msg_time > 0 then
        look.msg_time = look.msg_time - update_time_step
        if look.msg_time <= 0 then FLIR_LOOK_MSG:set(0) end
    end

    if look.step == "idle" then return end
    if FLIR.STATUS:get() ~= TURRET_READY then      -- power lost
        FLIR_LOOK_MODE:set(0)
        FLIR_LOOK_ON:set(0)
        return look_step("idle")
    end
    look.time = look.time + update_time_step

    if look.step == "prepare" then
        if look.time < 0.05 then return end
        if look.mode ~= 3 and FLIR_LOOK_LAT:get() == 0 and FLIR_LOOK_LON:get() == 0 then
            look_release()
            return look_message(LOOK_MSG.NO_WPT)
        end
        FLIR_LOOK_MODE:set(look.mode)
        look.error = 180
        look_step("slew")

    elseif look.step == "slew" and look.mode ~= 3 then      -- AZ/EL holds until the pilot stops it
        local error = look_error()
        local still = math.abs(error - look.error) < update_time_step      -- 1 deg/s
        look.error = error
        look.steady = still and error < 2 and look.steady + update_time_step or 0
        if look.steady >= 0.5 then
            look_release()
        elseif look.time > FLIR_CONFIG.look_timeout then
            look_release()
            look_message(LOOK_MSG.NOT_SEEN)
        end

    elseif look.step == "release" then
        -- The turret needs a frame without the look before it takes the track command
        if look.time < 0.05 + 0.3 * look.tries then return end
        if look.tries == 0 or (FLIR.MODE:get() == TURRET_SLAVED and look.tries < 4) then
            press(flir_commands.TrackBrk)
            look.tries = look.tries + 1
            return
        end
        if FLIR.MODE:get() == TURRET_SLAVED then
            log.alert(string.format("FLIR: turret still slaved after the look, az %s el %s", tostring(FLIR_AZ:get()), tostring(FLIR_EL:get())))
        end
        look_step("idle")
        if look.after then press(look.after) end
        look.after = nil
    end
end

-- Track type -----------------------------------------------------------------
-- FLIR_TRK: 1 or 4 area, 2 or 5 point, 3 inertial, 0 none, 6 air-to-air.
-- The command TrackBrk with 1 only goes between AREA and INR. With 2 (by Pipo, avSimplest.dll) it goes between AREA and POINT.

local FLIR_TRK_NAME = get_param_handle("FLIR_TRK_NAME")

local function track_type()
    local tracking = FLIR.TRACKING:get()
    if tracking == 1 or tracking == 4 then return "AREA"
    elseif tracking == 2 or tracking == 5 then return "POINT"
    elseif tracking == 3 then return "INR" end
    return "---"
end
FLIR_TRK_NAME:set("---")

-- TYPE button: AREA, POINT, INR and AREA again
local function next_track_type()
    crew_flir_take()
    if look_cancel() then return end        -- the release already ends in AREA
    if FLIR.CAGED:get() == 1 then press(flir_commands.Cage) end
    press(flir_commands.TrackBrk, track_type() == "AREA" and 2 or 1)
end

-- Turret of the player who does not hold the FLIR -----------------------------
local crew_turret = {
    press = press,
    laser = function()
        laser_warn(LASER_MSG.NONE)
        laser_asked, laser_off_msg = -1, FLIR_LASER_ON:get() == 1 and LASER_MSG.NONE or nil
        press(flir_commands.LaserOn)
    end,
    follow = function(x, y, z)
        if FLIR.STATUS:get() ~= TURRET_READY or look.step == "release" then return end
        if look.step ~= "follow" then
            slew_stop(GetDevice(devices.FLIR))
            FLIR_LOOK_ON:set(0)
            look_step("follow")
        end
        FLIR_LOOK_LAT:set(x)
        FLIR_LOOK_ALT:set(y)
        FLIR_LOOK_LON:set(z)
        FLIR_LOOK_MODE:set(1)
    end,
    busy = function() return look.step == "release" end,
    cage = function() if not look_cancel(flir_commands.Cage) then press(flir_commands.Cage) end end,
    release = function() if look.step == "follow" then look_cancel() end end,
}

-- Start -----------------------------------------------------------------------
-- avSimplest.dll leaves the turret free at mission start, fixed on the direction in space where the nose pointed at that
-- moment: in a hot start the picture stays there while the aircraft turns. DCS cages it only during the cooling of a cold start.
-- So CAGE is pressed once each time the FLIR becomes ready, if it is not caged yet. Then the pilot presses CAGE to move it.
local status_before = 0

local function update_start()
    local status = FLIR.STATUS:get()
    local ready = status == TURRET_READY and status_before ~= TURRET_READY
    status_before = status
    -- The turret that follows the other player takes the cage from him: who arrives later does not cage a FLIR in use
    if ready and look.step == "idle" and FLIR.CAGED:get() ~= 1 and not crew_flir_following() then press(flir_commands.Cage) end
end

-- Page ----------------------------------------------------------------------

function update_flir_page()
    update_look()
    crew_flir_update(crew_turret)
    update_start()
    update_slew(look.step ~= "idle")
    update_code()
    update_laser_msg()
    FLIR_TRK_NAME:set(FLIR.CAGED:get() == 1 and "---" or crew_flir_track_name() or track_type())
end

-- The zoom and the polarity do not end a look, only the one that follows the other player
local function flir_take()
    crew_flir_take()
    if look.step == "follow" then look_cancel() end
end

local flir_oss = {
    [1] = function() flir_take() press(flir_commands.WFOV) end,
    [2] = function() flir_take() press(flir_commands.NFOV) end,
    [3] = function() flir_take() press(flir_commands.Polarity) end,
    [4] = function() crew_flir_take() if not look_cancel() then press(flir_commands.TrackBrk) end end,
    [5] = function() crew_flir_take() if not look_cancel(flir_commands.Cage) then press(flir_commands.Cage) end end,
    [6] = laser_button,
    [11] = next_track_type,
    [10] = flir_look_waypoint,
    [13] = function() code_edit(true) end,
    [14] = function()
        slew_sel = slew_sel % #FLIR_CONFIG.slew_rates + 1
        FLIR_SLEW_NAME:set(FLIR_CONFIG.slew_names[slew_sel])
    end,
}

function SetCommandFlir(command,value, CMFD)
    if command == Keys.TDCX then
        slew_x = slew_input(command, value)
        if math.abs(slew_x) > 0.2 then crew_flir_take() look_cancel() end
        return
    elseif command == Keys.TDCY then
        slew_y = slew_input(command, value)
        if math.abs(slew_y) > 0.2 then crew_flir_take() look_cancel() end
        return
    elseif command == Keys.Cage then
        if value == 1 then flir_oss[5]() end
        return
    elseif command == Keys.TDC_Depress then
        if value == 1 then flir_oss[4]() end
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
    TGT_LAT = get_param_handle("FLIR_PT_LAT"),
    TGT_LON = get_param_handle("FLIR_PT_LON"),
    TGT_ALT = get_param_handle("FLIR_PT_ALT"),
    TGT_AVALILABLE = get_param_handle("FLIR_PT_AVAILABLE"),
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
        elseif crew_flir_track_name() then return crew_flir_track_name()
        elseif mode == 5 then return "TRK"
        elseif mode == 6 then return "HDHLD"
        elseif mode == 2 then return "INRPT"
        elseif tracking == 1 or tracking == 4 then return "AREA"
        elseif tracking == 2 or tracking == 5 then return "POINT"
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
        if FLIR.TGT_AVALILABLE:get() == 1 then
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