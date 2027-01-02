dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_pageID_defs.lua")
dofile(LockOn_Options.script_path.."CMFD/CMFD_BRT_defs.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")
dofile(LockOn_Options.script_path.."Systems/alarm_api.lua")
dofile(LockOn_Options.script_path.."Systems/avionics_api.lua")
dofile(LockOn_Options.script_path.."Systems/weapon_system_api.lua")
dofile(LockOn_Options.script_path.."utils.lua")



startup_print("cmfd_right: load")

dev = GetSelf()

update_time_step = 0.02 --update will be called 50 times per second
make_default_activity(update_time_step)

sensor_data = get_base_data()

dofile(LockOn_Options.script_path.."Systems/CMFD/menu1.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/menu2.lua")

dofile(LockOn_Options.script_path.."Systems/CMFD/dte.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/flir.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/dvr.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/checklist.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/pfl.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/bit.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/nav.lua")

dofile(LockOn_Options.script_path.."Systems/CMFD/hsd.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/hud.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/sms.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/ew.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/adhsi.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/ufcp.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/eicas.lua")
dofile(LockOn_Options.script_path.."Systems/CMFD/map.lua")

dev:listen_command(device_commands.CMFD2OSS1)
dev:listen_command(device_commands.CMFD2OSS2)
dev:listen_command(device_commands.CMFD2OSS3)
dev:listen_command(device_commands.CMFD2OSS4)
dev:listen_command(device_commands.CMFD2OSS5)
dev:listen_command(device_commands.CMFD2OSS6)
dev:listen_command(device_commands.CMFD2OSS7)
dev:listen_command(device_commands.CMFD2OSS8)
dev:listen_command(device_commands.CMFD2OSS9)
dev:listen_command(device_commands.CMFD2OSS10)
dev:listen_command(device_commands.CMFD2OSS11)
dev:listen_command(device_commands.CMFD2OSS12)
dev:listen_command(device_commands.CMFD2OSS13)
dev:listen_command(device_commands.CMFD2OSS14)
dev:listen_command(device_commands.CMFD2OSS15)
dev:listen_command(device_commands.CMFD2OSS16)
dev:listen_command(device_commands.CMFD2OSS17)
dev:listen_command(device_commands.CMFD2OSS18)
dev:listen_command(device_commands.CMFD2OSS19)
dev:listen_command(device_commands.CMFD2OSS20)
dev:listen_command(device_commands.CMFD2OSS21)
dev:listen_command(device_commands.CMFD2OSS22)
dev:listen_command(device_commands.CMFD2OSS23)
dev:listen_command(device_commands.CMFD2OSS24)
dev:listen_command(device_commands.CMFD2OSS25)
dev:listen_command(device_commands.CMFD2OSS26)
dev:listen_command(device_commands.CMFD2OSS27)
dev:listen_command(device_commands.CMFD2OSS28)
dev:listen_command(device_commands.CMFD2ButtonOn)
dev:listen_command(device_commands.CMFD2ButtonGain)
dev:listen_command(device_commands.CMFD2ButtonSymb)
dev:listen_command(device_commands.CMFD2ButtonBright)

dev:listen_command(device_commands.CMFD1OSS1)
dev:listen_command(device_commands.CMFD1OSS2)
dev:listen_command(device_commands.CMFD1OSS3)
dev:listen_command(device_commands.CMFD1OSS4)
dev:listen_command(device_commands.CMFD1OSS5)
dev:listen_command(device_commands.CMFD1OSS6)
dev:listen_command(device_commands.CMFD1OSS7)
dev:listen_command(device_commands.CMFD1OSS8)
dev:listen_command(device_commands.CMFD1OSS9)
dev:listen_command(device_commands.CMFD1OSS10)
dev:listen_command(device_commands.CMFD1OSS11)
dev:listen_command(device_commands.CMFD1OSS12)
dev:listen_command(device_commands.CMFD1OSS13)
dev:listen_command(device_commands.CMFD1OSS14)
dev:listen_command(device_commands.CMFD1OSS15)
dev:listen_command(device_commands.CMFD1OSS16)
dev:listen_command(device_commands.CMFD1OSS17)
dev:listen_command(device_commands.CMFD1OSS18)
dev:listen_command(device_commands.CMFD1OSS19)
dev:listen_command(device_commands.CMFD1OSS20)
dev:listen_command(device_commands.CMFD1OSS21)
dev:listen_command(device_commands.CMFD1OSS22)
dev:listen_command(device_commands.CMFD1OSS23)
dev:listen_command(device_commands.CMFD1OSS24)
dev:listen_command(device_commands.CMFD1OSS25)
dev:listen_command(device_commands.CMFD1OSS26)
dev:listen_command(device_commands.CMFD1OSS27)
dev:listen_command(device_commands.CMFD1OSS28)
dev:listen_command(device_commands.CMFD1ButtonOn)
dev:listen_command(device_commands.CMFD1ButtonGain)
dev:listen_command(device_commands.CMFD1ButtonSymb)
dev:listen_command(device_commands.CMFD1ButtonBright)

for command = device_commands.CMFD3OSS1, device_commands.CMFD4ButtonBright do dev:listen_command(command) end

dev:listen_command(Keys.DisplayMngt)
dev:listen_command(Keys.FlirWaypoint)       -- works with any page on the displays


local CMFDNumber=get_param_handle("CMFDNumber")
CMFDNumber:set(0)

