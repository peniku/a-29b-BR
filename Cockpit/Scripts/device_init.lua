dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.common_script_path.."tools.lua")
dofile(LockOn_Options.script_path.."materials.lua")

--show_param_handles_list()

layoutGeometry = {}

--MainPanel = {"ccSimplestMainPanel",LockOn_Options.script_path.."mainpanel_init.lua", {},}
MainPanel = {"ccMainPanel",LockOn_Options.script_path.."mainpanel_init.lua", {},}

-- Avionics devices initialization example
--	items in <...> are optional
--
-- creators[DEVICE_ID] = {"NAME_OF_CONTROLLER_CLASS",
--						  <"CONTROLLER_SCRIPT_FILE",>
--						  <{{linkname, devices.LINKED_DEVICE1}, {linkname2, devices.LINKED_DEVICE2}, ...},>
--						  <"INPUT_COMMANDS_SCRIPT_FILE",>
--						  <{{"NAME_OF_INDICATOR_CLASS", "INDICATOR_SCRIPT_FILE"}, ...}>
--						 }
creators                          = {}
creators[devices.ELECTRIC_SYSTEM] = {"avSimpleElectricSystem",LockOn_Options.script_path.."Systems/electric_system.lua"}
creators[devices.ENGINE]          = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/engine.lua"}
creators[devices.FUEL]            = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/fuel.lua"}
creators[devices.EXTLIGHTS]       = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/extlights.lua"}
creators[devices.INTLIGHTS]       = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/intlights.lua"}
creators[devices.ICEPROT]         = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/iceprot.lua"}
creators[devices.ENVIRON]         = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/environ.lua"}
creators[devices.GEAR]            = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/gear.lua"}
creators[devices.BRAKES]          = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/brakes.lua"}
creators[devices.CMFD]            = {"avSimplestMFD"           ,LockOn_Options.script_path.."Systems/cmfds.lua"}--,{devices.ALARM, devices.WEAPON_SYSTEM}}
creators[devices.HUD]             = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/hud.lua"}
creators[devices.AVIONICS]        = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/avionics.lua"}
creators[devices.AIRBRAKE]        = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/airbrake.lua"}
creators[devices.CANOPY]          = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/canopy.lua"}
creators[devices.FLAPS]           = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/flaps.lua"}
creators[devices.EXTANIM]         = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/externalanimations.lua"}
creators[devices.WEAPON_SYSTEM]   = {"avSimplestWeaponSystem"  ,LockOn_Options.script_path.."Systems/weapon_system.lua"}
creators[devices.VUHF1_RADIO]     = {"avSimplestRadio"         ,LockOn_Options.script_path.."Systems/uhf_radio.lua", {{"electric", devices.ELECTRIC_SYSTEM}}}
creators[devices.VUHF2_RADIO]     = {"avSimplestRadio"         ,LockOn_Options.script_path.."Systems/uhf_radio.lua", {{"electric", devices.ELECTRIC_SYSTEM}}}
-- creators[devices.HF3_RADIO]       = {"avSimplestRadio"         ,LockOn_Options.script_path.."Systems/uhf_radio.lua", {devices.ELECTRIC_SYSTEM}}

creators[devices.INTERCOM]        = {"avIntercom"            ,LockOn_Options.script_path.."Systems/intercom.lua"}

creators[devices.UFCP]            = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/ufcp.lua"}
creators[devices.ALARM]           = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/alarm.lua"}
creators[devices.AUTOPILOT]		  = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/autopilot.lua"}
creators[devices.HELMET_DEVICE]	  = {"avNightVisionGoggles"}
creators[devices.ILS]		      = {"avILS"                 , nil}
creators[devices.ILS_DEVICE]	  = {"LR::avSimplestILS"         ,LockOn_Options.script_path.."Systems/ils.lua", {{"ils", devices.ILS}}}

creators[devices.FLIR]		      = {"avSimplestFLIR"    ,LockOn_Options.script_path.."FLIR/device.lua"}

