dofile(LockOn_Options.script_path.."Systems/ufcp_api.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_HSD_ID_defs.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_MAP_defs.lua")

local hsd_rad_sel = 20

local HSD_FORMAT = get_param_handle("CMFD_HSD_FORMAT")

local HSD_RAD_SEL = get_param_handle("HSD_RAD_SEL")

local ADHSI_DTK_HDG = get_param_handle("ADHSI_DTK_HDG")
local ADHSI_DTK_DIST = get_param_handle("ADHSI_DTK_DIST")
local ADHSI_DTK = get_param_handle("ADHSI_DTK")
local CMFD_NAV_FYT = get_param_handle("CMFD_NAV_FYT")
local HSD_DL_MODE = get_param_handle("CMFD_HSD_DL_MODE")

local HSD_HSI_ORIGIN = get_param_handle("HSD_HSI_ORIGIN")
HSD_HSI_ORIGIN:set(CMFD_MAP.HSD_DEP_Y)

local CMFD_NAV_FYT_VALID = get_param_handle("CMFD_NAV_FYT_VALID")
local ADHSI_GPS_HDG = get_param_handle("ADHSI_GPS_HDG")

local HSD_FYT_MARK = get_param_handle("CMFD_HSD_FYT_MARK")
local HSD_GPS_MARK = get_param_handle("CMFD_HSD_GPS_MARK")
local HSD_GS = get_param_handle("CMFD_HSD_GS")
local HSD_TRK = get_param_handle("CMFD_HSD_TRK")
local HSD_TRK_TEXT = get_param_handle("CMFD_HSD_TRK_TEXT")
local HSD_TRK_VALID = get_param_handle("CMFD_HSD_TRK_VALID")
local HSD_WIND_DIR = get_param_handle("CMFD_HSD_WIND_DIR")
local HSD_WIND_SPEED = get_param_handle("CMFD_HSD_WIND_SPEED")

local HSD_DEP_CHECKED = get_param_handle("CMFD_HSD_DEP_CHECKED")
local HSD_SYM_CHECKED = get_param_handle("CMFD_HSD_SYM_CHECKED")
local HSD_ANM_CHECKED = get_param_handle("CMFD_HSD_ANM_CHECKED")
local HSD_ROUT_CHECKED = get_param_handle("CMFD_HSD_ROUT_CHECKED")
local HSD_BFI_CHECKED = get_param_handle("CMFD_HSD_BFI_CHECKED")
local HSD_DEL_CHECKED = get_param_handle("CMFD_HSD_DEL_CHECKED")
local HSD_ALL_CHECKED = get_param_handle("CMFD_HSD_ALL_CHECKED")
local HSD_AREA_CHECKED = get_param_handle("CMFD_HSD_AREA_CHECKED")
local HSD_WP_CHECKED = get_param_handle("CMFD_HSD_WP_CHECKED")
local HSD_INT_CHECKED = get_param_handle("CMFD_HSD_INT_CHECKED")
local HSD_STRM120_CHECKED = get_param_handle("CMFD_HSD_STRM120_CHECKED")
local HSD_SMTH_CHECKED = get_param_handle("CMFD_HSD_SMTH_CHECKED")
local HSD_MSG_CHECKED = get_param_handle("CMFD_HSD_MSG_CHECKED")

HSD_DEP_CHECKED:set(1)
HSD_SYM_CHECKED:set(0)
HSD_ANM_CHECKED:set(0)
HSD_ROUT_CHECKED:set(0)
HSD_BFI_CHECKED:set(0)
HSD_ALL_CHECKED:set(1)
HSD_DEL_CHECKED:set(0)
HSD_AREA_CHECKED:set(0)
HSD_WP_CHECKED:set(0)
HSD_INT_CHECKED:set(0)
HSD_STRM120_CHECKED:set(0)
HSD_SMTH_CHECKED:set(1)
HSD_MSG_CHECKED:set(1)
HSD_DL_MODE:set(CMFD_HSD_DL_IDS.ALL)

