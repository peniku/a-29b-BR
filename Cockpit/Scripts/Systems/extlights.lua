dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")

startup_print("extlights: load")

local dev = GetSelf()

local update_time_step = 1/50 --update will be called 50 times per second
make_default_activity(update_time_step)

local sensor_data = get_base_data()


function post_initialize()
    startup_print("extlights: postinit start")
    local birth = LockOn_Options.init_conditions.birth_place

    if birth=="GROUND_HOT" then
        dev:performClickableAction(device_commands.ExtLightSearch, 0, true)
        dev:performClickableAction(device_commands.ExtLightBeacon, 1, true)
        dev:performClickableAction(device_commands.ExtLightStrobe, 1, true)
        dev:performClickableAction(device_commands.ExtLightInfrared, 0, true)
        dev:performClickableAction(device_commands.ExtLightNormal, -1, true)
        dev:performClickableAction(device_commands.ExtLightNav, 0, true)
        dev:performClickableAction(device_commands.ExtLightTaxi, 0, true)
        dev:performClickableAction(device_commands.ExtLightLng, 0, true)
    elseif birth=="AIR_HOT" then
        dev:performClickableAction(device_commands.ExtLightSearch, 0, true)
        dev:performClickableAction(device_commands.ExtLightBeacon, 1, true)
        dev:performClickableAction(device_commands.ExtLightStrobe, 1, true)
        dev:performClickableAction(device_commands.ExtLightInfrared, 0, true)
        dev:performClickableAction(device_commands.ExtLightNormal, -1, true)
        dev:performClickableAction(device_commands.ExtLightNav, 0, true)
        dev:performClickableAction(device_commands.ExtLightTaxi, 0, true)
        dev:performClickableAction(device_commands.ExtLightLng, 0, true)
    elseif birth=="GROUND_COLD" then
        dev:performClickableAction(device_commands.ExtLightSearch, 0, true)
        dev:performClickableAction(device_commands.ExtLightBeacon, 0, true)
        dev:performClickableAction(device_commands.ExtLightStrobe, 0, true)
        dev:performClickableAction(device_commands.ExtLightInfrared, 0, true)
        dev:performClickableAction(device_commands.ExtLightNormal, -1, true)
        dev:performClickableAction(device_commands.ExtLightNav, 0, true)
        dev:performClickableAction(device_commands.ExtLightTaxi, 0, true)
        dev:performClickableAction(device_commands.ExtLightLng, 0, true)
    end
    startup_print("extlights: postinit end")
end

dev:listen_command(device_commands.ExtLightSearch)
dev:listen_command(device_commands.ExtLightBeacon)
dev:listen_command(device_commands.ExtLightStrobe)
dev:listen_command(device_commands.ExtLightInfrared)
dev:listen_command(device_commands.ExtLightNormal)
dev:listen_command(device_commands.ExtLightNav)
dev:listen_command(device_commands.ExtLightTaxi)
dev:listen_command(device_commands.ExtLightLng)


local searchlight = 0
local beaconlight = 0 
local strobelight = 0 
local irlight = 0 
local formationlight = 0
local navlight = 0
local taxilight = 0
local landlight = 0


function SetCommand(command,value)
    debug_message_to_user("extlights: command "..tostring(command).." = "..tostring(value))
    if command==device_commands.ExtLightSearch then
        searchlight = value
    elseif command == device_commands.ExtLightBeacon then
        beaconlight = value
    elseif command==device_commands.ExtLightStrobe then
        strobelight = value
    elseif command==device_commands.ExtLightInfrared then
        irlight = value
    elseif command == device_commands.ExtLightNormal then
        if value == 1 then 
            formationlight = 1
        elseif value == 0 then 
            formationlight = 0.5
        else 
            formationlight = 0
        end
    elseif command==device_commands.ExtLightNav then
        navlight = value
    elseif command==device_commands.ExtLightTaxi then
        taxilight = value
    elseif command==device_commands.ExtLightLng then
        landlight = value
    end
end