-- Page of each front display. What the display draws goes to CMFDnFormat: publish_formats()
local CMFD1Page=get_param_handle("CMFD1Page")
CMFD1Page:set(SUB_PAGE_ID.ADHSI)
get_param_handle("CMFD1Format"):set(SUB_PAGE_ID.ADHSI)

local CMFD2Page=get_param_handle("CMFD2Page")
CMFD2Page:set(SUB_PAGE_ID.EICAS)
get_param_handle("CMFD2Format"):set(SUB_PAGE_ID.EICAS)

local CMFDDoi=get_param_handle("CMFDDoi")
CMFDDoi:set(1)  -- Set FWD LCMFD as default DOI. This is set by DTE, but usually the aircraft has this as set.

local CMFD1DCLT=get_param_handle("CMFD1DCLT")
CMFD1DCLT:set(0)

local CMFD2DCLT=get_param_handle("CMFD2DCLT")
CMFD2DCLT:set(0)

local CMFD1Primary=get_param_handle("CMFD1Primary")
CMFD1Primary:set(0) -- 0=Left or OSS 19     1=Right or PSS 16

local CMFD2Primary=get_param_handle("CMFD2Primary")
CMFD2Primary:set(0) -- 0=Left or OSS 19     1=Right or PSS 16

local CMFD1Sel=get_param_handle("CMFD1Sel")
CMFD1Sel:set(SUB_PAGE_ID.ADHSI)

local CMFD2Sel=get_param_handle("CMFD2Sel")
CMFD2Sel:set(SUB_PAGE_ID.EICAS)

local CMFD1SelLeft=get_param_handle("CMFD1SelLeft")
CMFD1SelLeft:set(SUB_PAGE_ID.ADHSI)

local CMFD2SelLeft=get_param_handle("CMFD2SelLeft")
CMFD2SelLeft:set(SUB_PAGE_ID.EICAS)

local CMFD1SelLeftName=get_param_handle("CMFD1SelLeftName")
CMFD1SelLeftName:set(SUB_PAGE_NAME[CMFD1SelLeft:get()])

local CMFD2SelLeftName=get_param_handle("CMFD2SelLeftName")
CMFD2SelLeftName:set(SUB_PAGE_NAME[CMFD2SelLeft:get()])

local CMFD1SelRight=get_param_handle("CMFD1SelRight")
CMFD1SelRight:set(SUB_PAGE_ID.SMS)

local CMFD2SelRight=get_param_handle("CMFD2SelRight")
CMFD2SelRight:set(SUB_PAGE_ID.NAV)

local CMFD1SelRightName=get_param_handle("CMFD1SelRightName")
CMFD1SelRightName:set(SUB_PAGE_NAME[CMFD1SelRight:get()])

local CMFD2SelRightName=get_param_handle("CMFD2SelRightName")
CMFD2SelRightName:set(SUB_PAGE_NAME[CMFD2SelRight:get()])

local CMFD1On=get_param_handle("CMFD1On")
local CMFD2On=get_param_handle("CMFD2On")

local CMFD1SwOn=get_param_handle("CMFD1SwOn")
local CMFD2SwOn=get_param_handle("CMFD2SwOn")

-- BRT and SYM rockers of each display (3 and 4: rear cockpit). Both start at maximum; each press is one step.
--   CMFDn_BRT_STEP  steps of BRT below maximum: picks the colour of the background, the sky and the ground
--   CMFDn_SHADE     opacity of the shade over the FLIR video, from BRT only
--   CMFDn_BRIGHT    opacity of the symbols, lines and texts, from BRT and SYM
--   CMFDn_SYM       opacity of the black marks over the sky and the ground, from SYM only
local brt_down, sym_down = {0, 0, 0, 0}, {0, 0, 0, 0}      -- steps below maximum
local brightness_params = {}
for i = 1, 4 do
    brightness_params[i] = {BRT_STEP = get_param_handle("CMFD" .. i .. "_BRT_STEP"), SHADE = get_param_handle("CMFD" .. i .. "_SHADE"),
        BRIGHT = get_param_handle("CMFD" .. i .. "_BRIGHT"), SYM = get_param_handle("CMFD" .. i .. "_SYM")}
end

local function publish_brightness()
    for i, params in ipairs(brightness_params) do
        params.BRT_STEP:set(brt_down[i])
        params.SHADE:set(1 - CMFD_DIM_STEP ^ brt_down[i])
        params.BRIGHT:set(CMFD_SYMBOLS_AT_MIN_BRT ^ (brt_down[i] / CMFD_BRT_STEPS) * CMFD_DIM_STEP ^ sym_down[i])
        params.SYM:set(CMFD_DIM_STEP ^ sym_down[i])
    end
end
publish_brightness()


local DMSLeftElapsed = -1
local DMSRightElapsed = -1
local CREW_SEAT = get_param_handle("CREW_SEAT")       -- crew.lua
local publish_rear, publish_formats, restore_front_levers, update_crew_pages
local starting = 1                                      -- s, post_initialize() sets the front power switches from any seat

-- The display management switch moves the DOI between the displays of the cockpit where the player sits
local function seat_display(side)
    return CREW_SEAT:get() == 1 and side + 2 or side
end

-- The player who changes seat finds the DOI on the same side of his cockpit: a display of the other one takes no HOTAS commands
-- from here, although its arrow looks almost the same. There is no HUD in the rear cockpit.
local doi_seat = 0
local function update_doi_seat()
    local seat = CREW_SEAT:get() == 1 and 1 or 0
    if seat == doi_seat then return end
    doi_seat = seat
    local doi = CMFDDoi:get()
    if seat == 1 and doi < 3 then CMFDDoi:set(math.max(1, doi) + 2)
    elseif seat == 0 and doi > 2 then CMFDDoi:set(doi - 2) end