creators[devices.CLOCK]           = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/clock.lua"}

-- Radar warning receiver. If DCS stops loading the cockpit because of it, set RWR_INSTALLED to false.
RWR_INSTALLED = true
if RWR_INSTALLED then
    creators[devices.RWR]         = {"avSimpleRWR"           ,LockOn_Options.script_path.."Systems/rwr.lua"}
end

-- Phone on a cockpit mount. PHONE_INSTALLED is in PHONE_defs.lua
dofile(LockOn_Options.script_path.."PHONE/PHONE_defs.lua")
if PHONE_INSTALLED then
    creators[devices.PHONE]       = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/PHONE/phone.lua"}
end

-- Seat of this player and crew events
creators[devices.CREW]            = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/crew.lua"}
creators[devices.AIRFRAME_SOUND]  = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/airframe_sound.lua"}
creators[devices.CREW_SYNC]       = {"A29B::avSyncDevice"    ,LockOn_Options.script_path.."Systems/crew_sync.lua"}

creators[devices.AUTOSTART]       = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/autostart.lua"}

-- creators[devices.MAP]		      = {"LR::avSimplestMap"    ,LockOn_Options.script_path.."Systems/map.lua"}


-- creators[devices.TEST]		      = {"avLuaDevice"           ,LockOn_Options.script_path.."Systems/test_device.lua"}

indicators                  = {}
indicators[#indicators + 1] = {"ccSimplestMFD", LockOn_Options.script_path.."CMFD/CMFD_Left_init.lua" , devices.CMFD,{{"CENTER_HDD001_PNT","DOWN_HDD001_PNT","RIGHT_HDD001_PNT"}, {},1}, {{"flir", devices.FLIR}}}
indicators[#indicators + 1] = {"ccSimplestMFD", LockOn_Options.script_path.."CMFD/CMFD_Right_init.lua" , devices.CMFD,{{"CENTER_HDD002_PNT","DOWN_HDD002_PNT","RIGHT_HDD002_PNT"}, {},2}, {{"flir", devices.FLIR}}}
indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."BFI/init.lua" , nil,{{"CENTER_BFI_PNT","DOWN_BFI_PNT","RIGHT_BFI_PNT"}, {}}}
indicators[#indicators + 1] = {"ccSimplestHUD", LockOn_Options.script_path.."HUD/Indicator/HUD_page_init.lua" , devices.HUD ,	{ {"PTR-HUD-CENTER", "PTR-HUD-DOWN", "PTR-HUD-RIGHT"},{},3}}
indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."UFCP/UFCP_page_init.lua" , devices.UFCP ,	{ {"PTR-UFCP-CENTER", "PTR-UFCP-DOWN", "PTR-UFCP-RIGHT"},{},4}}
indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."CLOCK/init.lua" , devices.CLOCK,{{"CENTER_CLK","DOWN_CLK","RIGHT_CLK"}, {}}}
-- Phone. Half of its touch width is the distance between the connectors CENTER and RIGHT, 0.036 m
if PHONE_INSTALLED then
    indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."PHONE/init.lua" , devices.PHONE,{{"CENTER_PHONE_PNT","DOWN_PHONE_PNT","RIGHT_PHONE_PNT"}, {}}}
