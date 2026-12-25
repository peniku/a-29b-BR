-- Built-in test page: state of each system, read live
local BIT_TEXT = get_param_handle("CMFD_BIT_TEXT")
BIT_TEXT:set("")

local BIT_FLIR_STATUS = get_param_handle("FLIR_STATUS")
local BIT_RALT_SWITCH = get_param_handle("UFCP_RALT_SWITCH_STATE")
local BIT_ENG_DAMAGE = get_param_handle("EFM_ENG_DAMAGE")
local BIT_FAIL_HYD = get_param_handle("EFM_FAIL_HYD")
local BIT_FAIL_AP = get_param_handle("EFM_FAIL_AP")

local function state(failed, on)
    return failed and "FAIL" or (on and "GO" or "OFF")
end

function update_bit()
    local engine_on = get_engine_on()
    BIT_TEXT:set(table.concat({
        "SYSTEM STATUS",
        "ENGINE     " .. state(BIT_ENG_DAMAGE:get() > 0.15, engine_on),
        "HYDRAULIC  " .. state(BIT_FAIL_HYD:get() == 1, engine_on),
        "GENERATOR  " .. state(false, engine_on and get_generator_on()),
        "AUTOPILOT  " .. state(BIT_FAIL_AP:get() == 1, true),
        "RADAR ALT  " .. state(false, BIT_RALT_SWITCH:get() == 1),
        "FLIR       " .. state(false, BIT_FLIR_STATUS:get() > 1),
    }, "\n\n"))
end

function SetCommandBit(command,value, CMFD)
   
end

function post_initialize_bit()

end