end

local function load_dtc()
    pcall(cmfd_nav_load_dtc)
end

function update()
    CMFD1On:set((get_elec_avionics_ok() or (CMFD2SwOn:get() == 0 and get_elec_avionics_emergency_ok())) and 1 or 0)
    CMFD2On:set(get_elec_avionics_emergency_ok() and 1 or 0)

    load_dtc()
    update_doi_seat()

    update_menu1()
    update_menu2()

    update_dte()
    update_flir_page()   -- not update_flir(): nav.lua defines a global with that name
    update_dvr()
    update_checklist()
    update_pfl()
    update_bit()
    update_nav()

    update_hsd()
    update_hud()
    update_sms()
    update_ew()
    update_adhsi()
    update_ufcp()
    update_eicas()
    update_map()
   

    update_crew_pages()
    restore_front_levers()
    publish_brightness()
    publish_rear()
    publish_formats()
    
    if DMSLeftElapsed > 0 then
        DMSLeftElapsed = DMSLeftElapsed - update_time_step
    elseif DMSLeftElapsed > -1 then
        CMFDDoi:set(seat_display(1))
        DMSLeftElapsed = -1
    end
    if DMSRightElapsed > 0 then
        DMSRightElapsed = DMSRightElapsed - update_time_step
    elseif DMSRightElapsed > -1 then
        CMFDDoi:set(seat_display(2))
        DMSRightElapsed = -1
    end
end


function post_initialize()
    startup_print("cmfd_right: postinit start")
    
    local birth = LockOn_Options.init_conditions.birth_place
    if birth=="GROUND_HOT" then
    elseif birth=="AIR_HOT" then
    elseif birth=="GROUND_COLD" then
    end
    dev:performClickableAction(device_commands.CMFD1ButtonOn,1)
    dev:performClickableAction(device_commands.CMFD2ButtonOn,1)
    dev:performClickableAction(device_commands.CMFD3ButtonOn,1)
    dev:performClickableAction(device_commands.CMFD4ButtonOn,1)

    post_initialize_menu1()
    post_initialize_menu2()

    post_initialize_dte()
    post_initialize_flir()
    post_initialize_dvr()
    post_initialize_checklist()
    post_initialize_pfl()
    post_initialize_bit()
    post_initialize_nav()

    post_initialize_hsd()
    post_initialize_hud()
    post_initialize_sms()
    post_initialize_ew()
    post_initialize_map()
    post_initialize_adhsi()
    post_initialize_ufcp()
    post_initialize_eicas()
    
    startup_print("environ: postinit end")
end

local CMFD = {{},{}}
CMFD[1]["Number"]          = 1
CMFD[1]["DCLT"]            = CMFD1DCLT
CMFD[1]["Primary"]         = CMFD1Primary
CMFD[1]["Format"]          = CMFD1Page
CMFD[1]["SelLeft"]         = CMFD1SelLeft
CMFD[1]["SelRight"]        = CMFD1SelRight
CMFD[1]["SelLeftName"]     = CMFD1SelLeftName
CMFD[1]["SelRightName"]    = CMFD1SelRightName
CMFD[1]["Sel"]             = CMFD1Sel
CMFD[1]["On"]              = CMFD1On
CMFD[1]["SwOn"]            = CMFD1SwOn

CMFD[2]["Number"]          = 2
CMFD[2]["DCLT"]            = CMFD2DCLT
CMFD[2]["Primary"]         = CMFD2Primary
CMFD[2]["Format"]          = CMFD2Page
CMFD[2]["SelLeft"]         = CMFD2SelLeft
CMFD[2]["SelRight"]        = CMFD2SelRight
CMFD[2]["SelLeftName"]     = CMFD2SelLeftName
CMFD[2]["SelRightName"]    = CMFD2SelRightName
CMFD[2]["Sel"]             = CMFD2Sel
CMFD[2]["On"]              = CMFD2On
CMFD[2]["SwOn"]            = CMFD2SwOn
for i = 1, 2 do CMFD[i]["View"] = get_param_handle("CMFD" .. i .. "_ADHSI_VIEW") end

-- MENU 2: MSMD RST and SG RST
local FORMAT_DEFAULTS = {
    {SUB_PAGE_ID.ADHSI, SUB_PAGE_ID.SMS},
    {SUB_PAGE_ID.EICAS, SUB_PAGE_ID.NAV},
    {SUB_PAGE_ID.FLIR, SUB_PAGE_ID.ADHSI},      -- rear, left
    {SUB_PAGE_ID.EW, SUB_PAGE_ID.EICAS},        -- rear, right
}

-- Rear CMFDs (3 left, 4 right), by Pipo. Each one keeps its own pages here. With IND on (OSS 20) it shows them;
-- with IND off it repeats the front CMFD of its side, and its buttons work on that one.
-- What the display draws goes to the params CMFD3* and CMFD4*. Nothing is published while nobody looks at the rear displays.
local REAR_DISPLAYS = get_param_handle("REAR_DISPLAYS")      -- crew.lua
local IND = {get_param_handle("CMFD_IND1"), get_param_handle("CMFD_IND2")}
local PUBLISHED = {DCLT = "DCLT", Primary = "Primary", Format = "Page", Sel = "Sel", SelLeft = "SelLeft", SelRight = "SelRight",
    SelLeftName = "SelLeftName", SelRightName = "SelRightName", On = "On", SwOn = "SwOn", View = "_ADHSI_VIEW"}

