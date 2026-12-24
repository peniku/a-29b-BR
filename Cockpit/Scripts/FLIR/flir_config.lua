-- FLIR and laser settings (by Pipo). Plain numbers, safe to tune.

FLIR_CONFIG = {
    -- Slew speed at full TDC deflection, in picture widths per second, so it feels the same at any zoom.
    -- The turret also speeds up by itself while the TDC is held.
    slew_rates    = {0.2, 0.4, 0.8},
    slew_names    = {"LOW", "MED", "HGH"},
    slew_default  = 2,
    slew_base     = 1.25,       -- deg/s that avSimplest.dll gives for a command value of 1 (read from the code, not measured)
    slew_deadzone = 0.05,       -- TDC axis values below this count as zero
    slew_step     = 0.05,       -- TDC axis is rounded to this step
    slew_period   = 0.1,        -- s, shortest time between two speed changes

    hud_az_sign   = 1,          -- FLIR mark on the HUD: set to -1 if it moves to the wrong side

    ccrp_flir     = true,       -- CCRP aims at the point locked by the FLIR; without a lock it uses the waypoint/OAP

    laser_code_default = 1688,

    -- Code of the weapons at start, and always with the original avSimplest.dll, which ignores the FLIR code.
    weapon_code        = 1688,
    -- true only with the patched avSimplest.dll (by Pipo), which releases weapons with the FLIR code.
    weapon_code_linked = true,
}

-- DCS laser codes: 1111 to 1788, second digit 1 to 7, third and fourth digits 1 to 8.
function flir_laser_code_valid(text)
    return string.match(tostring(text), "^1[1-7][1-8][1-8]$") ~= nil
end
