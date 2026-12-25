-- Takeoff and landing speeds for the present weight. JOY RIGHT changes the page.
-- Reference: EMB-314 flight test, 4,065 kg, stall at 94 kt clean and 84 kt with gear and flaps.
-- The stall speed changes with the square root of the weight. The factors are the usual ones, not from the manual.
local EFM_MASS = get_param_handle("EFM_MASS")

local function speeds()
    local k = math.sqrt(math.max(EFM_MASS:get(), 2500) / 4065)
    local clean, flaps = 94 * k, 84 * k
    return {clean = clean, flaps = flaps, rotate = 1.1 * flaps, approach = 1.3 * flaps, touchdown = 1.15 * flaps}
end

function update_tk_l()
    local v = speeds()
    if ufcp_sel_format == UFCP_FORMAT_IDS.TK_L_TKOF then
        UFCP_TEXT:set(string.format("TK/L TKOF\nWEIGHT %4.0fKG\nROTATE %3.0fKT\nSTALL  %3.0fKT FLAPS DN", EFM_MASS:get(), v.rotate, v.flaps))
    elseif ufcp_sel_format == UFCP_FORMAT_IDS.TK_L_LAND then
        UFCP_TEXT:set(string.format("TK/L LAND\nWEIGHT %4.0fKG\nAPPROACH  %3.0fKT\nTOUCHDOWN %3.0fKT", EFM_MASS:get(), v.approach, v.touchdown))
    else
        UFCP_TEXT:set(string.format("TK/L DATA\nWEIGHT %4.0fKG\nSTALL %3.0fKT FLAPS UP\nSTALL %3.0fKT FLAPS DN", EFM_MASS:get(), v.clean, v.flaps))
    end
end

function SetCommandTkL(command,value)
    if command == device_commands.UFCP_JOY_RIGHT and value == 1 then
        ufcp_sel_format = ufcp_sel_format + 1
        if ufcp_sel_format > UFCP_FORMAT_IDS.TK_L_LAND then ufcp_sel_format = UFCP_FORMAT_IDS.TK_L_DATA end
    end
end
