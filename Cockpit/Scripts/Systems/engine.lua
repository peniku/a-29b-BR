
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."REAR/REAR_switches.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")
dofile(LockOn_Options.script_path.."Systems/engine_api.lua")
dofile(LockOn_Options.script_path.."utils.lua")

local ENGINE_ON_FIRE = get_param_handle("ENGINE_ON_FIRE")
ENGINE_ON_FIRE:set(0)   -- TODO detect when aircraft is on fire

startup_print("engine: load")

local dev = GetSelf()

local update_time_step = 0.02 --update will be called 50 times per second
make_default_activity(update_time_step)

local sensor_data = get_base_data()

local throttle_position_wma = WMA(0.35, 0)

local iCommandEnginesStart = 309
local iCommandEnginesStop  = 310
local iCommandPlaneThrustCommon = 2004

local ENGINE = {
    THROTTLE = get_param_handle("ENGINE_THROTTLE")
}
local EFM_ENG_LIMIT_WARN = get_param_handle("EFM_ENG_LIMIT_WARN")
local EFM_ENG_FIRE = get_param_handle("EFM_ENG_FIRE")
local ENG_BLEED_LOSS = get_param_handle("ENG_BLEED_LOSS")
local bus_voltage = get_param_handle("ELEC_BUS_VOLTAGE")     -- electric_sources.lua
local starter = get_param_handle("ELEC_STARTER")
local relay_chatter = get_param_handle("ELEC_RELAY_CHATTER")  -- 1 while a weak battery cannot hold the starter relay, read by airframe_sound.lua
local start_held = false
relay_chatter:set(0)
local separator_open = false

local ENGINE_STATE_IDS = {
    CUTOFF = 0,
    ST = 1,
    ON = 2,
}

local ENGINE_state = ENGINE_STATE_IDS.CUTOFF

local prev_throttle_pos = 0
local throttle_clickable_ref    -- front and rear throttle together

local function throttle_reference()
    local refs = {get_clickable_element_reference("PNT_911")}
    dofile(LockOn_Options.script_path.."REAR/REAR_defs.lua")
    if REAR_CLICKS_INSTALLED then refs[2] = get_clickable_element_reference("REAR_PNT_911") end
    return {
        hide   = function(_, hidden) for _, ref in ipairs(refs) do ref:hide(hidden) end end,
        update = function() for _, ref in ipairs(refs) do ref:update() end end,
    }
end

local fire_warning = 0
local eng_limit_warning = false

function update()
    local throttle = sensor_data.getThrottleLeftPosition()
    if ENGINE_state == ENGINE_STATE_IDS.ON then
        throttle_clickable_ref:hide(throttle>0.01)
    elseif ENGINE_state == ENGINE_STATE_IDS.ST then
        if get_engine_ng()*100>55 and throttle > 0.01 then ENGINE_state = ENGINE_STATE_IDS.ON end
        throttle_clickable_ref:hide(false)
        throttle = -0.5
    elseif ENGINE_state == ENGINE_STATE_IDS.CUTOFF then 
        throttle_clickable_ref:hide(false)
        local rpm = get_engine_ng()*100
        if rpm >=15 then engine_stop() end
        throttle = -1
    end

    local throttle_pos = throttle_position_wma:get_WMA(throttle)
    if prev_throttle_pos ~= throttle_pos then
        if throttle <= 0.01 then
            throttle_clickable_ref:update() -- ensure it is clickable at the correct position
        end
        prev_throttle_pos = throttle_pos
    end
    ENGINE.THROTTLE:set(throttle_position_wma:get_WMA(throttle))
    update_bleed_loss()
    local voltage = bus_voltage:get()
    relay_chatter:set((start_held and starter:get() == 0 and voltage > 0 and voltage < MIN_START_VOLTAGE) and 1 or 0)
    if starter:get() == 1 and bus_voltage:get() <= 0 then engine_try_start_interrupt() end     -- the power was lost during the start

    -- Heavy combat damage with the engine still turning: fire warning until it is shut down
    ENGINE_ON_FIRE:set((EFM_ENG_FIRE:get() == 1 and get_engine_ng() > 0.3) and 1 or 0)
    if is_engine_on_fire() then
        set_warning(WARNING_ID.FIRE, 1)
        fire_warning = 1
    elseif not is_engine_on_fire() then
        set_warning(WARNING_ID.FIRE, 0)
        fire_warning = 0
    end

    local efm_lim = (EFM_ENG_LIMIT_WARN:get() >= 0.5)
    if efm_lim and not eng_limit_warning then
        set_warning(WARNING_ID.ENG_LMTS, 1)
        eng_limit_warning = true
    elseif (not efm_lim) and eng_limit_warning then
        set_warning(WARNING_ID.ENG_LMTS, 0)
        eng_limit_warning = false
    end
end

-- Points of torque lost at the engine limit, read by A29B_EFM.dll. 0 = separator closed and air conditioning on.
function update_bleed_loss()
    local air_conditioning = switch_value(832) > 0.5
    ENG_BLEED_LOSS:set((separator_open and 3 or 0) - (air_conditioning and 0 or 2.5))