local format = CMFD_HSD_FORMAT_IDS.HSD

-- ROUTE page: two digits of the first waypoint and two of the last one, then ENT
local HSD_ROUTE_ENTRY = get_param_handle("CMFD_HSD_ROUTE_ENTRY")
local HSD_ROUTE_ERROR = get_param_handle("CMFD_HSD_ROUTE_ERROR")
local ROUTE_KEYS = {[28] = "1", [27] = "2", [26] = "3", [25] = "4", [24] = "5", [7] = "6", [8] = "7", [9] = "8", [10] = "9", [11] = "0"}
local route_digits = {}
for oss, digit in pairs(ROUTE_KEYS) do
    route_digits[device_commands["CMFD1OSS" .. oss]] = digit
    route_digits[device_commands["CMFD2OSS" .. oss]] = digit
end
local route_entry = ""

-- The font of the CMFD has no "_"
local function set_route_entry(entry, failed)
    route_entry = entry
    local text = entry .. string.rep("*", 4 - #entry)
    HSD_ROUTE_ENTRY:set("NEW " .. text:sub(1, 2) .. "-" .. text:sub(3))
    HSD_ROUTE_ERROR:set(failed and 1 or 0)
end
set_route_entry("")

local function set_command_route(command)
    if command == device_commands.CMFD1OSS1 or command == device_commands.CMFD2OSS1 then
        set_route_entry("")
        format = CMFD_HSD_FORMAT_IDS.HSD
    -- CLR: the entry; with no entry, back to all the waypoints
    elseif command == device_commands.CMFD1OSS2 or command == device_commands.CMFD2OSS2 then
        if route_entry == "" then select_route() end
        set_route_entry("")
    elseif command == device_commands.CMFD1OSS3 or command == device_commands.CMFD2OSS3 then
        if #route_entry == 4 and select_route(tonumber(route_entry:sub(1, 2)), tonumber(route_entry:sub(3))) then
            set_route_entry("")
            format = CMFD_HSD_FORMAT_IDS.HSD
        elseif route_entry ~= "" then
            set_route_entry(route_entry, true)
        end
    elseif route_digits[command] and #route_entry < 4 then
        set_route_entry(route_entry .. route_digits[command])
    end
end

local HSD = {
    WP = {},
    FLT_AREA = {},
    FLT_AREA_LABEL = {},
    CNT_LINE = {}
}

local function calc_brg_dist_elev_time(dest_lat_m, dest_lon_m, dest_alt_m, orig_lat_m, orig_lon_m, orig_alt_m)
    local o_lat_m, o_alt_m, o_lon_m = sensor_data.getSelfCoordinates()
    orig_lat_m = orig_lat_m or o_lat_m
    orig_lon_m = orig_lon_m or o_lon_m
    orig_alt_m = orig_alt_m or o_alt_m

    local brg, dist

    local lat = dest_lat_m - orig_lat_m
    local lon = dest_lon_m - orig_lon_m

    brg = math.atan2(lon, lat)
    dist = math.sqrt(lat * lat + lon * lon)

    return brg, dist
end

local function coord_project(orig_lat_m, orig_lon_m, brg, dist)
    orig_lat_m = orig_lat_m + dist * math.cos(math.rad(brg))
    orig_lon_m = orig_lon_m + dist * math.sin(math.rad(brg))
    return orig_lat_m, orig_lon_m
end

-- The map of the page, also used by map.lua. Screen units, from the centre; radius: length of the selected range, in NM
function hsd_map()
    local y, radius = CMFD_MAP.HSD_CTR_Y, CMFD_MAP.HSD_CTR_RADIUS
    if HSD_DEP_CHECKED:get() == 1 then y, radius = CMFD_MAP.HSD_DEP_Y, CMFD_MAP.HSD_DEP_RADIUS end
    local top, bottom, side = CMFD_MAP.HSD_TOP - y, CMFD_MAP.HSD_BOTTOM - y, CMFD_MAP.HSD_SIDE
    local edge = math.sqrt(math.max(top, -bottom) ^ 2 + side ^ 2)       -- past the corners: only the straight limits cut
    return {y = y, radius = radius, edge = edge, range = hsd_rad_sel, bottom = bottom, top = top, side = side}
end

local map, scale        -- of this update; scale: screen units in 1 m

local function map_point(brg, distance)
    distance = distance * scale
    return distance * math.cos(math.rad(brg)), distance * math.sin(math.rad(brg))
end

-- Distance on the page, in screen units; 0 (hidden) outside of the map
local function hsd_distance(brg, distance)
    local x, y = map_point(brg, distance)
    return inside_map(map, x, y, 0.03) and distance * scale or 0
end

-- Line between two points, cut at the limits of the map
local function set_line(line, lat1, lon1, lat2, lon2)
    local own_lat, _, own_lon = sensor_data.getSelfCoordinates()
    local x1, y1, x2, y2 = line_in_map(map, (lat1 - own_lat) * scale, (lon1 - own_lon) * scale, (lat2 - own_lat) * scale, (lon2 - own_lon) * scale)
    line.X:set(0)
    if x1 then
        line.BRG:set(math.deg(math.atan2(y1, x1)) % 360)
        line.DIST:set(math.sqrt(x1 * x1 + y1 * y1))
        line.BRG2:set(math.deg(math.atan2(y2 - y1, x2 - x1)) % 360)
        line.Y:set(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2))
    else
        line.Y:set(0)
    end
