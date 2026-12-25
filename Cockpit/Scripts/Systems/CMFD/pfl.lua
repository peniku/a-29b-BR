-- Pilot fault list: failures reported by the flight model (planned failures of the mission and damage)
local PFL_TEXT = get_param_handle("CMFD_PFL_TEXT")
PFL_TEXT:set("NO FAULTS")

local faults = {
    {param = "EFM_ENG_DAMAGE",   limit = 0.15, text = "ENG DEGRADED"},
    {param = "EFM_ENG_FIRE",     limit = 0.5,  text = "ENG FIRE"},
    {param = "EFM_PROP_DAMAGE",  limit = 0.05, text = "PROP DAMAGE"},
    {param = "EFM_FAIL_HYD",     limit = 0.5,  text = "HYD SYS FAIL"},
    {param = "EFM_FAIL_AP",      limit = 0.5,  text = "AUTOPILOT FAIL"},
    {param = "EFM_GEAR_DAMAGED", limit = 0.5,  text = "LDG GEAR DAMAGE"},
    {param = "EFM_FLAPS_JAMMED", limit = 0.5,  text = "FLAPS JAMMED"},
    {param = "EFM_WING_DAMAGED", limit = 0.5,  text = "WING STRUCT DAMAGE"},
    {param = "EFM_FUEL_LEAK",    limit = 0.5,  text = "FUEL LEAK"},
}
for _, fault in ipairs(faults) do fault.handle = get_param_handle(fault.param) end

local UFCP_PFL_KEY = get_param_handle("UFCP_PFL_KEY")
local PFL_CMFD_FORMAT = get_param_handle("CMFD2Format")
local PFL_CMFD_SEL = get_param_handle("CMFD2Sel")

function update_pfl()
    if UFCP_PFL_KEY:get() == 1 then     -- key 3 of the UFCP: PFL on the right CMFD, again returns
        UFCP_PFL_KEY:set(0)
        PFL_CMFD_FORMAT:set(PFL_CMFD_FORMAT:get() ~= SUB_PAGE_ID.PFL and SUB_PAGE_ID.PFL or PFL_CMFD_SEL:get())
    end

    local lines = {}
    for _, fault in ipairs(faults) do
        local on = fault.handle:get() > fault.limit
        if not on then fault.cleared = false end        -- a repaired system reports again
        if on and not fault.cleared then lines[#lines + 1] = fault.text end
    end
    PFL_TEXT:set(#lines > 0 and table.concat(lines, "\n\n") or "NO FAULTS")
end

-- CLR hides the faults on the list; each one returns only if it happens again
function SetCommandPfl(command,value, CMFD)
    if value == 1 and (command == device_commands.CMFD1OSS2 or command == device_commands.CMFD2OSS2) then
        for _, fault in ipairs(faults) do
            if fault.handle:get() > fault.limit then fault.cleared = true end
        end
    end
end

function post_initialize_pfl()
end