local function own_value(value)
    return {get = function() return value end, set = function(_, new) value = new end}
end

local rear_out = {}
for i = 3, 4 do
    local front, left, right = CMFD[i - 2], FORMAT_DEFAULTS[i][1], FORMAT_DEFAULTS[i][2]
    CMFD[i] = {
        Number = i, On = front["On"], SwOn = own_value(1),
        DCLT = own_value(0), Primary = own_value(0), View = own_value(ADHSI_VIEW_IDS.SPLIT),
        Format = own_value(left), Sel = own_value(left), SelLeft = own_value(left), SelRight = own_value(right),
        SelLeftName = own_value(SUB_PAGE_NAME[left]), SelRightName = own_value(SUB_PAGE_NAME[right]),
    }
    IND[i - 2]:set(1)
    rear_out[i] = {}
    for field, name in pairs(PUBLISHED) do rear_out[i][field] = get_param_handle("CMFD" .. i .. name) end
    rear_out[i].SelLeftName:set(SUB_PAGE_NAME[left])
    rear_out[i].SelRightName:set(SUB_PAGE_NAME[right])
    rear_out[i].Format:set(SUB_PAGE_ID.BLANK)
end

-- State used by a display: its own, or the one of the front display it repeats
local function display_state(number)
    if number > 2 and IND[number - 2]:get() == 0 then return CMFD[number - 2] end
    return CMFD[number]
end

function publish_rear()
    local shown = REAR_DISPLAYS:get() == 1
    for i = 3, 4 do
        if shown then
            local state = display_state(i)
            for field in pairs(PUBLISHED) do rear_out[i][field]:set(state[field]:get()) end
            rear_out[i].SwOn:set(CMFD[i]["SwOn"]:get())     -- its own switch, also when it repeats the front display
        else
            rear_out[i].Format:set(SUB_PAGE_ID.BLANK)
        end
    end
end

-- avSimplest.dll draws a camera for each display whose CMFDnFormat is the FLIR page, and each camera costs frame rate.
-- CMFDnPage always has the real page; CMFDnFormat is what the display draws.
-- Options > Special > A-29B, frontFlirFromRear: 0 the front displays have no FLIR picture while the player sits in the rear,
-- 1 they keep it. Read when the mission starts; each PC uses its own setting.
local ok, front_flir_option = pcall(function() return get_plugin_option_value("A-29B", "frontFlirFromRear", "local") end)
local FRONT_FLIR_FROM_REAR = ok and tonumber(front_flir_option) == 1
-- The DLL cuts the decimals of CMFDnFormat: 3.96 draws no camera. StreamDeck/A-29B.lua takes it as the FLIR page (within 0.05).
local FLIR_NO_CAMERA = SUB_PAGE_ID.FLIR - 0.04
local out = {}
for i = 1, 4 do
    out[i] = {Page = get_param_handle("CMFD" .. i .. "Page"), Format = get_param_handle("CMFD" .. i .. "Format"),
        On = get_param_handle("CMFD" .. i .. "On"), SwOn = get_param_handle("CMFD" .. i .. "SwOn")}
end
for i = 3, 4 do out[i].Format:set(SUB_PAGE_ID.BLANK) end

local function has_picture(i)
    if out[i].On:get() ~= 1 or out[i].SwOn:get() ~= 1 then return false end
    return FRONT_FLIR_FROM_REAR or (i > 2) == (CREW_SEAT:get() == 1)
end

function publish_formats()
    for i = 1, 4 do
        local page = out[i].Page:get()
        if page == SUB_PAGE_ID.FLIR and not has_picture(i) then page = FLIR_NO_CAMERA end
        out[i].Format:set(page)
    end
end

function cmfd_reset_formats()
    for i, default in ipairs(FORMAT_DEFAULTS) do
        CMFD[i]["Primary"]:set(0)
        CMFD[i]["SelLeft"]:set(default[1])
        CMFD[i]["SelRight"]:set(default[2])
        CMFD[i]["SelLeftName"]:set(SUB_PAGE_NAME[default[1]])
        CMFD[i]["SelRightName"]:set(SUB_PAGE_NAME[default[2]])
        CMFD[i]["Sel"]:set(default[1])
        CMFD[i]["Format"]:set(default[1])
    end
    CMFDDoi:set(seat_display(1))
end

-- The keys only know the front displays. For the player in the rear seat, all the CMFD keys work the rear display of the same side.
-- A click in the rear cockpit already comes with the rear command.
local REAR_BUTTON = {}
for i = 0, device_commands.CMFD1ButtonBright - device_commands.CMFD1OSS1 do
    REAR_BUTTON[device_commands.CMFD1OSS1 + i] = device_commands.CMFD3OSS1 + i
    REAR_BUTTON[device_commands.CMFD2OSS1 + i] = device_commands.CMFD4OSS1 + i
end
local POWER_OF = {[device_commands.CMFD1ButtonOn] = CMFD1SwOn, [device_commands.CMFD2ButtonOn] = CMFD2SwOn}
local SEAT_TIME = 0.5           -- s after a change of seat in which the power commands still belong to the seat left: they can come late
local HELD_TIME = 0.15          -- s with a key down before the front button goes back; a quick touch ends before that
local HEADING = {[device_commands.CMFD1OSS12] = true, [device_commands.CMFD1OSS13] = true,     -- turn the heading bug of the ADHSI
    [device_commands.CMFD2OSS12] = true, [device_commands.CMFD2OSS13] = true}                  -- while held: only the key ends it
