dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."REAR/REAR_switches.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")
dofile(LockOn_Options.script_path.."Systems/electric_sources.lua")
dofile(LockOn_Options.script_path.."Systems/crew_electric.lua")
dofile(LockOn_Options.script_path.."Systems/engine_api.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")

--dofile(LockOn_Options.script_path.."utils.lua")

-- 50%ng GCU abre o CPM (contactor de partida do motor)

-- Barras DC
--      Barra Principal DC
--      Barra Quente
--      Barra Quente Reserva
--      Barra Reserva 1
--      Barra Reserva 2
--      Barra Emergência Reserva
--      Barra Emergência DC
--      Barra Principal DC Avionics Master
--      Barra Emergência DC Avionics Master
-- Elemento com maior tensao irá fornecer. Normalmente 28V do gerador
-- Barras quentes estão sempre ligadas a uma bateria, mesmo sem gerador, barras de emergência podem ser conectadas à bateria quando sem gerador

-- Alimentação Externa
--      Conecta na barra principal DC quando EXT PWR ON
--      Quando conectada tem prioridade
--      Deve ter 28.5V e 1200A a 15V e 400A a 28,5V contínuo

-- Avionics master
--      Barra principal Avionics Master, Barra Emergência Avionics Master e interruptor Avionics Master
--      Isola eqp nav e com durante a partida



-- batteries
-- CPM2 -> bateria interna
-- caso de falha pode alimentar a aeronave por 30 minutos
-- Bateria desligada o descarregando -> ERRO BATTERY, CAUTION sound, CAUT flash
-- monitoramento de temperatura > 76oC WARN BAT TEMP, WARN soiund, WARN flash, WARN HUD
-- BAT TEMP -> piloto deve colocar em off (não carregar)
-- verificar tensão da bateria antes da partida com a chave em on
-- se menor que 22V, remover para manutenção
-- bateria reserva alimenta a barra quente reserva e é carreada pela barra principal dc
-- durante a partida, a bat reserva provê alimentação para barra quente reserva, barra reserva 1, barra reserva 2 e barra de emergência reserva
-- em caso de emergência, auto ou manual, a bat reserva alimenta apenas barra quente reserva e barra de emergência reserva
--      nesse caso não é carregada e alimenta por até 2h: BFI (basic flight instrument) BFI traseiro, GPS, Iluminação e Bússola Magnética


startup_print("electric_system: load")

local electric_system = GetSelf()
local dev = electric_system

local update_time_step = 0.02 --update will be called 50 times per second
make_default_activity(update_time_step)

local sensor_data = get_base_data()


local mdp_warmup_delay = 28
local avoinics_master_on_delay = 2
local mdp_switch_delay = 2

local battery_caution = 0
local gen_caution = 0

local elec_avionics_emergency_warm_up_until = 0
local elec_avionics_warm_up_until = 0

