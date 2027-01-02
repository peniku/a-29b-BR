-- One FLIR for the two players, by Pipo. Loaded by flir.lua.
-- The player who touched the FLIR last holds it. His PC sends the point on the ground at the centre of the picture, and the
-- turret of the other PC looks at that point, with the same zoom, polarity and cage.
dofile(LockOn_Options.script_path.."Systems/crew_sync_api.lua")

local STEP = 0.02
local SEND_PERIOD = 0.1     -- s, same as the DLL
local BEAT_PERIOD = 1       -- s
local BEAT_LIMIT = 4        -- s without a beat: the other player is not there
local PRESS_PERIOD = 0.25   -- s between two presses of a button on the turret that follows
local SMOOTH = 0.12         -- s, the points arrive 10 times a second
local FAR = 20000           -- m, used when there is no ground under the line of sight
local POD = {1.0, -1.4}     -- m, ahead and up, pos in FLIR/device.lua

local Terrain = require('terrain')
local function param(name) return get_param_handle(name) end
local AZ, EL, STATUS, CAGED, ZOOM, POL = param("FLIR_AZ"), param("FLIR_EL"), param("FLIR_STATUS"), param("FLIR_CAGED"), param("FLIR_ZOOM"), param("FLIR_POL")
local TGT = {ON = param("FLIR_TGT_AVAILABLE"), X = param("FLIR_TGT_LAT"), Y = param("FLIR_TGT_ALT"), Z = param("FLIR_TGT_LON")}
-- Locked point for the other systems: the one of this turret, or the one of the other player while this turret follows
local POINT = {ON = param("FLIR_PT_AVAILABLE"), X = param("FLIR_PT_LAT"), Y = param("FLIR_PT_ALT"), Z = param("FLIR_PT_LON")}
local sync_state = param("SYNC_STATE")

-- The DLL also writes in TX what it receives, so TX is always the last value of the two players. 0 is "no value".
local function feed(name) return {tx = param("SYNC_"..name.."_TX"), n = param("SYNC_"..name.."_N")} end
local X, Y, Z, STATE = feed("FLIR_X"), feed("FLIR_Y"), feed("FLIR_Z"), feed("FLIR_STATE")
local BEAT = {[0] = feed("BEAT0"), feed("BEAT1")}
for _, f in ipairs({X, Y, Z, STATE, BEAT[0], BEAT[1]}) do f.tx:set(0) end

-- Laser of each seat, in SYNC_LASEx_TX. Only that seat writes its own.
local LASER = {OFF = 1, ON = 2, SWITCHED_OFF = 3}       -- off by itself (cooling, damaged) or by the player
local LASE = {[0] = param("SYNC_LASE0_TX"), param("SYNC_LASE1_TX")}
local LASER_ON, LASER_ANY = param("FLIR_LASER_ON"), param("FLIR_LASER_ANY")
LASE[0]:set(0)
LASE[1]:set(0)
LASER_ANY:set(0)

local function seat() return get_player_crew_index() == 0 and 0 or 1 end

local owner = 0             -- seat of the player who holds the FLIR
local owner_item = crew_share("FLIR_OWN", function() return owner end, function(value) owner = value end)

local time, send_time, beat_time, press_time = 0, 0, 0, 0
local beat, beat_seen, beat_at = 0, nil, -BEAT_LIMIT
local accompanied = false   -- the other player was there in the last update
local point                 -- where the turret that follows looks now

local function together() return sync_state:get() == 1 and time - beat_at < BEAT_LIMIT end

function crew_flir_following() return owner ~= seat() and together() and STATE.tx:get() > 0 end

function crew_flir_take() owner = seat() end

