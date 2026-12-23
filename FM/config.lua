debug = false
nws = true


-- LANDING GEAR (by Pipo). Struts tuned for ~3,900 kg; travel and wheel sizes measured on Shapes/a-29b.EDM.
-- spring force = amortizer_spring_force_factor * compression ^ amortizer_spring_force_factor_rate
-- static load at 3,900 kg: about 18 kN per main leg, 2.3 kN on the nose.
-- DCS only uses these values because they are stored in A29B.suspension (see the end of this file).

local noseGear = {
	amortizer_min_length					= 0.0,
	amortizer_max_length					= 0.155,	-- strut travel in the 3D model (arg 1)
	amortizer_basic_length					= 0.155,
	amortizer_reduce_length					= 0.01,
	amortizer_spring_force_factor			= 4.0e+6,
	amortizer_spring_force_factor_rate		= 2.5,
	amortizer_static_force					= 1000.0,
	amortizer_direct_damper_force_factor	= 9000.0,	-- compression
	amortizer_back_damper_force_factor		= 9000.0,	-- extension
	allowable_hard_contact_length			= 0.1,

	wheel_radius							= 0.2165,	-- 0.433 m diameter
	wheel_moment_of_inertia					= 0.25,
}

local mainGear = {
	amortizer_min_length					= 0.0,
	amortizer_max_length					= 0.153,	-- strut travel in the 3D model (args 4 / 6)
	amortizer_basic_length					= 0.153,
	amortizer_reduce_length					= 0.01,
	amortizer_spring_force_factor			= 1.3e+7,
	amortizer_spring_force_factor_rate		= 2.5,
	amortizer_static_force					= 1000.0,
	amortizer_direct_damper_force_factor	= 22000.0,	-- compression
	amortizer_back_damper_force_factor		= 18000.0,	-- extension
	allowable_hard_contact_length			= 0.1,

	wheel_radius							= 0.2815,	-- 0.563 m diameter
	wheel_moment_of_inertia					= 1.0,
	wheel_brake_moment_max					= 2400.0,	-- N*m per wheel, ~0.45 G with both brakes (moment / wheel_radius)
}

local wheel_static_friction	= 0.71
local wheel_side_friction	= 0.73	-- affects the ability to slide in turns - decrease for better turning
local wheel_roll_friction	= 0.022
local wheel_glide_friction	= 0.69

	-- spinner_tip_position = {3.594, -0.552, 0}
	-- empty_cg_position = (spinner_tip_position[1] - 3.454) - 1.820 * 0.335
	-- center_of_mass		=	{ empty_cg_position , spinner_tip_position[2] , 0.0},		-- center of mass position relative to object 3d model center for empty aircraft
	-- moment_of_inertia  	= 	{14056.0, 40927.0, 30700.0},   	-- moment of inertia of empty aircraft


A29B =
{
	center_of_mass		=	{-0.4697  , -0.552 , 0.0},			-- center of mass position relative to object 3d model center for empty aircraft
	-- [A29B_EFM] Momentos de inercia realistas para turboelice de 3.356 kg vazio (Ixx=roll, Iyy=yaw, Izz=pitch).
	-- Valores anteriores {14056.0, 40927.0, 30700.0} eram ~2.7x superdimensionados e agravavam o giro de yaw no rudder.
	moment_of_inertia  	= 	{5800.0, 14500.0, 11500.0},   -- moment of inertia of empty aircraft

	disable_built_in_oxygen_system	= true,

	-- FFB force multiplier
	ffbPitchK	= 0.65,
	ffbRollK	= 0.65,

	-- view shake amplitude
	minor_shake_ampl = 0.07,
	major_shake_ampl = 0.25,

	debugLine = "{M}:%1.3f {KCAS}:%4.1f {KEAS}:%4.1f {KTAS}:%4.1f {Mind}:%1.3f {IndAS}:%4.1f {AoA}:%4.1f {AoS}:%4.1f {nx}:%2.1f {ny}:%4.1f {nz}:%5.2f {wx}:%4.1f {wy}:%4.1f {wz}:%4.1f {Fx}:%7.0f {Pl}:%7.0f {mass_lb}:%4.1f {X}:%2.2f {Lstab}:%2.1f {Lail}:%2.1f {Rud}:%2.1f {pitch}:%2.1f {Vy}:%7.1f {DI}:%3.0f",

}