end

local function update_waypoints()
    for k=1,100 do
        if nav_fyt_list[k] and nav_fyt_list[k].lat >= -90 and nav_fyt_list[k].lat <= 90 and nav_fyt_list[k].lon >= -180 and nav_fyt_list[k].lon <= 180 then

            local dest_lat_m = nav_fyt_list[k].lat_m
            local dest_lon_m = nav_fyt_list[k].lon_m
            local dest_alt_m = nav_fyt_list[k].altitude / 3.28084

            local hdg, distance = calc_brg_dist_elev_time(dest_lat_m, dest_lon_m, dest_alt_m)
            hdg = math.deg(hdg) % 360

            HSD.WP[k].ID:set(string.format("%02d", k-1))
            HSD.WP[k].BRG:set(hdg)
            HSD.WP[k].DIST:set(hsd_distance(hdg, distance))

            HSD.WP[k].DTK_BRG:set(hdg)
            HSD.WP[k].DTK_DIST:set(hsd_distance(hdg, distance))
            HSD.WP[k].DTK:set((ADHSI_DTK:get() == 1 and CMFD_NAV_FYT:get() == k-1) and 1 or 0)

            if ADHSI_DTK:get() == 1 and CMFD_NAV_FYT:get() == k-1 then 
                dest_lat_m, dest_lon_m = coord_project(dest_lat_m, dest_lon_m, ADHSI_DTK_HDG:get()+180, ADHSI_DTK_DIST:get()/0.000539957)
                
                hdg, distance = calc_brg_dist_elev_time(dest_lat_m, dest_lon_m, dest_alt_m)
                hdg = math.deg(hdg) % 360

                HSD.WP[k].BRG:set(hdg)
                HSD.WP[k].DIST:set(hsd_distance(hdg, distance))
            end


        else
            HSD.WP[k].ID:set(string.format("%02d", k-1))
            HSD.WP[k].BRG:set(0)
            HSD.WP[k].DIST:set(0)
        end
    end
end

