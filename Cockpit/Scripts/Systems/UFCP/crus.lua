-- Cruise: fuel flow, endurance and range at the present speed, and fuel left at the waypoint
local EICAS_FUEL = get_param_handle("EICAS_FUEL")
local EICAS_FUEL_FLOW = get_param_handle("EICAS_FUEL_FLOW")
local UFCP_FUEL_BINGO = get_param_handle("UFCP_FUEL_BINGO")
local CMFD_NAV_FYT = get_param_handle("CMFD_NAV_FYT")
local CMFD_NAV_FYT_VALID = get_param_handle("CMFD_NAV_FYT_VALID")
local CMFD_NAV_FYT_LAT_M = get_param_handle("CMFD_NAV_FYT_LAT_M")
local CMFD_NAV_FYT_LON_M = get_param_handle("CMFD_NAV_FYT_LON_M")

function update_crus()
    local fuel, flow = EICAS_FUEL:get(), EICAS_FUEL_FLOW:get()
    local vx, _, vz = sensor_data.getSelfVelocity()
    local gs = math.sqrt(vx * vx + vz * vz) * 1.943844

    local endurance, range, at_fyt = "--:--", "----", "----"
    if flow > 10 then
        local hours = math.min(fuel / flow, 9.98)
        endurance = string.format("%02d:%02d", math.floor(hours), math.floor(hours % 1 * 60))
        range = string.format("%4.0f", hours * gs)
        if gs > 50 and CMFD_NAV_FYT_VALID:get() == 1 then
            local x, _, z = sensor_data.getSelfCoordinates()
            local dx, dz = CMFD_NAV_FYT_LAT_M:get() - x, CMFD_NAV_FYT_LON_M:get() - z
            at_fyt = string.format("%4.0f", math.max(0, fuel - math.sqrt(dx * dx + dz * dz) / 1852 / gs * flow))
        end
    end
    UFCP_TEXT:set(string.format("CRUS\nFUEL %4.0fKG FF %3.0fKG/H\nEND %s  RNG %sNM\nWPT %2.0f FUEL %sKG\nBINGO %4.0fKG",
        fuel, flow, endurance, range, CMFD_NAV_FYT:get(), at_fyt, UFCP_FUEL_BINGO:get()))
end

function SetCommandCrus(command,value)

end
