local sensor_data = get_base_data()

local ENGINE_ON_FIRE = get_param_handle("ENGINE_ON_FIRE")
local ENGINE_FIRE_TEST = get_param_handle("ENGINE_FIRE_TEST")

local EFM_NG = get_param_handle("EFM_NG")
local EFM_NG_VALID = get_param_handle("EFM_NG_VALID")

-- Gas generator speed (Ng), 0..1. getEngineLeftRPM() is the propeller speed: DCS uses that value for the propeller blur.
function get_engine_ng()
    if EFM_NG_VALID:get() == 1 then return EFM_NG:get() end
    return sensor_data.getEngineLeftRPM()
end

function get_engine_on()
    return get_engine_ng()*100>=50
end

function is_engine_on_fire()
    return ENGINE_FIRE_TEST:get() == 1 or ENGINE_ON_FIRE:get() == 1
end