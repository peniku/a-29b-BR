-- EW page: contacts of the radar warning receiver (Systems/rwr.lua), nose up.
-- Strong signals are drawn near the centre. LOCK: tracking us. LAUNCH: missile guidance.
local EW_CONTACTS = 10      -- also in CMFD_EW.lua
local RWR_ON = get_param_handle("RWR_ON")
local EW_STATUS = get_param_handle("EW_STATUS")
EW_STATUS:set("RWR OFF")

local FIELDS = {"TIME", "AZIMUTH", "SIGNAL", "POWER", "UNIT_TYPE"}
local contacts = {}
for i = 1, EW_CONTACTS do
    local c = {}
    for _, field in ipairs(FIELDS) do c[field] = get_param_handle(string.format("RWR_CONTACT_%02d_%s", i, field)) end
    c.out_az = get_param_handle("EW_" .. i .. "_AZ")            -- deg, clockwise from the nose
    c.out_radius = get_param_handle("EW_" .. i .. "_RADIUS")    -- 0: hidden, 1: outer ring
    c.out_text = get_param_handle("EW_" .. i .. "_TEXT")
    c.out_text:set("-")
    contacts[i] = c
end

-- Range button (OSS 1). The receiver measures the strength of the signal, not the distance:
-- each step spreads the strongest signals over the whole circle. Weaker ones stay on the outer ring.
local EW_RANGE = get_param_handle("EW_RANGE")
local RANGES = {{"FAR", 0}, {"MED", 0.5}, {"NEAR", 0.75}}       -- name, strength at the outer ring
local range = 1
EW_RANGE:set(RANGES[range][1])

-- Short names of the radars, by a piece of the DCS unit name in small letters
local NAMES = {
    {"s-300", "SA10"}, {"snr s-125", "SA3"}, {"p-19", "P19"}, {"snr_75", "SA2"}, {"rpc_5n62", "SA5"}, {"rls_19j6", "SA5"},
    {"kub", "SA6"}, {"osa", "SA8"}, {"buk", "SA11"}, {"tor ", "SA15"}, {"2s6", "SA19"}, {"shilka", "ZSU23"}, {"son_9", "SON9"},
    {"hawk c", "HAWK"}, {"hawk s", "HAWK"}, {"hawk t", "HAWK"}, {"patriot", "PATRIOT"}, {"nasams", "NASAMS"}, {"roland", "ROLAND"},
    {"rapier", "RAPIER"}, {"gepard", "GEPARD"}, {"ewr", "EWR"}, {"dog ear", "DOGEAR"},
}

-- Always starts with a letter: DCS turns a text such as "29" into a number, and drawing it crashes the game
local function contact_text(unit, signal)
    unit = tostring(unit)
    local lower, short = unit:lower(), nil
    for _, n in ipairs(NAMES) do
        if lower:find(n[1], 1, true) then short = n[2] break end
    end
    unit = short or unit:gsub("[^%w%-]", ""):sub(1, 7):upper()
    signal = tonumber(signal) or 0
    if not unit:match("^%a") then unit = "U" .. unit end
    return unit .. (signal >= 3 and " LAUNCH" or signal >= 2 and " LOCK" or "")
end

function update_ew()
    local on, count = RWR_ON:get() == 1, 0
    for _, c in ipairs(contacts) do
        local power, unit = c.POWER:get(), c.UNIT_TYPE:get()
        local valid = on and type(power) == "number" and power > 0 and unit ~= nil and unit ~= "" and unit ~= 0
        if valid then
            count = count + 1
            c.out_az:set(-math.deg(c.AZIMUTH:get()) % 360)      -- DCS: radians, positive to the left
            local edge = RANGES[range][2]
            c.out_radius:set(1 - 0.75 * math.max(0, math.min((power - edge) / (1 - edge), 1)))
            c.out_text:set(contact_text(unit, c.SIGNAL:get()))
        else
            c.out_radius:set(0)
        end
    end
    EW_STATUS:set(not on and "RWR OFF" or count == 0 and "RWR ON" or "RWR CONTACT")
end

function SetCommandEw(command,value, CMFD)
    if value == 1 and (command == device_commands.CMFD1OSS1 or command == device_commands.CMFD2OSS1) then
        range = range % #RANGES + 1
        EW_RANGE:set(RANGES[range][1])
    end
end

function post_initialize_ew()

end
