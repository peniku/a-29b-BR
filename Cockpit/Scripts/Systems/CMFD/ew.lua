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

-- Always starts with a letter: DCS turns a text such as "29" into a number, and drawing it crashes the game
local function contact_text(unit, signal)
    unit = tostring(unit):gsub("[^%w%-]", ""):sub(1, 7):upper()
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
            c.out_radius:set(1 - 0.75 * math.min(power, 1))
            c.out_text:set(contact_text(unit, c.SIGNAL:get()))
        else
            c.out_radius:set(0)
        end
    end
    EW_STATUS:set(not on and "RWR OFF" or count == 0 and "RWR ON" or "RWR CONTACT")
end

function SetCommandEw(command,value, CMFD)

end

function post_initialize_ew()

end