-- Centre of the picture: x north, y up, z east, and true if the point is locked
local function line_of_sight()
    local x, y, z = sensor_data.getSelfCoordinates()
    local heading, pitch, roll = -sensor_data.getHeading(), sensor_data.getPitch(), sensor_data.getRoll()
    local sh, ch, sp, cp, sr, cr = math.sin(heading), math.cos(heading), math.sin(pitch), math.cos(pitch), math.sin(roll), math.cos(roll)
    local function world(ahead, above, right)   -- from the axes of the aircraft; the same angles as look_error() in flir.lua
        right, above = right * cr + above * sr, above * cr - right * sr
        ahead, above = ahead * cp - above * sp, ahead * sp + above * cp
        return ahead * ch - right * sh, above, ahead * sh + right * ch
    end
    local px, py, pz = world(POD[1], POD[2], 0)
    x, y, z = x + px, y + py, z + pz
    local az, el = AZ:get(), EL:get()
    local dx, dy, dz = world(math.cos(el) * math.cos(az), math.sin(el), math.cos(el) * math.sin(az))
    if TGT.ON:get() == 1 then
        -- The locked point is more exact, but the turret may already be looking away from it
        local tx, ty, tz = TGT.X:get() - x, TGT.Y:get() - y, TGT.Z:get() - z
        if tx * dx + ty * dy + tz * dz > 0.9999 * math.sqrt(tx * tx + ty * ty + tz * tz) then return TGT.X:get(), TGT.Y:get(), TGT.Z:get(), true end
    end
    local function above_ground(d) return y + dy * d - Terrain.GetHeight(x + dx * d, z + dz * d) end
    local near, far = 0, 10
    while above_ground(far) > 0 do
        if far >= FAR then return x + dx * FAR, y + dy * FAR, z + dz * FAR, false end
        near, far = far, math.min(FAR, far * 1.06 + 5)
    end
    for _ = 1, 14 do
        local middle = (near + far) / 2
        if above_ground(middle) > 0 then near = middle else far = middle end
    end
    return x + dx * far, y + dy * far, z + dz * far, false
end

-- Largest values in crew_sync_api.lua. A value has 24 bits: 0.5 m over the whole map, and one bit that changes every second.
-- Without that bit a value lost when both players change it together would stay lost: the DLL sends changes only.
local XZ_MAX, Y_MAX = 16777212, 120000
local function pack(value, offset, max) return math.max(1, math.min(max, 2 * math.floor((value + offset) * 2 + 0.5) + beat % 2)) end
local function unpack_length(value, offset) return math.floor(value / 2) / 2 - offset end
local function send_point()
    local ok, x, y, z, locked = pcall(line_of_sight)
    if ok then
        X.tx:set(pack(x, 2097151, XZ_MAX))
        Z.tx:set(pack(z, 2097151, XZ_MAX))
        Y.tx:set(pack(y, 1000, Y_MAX))
    end
    local track = ({AREA = 1, POINT = 2, INR = 3})[param("FLIR_TRK_NAME"):get()] or 0
    STATE.tx:set(1 + CAGED:get() + 2 * math.floor(ZOOM:get() * 5 + 0.5) + 16 * math.max(0, math.min(3, POL:get())) + 64 * track
        + (ok and locked and 256 or 0) + 512 * (beat % 2))
end

local function received_state()
    local s = math.floor(STATE.tx:get() + 0.5) - 1
    return {caged = s % 2, zoom = math.floor(s / 2) % 8, pol = math.floor(s / 16) % 4, track = math.floor(s / 64) % 4, locked = math.floor(s / 256) % 2 == 1}
end

function crew_flir_track_name()
    return crew_flir_following() and ({[0] = "---", "AREA", "POINT", "INR"})[received_state().track] or nil
end

local function own_point()
    POINT.ON:set(TGT.ON:get())
    POINT.X:set(TGT.X:get())
    POINT.Y:set(TGT.Y:get())
    POINT.Z:set(TGT.Z:get())
end