function update()
    if update_power_sources(sensor_data.getWOW_LeftMainLandingGear() > 0, update_crew_electric(update_time_step)) then
        dev:DC_Battery_on(power_sources.battery or power_sources.external)
    end

    if power_sources.battery or power_sources.generator or power_sources.external then
        elec_main_bar_ok:set(((sensor_data.getWOW_LeftMainLandingGear() > 0 or get_engine_on()) and not get_emer_ovrd()) and 1 or 0)
        if elec_emergency_ok:get() == 0 then set_caution(CAUTION_ID.EMER_BUS,0) end
        elec_emergency_ok:set(1)
        
        if (power_sources.battery or power_sources.external) and get_cockpit_draw_argument_value(964) == 1 then 
            elec_emergency_reserve_ok:set(1) 
        else 
            elec_emergency_reserve_ok:set(0) 
        end

        local mdp = elec_avionics_master_mdp:get()
        if mdp == 0 and get_mdp1_on() then
            elec_avionics_master_mdp:set(1)
        elseif mdp == 0 and get_mdp2_on() then
            elec_avionics_master_mdp:set(2)
        elseif (mdp == 1 and not get_mdp1_on()) or (mdp == 2 and not get_mdp2_on()) then
            elec_avionics_master_mdp:set(0)
    
            -- Load backup MDP in two seconds, if available
            if get_mdp1_on() or get_mdp2_on() then
                if get_mdp1_on() then
                    elec_avionics_master_mdp:set(1)
                elseif get_mdp2_on() then
                    elec_avionics_master_mdp:set(2)
                end

                elec_avionics_emergency_ok:set(0)
                elec_avionics_ok:set(0)
                elec_avionics_emergency_warm_up_until = get_absolute_model_time() + mdp_switch_delay
                elec_avionics_warm_up_until = get_absolute_model_time() + mdp_switch_delay
            end
        end

        if elec_avionics_ok:get() == 0 then
            if get_avionics_on() and elec_avionics_master_mdp:get() > 0 and get_elec_main_bar_ok() and (sensor_data.getWOW_LeftMainLandingGear() > 0 or get_engine_on()) then
                if elec_avionics_warm_up_until == -1 then
                    -- Start warm up
                    elec_avionics_warm_up_until = get_absolute_model_time() + avoinics_master_on_delay
                    --elec_avionics_emergency_ok:set(1)
                elseif get_absolute_model_time() >= elec_avionics_warm_up_until and get_absolute_model_time() >= elec_avionics_emergency_warm_up_until then
                    -- End warm up
                    elec_avionics_ok:set(1)
                    elec_avionics_warm_up_until = -1.0
                else
                    -- Continue warm up
                end
            else
                elec_avionics_ok:set(0)
                if elec_avionics_warm_up_until > 0 then
                    elec_avionics_warm_up_until = -1.0
                end
            end
        else
            if get_avionics_on() and elec_avionics_master_mdp:get() > 0 and get_elec_main_bar_ok() and (sensor_data.getWOW_LeftMainLandingGear() > 0 or get_engine_on()) then

            else
                elec_avionics_ok:set(0)
                elec_avionics_warm_up_until = -1.0
            end
        end

        if elec_avionics_emergency_ok:get() == 0 then
            -- Take 28 seconds to turn it on
            if elec_avionics_master_mdp:get() > 0 and get_elec_emergency_ok() then
                if elec_avionics_emergency_warm_up_until == -1 then
                    -- Start warm up
                    elec_avionics_emergency_warm_up_until = get_absolute_model_time() + mdp_warmup_delay
                    --elec_avionics_emergency_ok:set(1)
                elseif get_absolute_model_time() >= elec_avionics_emergency_warm_up_until then
                    -- End warm up
                    elec_avionics_emergency_ok:set(1)
                    elec_avionics_emergency_warm_up_until = -1.0
                else
                    -- Continue warm up
                end
            else
                elec_avionics_emergency_ok:set(0)
                if elec_avionics_emergency_warm_up_until > 0 then
                    elec_avionics_emergency_warm_up_until = -1.0
                end
            end
        else
            if elec_avionics_master_mdp:get() > 0 and get_elec_emergency_ok() then

            else
                elec_avionics_emergency_ok:set(0)
                elec_avionics_emergency_warm_up_until = -1.0
            end 
        end
        
    else
        elec_main_bar_ok:set(0)
        elec_avionics_ok:set(0)
        elec_avionics_emergency_ok:set(0)
        if elec_emergency_ok:get() == 1 then set_caution(CAUTION_ID.EMER_BUS,1) end
        elec_emergency_ok:set(0)
        if sensor_data.getWOW_LeftMainLandingGear() > 0 then  elec_emergency_reserve_ok:set(0) end
    end
    if sensor_data.getWOW_LeftMainLandingGear() == 0 then
        elec_emergency_reserve_ok:set(1)
    end

    local battery_fault = not get_batt_on() or battery_is_low()
    if battery_fault and battery_caution == 0 then
        set_caution(CAUTION_ID.BATTERY, 1)
        battery_caution = 1
    elseif not battery_fault and battery_caution == 1 then
        set_caution(CAUTION_ID.BATTERY, 0)
        battery_caution = 0
    end

    -- Engine is running but generator switch is off
    if get_engine_on() and not get_generator_on() and gen_caution == 0 then
        set_caution(CAUTION_ID.GEN, 1)
        gen_caution = 1
    -- Engine is running and generator switch is on
    elseif get_engine_on() and get_generator_on() and gen_caution == 1 then
        set_caution(CAUTION_ID.GEN, 0)
        gen_caution = 0
    -- Engine is not running and aircraft is airborne
    elseif not get_engine_on() and sensor_data.getWOW_LeftMainLandingGear() == 0 then
        set_caution(CAUTION_ID.GEN, 1)
        gen_caution = 1
    -- Engine is not running and aircraft is on the ground
    elseif not get_engine_on() and sensor_data.getWOW_LeftMainLandingGear() > 0 then
        set_caution(CAUTION_ID.GEN, 0)
        gen_caution = 0
    end

    if get_acft_intc_on() and get_engine_on() and get_generator_on() and get_batt_on() and not get_ext_pwr_on() then
        set_advice(ADVICE_ID.INTC_ON, 1)
    else
        set_advice(ADVICE_ID.INTC_ON, 0)
    end

