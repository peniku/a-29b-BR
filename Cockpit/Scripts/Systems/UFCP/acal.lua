-- Altitude check: barometric altitude against the true altitude and the radar altitude plus terrain.
-- It only shows the difference. Correct it with the BARO knob.
local BFI_MB = get_param_handle("BFI_MB")
local AVIONICS_RALT = get_param_handle("AVIONICS_RALT")

function update_acal()
    local x, y, z = sensor_data.getSelfCoordinates()
    local baro, gps = sensor_data.getBarometricAltitude() * 3.28084, y * 3.28084
    local ralt = AVIONICS_RALT:get()
    local ralt_text = "-----"
    if ralt >= 0 then ralt_text = string.format("%5.0f", ralt + Terrain.GetHeight(x, z) * 3.28084) end
    UFCP_TEXT:set(string.format("ACAL    QNH %4.0f HPA\nBARO %5.0f FT\nGPS  %5.0f FT\nRALT %s FT\nDELTA %5.0f FT",
        BFI_MB:get(), baro, gps, ralt_text, baro - gps))
end

function SetCommandACal(command,value)

end