local ExtLight_Nav_arg = 49
local ExtLight_Landing_arg = 51
local ExtLight_Strobe_arg = 83
local ExtLight_Formation_arg = 88
local ExtLight_Beacon_arg = 200
local ExtLight_BeaconRot_arg = 201
local ExtLight_Taxi_arg = 208
local ExtLight_Search_arg = 209


local flashcounter = 0.5
local flashperminute = 60
local anticoll_inc = 1

-- returns linear movement from 0.0 to 1.0 at 85 cycles per minute
function update_anticoll_value()
    -- if anticoll_inc == 1 then
    --     flashcounter = flashcounter + (update_time_step*(flashperminute/60) * 0.5)
    -- else
    --     flashcounter = flashcounter - (update_time_step*(flashperminute/60) * 0.5)
    -- end

    -- if flashcounter > 1 or flashcounter < 0.075 then
    --     anticoll_inc = 1 - anticoll_inc
    -- end

    -- -- set flashing duty cycle here
    -- local a,b = math.modf(flashcounter) -- extract the decimal part
    -- return b

    local increase = update_time_step * (flashperminute/60)
    
    local y = flashcounter % 1
    flashcounter = flashcounter + increase
    return y

end


local flashcounter_ext = 0
local flashperminute_ext = 80

function update_flashing_ext()
    -- exterior lights flash 80 flashes/minute, on for 0.54 seconds and off for 0.21 seconds.
    flashcounter_ext = flashcounter_ext + (update_time_step*(flashperminute_ext/60))
    if flashcounter_ext > flashperminute_ext then
        flashcounter_ext = 0
    end

    -- set flashing duty cycle here
    local a,b = math.modf(flashcounter_ext) -- extract the decimal part
    if b < (0.54/(0.54+0.21)) then
        return 1
    else
        return 0
    end
end

-- Rotating beacon: the head has two opposite beams, so 0..1 on arg 201 is half a turn and the loop has no visible jump.
local beacon_flashes_per_minute = 90
local beacon_rotation = 0

function update_beacon_rotation()
    beacon_rotation = (beacon_rotation + update_time_step * beacon_flashes_per_minute / 60) % 1
    return beacon_rotation
end

local extlight_flashsteady=0
function update()
    local anticoll = update_anticoll_value()
    local flashon_ext = update_flashing_ext()
    local gear = get_aircraft_draw_argument_value(3)    -- right main gear extension

    if get_elec_main_bar_ok() then
        local nav_val = (extlight_flashsteady == 1) and (navlight * flashon_ext) or navlight
        set_aircraft_draw_argument_value(ExtLight_Nav_arg, nav_val)
        set_aircraft_draw_argument_value(ExtLight_Strobe_arg, strobelight * flashon_ext)

        -- Taxi light: ON (1) whenever gear down; AUTO (0) when gear down & on ground (WOW > 0)
        if (gear > 0.5) and (taxilight == 1 or (taxilight == 0 and sensor_data.getWOW_LeftMainLandingGear() > 0)) then
            set_aircraft_draw_argument_value(ExtLight_Taxi_arg, 1)
        else
            set_aircraft_draw_argument_value(ExtLight_Taxi_arg, 0)
        end

        set_aircraft_draw_argument_value(ExtLight_Beacon_arg, beaconlight)
        if beaconlight > 0 then
            set_aircraft_draw_argument_value(ExtLight_BeaconRot_arg, update_beacon_rotation())
        end
        set_aircraft_draw_argument_value(ExtLight_Search_arg, searchlight)
        set_aircraft_draw_argument_value(ExtLight_Landing_arg, landlight)
        set_aircraft_draw_argument_value(ExtLight_Formation_arg, formationlight)

    else
        set_aircraft_draw_argument_value(ExtLight_Nav_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Strobe_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Taxi_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Landing_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Formation_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Search_arg, 0)
        set_aircraft_draw_argument_value(ExtLight_Beacon_arg, 0)
    end

end


startup_print("extlights: load end")
need_to_be_closed = false -- close lua state after initialization


