-- A-29B Super Tucano - DCSBrasil: export module for DCS-ExportScript
-- Copy to Saved Games\DCS\Scripts\DCS-ExportScript\ExportsModules\A-29B.lua
-- Generated from the cockpit scripts of the module. Do not edit by hand.

ExportScript.FoundDCSModule = true
ExportScript.Version.A29B = "0.4.1"

ExportScript.ConfigEveryFrameArguments = {
    [205] = "%.2f", -- WARNING light
    [206] = "%.2f", -- CAUTION light
    [207] = "%.2f", -- FIRE light
    [208] = "%.2f", -- parking brake light
    [209] = "%.2f", -- nose gear light
    [210] = "%.2f", -- left gear light
    [211] = "%.2f", -- right gear light
    [212] = "%.2f", -- gear handle light
    [213] = "%.2f", -- AP lights, green: R/P
    [214] = "%.2f", -- HDG
    [215] = "%.2f", -- ALT
    [219] = "%.2f", -- NAV
    [221] = "%.2f", -- APR
    [223] = "%.2f", -- GS
    [225] = "%.2f", -- AP
    [80]  = "%.2f", -- throttle lever: -1 cutoff, -0.5 start, 0..1 idle to max
}

ExportScript.ConfigArguments = {
    [431] = "%.2f", -- AP Roll/Pitch
    [432] = "%.2f", -- AP Heading
    [433] = "%.2f", -- AP Altitude
    [435] = "%.2f", -- AP Nav
    [436] = "%.2f", -- AP Approach
    [437] = "%.2f", -- AP GS
    [438] = "%.2f", -- AP
    [441] = "%.2f", -- Warning
    [442] = "%.2f", -- Caution
    [451] = "%.2f", -- COM 1
    [452] = "%.2f", -- COM 2
    [453] = "%.2f", -- NAV AIDS
    [454] = "%.2f", -- A/G
    [455] = "%.2f", -- NAV
    [456] = "%.2f", -- A/A
    [457] = "%.2f", -- BARO/RALT
    [458] = "%.2f", -- IDNT
    [459] = "%.2f", -- 1
    [460] = "%.2f", -- 2
    [461] = "%.2f", -- 3
    [462] = "%.2f", -- 4
    [463] = "%.2f", -- 5
    [464] = "%.2f", -- 6
    [465] = "%.2f", -- 7
    [466] = "%.2f", -- 8
    [467] = "%.2f", -- 9
    [468] = "%.2f", -- 0
    [469] = "%.2f", -- Clear
    [470] = "%.2f", -- Enter
    [471] = "%.2f", -- CZ
    [472] = "%.2f", -- Airspeed
    [473] = "%.2f", -- Warning Reset
    [474] = "%.2f", -- Up
    [475] = "%.2f", -- Down
    [476] = "%.2f", -- Day/Night/Auto
    [477] = "%.2f", -- Radar Altimeter Transmit / Off
    [478] = "%.2f", -- DVR Rec/Standby/Off
    [479] = "%.2f", -- EGI Nav/Align/Storage Heading/Off/Test
    [480] = "%.2f", -- UFC BRT/OFF
    [481] = "%.2f", -- HUD Test
    [482] = "%.2f", -- SBS On
    [483] = "%.2f", -- HUD Britghness
    [484] = "%.2f", -- SBS Adjust
    [485] = "%.2f", -- Right
    [486] = "%.2f", -- Left
    [487] = "%.2f", -- Up
    [488] = "%.2f", -- Down
    [491] = "%.2f", -- Clock SEL - C/ET (hold 3 s: display test)
    [492] = "%.2f", -- Clock CTRL - ET start/stop/reset (hold 2 s in C: set time)
    [501] = "%.2f", -- CMFD #1 OSS 1
    [502] = "%.2f", -- CMFD #1 OSS 2
    [503] = "%.2f", -- CMFD #1 OSS 3
    [504] = "%.2f", -- CMFD #1 OSS 4
    [505] = "%.2f", -- CMFD #1 OSS 5
    [506] = "%.2f", -- CMFD #1 OSS 6
    [507] = "%.2f", -- CMFD #1 OSS 7
    [508] = "%.2f", -- CMFD #1 OSS 8
    [509] = "%.2f", -- CMFD #1 OSS 9
    [510] = "%.2f", -- CMFD #1 OSS 10
    [511] = "%.2f", -- CMFD #1 OSS 11
    [512] = "%.2f", -- CMFD #1 OSS 12
    [513] = "%.2f", -- CMFD #1 OSS 13
    [514] = "%.2f", -- CMFD #1 OSS 14
    [515] = "%.2f", -- CMFD #1 OSS 15
    [516] = "%.2f", -- CMFD #1 OSS 16
    [517] = "%.2f", -- CMFD #1 OSS 17
    [518] = "%.2f", -- CMFD #1 OSS 18
    [519] = "%.2f", -- CMFD #1 OSS 19
    [520] = "%.2f", -- CMFD #1 OSS 20
    [521] = "%.2f", -- CMFD #1 OSS 21
    [522] = "%.2f", -- CMFD #1 OSS 22
    [523] = "%.2f", -- CMFD #1 OSS 23
    [524] = "%.2f", -- CMFD #1 OSS 24
    [525] = "%.2f", -- CMFD #1 OSS 25
    [526] = "%.2f", -- CMFD #1 OSS 26
    [527] = "%.2f", -- CMFD #1 OSS 27
    [528] = "%.2f", -- CMFD #1 OSS 28
    [529] = "%.2f", -- CMFD #1 Power (On/Off)
    [530] = "%.2f", -- CMFD #1 Gain
    [531] = "%.2f", -- CMFD #1 Symbology
    [532] = "%.2f", -- CMFD #1 Bright
    [551] = "%.2f", -- CMFD #2 OSS 1
    [552] = "%.2f", -- CMFD #2 OSS 2
    [553] = "%.2f", -- CMFD #2 OSS 3
    [554] = "%.2f", -- CMFD #2 OSS 4
    [555] = "%.2f", -- CMFD #2 OSS 5
    [556] = "%.2f", -- CMFD #2 OSS 6
    [557] = "%.2f", -- CMFD #2 OSS 7
    [558] = "%.2f", -- CMFD #2 OSS 8
    [559] = "%.2f", -- CMFD #2 OSS 9
    [560] = "%.2f", -- CMFD #2 OSS 10
    [561] = "%.2f", -- CMFD #2 OSS 11
    [562] = "%.2f", -- CMFD #2 OSS 12
    [563] = "%.2f", -- CMFD #2 OSS 13
    [564] = "%.2f", -- CMFD #2 OSS 14
    [565] = "%.2f", -- CMFD #2 OSS 15
    [566] = "%.2f", -- CMFD #2 OSS 16
    [567] = "%.2f", -- CMFD #2 OSS 17
    [568] = "%.2f", -- CMFD #2 OSS 18
    [569] = "%.2f", -- CMFD #2 OSS 19
    [570] = "%.2f", -- CMFD #2 OSS 20
    [571] = "%.2f", -- CMFD #2 OSS 21
    [572] = "%.2f", -- CMFD #2 OSS 22
    [573] = "%.2f", -- CMFD #2 OSS 23
    [574] = "%.2f", -- CMFD #2 OSS 24
    [575] = "%.2f", -- CMFD #2 OSS 25
    [576] = "%.2f", -- CMFD #2 OSS 26
    [577] = "%.2f", -- CMFD #2 OSS 27
    [578] = "%.2f", -- CMFD #2 OSS 28
    [579] = "%.2f", -- CMFD #2 Power (On/Off)
    [580] = "%.2f", -- CMFD #2 Gain
    [581] = "%.2f", -- CMFD #2 Symbology
    [582] = "%.2f", -- CMFD #2 Bright
    [741] = "%.2f", -- ELT (On/Arm-Reset)
    [742] = "%.2f", -- Manual Sync (CW/CCW)
    [743] = "%.2f", -- Slave (Free/Slave/Fast Slave)
    [761] = "%.2f", -- Audio Selector (Normal/Backup)
    [762] = "%.2f", -- COM 1 Audio
    [763] = "%.2f", -- COM 2 Audio
    [764] = "%.2f", -- COM 3 Audio
    [765] = "%.2f", -- COM 4 Audio
    [766] = "%.2f", -- ADF
    [767] = "%.2f", -- NAV
    [768] = "%.2f", -- Missile
    [769] = "%.2f", -- MKR
    [770] = "%.2f", -- Volume
    [771] = "%.2f", -- VOX
    [781] = "%.2f", -- Mass (Sim/Save/Live)
    [782] = "%.2f", -- Late Arm (On/Safe)
    [791] = "%.2f", -- Emergency/Parking Brakes
    [801] = "%.2f", -- Fuel Main Pump (Auto/Off)
    [802] = "%.2f", -- Fuel Aux Pump (LH/Auto/RH/Both)
    [803] = "%.2f", -- Fuel Transfer (U-Wing/Ventral-Auto/Off)
    [811] = "%.2f", -- Salvo
    [821] = "%.2f", -- Landing Gear (Up/Down)
    [822] = "%.2f", -- Beep Supress
    [823] = "%.2f", -- Down Lock Override
    [831] = "%.2f", -- Temperature (Cold/Hot)
    [832] = "%.2f", -- Air Conditioner (On/Off)
    [833] = "%.2f", -- ECS (Auto/Manual)
    [834] = "%.2f", -- Recirculating Fan (On/Off)
    [841] = "%.2f", -- MDP 1 (On/Off)
    [842] = "%.2f", -- MDP 2 (On/Off)
    [843] = "%.2f", -- Avionics Master (On/Off)
    [844] = "%.2f", -- SMS (On/Off)
    [845] = "%.2f", -- V/UHF (Guard/Normal)
    [871] = "%.2f", -- Fuel/Hydraulic/Bleed Shutoff (Open/Close/Close)
    [881] = "%.2f", -- Emergency Spead Break (Close/Off/Normal)
    [891] = "%.2f", -- Seat (Up/Stop/Down)
    [901] = "%.2f", -- Aileron Emergency (Left/Stop/Right)
    [902] = "%.2f", -- Elevator Emergency (Down/Stop/Up)
    [903] = "%.2f", -- Auto Rudder (Engage/Power/Off)
    [911] = "%.2f", -- Throttle
    [912] = "%.2f", -- Flaps (Up/Down)
    [921] = "%.2f", -- PMU (Auto/Manual)
    [922] = "%.2f", -- Ignition (On/Auto/Off)
    [923] = "%.2f", -- Start (Start/No Function/Interrupt
    [924] = "%.2f", -- Innertial Separation (Open/Close)
    [931] = "%.2f", -- Search (On/Off)
    [932] = "%.2f", -- Beacon (On/Off)
    [933] = "%.2f", -- Strobe (On/Off)
    [934] = "%.2f", -- Formation Infrared (On/Off)
    [935] = "%.2f", -- Formation Normal (Brt/Dim/Off)
    [936] = "%.2f", -- Navigation (On/Off)
    [937] = "%.2f", -- Taxi (On/Auto/Off)
    [938] = "%.2f", -- Landing (On/Off)
    [941] = "%.2f", -- Panel (Off/Brightness)
    [942] = "%.2f", -- Storm (On/Off)
    [943] = "%.2f", -- Console (Off/Brightness)
    [944] = "%.2f", -- Alarm Test (Panel/Fire)
    [945] = "%.2f", -- Chart (Off/Brightness)
    [946] = "%.2f", -- Nightvision (NVG/Norm)
    [951] = "%.2f", -- Bright
    [952] = "%.2f", -- STD
    [953] = "%.2f", -- BARO
    [961] = "%.2f", -- Battery (Reset/On/Off)
    [962] = "%.2f", -- Generator (On/Off-Reset)
    [963] = "%.2f", -- External Power (ON/Off)
    [964] = "%.2f", -- Backup (Auto/Off)
    [965] = "%.2f", -- Emergency Override (Emergency/Auto/Auto)
    [966] = "%.2f", -- Aircraft Interconnect (On/Off/Off)
    [991] = "%.2f", -- Propeller (On/Off)
    [992] = "%.2f", -- Windshield (Start/Set/Off)
    [993] = "%.2f", -- Pitot / Stat - Pri/Tat (On/Off)
    [994] = "%.2f", -- Pitot / Stat - Sec (On/Off)
}

-- Position of each knob as text, sent as 6000 + argument
local percent = function(value) return string.format("%.0f%%", value * 100) end
local inverted = function(value) return string.format("%.0f%%", (1 - value) * 100) end   -- 1 is the dark end
local steps = function(names)       -- 0.25 per step
    return function(value) return names[math.floor(value * 4 + 0.5) + 1] or "?" end
end
local KNOBS = {
    [479] = steps{"TEST", "OFF", "STHD", "ALIGN", "NAV"},
    [480] = percent,
    [483] = inverted,
    [762] = percent,
    [763] = percent,
    [768] = percent,
    [801] = function(value) return value > 0.5 and "AUTO" or "OFF" end,
    [802] = steps{"LH", "AUTO", "RH", "BOTH"},
    [941] = percent,
    [943] = percent,
    [945] = percent,
}

function ExportScript.ProcessIkarusDCSConfigHighImportance(mainPanelDevice) end

-- Selected heading. The aircraft has no knob for it: only the HDG buttons of the ADHSI page (OSS 12 and 13).
-- The Stream Deck sends "device 1000", which DCS-ExportScript hands to genericRadio, and the buttons
-- of the CMFD that shows that page are pressed here. Other aircraft keep the original genericRadio.
local HDG_BUTTONS = {["1"] = {["3001"] = 3241, ["3002"] = 3242}, ["2"] = {["3001"] = 3273, ["3002"] = 3274}}
local hdg_pressed = nil     -- button being held
local fast_reads = 0        -- reads of the parameters left at the fast rate, after a press

local function adhsi_display(params)
    for display = 1, 2 do
        if tonumber(params:match("CMFD" .. display .. "Format:([%-%d%.]+)")) == 14 then return tostring(display) end
    end
end

ExportScript.originalGenericRadio = ExportScript.originalGenericRadio or ExportScript.genericRadio
function ExportScript.genericRadio(key, value)
    if ExportScript.ModuleName ~= "A-29B" then return ExportScript.originalGenericRadio(key, value) end
    local cmfd = GetDevice(10)
    if type(cmfd) ~= "table" then return end
    if hdg_pressed then     -- also when the page was changed with the key held
        cmfd:performClickableAction(hdg_pressed, 0)
        hdg_pressed = nil
    end
    if tonumber(value) == 1 then
        local ok, params = pcall(list_cockpit_params)
        local display = ok and type(params) == "string" and adhsi_display(params)
        hdg_pressed = display and HDG_BUTTONS[display][tostring(key)]
        if hdg_pressed then cmfd:performClickableAction(hdg_pressed, 1) end
    end
    fast_reads = 10
end

-- Legends of the 28 buttons around each CMFD: {button, text, parameter, format, conditions to show, conditions of the highlighted state}
-- 7101..7128 and 7201..7228 = text (left and right CMFD), 7301..7328 and 7401..7428 = 1 when highlighted
local LEGENDS = {
    {15,"DCLT",false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1DCLT",1}}},
    {15,false,false,false,{{"on","CMFD1_BRIGHT"},{"in","CMFD1DCLT",0.95,1.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {19,false,false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1Primary",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {19,"","CMFD1SelLeftName","%s",{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Primary",0}}},
    {16,false,false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1Primary",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {16,"","CMFD1SelRightName","%s",{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Primary",1}}},
    {18,"SWAP",false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {20,"IND",false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"MENU\n1",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MSMD\nRST",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"SG\nRST",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"DTE",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",3}}},
    {8,"FLIR",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",4}}},
    {9,"DVR",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",5}}},
    {10,"CHECK\nLIST",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",6}}},
    {11,"PFL",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",7}}},
    {12,"BIT",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",8}}},
    {13,"NAV",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",9}}},
    {22,"EICAS",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",16}}},
    {23,"UFCP",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",15}}},
    {24,"ADHSI",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",14}}},
    {25,"EW",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",13}}},
    {26,"SMS",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",12}}},
    {27,"HUD",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",21}}},
    {28,"HSD",false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"eq","CMFD1Sel",10}}},
    {7,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",2.95,3.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {8,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",3.95,4.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {9,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",4.95,5.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {10,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",5.95,6.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {11,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",6.95,7.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {12,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",7.95,8.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {13,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",8.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {22,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",15.95,16.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {23,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",14.95,15.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {24,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",13.95,14.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {25,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",12.95,13.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",11.95,12.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",20.95,21.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {28,false,false,false,{{"eq","CMFD1Format",1},{"on","CMFD1_BRIGHT"},{"in","CMFD1Sel",9.95,10.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {1,"MENU\n2",false,false,{{"eq","CMFD1Format",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MSMD\nRST",false,false,{{"eq","CMFD1Format",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"SG\nRST",false,false,{{"eq","CMFD1Format",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"","CMFD_DTE_DVR_STATE","%s",{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"CLR",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"QCHK",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {5,"ALL",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"SIM\nINV",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_SIM_INV_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_SIM_INV_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {11,"MSMD",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_MSMD_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_MSMD_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {24,"HSD",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_HSD_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_HSD_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {25,"INV",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_INV_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_INV_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,"PROG",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_PROG_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_PROG_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"DB",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_DB_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_DB_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {28,"MPD",false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD_DTE_MPD_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,false,false,false,{{"eq","CMFD1Format",3},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DTE_MPD_STATE",3},{"eq","CMFD_DTE_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {21,"COMP",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"BRT/C",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"WIDE",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"NRW",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"POL",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"TRK",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"in","FLIR_MODE",2.5,5.5},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {5,"CAGE",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_CAGED",1},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {6,"LASR",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {6,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LASER_ANY",1},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {11,"TYPE\nAREA","FLIR_TRK_NAME","TYPE\n%s",{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"WPT\n01","CMFD_NAV_FYT","WPT\n%02.0f",{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LOOK_ON",2},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {13,"CODE\n1688","FLIR_LASER_CODE","CODE\n%04.0f",{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"SLEW\nMED","FLIR_SLEW_NAME","SLEW\n%s",{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"gt","FLIR_STATUS",1},{"eq","FLIR_LCODE_EDIT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"FLIR",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"ENT",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {28,"1",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"2",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,"3",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {25,"4",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {24,"5",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {7,"6",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {8,"7",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {9,"8",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {10,"9",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,false,false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {11,"0",false,false,{{"eq","CMFD1Format",4},{"on","CMFD1_BRIGHT"},{"eq","FLIR_LCODE_EDIT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"DVR",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"","CMFD_DVR_STATE","%s",{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"MODE","CMFD_DVR_MODE","%s",{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"CYCLE\nREC",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_CYCLE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {6,"RESET\nDVR",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_RESET_BLINK",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"FLIR",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_FLIR_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {9,"AFT\nRCMFD",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_AFT_RCMFD_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {10,"AFT\nLCMFD",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_AFT_LCMFD_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {25,"FWD\nLCMFD",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_FWD_LCMFD_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,"FWD\nRCMFD",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_FWD_RCMFD_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"HUD",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,false,false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD_DVR_HUD_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {23,"PLBCK",false,false,{{"eq","CMFD1Format",5},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"CHECK\nLIST ",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"NORM\nPROC",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"FLT\nWARN",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"FLT\nCAUT",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"FLT\nGNRL",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"LAND\nWARN",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"LAND\nCAUT",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"LAND\nGNRL",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"TKOFF\nGNRL",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"TKOFF\nCAUT",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"TKOFF\nWARN",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"GND\nGNRL",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"GND\nCAUT",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"GND\nWARN",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"MAIN",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"in","CMFD_CHECKLIST_LEVEL",0.5,2.5},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {6,"MORE",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"in","CMFD_CHECKLIST_LEVEL",0.5,2.5},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"9",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"10",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"11",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"12",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"13",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"14",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"15",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"16",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {21,"8",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"7",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"6",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"5",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"4",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"3",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"2",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"1",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"25",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"26",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"27",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"28",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"29",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"30",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"31",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"32",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {21,"24",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"23",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"22",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"21",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"20",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"19",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"18",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"17",false,false,{{"eq","CMFD1Format",6},{"on","CMFD1_BRIGHT"},{"eq","CMFD_CHECKLIST_LEVEL",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR",false,false,{{"eq","CMFD1Format",7},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"BIT P",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"VER",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"CMFDS",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"FLIR",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"EICAS",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"HUD",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"UFCP",false,false,{{"eq","CMFD1Format",8},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"ROUT",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,false,false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {4,"FYT",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,false,false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {5,"MARK",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,false,false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {7,"A/C",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,false,false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {28,"AFLD",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,false,false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",4},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"▲",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"▼",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"▼",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_PG_NEXT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"▲",false,false,{{"eq","CMFD1Format",9},{"on","CMFD1_BRIGHT"},{"eq","CMFD_NAV_PG_PREV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"▲",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"▼",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"MAN",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"DL",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"","CMFD_HSD_ROUTE_LAST","ROUTE\n00-%02.0f",{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"DEP",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_DEP_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"CTR",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_DEP_CHECKED",0},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"SYM",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_SYM_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {10,"ANM",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_ANM_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {11,"ROUT",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_ROUT_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {12,"CLR\nSTRM",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"BFI",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_BFI_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {24,"ALL",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_ALL_CHECKED",1},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"OFF",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_ALL_CHECKED",0},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"DEL",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"ADHSI",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"DL",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,"SMTH",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD_HSD_SMTH_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"MODE","CMFD_HSD_DL_MODE","%s",{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"MSG",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",1},{"eq","CMFD_HSD_MSG_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {1,"HSD",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"ENT",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"6",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"7",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"8",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"9",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"0",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"5",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"4",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"3",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"2",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"1",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"DEL",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {7,"AREA",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD_HSD_AREA_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {8,"WP",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD_HSD_WP_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {9,"INT",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD_HSD_INT_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {10,"STRM\n120`",false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,false,false,false,{{"eq","CMFD1Format",10},{"on","CMFD1_BRIGHT"},{"eq","CMFD_HSD_FORMAT",2},{"eq","CMFD_HSD_STRM120_CHECKED",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {1,"SAFE",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"WPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_MODE",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"RACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_MODE",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"INV",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"SJ",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,false,false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {2,"CLR\nWPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR\nRACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {6,"SIML",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"LOAD",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"NO\nARMR",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"FLIR",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"ST4",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"ST5",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"ST1",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"ST2",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"ST3",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"GUN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"SJ",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"WPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"RACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"ST4",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"ST5",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"ST1",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"ST2",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"ST3",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",3},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"E-J",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",4},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"WPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_MODE",4},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"RACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_MODE",4},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"A/A",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"WPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"RACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"INV",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"SJ",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"SNAP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SIGHT",2},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"LCOS",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SIGHT",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"SSLC",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SIGHT",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"QTY TYPE","WPN_AA_NAME","%s",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","WPN_AA_QTY",-0.05,999},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"AMN\nQTY","WPN_AA_INTRG_QTY","INTRG\n%01.0f",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"RR\nRATE","WPN_AA_RR","RR\n%01.0f",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"DL",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_RR_SRC",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"MAN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_RR_SRC",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"DL",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SLV_SRC",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"BST",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SLV_SRC",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"COOL",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_COOL",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"WARM",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_COOL",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"SPOT",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SCAN",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"SCAN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_SCAN",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"TD",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_LIMIT",0},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"BP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_AA_LIMIT",1},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"STEP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"WPN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"RACK",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_CARGOTYPE",1},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"INV",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"SJ",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"A/G",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",9.95,15.05},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"GUN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",6.5,8.05},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"FREE",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",1},{"in","AVIONICS_MASTER_MODE",6.95,8.05},{"eq","SMS_INV",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"STRF",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",6.5,8.05},{"eq","SMS_MODE",1},{"in","AVIONICS_MASTER_MODE",6.95,8.05},{"eq","SMS_INV",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MAN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","AVIONICS_MASTER_MODE",9},{"eq","SMS_MODE",1},{"in","AVIONICS_MASTER_MODE",6.95,8.05},{"eq","SMS_INV",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"QTY TYPE","WPN_AG_NAME","%s",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","WPN_AG_QTY",-0.05,999},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"REL",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CCIP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",12.95,14.05},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MAN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","AVIONICS_MASTER_MODE",15},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CCRP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","AVIONICS_MASTER_MODE",12},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"DTOS",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",9.95,11.05},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"SD","WPN_SD","SD\n%03.0f",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"N+T",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_SEL",0},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"N",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_SEL",1},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"T",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_SEL",2},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"SAFE",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_SEL",3},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"IMPC",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_TYPE",0},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"PROX",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_TYPE",1},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"1TIME",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_FUSE_TYPE",2},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"IS","WPN_IS_M","%03.0fM",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.95,14.05},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"IS","WPN_IS_TIME","%04.0fMS",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",4},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"IS","WPN_IS_TIME","%04.0fMS",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"eq","AVIONICS_MASTER_MODE",15},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"RPBR","WPN_RP_TOTAL","(BR%02.0f)",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"RPBR","WPN_RP_TOTAL","(RR%02.0f)",{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",4},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"SGL",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_LAUNCH_OP",0},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"PAIR",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_LAUNCH_OP",1},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"SALVO",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_LAUNCH_OP",2},{"in","AVIONICS_MASTER_MODE",9.5,15.05},{"eq","SMS_INV",0},{"eq","SMS_MODE",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"A/G",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"CCIP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,false,false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",12.95,14.05},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {27,"MAN",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,false,false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","AVIONICS_MASTER_MODE",15},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {26,"CCRP",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,false,false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","AVIONICS_MASTER_MODE",12},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {25,"DTOS",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"eq","WPN_SELECTED_WEAPON_TYPE",3},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,false,false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","AVIONICS_MASTER_MODE",9.95,11.05},{"eq","SMS_MODE",6},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}}},
    {1,"A/G",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"CLR",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"ENT",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"1",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"2",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"3",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"4",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"5",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"6",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"7",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"8",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"9",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"0",false,false,{{"eq","CMFD1Format",12},{"on","CMFD1_BRIGHT"},{"in","SMS_MODE",6.95,9.05},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"","EW_RANGE","RNG\n%s",{{"eq","CMFD1Format",13},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"▲",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"▼",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"▲",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"▼",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"UFC1",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MAIN",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"MENU",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"UP",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"DOWN",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {6,"ENT",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"TIME\n6 E ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"MARK\n7   ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"FIX\n8 S",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"TIP\n9  ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"M SEL\n0-   ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"A/A",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"A/G",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"NAV",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {21,"CLR",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"XPDR\n5   ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"WPT\n4 W",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"FACK\n3   ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"DA/H\n2 N",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"VV\n1 ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"UFC2",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {2,"MAIN",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {3,"MENU",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {4,"UP",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {5,"DOWN",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {6,"ENT",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"COM 1",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"COM 2",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"NAV \nAIDS",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"IDNT",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"BARO\nRALT",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"A/A",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"A/G",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"NAV",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {21,"CLR",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"CFG \nCOM2",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"CFG \nCOM1",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"WARN\nRST ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"AIR\nSPD",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"CZ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {1,"UFC3",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {7,"INS\nOFF",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"INS\nSH ",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {9,"INS\nGC",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {10,"INS\nNAV",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"INS\nTST",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {27,"RAL\nXMT",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {28,"RAL\nOFF",false,false,{{"eq","CMFD1Format",15},{"on","CMFD1_BRIGHT"},{"eq","CMFD_UFCP_FORMAT",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"VIEW\nSPLIT",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1_ADHSI_VIEW",0},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"VIEW\nADI",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1_ADHSI_VIEW",1},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"VIEW\nHSI",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1_ADHSI_VIEW",2},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {8,"VV",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {12,"HDG\n▲",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {13,"HDG\n▼",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"DTK",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {21,"CDI",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {22,"RNG\n-",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {23,"RNG\n+",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {24,"NAV\nSRC",false,false,{{"eq","CMFD1Format",14},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {11,"INIT\n+",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1},{"eq","EICAS_INIT",1}},false},
    {12,"INIT\n-",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1},{"eq","EICAS_INIT",1}},false},
    {13,"JOKER\n+",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {14,"JOKER\n-",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {25,"OAT\n-",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {26,"OAT\n+",false,false,{{"eq","CMFD1Format",16},{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},false},
    {17,"DOI",false,false,{{"on","CMFD1_BRIGHT"},{"eq","CMFD1On",1},{"eq","CMFD1SwOn",1}},{{"side","CMFDDoi"}}},
}

-- Every parameter used by the legends, with its name on each CMFD and where it was found last time
local WANTED, SIDE = {{}, {}}, {{}, {}}
for _, row in ipairs(LEGENDS) do
    local names = {row[3] or nil}
    for _, list in ipairs{row[5], row[6] or {}} do for _, c in ipairs(list) do names[#names + 1] = c[2] end end
    for _, name in ipairs(names) do
        for display = 1, 2 do
            SIDE[display][name] = name:gsub("^CMFD1", "CMFD" .. display)
            WANTED[SIDE[display][name]] = 1
        end
    end
end
WANTED[1], WANTED[2] = nil, nil
for _, name in ipairs{"EFM_NG_VALID", "EFM_NG", "BFI_BARO", "ADHSI_HDG_SEL"} do WANTED[name] = 1 end

-- The list has thousands of lines: look for each parameter near its last position instead of reading all of it
local reading, missing = 0, {}
local function read_params(raw)
    local params = {}
    raw = "\n" .. raw
    reading = reading + 1
    for name, hint in pairs(WANTED) do
        if not missing[name] or reading >= missing[name] then
            local key = "\n" .. name .. ":"
            local first, last = raw:find(key, math.max(1, hint - 300), true)
            if not first and hint > 1 then first, last = raw:find(key, 1, true) end
            if first then
                WANTED[name], missing[name] = first, nil
                local text = raw:byte(last + 1) == 34 and raw:match('^"([^"]*)"', last + 1)
                params[name] = text or raw:match("^[^\r\n]*", last + 1)
            else missing[name] = reading + 6 end
        end
    end
    return params
end

local function legend_condition(c, params, display)
    local kind = c[1]
    local value = tonumber(params[SIDE[display][c[2]]]) or 0
    if kind == "on" then return value > 0.01 end
    if kind == "eq" then return math.abs(value - c[3]) < 0.05 end
    if kind == "gt" then return value > c[3] + 0.05 end
    if kind == "lt" then return value < c[3] - 0.05 end
    if kind == "side" then return math.abs(value - display) < 0.05 end
    return value > c[3] and value < c[4]    -- "in"
end

local function legend_visible(list, params, display)
    for _, c in ipairs(list) do if not legend_condition(c, params, display) then return false end end
    return true
end

local function legend_text(row, params, display)
    local value = row[3] and params[SIDE[display][row[3]]]
    if not value then return row[2] end
    if row[4]:find("%%[%d%.]*f") then value = tonumber(value) end
    local ok, text = pcall(string.format, row[4], value)
    return ok and text or row[2]
end

local function send_legends(params)
    for display = 1, 2 do
        local text, lit = {}, {}
        for _, row in ipairs(LEGENDS) do
            local oss = row[1]
            if legend_visible(row[5], params, display) then
                if not row[2] then lit[oss] = true
                else
                    local line = legend_text(row, params, display)
                    if line:find("%S") and not (text[oss] or ""):find(line, 1, true) then text[oss] = text[oss] and text[oss] .. "\n" .. line or line end
                    if row[6] and legend_visible(row[6], params, display) then lit[oss] = true end
                end
            end
        end
        for oss = 1, 28 do      -- ":" separates the values in the packet
            ExportScript.Tools.SendData(7000 + 100 * display + oss, ((text[oss] or " "):gsub(":", ".")))
            ExportScript.Tools.SendData(7200 + 100 * display + oss, lit[oss] and "1" or "0")
        end
    end
end

-- 5001 = Ng in percent, 5002 = canopy (0 closed, 1 open), 5003 = altimeter setting,
-- 5004 = selected heading, or "ADHSI" when no CMFD shows that page and the keys cannot turn it
-- 5479 = EGI knob on its nearest stop: a cold start leaves it at 0.15, between two of them
local tick = 0
local read_every = math.max(1, math.floor(0.4 / (tonumber(ExportScript.Config and ExportScript.Config.ExportLowTickInterval) or 0.1) + 0.5))
function ExportScript.ProcessIkarusDCSConfigLowImportance(mainPanelDevice)
    local send = ExportScript.Tools.SendData
    for arg, text in pairs(KNOBS) do send(6000 + arg, text(mainPanelDevice:get_argument_value(arg))) end
    send(5479, string.format("%.2f", math.max(1, math.floor(mainPanelDevice:get_argument_value(479) * 4 + 0.5)) / 4))

    tick = tick + 1
    if hdg_pressed then fast_reads = 10 end
    fast_reads = math.max(0, fast_reads - 1)
    if tick % read_every ~= 0 and fast_reads == 0 then return end    -- the parameter list is long: read it about twice a second

    local ng
    local ok, params = pcall(list_cockpit_params)
    if ok and type(params) == "string" then
        local values = read_params(params)
        send_legends(values)
        if tonumber(values["EFM_NG_VALID"]) == 1 then
            ng = tonumber(values["EFM_NG"])
            ng = ng and ng * 100
        end
        local baro = tonumber(values.BFI_BARO)
        if baro then send(5003, string.format("%.2f", baro)) end
        local hdg = tonumber(values.ADHSI_HDG_SEL)
        local shown = tonumber(values.CMFD1Format) == 14 or tonumber(values.CMFD2Format) == 14
        if hdg then send(5004, shown and string.format("%03d", math.floor(hdg + 0.5) % 360) or "ADHSI") end
    end
    if not ng then
        local ok_engine, engine = pcall(LoGetEngineInfo)
        ng = ok_engine and engine and engine.RPM and engine.RPM.left
    end
    if ng then send(5001, string.format("%.0f", ng)) end

    local ok_mech, mech = pcall(LoGetMechInfo)
    if ok_mech and mech and mech.canopy and mech.canopy.value then
        send(5002, string.format("%.2f", mech.canopy.value))
    end
end

function ExportScript.ProcessDACConfigHighImportance(mainPanelDevice) end
function ExportScript.ProcessDACConfigLowImportance(mainPanelDevice) end