end

electric_system:listen_command(315) -- iCommandPowerBattery1

electric_system:listen_command(706) -- iCommandPowerBattery1
electric_system:listen_command(707) -- iCommandPowerBattery1Cover
electric_system:listen_command(708) -- iCommandPowerBattery2
electric_system:listen_command(709) -- iCommandPowerBattery1Cover
electric_system:listen_command(710) -- iCommandPowerBattery1Cover
electric_system:listen_command(711) -- iCommandPowerBattery1Cover
electric_system:listen_command(712) -- iCommandPowerBattery1Cover
electric_system:listen_command(713) -- iCommandPowerBattery1Cover

electric_system:listen_command(1071) -- iCommandPowerBattery1Cover
electric_system:listen_command(1072) -- iCommandPowerBattery1Cover
electric_system:listen_command(1073) -- iCommandPowerBattery1Cover
electric_system:listen_command(1074) -- iCommandPowerBattery1Cover
electric_system:listen_command(1075) -- iCommandPowerBattery1Cover
electric_system:listen_command(1076) -- iCommandPowerBattery1Cover


function post_initialize()
    startup_print("electric_system: postinit start")

    local birth = LockOn_Options.init_conditions.birth_place

    if birth=="GROUND_HOT" or birth=="AIR_HOT" then
        dev:performClickableAction(device_commands.ElecBatt, 0, true)
        dev:performClickableAction(device_commands.AviMst, 1, true)
    elseif birth=="GROUND_COLD" then
        dev:performClickableAction(device_commands.ElecBatt, -1, true)
        dev:performClickableAction(device_commands.AviMst, 0, true)
        elec_avionics_emergency_warm_up_until = -1.0
        elec_avionics_warm_up_until = -1.0
    end

    dev:performClickableAction(device_commands.ElecExtPwr, 0, true)
    dev:performClickableAction(device_commands.ElecEmer, -1, true)
    dev:performClickableAction(device_commands.ElecAcftIntc, -1, true)
    dev:performClickableAction(device_commands.AviVuhf, 0, true)

    dev:performClickableAction(device_commands.AviMdp1, 1, true)
    dev:performClickableAction(device_commands.AviMdp2, 1, true)
    dev:performClickableAction(device_commands.ElecBkp, 1, true)
    dev:performClickableAction(device_commands.AviSms, 1, true)
    dev:performClickableAction(device_commands.ElecGen, 1, true)
    startup_print("electric_system: postinit end")
end


dev:listen_command(Keys.BatteryPower)
dev:listen_command(Keys.PowerGeneratorLeft)
dev:listen_command(Keys.PowerGeneratorRight)  -- No 2nd generator on A-29B

dev:listen_command(device_commands.ElecBatt)
dev:listen_command(device_commands.ElecGen)
dev:listen_command(device_commands.ElecExtPwr)
dev:listen_command(device_commands.ElecBkp)
dev:listen_command(device_commands.ElecEmer)
dev:listen_command(device_commands.ElecAcftIntc)
dev:listen_command(device_commands.AviMdp1)
dev:listen_command(device_commands.AviMdp2)
dev:listen_command(device_commands.AviMst)
dev:listen_command(device_commands.AviSms)
dev:listen_command(device_commands.AviVuhf)
dev:listen_command(Keys.AviMdp1)
dev:listen_command(Keys.AviMdp2)
dev:listen_command(Keys.AviMst)
dev:listen_command(Keys.AviSms)
dev:listen_command(Keys.AviVuhf)
dev:listen_command(Keys.ElecBatt)
dev:listen_command(Keys.ElecGen)
dev:listen_command(Keys.ElecExtPwr)
dev:listen_command(Keys.ElecBkp)
dev:listen_command(Keys.ElecEmer)
dev:listen_command(Keys.ElecAcftIntc)


for _, event in ipairs(GROUND_POWER_EVENTS) do dev:listen_event(event) end

function CockpitEvent(event, value)
    ground_power_event(event)
end