A29B.suspension =
{
	{ -- NOSE
		damage_element							= 83,
		wheel_axle_offset						= 0.0,
		self_attitude							= false,
		amortizer_min_length					= noseGear.amortizer_min_length,
		amortizer_max_length					= noseGear.amortizer_max_length,
		amortizer_basic_length					= noseGear.amortizer_basic_length,
		amortizer_reduce_length					= noseGear.amortizer_reduce_length,
		amortizer_spring_force_factor			= noseGear.amortizer_spring_force_factor,
		amortizer_spring_force_factor_rate		= noseGear.amortizer_spring_force_factor_rate,
		amortizer_static_force					= noseGear.amortizer_static_force,
		amortizer_direct_damper_force_factor	= noseGear.amortizer_direct_damper_force_factor,
		amortizer_back_damper_force_factor		= noseGear.amortizer_back_damper_force_factor,
		allowable_hard_contact_length			= noseGear.allowable_hard_contact_length,
		wheel_radius							= noseGear.wheel_radius,
		wheel_moment_of_inertia					= noseGear.wheel_moment_of_inertia,
		wheel_static_friction_factor			= wheel_static_friction,
		wheel_side_friction_factor				= wheel_side_friction,
		wheel_roll_friction_factor				= wheel_roll_friction,
		wheel_glide_friction_factor				= wheel_glide_friction,
		wheel_damage_force_factor				= 450.0,
		wheel_damage_speedX						= 115.0,
		wheel_damage_delta_speedX				= 11.5,
		wheel_brake_moment_max					= 0.0,
		yaw_limit								= math.rad(20),
		damper_coeff							= 300.0,
		anti_skid_installed						= false,
		wheel_kz_factor							= 0.3,
		noise_k									= 0.2,
		arg_post								= 0,
		arg_amortizer							= 901,	-- unused arg: A29B_EFM.dll draws the strut (arg 1) without the DCS buzz
		arg_wheel_rotation						= 76,
		arg_wheel_yaw							= 2,
		collision_shell_name					= "WHEEL_F",
	},
	{ -- LEFT MAIN
		damage_element							= 84,
		wheel_axle_offset						= 0.0,
		self_attitude							= false,
		amortizer_min_length					= mainGear.amortizer_min_length,
		amortizer_max_length					= mainGear.amortizer_max_length,
		amortizer_basic_length					= mainGear.amortizer_basic_length,
		amortizer_reduce_length					= mainGear.amortizer_reduce_length,
		amortizer_spring_force_factor			= mainGear.amortizer_spring_force_factor,
		amortizer_spring_force_factor_rate		= mainGear.amortizer_spring_force_factor_rate,
		amortizer_static_force					= mainGear.amortizer_static_force,
		amortizer_direct_damper_force_factor	= mainGear.amortizer_direct_damper_force_factor,
		amortizer_back_damper_force_factor		= mainGear.amortizer_back_damper_force_factor,
		allowable_hard_contact_length			= mainGear.allowable_hard_contact_length,
		wheel_radius							= mainGear.wheel_radius,
		wheel_moment_of_inertia					= mainGear.wheel_moment_of_inertia,
		wheel_brake_moment_max					= mainGear.wheel_brake_moment_max,
		wheel_static_friction_factor			= wheel_static_friction,
		wheel_side_friction_factor				= wheel_side_friction,
		wheel_roll_friction_factor				= wheel_roll_friction,
		wheel_glide_friction_factor				= wheel_glide_friction,
		wheel_damage_force_factor				= 450.0,
		wheel_damage_speedX						= 115.0,
		wheel_damage_delta_speedX				= 11.5,
		yaw_limit								= 0.0,
		damper_coeff							= 100.0,
		anti_skid_installed						= true,
		wheel_kz_factor							= 0.52,
		noise_k									= 0.4,
		arg_post								= 5,
		arg_amortizer							= 906,	-- unused arg: A29B_EFM.dll draws the strut (arg 6)
		arg_wheel_rotation						= 77,
		arg_wheel_yaw							= -1,
		collision_shell_name					= "WHEEL_L",
	},
	{ -- RIGHT MAIN
		damage_element							= 85,
		wheel_axle_offset						= 0.0,
		self_attitude							= false,
		amortizer_min_length					= mainGear.amortizer_min_length,
		amortizer_max_length					= mainGear.amortizer_max_length,
		amortizer_basic_length					= mainGear.amortizer_basic_length,
		amortizer_reduce_length					= mainGear.amortizer_reduce_length,
		amortizer_spring_force_factor			= mainGear.amortizer_spring_force_factor,
		amortizer_spring_force_factor_rate		= mainGear.amortizer_spring_force_factor_rate,
		amortizer_static_force					= mainGear.amortizer_static_force,
		amortizer_direct_damper_force_factor	= mainGear.amortizer_direct_damper_force_factor,
		amortizer_back_damper_force_factor		= mainGear.amortizer_back_damper_force_factor,
		allowable_hard_contact_length			= mainGear.allowable_hard_contact_length,
		wheel_radius							= mainGear.wheel_radius,
		wheel_moment_of_inertia					= mainGear.wheel_moment_of_inertia,
		wheel_brake_moment_max					= mainGear.wheel_brake_moment_max,
		wheel_static_friction_factor			= wheel_static_friction,
		wheel_side_friction_factor				= wheel_side_friction,
		wheel_roll_friction_factor				= wheel_roll_friction,
		wheel_glide_friction_factor				= wheel_glide_friction,
		wheel_damage_force_factor				= 450.0,
		wheel_damage_speedX						= 115.0,
		wheel_damage_delta_speedX				= 11.5,
		yaw_limit								= 0.0,
		damper_coeff							= 100.0,
		anti_skid_installed						= true,
		wheel_kz_factor							= 0.52,
		noise_k									= 0.4,
		arg_post								= 3,
		arg_amortizer							= 904,	-- unused arg: A29B_EFM.dll draws the strut (arg 4)
		arg_wheel_rotation						= 103,
		arg_wheel_yaw							= -1,
		collision_shell_name					= "WHEEL_R",
	},
}