-- turret: functions of flir.lua. press(command); laser(); follow(x, y, z); cage(); release(); busy()
local function follow(turret)
    local s = received_state()
    -- A look being released presses its own button at the end, and the parameters show it only in the next frame
    if turret.busy() then press_time = time + PRESS_PERIOD end
    if time >= press_time and STATUS:get() == 5 then
        press_time = time + PRESS_PERIOD
        local zoom = math.floor(ZOOM:get() * 5 + 0.5)
        if s.caged ~= CAGED:get() then
            if s.caged == 1 then turret.cage() else turret.press(flir_commands.Cage) end
        end
        if s.zoom ~= zoom then turret.press(s.zoom > zoom and flir_commands.NFOV or flir_commands.WFOV) end
        if s.pol > 0 and POL:get() > 0 and s.pol ~= POL:get() then turret.press(flir_commands.Polarity) end
    end
    if X.tx:get() <= 0 or Y.tx:get() <= 0 or Z.tx:get() <= 0 then return end

    local to = {unpack_length(X.tx:get(), 2097151), unpack_length(Y.tx:get(), 1000), unpack_length(Z.tx:get(), 2097151)}
    if not point then point = to end
    for i = 1, 3 do point[i] = point[i] + (to[i] - point[i]) * (STEP / SMOOTH) end
    if s.caged == 0 and CAGED:get() ~= 1 then turret.follow(point[1], point[2], point[3]) end
    POINT.X:set(to[1])
    POINT.Y:set(to[2])
    POINT.Z:set(to[3])
    POINT.ON:set(s.locked and s.caged == 0 and 1 or 0)
end

-- Both turrets look at the same point and have the same code, so they fire together: the pilot's weapons find the spot on
-- his PC, and the two players see that the laser is on.
local laser_own, laser_other = false, LASER.OFF
local laser_changed = -10       -- s, last change of the laser of this PC
local laser_follows = false     -- it was switched on by the other player
local laser_asked_off = false

local function other_laser_on() return together() and LASE[1 - seat()]:get() == LASER.ON end

-- LASR button, before the turret gets it. True: the laser is only on in the other PC and this switches it off.
function crew_flir_laser_button()
    if LASER_ON:get() == 1 then
        laser_asked_off = true
    elseif other_laser_on() then
        laser_asked_off = true
        LASE[seat()]:set(LASER.SWITCHED_OFF)
        return true
    end
    laser_follows = false
end

local function update_laser(turret)
    local own = LASER_ON:get() == 1
    if own ~= laser_own then
        laser_own, laser_changed = own, time
        if own then laser_asked_off = false else laser_follows = false end
    end
    if own then LASE[seat()]:set(LASER.ON)
    else LASE[seat()]:set(laser_asked_off and LASER.SWITCHED_OFF or LASER.OFF) end

    local other = together() and LASE[1 - seat()]:get() or LASER.OFF
    if other ~= laser_other and other > 0 and time - laser_changed > 0.5 then
        laser_other = other
        if other == LASER.ON then laser_asked_off = false end
        if other == LASER.ON and not own then
            laser_follows = true
            turret.laser()
        elseif own and (other == LASER.SWITCHED_OFF or other == LASER.OFF and laser_follows) then
            turret.laser()
        end
    end
    LASER_ANY:set((own or other == LASER.ON) and 1 or 0)
end

local function update(turret)
    time = time + STEP
    owner_item.update(STEP)
    if sync_state:get() == 1 then
        local count = BEAT[1 - seat()].n:get()
        if beat_seen and count ~= beat_seen then beat_at = time end
        beat_seen = count
        if time >= beat_time then
            beat_time, beat = time + BEAT_PERIOD, 3 - math.max(1, beat)
            BEAT[seat()].tx:set(beat)
        end
    end

    -- The pilot who stays alone holds the FLIR: the next player who joins must not cage the one he is using
    if accompanied and not together() and seat() == 0 then crew_flir_take() end
    accompanied = together()

    update_laser(turret)
    if crew_flir_following() then return follow(turret) end
    if point then
        point = nil
        turret.release()
    end
    own_point()
    if owner == seat() and together() and STATUS:get() > 1 and time >= send_time then
        send_time = time + SEND_PERIOD
        send_point()
    end
end

local failed = false
function crew_flir_update(turret)
    if failed then
        LASER_ANY:set(LASER_ON:get())
        return own_point()
    end
    local ok, err = pcall(update, turret)
    if not ok then      -- the page must go on without it
        failed, owner = true, seat()
        if log and log.info then log.info("A-29B crew: FLIR not shared: "..tostring(err)) end
    end
end