local function update_contact_line()
    for k=101,105 do
        if nav_fyt_list[k] and nav_fyt_list[k].lat >= -90 and nav_fyt_list[k].lat <= 90 and nav_fyt_list[k].lon >= -180 and nav_fyt_list[k].lon <= 180 then
            local origin_lat_m = nav_fyt_list[k].lat_m
            local origin_lon_m = nav_fyt_list[k].lon_m

            HSD.CNT_LINE[k].ID:set(string.format("%02d", k-100))
            local dest = nav_fyt_list[k+1]
            if k < 105 and dest and dest.lat >= -90 and dest.lat <= 90 and dest.lon >= -180 and dest.lon <= 180 then
                set_line(HSD.CNT_LINE[k], origin_lat_m, origin_lon_m, dest.lat_m, dest.lon_m)
            else
                HSD.CNT_LINE[k].X:set(0)
                HSD.CNT_LINE[k].Y:set(0)
            end

        else
            HSD.CNT_LINE[k].ID:set(string.format("%02d", k-100))
            HSD.CNT_LINE[k].BRG:set(0)
            HSD.CNT_LINE[k].DIST:set(0)
            HSD.CNT_LINE[k].BRG2:set(0)
            HSD.CNT_LINE[k].X:set(0)
            HSD.CNT_LINE[k].Y:set(0)
        end
    end
end

local function update_flight_areas()
    for area=1,25 do
        local lat_sum = 0
        local lon_sum = 0
        local code = ""
        local count = 0
        local color = CMFD_HSD_FLTAREA_COLORS.GREEN

        for point=1,6 do
            local k = 200 + (area - 1) * 6 + (point - 1) + 1

            if nav_fyt_list[k] and nav_fyt_list[k].lat >= -90 and nav_fyt_list[k].lat <= 90 and nav_fyt_list[k].lon >= -180 and nav_fyt_list[k].lon <= 180 then
                local origin_lat_m = nav_fyt_list[k].lat_m
                local origin_lon_m = nav_fyt_list[k].lon_m

                code = nav_fyt_list[k].code

                if point <= nav_fyt_list[k].points then
                    lat_sum = lat_sum + origin_lat_m
                    lon_sum = lon_sum + origin_lon_m
                    count = count + 1
                end

                if nav_fyt_list[k].type == CMFD_HSD_FLTAREA_TYPES.A or nav_fyt_list[k].type == CMFD_HSD_FLTAREA_TYPES.D or nav_fyt_list[k].type == CMFD_HSD_FLTAREA_TYPES.G then
                    color = CMFD_HSD_FLTAREA_COLORS.YELLOW
                elseif nav_fyt_list[k].type == CMFD_HSD_FLTAREA_TYPES.B or nav_fyt_list[k].type == CMFD_HSD_FLTAREA_TYPES.E then
                    color = CMFD_HSD_FLTAREA_COLORS.GREEN
                else
                    color = CMFD_HSD_FLTAREA_COLORS.PURPLE
                end

                HSD.FLT_AREA[k].BOOL:set(1)
                HSD.FLT_AREA[k].ID:set(nav_fyt_list[k].code)
                HSD.FLT_AREA[k].TYPE:set(nav_fyt_list[k].type)
                HSD.FLT_AREA[k].COLOR:set(color)

                local l = k + 1
                if point == 6 then
                    l = 200 + (area - 1) * 6 + 1
                end

                if nav_fyt_list[l] and nav_fyt_list[l].lat >= -90 and nav_fyt_list[l].lat <= 90 and nav_fyt_list[l].lon >= -180 and nav_fyt_list[l].lon <= 180 then
                    set_line(HSD.FLT_AREA[k], origin_lat_m, origin_lon_m, nav_fyt_list[l].lat_m, nav_fyt_list[l].lon_m)
                else
                    HSD.FLT_AREA[k].BRG2:set(0)
                    HSD.FLT_AREA[k].X:set(0)
                    HSD.FLT_AREA[k].Y:set(0)
                end

            else
                HSD.FLT_AREA[k].BOOL:set(0)
                HSD.FLT_AREA[k].ID:set("")
                HSD.FLT_AREA[k].BRG:set(0)
                HSD.FLT_AREA[k].DIST:set(0)
                HSD.FLT_AREA[k].BRG2:set(0)
                HSD.FLT_AREA[k].X:set(0)
                HSD.FLT_AREA[k].Y:set(0)
            end
        end

        if count > 0 then
            local label_lat = lat_sum / count
            local label_lon = lon_sum / count

            local hdg, distance = calc_brg_dist_elev_time(label_lat, label_lon, 0)
            hdg = math.deg(hdg) % 360  

            distance = hsd_distance(hdg, distance)
            HSD.FLT_AREA_LABEL[area].BOOL:set(distance > 0 and 1 or 0)
            HSD.FLT_AREA_LABEL[area].ID:set(code)
            HSD.FLT_AREA_LABEL[area].BRG:set(hdg) -- Rotation relative to the HSI center
            HSD.FLT_AREA_LABEL[area].DIST:set(distance)
            HSD.FLT_AREA_LABEL[area].COLOR:set(color)
        else
            HSD.FLT_AREA_LABEL[area].BOOL:set(0)
            HSD.FLT_AREA_LABEL[area].ID:set("")
            HSD.FLT_AREA_LABEL[area].BRG:set(0) -- Rotation relative to the HSI center
            HSD.FLT_AREA_LABEL[area].DIST:set(0) -- Rotation relative to the HSI center
            HSD.FLT_AREA_LABEL[area].COLOR:set(0)
        end
    end