local pressed_in_rear = {}      -- front command -> true if the key went down in the rear seat: its release goes to the same display
local levers_to_restore = {}    -- front command whose lever a key moved for the rear player -> s to wait
local power_moved = {}          -- front power switch -> true if a key moved it for the rear player
local power_seat, seat_time = 0, 0

local function is_for_rear(command, value)
    if starting > 0 or not REAR_BUTTON[command] or math.abs(value) > 1 then return false end      -- -100 and -200: salvo and E-J, weapon system
    if POWER_OF[command] then return power_seat == 1 end       -- a switch, it has no release
    local rear = CREW_SEAT:get() == 1
    if value ~= 0 then
        pressed_in_rear[command] = rear
    elseif pressed_in_rear[command] ~= nil then
        rear = pressed_in_rear[command]
        pressed_in_rear[command] = nil
    end
    return rear
end

-- With two players, the front displays seen from the rear seat are the ones of the pilot: page, pages of OSS 16 and 19, DCLT,
-- view of the ADHSI and power. Only the pilot's PC sends them, so nothing done in the rear seat changes his displays, and what
-- the rear player does to a front display (a repeater with IND off, for example) is undone here before it is drawn.
local PAGE_SIZE = 32                                        -- a page number is less than this
local PRIMARY, DCLT, POWER, VIEW = 2 ^ 15, 2 ^ 16, 2 ^ 17, 2 ^ 18       -- after the three pages. Largest value: crew_sync_api.lua
local pilot_here = crew_watch()
local pilot_display = {}        -- last value received for each front display
local crew_displays = {}

local function pack_display(display)
    return display["Format"]:get() + display["SelLeft"]:get() * PAGE_SIZE + display["SelRight"]:get() * PAGE_SIZE ^ 2
        + (display["Primary"]:get() == 1 and PRIMARY or 0) + (display["DCLT"]:get() == 1 and DCLT or 0)
        + (display["SwOn"]:get() == 1 and POWER or 0) + display["View"]:get() * VIEW
end

local function unpack_display(display, value)
    local function part(position, size) return math.floor(value / position) % size end
    local left, right, primary = part(PAGE_SIZE, PAGE_SIZE), part(PAGE_SIZE ^ 2, PAGE_SIZE), part(PRIMARY, 2)
    display["Format"]:set(part(1, PAGE_SIZE))
    display["SelLeft"]:set(left)
    display["SelRight"]:set(right)
    display["SelLeftName"]:set(SUB_PAGE_NAME[left] or "")
    display["SelRightName"]:set(SUB_PAGE_NAME[right] or "")
    display["Primary"]:set(primary)
    display["Sel"]:set(primary == 1 and right or left)
    display["DCLT"]:set(part(DCLT, 2))
    display["SwOn"]:set(part(POWER, 2))
    display["View"]:set(part(VIEW, 4))
end

for i = 1, 2 do
    crew_displays[i] = crew_share("CMFD" .. i, function()
        if get_player_crew_index() == 0 then return pack_display(CMFD[i]) end
    end, function(value) pilot_display[i] = value end)
end

function update_crew_pages()
    for i = 1, 2 do crew_displays[i].update(update_time_step) end
    if not pilot_here(update_time_step) or get_player_crew_index() == 0 then return end
    for i, value in pairs(pilot_display) do
        if pack_display(CMFD[i]) ~= value then
            unpack_display(CMFD[i], value)
            power_moved[device_commands["CMFD" .. i .. "ButtonOn"]] = true     -- its switch follows if this player goes to the front
        end
    end
end

-- In update(): DCS moves the front lever together with the key, so it goes back to its place. The buttons only when the key is
-- held: with quick touches, a button put back from here can arrive between two of them. A 0 too many does nothing on the pages.
-- A power switch only when the player is in front again: DCS sends its command back here, and in the rear seat that is a key.
function restore_front_levers()
    starting = starting - update_time_step
    local seat = CREW_SEAT:get() == 1 and 1 or 0
    seat_time = seat == power_seat and 0 or seat_time + update_time_step
    if seat_time >= SEAT_TIME or starting > 0 then power_seat, seat_time = seat, 0 end

    for command, wait in pairs(levers_to_restore) do
        if wait > 0 then
            levers_to_restore[command] = wait - update_time_step
        else
            levers_to_restore[command] = nil
            dev:performClickableAction(command, 0, true)
        end
    end
    if power_seat == 0 and seat == 0 then
        for command in pairs(power_moved) do
            power_moved[command] = nil
            dev:performClickableAction(command, POWER_OF[command]:get(), true)
        end
    end
end

function cmfd_reset_brightness()
    for i = 1, 4 do brt_down[i], sym_down[i] = 0, 0 end
end

