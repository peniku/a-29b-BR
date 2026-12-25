-- Points for MARK and FIX, in degrees and feet. Each function returns nil when it has no point.

local FLIR_TGT_AVAILABLE = get_param_handle("FLIR_TGT_AVAILABLE")
local FLIR_TGT_LAT = get_param_handle("FLIR_TGT_LAT")
local FLIR_TGT_LON = get_param_handle("FLIR_TGT_LON")
local FLIR_TGT_ALT = get_param_handle("FLIR_TGT_ALT")

local HUD_RANGE = 20000     -- m, longest distance searched
local HUD_STEP = 100        -- m

function ufcp_point_ontop()
    local lat_m, alt_m, lon_m = sensor_data.getSelfCoordinates()
    local lat, lon = Terrain.convertMetersToLatLon(lat_m, lon_m)
    return lat, lon, alt_m * 3.28084
end

function ufcp_point_flir()
    if FLIR_TGT_AVAILABLE:get() ~= 1 then return nil end
    local lat, lon = Terrain.convertMetersToLatLon(FLIR_TGT_LAT:get(), FLIR_TGT_LON:get())
    return lat, lon, FLIR_TGT_ALT:get() * 3.28084
end

-- HUD: the ground under the flight path marker
local hud_time, hud_lat, hud_lon, hud_elev = -1, nil, nil, nil
function ufcp_point_hud()
    local now = get_absolute_model_time()
    if math.abs(now - hud_time) < 0.2 then return hud_lat, hud_lon, hud_elev end
    hud_time, hud_lat, hud_lon, hud_elev = now, nil, nil, nil

    local x, y, z = sensor_data.getSelfCoordinates()
    local vx, vy, vz = sensor_data.getSelfVelocity()
    local v = math.sqrt(vx * vx + vy * vy + vz * vz)
    if v < 10 or vy >= 0 then return nil end
    vx, vy, vz = vx / v, vy / v, vz / v

    local function above_ground(d) return y + vy * d - Terrain.GetHeight(x + vx * d, z + vz * d) end
    for d = HUD_STEP, HUD_RANGE, HUD_STEP do
        if above_ground(d) <= 0 then
            local near, far = d - HUD_STEP, d
            for _ = 1, 8 do
                local mid = (near + far) / 2
                if above_ground(mid) > 0 then near = mid else far = mid end
            end
            hud_lat, hud_lon = Terrain.convertMetersToLatLon(x + vx * far, z + vz * far)
            hud_elev = (y + vy * far) * 3.28084
            break
        end
    end
    return hud_lat, hud_lon, hud_elev
end

function ufcp_point(mode)
    if mode == UFCP_MARK_MODE_IDS.HUD then return ufcp_point_hud() end
    if mode == UFCP_MARK_MODE_IDS.FLIR then return ufcp_point_flir() end
    return ufcp_point_ontop()
end