end
-- Rear cockpit. The indicators come after the front ones, which count themselves (CMFDNumber).
-- The last number of a ccSimplestMFD is its picture (render_target_n) and the param with its page (CMFDnFormat): avSimplest.dll
-- draws the camera of the FLIR for that display while the page is the FLIR one (cmfds.lua decides). So the rear CMFDs are number 3 and 4.
dofile(LockOn_Options.script_path.."REAR/REAR_defs.lua")
if REAR_DISPLAYS_INSTALLED then
    local rear = LockOn_Options.script_path.."REAR/"
    indicators[#indicators + 1] = {"ccSimplestMFD", rear.."CMFD_Left_init.lua" , devices.CMFD,{{"REAR_CENTER_HDD001_PNT","REAR_DOWN_HDD001_PNT","REAR_RIGHT_HDD001_PNT"}, {},3}, {{"flir", devices.FLIR}}}
    indicators[#indicators + 1] = {"ccSimplestMFD", rear.."CMFD_Right_init.lua" , devices.CMFD,{{"REAR_CENTER_HDD002_PNT","REAR_DOWN_HDD002_PNT","REAR_RIGHT_HDD002_PNT"}, {},4}, {{"flir", devices.FLIR}}}
    indicators[#indicators + 1] = {"ccIndicator", rear.."BFI_init.lua" , nil,{{"REAR_CENTER_BFI_PNT","REAR_DOWN_BFI_PNT","REAR_RIGHT_BFI_PNT"}, {}}}
    indicators[#indicators + 1] = {"ccIndicator", rear.."UFCP_init.lua" , devices.UFCP,{{"REAR_PTR-UFCP-CENTER","REAR_PTR-UFCP-DOWN","REAR_PTR-UFCP-RIGHT"}, {}}}
    indicators[#indicators + 1] = {"ccIndicator", rear.."CLOCK_init.lua" , devices.CLOCK,{{"REAR_CENTER_CLK","REAR_DOWN_CLK","REAR_RIGHT_CLK"}, {}}}
end
--indicators[#indicators + 1] = {"ccCamera", LockOn_Options.script_path.."FLIR/indicator.lua", devices.FLIR}
--indicators[#indicators + 1] = {"ccCamera", LockOn_Options.script_path.."CMFD//Indicator/CMFD_HUD_Camera.lua", nil,	{{}}}


-- indicators[#indicators + 1] = {"LR::ccSimplestMap", LockOn_Options.script_path.."MAP/indicator.lua" , devices.MAP ,	{{}}}

--indicators[#indicators + 1] = {"ccChart", LockOn_Options.script_path.."Systems/test_device.lua" , devices.TEST ,	{ {"PTR-HUD-CENTER", "PTR-HUD-DOWN", "PTR-HUD-RIGHT"},{},2},2}

-- indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."avRadar/Indicator/init.lua" , nil,		{ {},{sz_l = 0.0,sx_l = -0.50, sy_l =  -0.07 },  1}}
-- indicators[#indicators + 1] = {"ccChart",     LockOn_Options.common_script_path.."dbg_chart.lua"  ,nil,{{"PTR-HUD-CENTER", "PTR-HUD-DOWN", "PTR-HUD-RIGHT"},{} }}

--attributes = {
--	"support_for_cws",
--}

--  indicators[#indicators + 1] = {
--      "className",
--      script_path,
--      controller_id,
--      {
-- 	        {}, -- initial geometry anchor , triple of connector names
-- 	        {
--              sx_l =  0,  -- center position correction in meters (forward , backward)
-- 	            sy_l =  0,  -- center position correction in meters (up , down)
-- 	            sz_l =  0.3,  -- center position correction in meters (left , right)
-- 	            sh   =  0,  -- half height correction
-- 	            sw   =  0,  -- half width correction
-- 	            rz_l =  0,  -- rotation corrections
-- 	            rx_l =  0,
-- 	            ry_l =  0
--          },
--          render_target,
--      },
--      {{"linkname", device_id}} -- device links
-- } 

---------------------------------------------
local before_kneeboard = #indicators
dofile(LockOn_Options.common_script_path.."KNEEBOARD/declare_kneeboard_device.lua")
-- DCS gives the kneeboard picture 4 (render_target_4), already used by the rear right CMFD: its FLIR page showed the kneeboard map.
-- The kneeboard pages read their picture number from here, so it moves to number 5, which nothing else uses.
if REAR_DISPLAYS_INSTALLED then
    for i = before_kneeboard + 1, #indicators do
        local geometry = indicators[i][4]
        if geometry and geometry[3] == 4 then
            geometry[3] = 5
        end
    end
end
---------------------------------------------