end

local function update_marks()
    HSD_FYT_MARK:set(CMFD_NAV_FYT_VALID:get() == 1 and 1 or 0)
    HSD_GPS_MARK:set(ADHSI_GPS_HDG:get() >= 0 and AVIONICS_ANS_MODE:get() == AVIONICS_ANS_MODE_IDS.GPS and 1 or 0)
end

local function update_speed()
    local vx, _, vz = sensor_data.getSelfVelocity()
    local ax, _, az = sensor_data.getSelfAirspeed()
    local speed = math.sqrt(vx * vx + vz * vz) * 1.94384
    local track = math.deg(math.atan2(vz, vx)) % 360
    local valid = speed > 20
    HSD_GS:set(math.floor(speed + 0.5))
    HSD_TRK:set(track)
    HSD_TRK_TEXT:set(math.floor(track + 0.5) % 360)
    HSD_TRK_VALID:set(valid and 1 or 0)

    -- Same as the NAV page: where the wind comes from
    local wind = math.sqrt((ax - vx) ^ 2 + (az - vz) ^ 2) * 1.94384
    HSD_WIND_SPEED:set(math.floor(wind + 0.5))
    HSD_WIND_DIR:set(wind < 0.5 and 0 or math.floor(math.deg(math.atan2(az - vz, ax - vx)) + 0.5) % 360)
end

function update_hsd()
    map = hsd_map()
    scale = 0.000539957 / map.range * map.radius
    update_marks()
    update_speed()
    update_waypoints()
    update_contact_line()
    update_flight_areas()

    HSD_RAD_SEL:set(hsd_rad_sel)
    HSD_HSI_ORIGIN:set(map.y)

    HSD_FORMAT:set(format)
end