function SetCommand(command,value)
    if is_for_rear(command, value) then
        if POWER_OF[command] then
            power_moved[command] = true
            local display = command == device_commands.CMFD1ButtonOn and 3 or 4
            CMFD[display]["SwOn"]:set(value)
            dev:performClickableAction(REAR_BUTTON[command], value, true)       -- the rear switch moves too
            return
        end
        levers_to_restore[command] = value ~= 0 and not HEADING[command] and HELD_TIME or nil
        command = REAR_BUTTON[command]      -- the rear button does not move: DCS could delay or drop quick touches
    end

    local cmfdnumber = 0
    if command >= device_commands.CMFD1OSS1 and command <= device_commands.CMFD1ButtonBright then 
        cmfdnumber=1
    elseif command >= device_commands.CMFD2OSS1 and command <= device_commands.CMFD2ButtonBright then 
        cmfdnumber=2
    elseif command >= device_commands.CMFD3OSS1 and command <= device_commands.CMFD4ButtonBright then
        -- The pages only know the buttons of the front displays
        cmfdnumber = command < device_commands.CMFD4OSS1 and 3 or 4
        command = command - device_commands["CMFD" .. cmfdnumber .. "OSS1"] + device_commands["CMFD" .. (cmfdnumber - 2) .. "OSS1"]
    end

    if command == device_commands.CMFD1OSS1 and value == -100 then -- Salvo Pressed
        CMFD1Page:set(SUB_PAGE_ID.SMS)
        SetCommandSms(command, value, CMFD[cmfdnumber])
        return 0
    elseif command == device_commands.CMFD1OSS1 and value == -200 then -- E-J Finished
        SetCommandSms(command, value, CMFD[cmfdnumber])
        CMFD1Page:set(CMFD1Sel:get())
        return 0
    elseif command == device_commands.NAV_INC_FYT or command == device_commands.NAV_DEC_FYT or command == device_commands.NAV_SET_FYT then
        SetCommandNav(command, value)
        return 0
    end
    if command == Keys.FlirWaypoint then
        if value == 1 then flir_look_waypoint() end
        return 0
    end
    if command == Keys.DisplayMngt then
        if value == 1 then -- Fwd
            CMFDDoi:set(0)
        elseif value == 3 then -- Left
            if DMSLeftElapsed > 0 then
                DMSLeftElapsed = -1
                if seat_display(1) == 3 then
                    SetCommand(device_commands[display_state(3)["Primary"]:get() == 1 and "CMFD3OSS19" or "CMFD3OSS16"], 1)
                elseif CMFD1Primary:get() == 1 then 
                    dev:performClickableAction(device_commands.CMFD1OSS19, 1)
                else
                    dev:performClickableAction(device_commands.CMFD1OSS16, 1)
                end
            else
                DMSLeftElapsed = 0.4
            end
        elseif value == 4 then -- Right
            if DMSRightElapsed > 0 then
                DMSRightElapsed = -1
                if seat_display(2) == 4 then
                    SetCommand(device_commands[display_state(4)["Primary"]:get() == 1 and "CMFD4OSS19" or "CMFD4OSS16"], 1)
                elseif CMFD2Primary:get() == 1 then 
                    dev:performClickableAction(device_commands.CMFD2OSS19, 1)
                else
                    dev:performClickableAction(device_commands.CMFD2OSS16, 1)
                end
            else
                DMSRightElapsed = 0.4
            end
        end
        return 0
    end


    if command == device_commands.CMFD1ButtonOn or command == device_commands.CMFD2ButtonOn then
        -- Quando se liga o CMFD, as imagens tornam-se visíveis depois de aproximadamente 30 segundos e o seu desempenho é total depois de 5 minutos.
        -- O CMFD liga na hora. Essa lógica acima é do MDP.
        CMFD[cmfdnumber]["SwOn"]:set(value)
    end

    if cmfdnumber == 0 then
        cmfdnumber = CMFDDoi:get()
    end
    if CMFD[cmfdnumber] == nil then return end   -- HUD is the DOI
    local CMFD = {[cmfdnumber] = display_state(cmfdnumber)}
    if CMFD[cmfdnumber]["On"]:get() == 0 then return end

    if CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU1 then SetCommandMenu1(command,value, CMFD[cmfdnumber]) 
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU2 then SetCommandMenu2(command,value, CMFD[cmfdnumber]) 

    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.DTE   then SetCommandDte(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.FLIR   then SetCommandFlir(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.DVR   then SetCommandDvr(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.CHECKLIST   then SetCommandChecklist(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.PFL   then SetCommandPfl(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.BIT   then SetCommandBit(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.NAV   then SetCommandNav(command,value, CMFD[cmfdnumber])

    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.HSD then SetCommandHsd(command,value, CMFD[cmfdnumber]) 
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.HUD then SetCommandHud(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.SMS   then SetCommandSms(command,value, CMFD[cmfdnumber]) 
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.EW then SetCommandEw(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.ADHSI then SetCommandAdhsi(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.UFCP then SetCommandUfcp(command,value, CMFD[cmfdnumber])
    elseif CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.EICAS then SetCommandEicas(command,value, CMFD[cmfdnumber])  


    end

    if command == device_commands.CMFD1ButtonBright or command == device_commands.CMFD2ButtonBright then
        brt_down[cmfdnumber] = math.max(0, math.min(CMFD_BRT_STEPS, brt_down[cmfdnumber] - value))
    elseif command == device_commands.CMFD1ButtonSymb or command == device_commands.CMFD2ButtonSymb then
        sym_down[cmfdnumber] = math.max(0, math.min(CMFD_SYM_STEPS, sym_down[cmfdnumber] - value))
    end

    if value == 1 then
        --print_message_to_user("CMFD: command "..tostring(command).." = "..tostring(value) .. " Tela=" .. tostring(CMFD["Selected"]))

        if command == device_commands.CMFD1OSS15 or command == device_commands.CMFD2OSS15 then
            CMFD[cmfdnumber]["DCLT"]:set((CMFD[cmfdnumber]["DCLT"]:get()+1)%2)
            -- OSS 15 (DCLT) – Tem a função de alternar entre ocultar e apresentar as legendas adjacentes aos OSS 1 a 14 e 21 a 28.
            -- A legenda DCLT fica em vídeo inverso quando a função de ocultar estiver ativada e em vídeo normal quando desativada.
            -- Mesmo quando as legendas estiverem ocultas, os OSS continuam com suas funções habilitadas.
            -- A função DCLT é individual para cada formato, e é mantida a última seleção feita.
        elseif command == device_commands.CMFD1OSS16 or command == device_commands.CMFD2OSS16 then
            if CMFD[cmfdnumber]["Primary"]:get()==1 then
                if (CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU1) or (CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU2) then
                    CMFD[cmfdnumber]["Format"]:set(CMFD[cmfdnumber]["SelRight"]:get())
                    CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelRight"]:get())
                else 
                    CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelRight"]:get())
                    CMFD[cmfdnumber]["Format"]:set(SUB_PAGE_ID.MENU1)
                end
            else 
                CMFD[cmfdnumber]["Primary"]:set(1)
                CMFD[cmfdnumber]["Format"]:set(CMFD[cmfdnumber]["SelRight"]:get())
                CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelRight"]:get())
            end
        elseif command == device_commands.CMFD1OSS19 or command == device_commands.CMFD2OSS19 then
            if CMFD[cmfdnumber]["Primary"]:get()==0 then
                if (CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU1) or (CMFD[cmfdnumber]["Format"]:get() == SUB_PAGE_ID.MENU2) then
                    CMFD[cmfdnumber]["Format"]:set(CMFD[cmfdnumber]["SelLeft"]:get())
                    CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelLeft"]:get())
                else 
                    CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelLeft"]:get())
                    CMFD[cmfdnumber]["Format"]:set(SUB_PAGE_ID.MENU1)
                end
            else 
                CMFD[cmfdnumber]["Primary"]:set(0)
                CMFD[cmfdnumber]["Format"]:set(CMFD[cmfdnumber]["SelLeft"]:get())
                CMFD[cmfdnumber]["Sel"]:set(CMFD[cmfdnumber]["SelLeft"]:get())
            end
            -- OSS 16 e 19 (Formatos Primário e Secundário) – Têm a função de selecionar o formato primário de apresentação.
            -- As legendas adjacentes aos OSS 16 e 19 representam os formatos primário e secundário selecionados e podem ser qualquer uma daquelas que representam os formatos possíveis de serem selecionados, quais sejam: HSD, SMS, UFCP, DVR, EW, ADHSI, EICAS, FLIR, EMERG, PFL, BIT, HUD, DTE e NAV.
            -- A legenda adjacente a um destes OSS que estiver em vídeo inverso indica que o respectivo formato é o primário e a que estiver em vídeo normal indica que o respectivo formato é o secundário.
            -- Pressionando-se o OSS adjacente à legenda do formato secundário (vídeo normal), inverte-se a seleção de formato primário e secundário entre as duas opções.
            -- Pressionando-se o OSS adjacente à legenda do formato primário (vídeo inverso), seleciona-se o formato MENU. Selecionando-se um outro formato a partir do formato MENU, este passa a ser o novo formato primário.
            -- Os displays primário e secundário apresentados ao ligar o sistema aviônico são determinados pelo modo principal selecionado ou da programação carregada por meio do DTC.
        elseif command == device_commands.CMFD1OSS17 or command == device_commands.CMFD2OSS17 then
            CMFDDoi:set(cmfdnumber)     -- 3 and 4: rear CMFDs
            -- OSS 17 (DOI) – Tem a função de indicar se o respectivo CMFD é o display de interesse (Display Of Interest – DOI) selecionado.
            -- A seleção do DOI é feita pressionando-se o OSS 17 do respectivo CMFD ou movendo-se para a esquerda ou para a direita no Interruptor de Gerenciamento dos Displays no manche.
            -- O CMFD selecionado como DOI é aquele que estiver habilitado no momento para ser controlado pelos interruptores da função HOTAS.
            -- A seta do DOI pode ser apresentada apontando para cima ou para baixo nos CMFD e segue a seguinte lógica:
            --  • Seta para cima (⇑) no CMFD direito ou esquerdo indica que o referido display da nacele dianteira é o DOI;
            --  • Seta para baixo (⇓) no CMFD direito ou esquerdo indica que o referido display da nacele traseira é o DOI;
            --  • Nenhuma seta nos CMFD indica que o HUD é o DOI.
            -- A seleção do DOI é mantida de acordo com a última seleção feita ou modificada através da programação carregada por meio do DTC.
        elseif command == device_commands.CMFD1OSS18 or command == device_commands.CMFD2OSS18 then
            -- OSS 18 (SWAP) – Tem a função de trocar os formatos que estiverem sendo apresentados nos CMFDs da esquerda e da direita.
            -- Ao pressionar o OSS 18, o formato que esta sendo apresentado no CMFD esquerdo passa a ser apresentado no CMFD direito e vice-versa.
            -- Pode-se efetuar a troca (SWAP) entre os displays primário e secundário de um mesmo CMFD através de dois movimentos para a esquerda no Interruptor de Gerenciamento dos Displays (DMS) no punho do manche para o CMFD da esquerda. Analogamente pode-se fazer a mesma troca no CMFD da direita.
            -- A função de troca (SWAP) continua disponível mesmo que o CMFD direito não esteja instalado.
            if cmfdnumber > 2 and (IND[1]:get() == 1 or IND[2]:get() == 1) then
                IND[1]:set(0)
                IND[2]:set(0)
                return
            end
            if CMFD1Primary:get() == 0 then
                selected1 = CMFD1SelLeft
                name1 = CMFD1SelLeftName
            else 
                selected1 = CMFD1SelRight
                name1 = CMFD1SelRightName
            end
            if CMFD2Primary:get() == 0 then
                selected2 = CMFD2SelLeft
                name2 = CMFD2SelLeftName
            else 
                selected2 = CMFD2SelRight
                name2 = CMFD2SelRightName
            end
            seltemp = selected1:get()
            nametemp = name1:get()
            selected1:set(selected2:get())
            name1:set(name2:get())
            selected2:set(seltemp)
            name2:set(nametemp)
            CMFD1Sel:set(selected1:get())
            CMFD1Page:set(selected1:get())
            CMFD2Sel:set(selected2:get())
            CMFD2Page:set(selected2:get())
        elseif command == device_commands.CMFD1OSS20 or command == device_commands.CMFD2OSS20 then
            -- OSS 20 (IND) – Tem a função de individualizar a seleção dos formatos dos CMFDs dianteiro e traseiro de um mesmo lado.
            -- Esta função está habilitada somente na nacele traseira e a sua ativação e desativação é feita pressionando-se o OSS 20. Entretanto, a legenda é apresentada nas duas naceles.
            -- Quando a função estiver ativada, a legenda IND é apresentada com uma moldura. Neste caso, é possível selecionar formatos distintos nos CMFDs do mesmo lado.
            -- Quando a legenda IND é apresentada sem moldura (função desativada), os CMFDs dianteiro e traseiro do mesmo lado apresentam obrigatoriamente o mesmo formato.
            -- Durante a operação com a função IND ativada, a edição de dados em um dos CMFDs edita os mesmos dados no outro CMFD (exemplo: modificação do ponto FYT).
            -- Pressionando-se o OSS 18 (SWAP) nos CMFDs da nacele traseira estando com a função IND ativada em um ou ambos os CMFD, a função IND é desativada em todos os CMFDs. Caso a função SWAP seja acionada na nacele dianteira, não provoca a desativação da função IND.
            if cmfdnumber > 2 then IND[cmfdnumber - 2]:set(1 - IND[cmfdnumber - 2]:get()) end
            -- Uma troca de modo principal não afeta quando a função IND está ativada. O modo principal afeta os CMFDs da nacele dianteira e todos os outros CMFDs que estiverem no modo de CMFD repetidor.
        end
    end

end

dev:listen_event("WeaponRearmComplete")
dev:listen_event("ReloadDone")
dev:listen_event("RefuelDone")

-- dev:listen_event("WeaponRearmFirstStep")
-- dev:listen_event("GroundPowerOn")
-- dev:listen_event("GroundPowerOff")
-- dev:listen_event("DisableTurboGear")
-- dev:listen_event("EnableTurboGear")
-- dev:listen_event("switch_datalink")
-- dev:listen_event("WeaponRearmSingleStepComplete")
-- dev:listen_event("WheelChocksOn")
-- dev:listen_event("WheelChocksOff")
-- dev:listen_event("setup_HMS")
-- dev:listen_event("setup_NVG")
-- dev:listen_event("LinkNOPtoNet")
-- dev:listen_event("UnlinkNOPfromNet")
-- dev:listen_event("initChaffFlarePayload")
-- dev:listen_event("OnNewNetPlane")
-- dev:listen_event("Repair")
-- dev:listen_event("UnlimitedWeaponStationRestore")
-- dev:listen_event("GroundAirOff")
-- dev:listen_event("GroundAirOn")
-- dev:listen_event("EGI_TurnOff")
-- dev:listen_event("EGI_TurnOn")
-- dev:listen_event("RestoreEGIoperation")
-- dev:listen_event("TISLmodeChange")
-- dev:listen_event("cockpit_release")
-- dev:listen_event("CanopyOpen")
-- dev:listen_event("CanopyClose")
dev:listen_event("refuel")
-- dev:listen_event("refuelcomplete")
-- dev:listen_event("refueldone")
-- dev:listen_event("")

function CockpitEvent(command, val)
    -- val seems to mostly be empty table: {}
    -- log.alert("CockpitEvent event: "..tostring(command).."="..tostring(val))
    -- if val then
    --     local str=dump("event",val)
    --     local lines=strsplit("\n",str)
    --     for k,v in ipairs(lines) do
    --         log.alert(v)
    --     end
    -- end
    -- print_message_to_user("CockpitEvent event: "..tostring(command).."="..tostring(val))
    -- log.alert("CockpitEvent event: "..tostring(command).."="..tostring(val))
    -- if val then
    --     local str=dump("event",val)
    --     local lines=strsplit("\n",str)
    --     for k,v in ipairs(lines) do
    --         log.alert(v)
    --         print_message_to_user(v)
    --     end
    -- end
    if command == "RefuelDone" then 
        reset_fuel_totalizer()
    elseif command == "WeaponRearmComplete" then
        set_fuel_joker_half()
    end
    
end

dofile(LockOn_Options.script_path.."Systems/CMFD/cmfd_text.lua")

function text_from_lua_function (number)
    return (
        text_from_lua_function_flir(number) or
        "CMFD TEST"
    )
end

startup_print("CMFD2: load end")
need_to_be_closed = false -- close lua state after initialization


