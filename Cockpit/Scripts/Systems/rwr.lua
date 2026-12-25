-- Radar warning receiver: DCS device avSimpleRWR. The contacts go to the parameters RWR_CONTACT_nn_*,
-- drawn by the EW page (Systems/CMFD/ew.lua). It also plays the search, lock and launch tones.
dofile(LockOn_Options.common_script_path.."AN_ALR_SymbolsBase.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")

local dev = GetSelf()

device_timer_dt     = 0.2
MaxThreats          = 16
EmitterLiveTime     = 7
EmitterSoundTime    = 0.5
LaunchSoundDelay    = 15
RWR_detection_coeff = 0.85

-- Four antennas: two on the nose, two on the tail
eyes = {}
for i, a in ipairs({{45, 2.5, 0.5}, {-45, 2.5, -0.5}, {135, -5.5, 0.4}, {-135, -5.5, -0.4}}) do
    eyes[i] = {
        position      = {x = a[2], y = 0, z = a[3]},
        orientation   = {azimuth = math.rad(a[1]), elevation = 0},
        field_of_view = math.rad(120),
    }
end

make_default_activity(device_timer_dt)

local RWR_ON = get_param_handle("RWR_ON")
RWR_ON:set(0)

function update()
    local on = get_elec_avionics_ok()
    dev:set_power(on)
    RWR_ON:set(on and 1 or 0)
end

function post_initialize()
end

function SetCommand(command, value)
end

need_to_be_closed = false