function SetCommand(command,value)
    --debug_message_to_user("electric_system: command "..tostring(command).." = "..tostring(value))
    if command == device_commands.ElecBatt then
        if value==0 then
            dev:DC_Battery_on(battery_has_charge() or power_sources.external)
        elseif value == -1 then 
            dev:DC_Battery_on(power_sources.external)  -- the device stays powered by the ground unit
        end
    elseif command == device_commands.ElecGen then
        if value==1 then
            electric_system:AC_Generator_1_on(true)
        else
            electric_system:AC_Generator_1_on(false)
        end
    elseif command == Keys.PowerGeneratorLeft then
        if value==1 then
            electric_system:AC_Generator_1_on(true)
        else
            electric_system:AC_Generator_1_on(false)
        end
    elseif command == Keys.BatteryPower then
        if value==0 then
            dev:DC_Battery_on(battery_has_charge() or power_sources.external)
        elseif value == -1 then 
            dev:DC_Battery_on(power_sources.external)  -- the device stays powered by the ground unit
        end
    elseif command == Keys.AviMdp1 then
        move_own_switch(dev, device_commands.AviMdp1, (own_switch_value(841) + 1) % 2)
    elseif command == Keys.AviMdp2 then
        move_own_switch(dev, device_commands.AviMdp2, (own_switch_value(842) + 1) % 2)
    elseif command == Keys.AviMst then
        move_own_switch(dev, device_commands.AviMst, (own_switch_value(843) + 1) % 2)
    elseif command == Keys.AviSms then
        move_own_switch(dev, device_commands.AviSms, (own_switch_value(844) + 1) % 2)
    elseif command == Keys.AviVuhf then
        move_own_switch(dev, device_commands.AviVuhf, (own_switch_value(845) + 1) % 2)
    elseif command == Keys.ElecBatt then
        dev:performClickableAction(device_commands.ElecBatt, get_cockpit_draw_argument_value(961) == 0 and -1 or 0)
    elseif command == Keys.ElecGen then
        dev:performClickableAction(device_commands.ElecGen, (get_cockpit_draw_argument_value(962) + 1) % 2)
    elseif command == Keys.ElecExtPwr then
        dev:performClickableAction(device_commands.ElecExtPwr, (get_cockpit_draw_argument_value(963) + 1) % 2)
    elseif command == Keys.ElecBkp then
        dev:performClickableAction(device_commands.ElecBkp, (get_cockpit_draw_argument_value(964) + 1) % 2)
    elseif command == Keys.ElecEmer then
        dev:performClickableAction(device_commands.ElecEmer, get_cockpit_draw_argument_value(965) == 1 and -1 or 1)
    elseif command == Keys.ElecAcftIntc then
        dev:performClickableAction(device_commands.ElecAcftIntc, get_cockpit_draw_argument_value(966) == 1 and -1 or 1)
    end
end

startup_print("electric_system: load end")
install_rear_switches(dev)

need_to_be_closed = false -- close lua state after initialization



--[[
gyrovague's notes&observations of avSimpleElectricSystem device:
This simple system provides two AC power sources and two DC power sources. It
seems like the two AC power sources are based on emulated generators connected
to the left and right engines, and the 2nd AC is always 0 for the A-4E (having no second engine...)
The AC voltage is either 115 or 0 (depending on 1 or 0 supplied to AC_Generator_x_on() as
well as corresponding engine RPM)

The first DC bus gives 28V if either of the AC sources is 115VAC, and 0 otherwise, so would
appear to emulate an AC-to-DC converter output. The second DC bus is indepedent of the
AC, and goes to 0 if DC_Battery_on(0) is called.

From DLL exports inspection, these are the methods support by avSimpleElectricSystem:
AC_Generator_1_on   <- pass true or false to this to enable or disable
AC_Generator_2_on   <- pass true or false to this to enable or disable
DC_Battery_on       <- pass true or false to this to enable or disable
get_AC_Bus_1_voltage  <- returns 115 if enabled (and left engine running), otherwise 0
get_AC_Bus_2_voltage  <- returns 115 if enabled (and right engine running), otherwise 0
get_DC_Bus_1_voltage  <- returns 28 if either AC bus has 115V, otherwise 0
get_DC_Bus_2_voltage  <- returns 28 if battery enabled, otherwise 0


potentially relevant standard base input commands:
iCommandPowerOnOff	315   -- the command dispatched by rshift-L in FC modules

iCommandGroundPowerDC	704
iCommandGroundPowerDC_Cover	705
iCommandPowerBattery1	706
iCommandPowerBattery1_Cover	707
iCommandPowerBattery2	708
iCommandPowerBattery2_Cover	709
iCommandGroundPowerAC	710
iCommandPowerGeneratorLeft	711
iCommandPowerGeneratorRight	712
iCommandElectricalPowerInverter	713

iCommandAPUGeneratorPower	1071
iCommandBatteryPower	1073
iCommandElectricalPowerInverterSTBY	1074
iCommandElectricalPowerInverterOFF	1075
iCommandElectricalPowerInverterTEST	1076
--]]