end

function post_initialize()
    startup_print("engine: postinit start")
    throttle_clickable_ref = throttle_reference()
    local birth = LockOn_Options.init_conditions.birth_place

    if birth=="GROUND_HOT" or birth=="AIR_HOT" then
        dev:performClickableAction(device_commands.EngineStart, 0, true)
        dev:performClickableAction(device_commands.FuelHydBleed, -1, true)
        ENGINE_state = ENGINE_STATE_IDS.ON
    elseif birth=="GROUND_COLD" then
        dev:performClickableAction(device_commands.EngineStart, 0, true)
        dev:performClickableAction(device_commands.FuelHydBleed, -1, true)
        ENGINE_state = ENGINE_STATE_IDS.CUTOFF
    end
    dev:performClickableAction(device_commands.EnginePMU, 1, true)
    dev:performClickableAction(device_commands.EngineIgnition, 0, true)
startup_print("engine: postinit end")
end


dev:listen_command(iCommandEnginesStart)
dev:listen_command(iCommandEnginesStop)
dev:listen_command(iCommandPlaneThrustCommon)

dev:listen_command(device_commands.EnginePMU)
dev:listen_command(device_commands.EngineIgnition)
dev:listen_command(device_commands.EngineStart)
dev:listen_command(device_commands.FuelHydBleed)
dev:listen_command(device_commands.ThrottleAxis)

dev:listen_command(Keys.Cutoff)
dev:listen_command(Keys.ThrottleLever)

function SetCommand(command,value)
    debug_message_to_user("engine: command "..tostring(command).." = "..tostring(value))
    if command==device_commands.EngineStart then
        start_held = value == 1
        if value==1 then 
            engine_try_start()
        elseif value==-1 then
            engine_try_start_interrupt()
        end
    elseif command == device_commands.ThrottleClick then
        if value == -1 and (ENGINE_state == ENGINE_STATE_IDS.ON or ENGINE_state == ENGINE_STATE_IDS.ST) and sensor_data.getThrottleLeftPosition() < 0.1 then
            ENGINE_state = ENGINE_STATE_IDS.CUTOFF
            engine_stop()
        elseif value == 1 and ENGINE_state == ENGINE_STATE_IDS.CUTOFF then
            ENGINE_state = ENGINE_STATE_IDS.ST
        elseif value == 1 and ENGINE_state == ENGINE_STATE_IDS.ST then
            ENGINE_state = ENGINE_STATE_IDS.ON
        end
    elseif command == Keys.Cutoff then
        if value == 1 then 
            ENGINE_state = ENGINE_STATE_IDS.CUTOFF
            engine_stop()
        else
            ENGINE_state = ENGINE_STATE_IDS.ST
        end
    elseif command == Keys.ThrottleLever then
        if value == -1 then
            ENGINE_state = ENGINE_STATE_IDS.CUTOFF
            engine_stop()
        elseif value == 0 then
            ENGINE_state = ENGINE_STATE_IDS.ST
        elseif value == 1 then
            ENGINE_state = ENGINE_STATE_IDS.ON
        end
    elseif command == iCommandPlaneThrustCommon then
    elseif command == device_commands.FuelHydBleed and value == 1 then
        engine_stop()
    elseif command == device_commands.EngineIgnition and value == -1 then 
    elseif command == device_commands.EngineInnSep then
        set_advice(ADVICE_ID.INERT_SEP,value)
        separator_open = value == 1
    end
end

function engine_try_start()
    local power = bus_voltage:get() >= MIN_START_VOLTAGE   -- from the battery or from the external power
    local ign_sw=get_cockpit_draw_argument_value(922) >= 0
    local fuelbld_sw=switch_value(871) <= 0
    local fuelmainpump_sw=switch_value(801) > 0.5
    local pmu_sw=get_cockpit_draw_argument_value(921) == 1
    
    if power and ign_sw and fuelbld_sw and fuelmainpump_sw and pmu_sw then
        debug_message_to_user("Starter On")
        dispatch_action(nil,iCommandEnginesStart,0)
        if get_engine_ng() < 0.5 then starter:set(1) end
    end
end

function engine_try_start_interrupt()
    if get_engine_ng()*100 <= 50 then
        debug_message_to_user("Starter Interrupt")
        starter:set(0)
        dispatch_action(nil,iCommandEnginesStop,0)
    end
end

function engine_stop()
    debug_message_to_user("Engine stopping")
    dispatch_action(nil,iCommandEnginesStop,0)
    starter:set(0)
end


startup_print("engine: load end")
install_rear_switches(dev)

need_to_be_closed = false -- close lua state after initialization

-- iCommandEnginesStart 309
-- iCommandEnginesStop  310
-- iCommandLeftEngineStart
-- iCommandLeftEngineStop
-- iCommandRightEngineStart
-- iCommandRightEngineStop
-- - SE A NP ≥ 106% POR MAIS DE 3 SEGUNDOS NO MODO AUTOMÁTICO, A PMU REVERTE PARA O MODO MANUAL.