function SetCommandHsd(command,value, CMFD)
    if value == 1 then 
        local selected=-1

        -- HSD format
        if format == CMFD_HSD_FORMAT_IDS.HSD then
            -- Change zoom
            if command==device_commands.CMFD1OSS27 or command==device_commands.CMFD2OSS27 then 
                hsd_rad_sel = math.max(10, hsd_rad_sel / 2) -- increase zoom
            elseif command==device_commands.CMFD1OSS28 or command==device_commands.CMFD2OSS28 then 
                hsd_rad_sel = math.min(160, hsd_rad_sel * 2) -- decrease zoom
            -- Select ADHSI format
            elseif command==device_commands.CMFD1OSS26 or command==device_commands.CMFD2OSS26 then 
                selected=SUB_PAGE_ID.ADHSI
            -- Toggle DL subformat
            elseif (command==device_commands.CMFD1OSS3 or command==device_commands.CMFD2OSS3) then
                format = CMFD_HSD_FORMAT_IDS.DL
            -- Open ROUTE subformat
            elseif (command==device_commands.CMFD1OSS5 or command==device_commands.CMFD2OSS5) then
                format = CMFD_HSD_FORMAT_IDS.ROUTE
            elseif (command==device_commands.CMFD1OSS7 or command==device_commands.CMFD2OSS7) then
                -- Toggle between DEP and CTR
                HSD_DEP_CHECKED:set(1 - HSD_DEP_CHECKED:get())
            -- Toggle SYM
            elseif (command==device_commands.CMFD1OSS9 or command==device_commands.CMFD2OSS9) then
                HSD_SYM_CHECKED:set(1 - HSD_SYM_CHECKED:get())
            -- Toggle ANM
            elseif (command==device_commands.CMFD1OSS10 or command==device_commands.CMFD2OSS10) then
                HSD_ANM_CHECKED:set(1 - HSD_ANM_CHECKED:get())
            -- Toggle ROUT
            elseif (command==device_commands.CMFD1OSS11 or command==device_commands.CMFD2OSS11) then
                HSD_ROUT_CHECKED:set(1 - HSD_ROUT_CHECKED:get())
            -- Toggle BFI
            elseif (command==device_commands.CMFD1OSS14 or command==device_commands.CMFD2OSS14) then
                HSD_BFI_CHECKED:set(1 - HSD_BFI_CHECKED:get())
            -- Toggle between ALL and OFF
            elseif (command==device_commands.CMFD1OSS24 or command==device_commands.CMFD2OSS24) then
                HSD_ALL_CHECKED:set(1 - HSD_ALL_CHECKED:get())
            -- Toggle DCTL subformat
            elseif (command==device_commands.CMFD1OSS25 or command==device_commands.CMFD2OSS25) then
                HSD_DEL_CHECKED:set(1)
                format = CMFD_HSD_FORMAT_IDS.DCTL
            end

        -- DL format
        elseif format == CMFD_HSD_FORMAT_IDS.DL then
            if (command==device_commands.CMFD1OSS3 or command==device_commands.CMFD2OSS3) then
                format = CMFD_HSD_FORMAT_IDS.HSD
            -- Toggle MSG
            elseif (command==device_commands.CMFD1OSS28 or command==device_commands.CMFD2OSS28) then
                HSD_MSG_CHECKED:set(1 - HSD_MSG_CHECKED:get())
            elseif (command==device_commands.CMFD1OSS27 or command==device_commands.CMFD2OSS27) then
                local mode = HSD_DL_MODE:get()
                if mode == CMFD_HSD_DL_IDS.ALL then
                    mode = CMFD_HSD_DL_IDS.FORM
                elseif mode == CMFD_HSD_DL_IDS.FORM then
                    mode = CMFD_HSD_DL_IDS.TGT
                elseif mode == CMFD_HSD_DL_IDS.TGT then
                    mode = CMFD_HSD_DL_IDS.NONE
                elseif mode == CMFD_HSD_DL_IDS.NONE then
                    mode = CMFD_HSD_DL_IDS.ALL
                end

                HSD_DL_MODE:set(mode)
            -- Toggle SMTH
            elseif (command==device_commands.CMFD1OSS26 or command==device_commands.CMFD2OSS26) then
                HSD_SMTH_CHECKED:set(1 - HSD_SMTH_CHECKED:get())
            end

        -- DCTL format
        elseif format == CMFD_HSD_FORMAT_IDS.DCTL then
            if (command==device_commands.CMFD1OSS25 or command==device_commands.CMFD2OSS25) then
                format = CMFD_HSD_FORMAT_IDS.HSD
            -- Toggle AREA
            elseif (command==device_commands.CMFD1OSS7 or command==device_commands.CMFD2OSS7) then
                HSD_AREA_CHECKED:set(1 - HSD_AREA_CHECKED:get())
            -- Toggle WPT
            elseif (command==device_commands.CMFD1OSS8 or command==device_commands.CMFD2OSS8) then
                HSD_WP_CHECKED:set(1 - HSD_WP_CHECKED:get())
            -- Toggle INT
            elseif (command==device_commands.CMFD1OSS9 or command==device_commands.CMFD2OSS9) then
                HSD_INT_CHECKED:set(1 - HSD_INT_CHECKED:get())
            -- Toggle STRM 120
            elseif (command==device_commands.CMFD1OSS10 or command==device_commands.CMFD2OSS10) then
                HSD_STRM120_CHECKED:set(1 - HSD_STRM120_CHECKED:get())
            end
        elseif format == CMFD_HSD_FORMAT_IDS.ROUTE then
            set_command_route(command)
        end

        if selected > 0 then
            CMFD["Format"]:set(selected)
            CMFD["Sel"]:set(selected)
            if CMFD["Primary"]:get()==1 then
                CMFD["SelRight"]:set(selected)
                CMFD["SelRightName"]:set(SUB_PAGE_NAME[selected])
            else 
                CMFD["SelLeft"]:set(selected)
                CMFD["SelLeftName"]:set(SUB_PAGE_NAME[selected])
            end
        end
    end
end

function post_initialize_hsd()
    for k=1,100 do
        HSD.WP[k] = {
            ID = get_param_handle("CMFD_HSD_WP" .. k .. "_ID"),
            BRG = get_param_handle("CMFD_HSD_WP" .. k .. "_BRG"),
            DIST = get_param_handle("CMFD_HSD_WP" .. k .. "_DIST"),
            DTK_BRG = get_param_handle("CMFD_HSD_DTK" .. k .. "_BRG"),
            DTK_DIST = get_param_handle("CMFD_HSD_DTK" .. k .. "_DIST"),
            DTK = get_param_handle("CMFD_HSD_DTK" .. k)
        }
    end

    for area=1,25 do
        for point=1,6 do
            local k = 200 + (area - 1) * 6 + (point - 1) + 1

            HSD.FLT_AREA[k] = {
                BOOL = get_param_handle("CMFD_HSD_FLTAREA" .. k .. ""),
                ID = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_ID"),
                TYPE = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_TYPE"),
                COLOR = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_COLOR"),
                BRG = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_BRG"),
                DIST = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_DIST"),
                BRG2 = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_BRG2"),
                X = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_X"),
                Y = get_param_handle("CMFD_HSD_FLTAREA" .. k .. "_Y")
            }
        end
        
        HSD.FLT_AREA_LABEL[area] = {
            BOOL = get_param_handle("CMFD_HSD_FLTAREA_LABEL" .. area .. ""),
            ID = get_param_handle("CMFD_HSD_FLTAREA_LABEL" .. area .. "_ID"),
            BRG = get_param_handle("CMFD_HSD_FLTAREA_LABEL" .. area .. "_BRG"),
            DIST = get_param_handle("CMFD_HSD_FLTAREA_LABEL" .. area .. "_DIST"),
            COLOR = get_param_handle("CMFD_HSD_FLTAREA_LABEL" .. area .. "_COLOR")
        }
    end

    for k=101,105 do
        HSD.CNT_LINE[k] = {
            ID = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_ID"),
            BRG = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_BRG"),
            DIST = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_DIST"),
            BRG2 = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_BRG2"),
            X = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_X"),
            Y = get_param_handle("CMFD_HSD_CNTLINE" .. k .. "_Y")
        }
    end
end
