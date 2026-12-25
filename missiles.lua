-- MAA-1B Piranha: Brazilian IR air-to-air missile, carried on a LAU-7 rail on the outer pylons (1 and 5).
-- Game profile, not real data: airframe and motor scaled from DCS's own AIM-9M/AIM-9X, wide-angle seeker from the Piranha kit.
-- The names are our own so they cannot clash with other mods that carry the same 3D model.

local MAA1B_MASS = 90.0
local LAU7_MASS  = 41.0

local MAA1B =
{
	category		= CAT_AIR_TO_AIR,
	name			= "A29B_MAA1B",
	user_name		= _("MAA-1B Piranha"),
	display_name_short = "MAA-1B",
	wsTypeOfWeapon	= {wsType_Weapon,wsType_Missile,wsType_AA_Missile,WSTYPE_PLACEHOLDER},
	Escort			= 0,
	Head_Type		= 1,	-- IR
	sigma			= {2, 2, 2},
	M				= MAA1B_MASS,
	H_max			= 18000.0,
	H_min			= -1,
	Diam			= 152.0,
	Cx_pil			= 1.2,
	D_max			= 10000.0,
	D_min			= 300.0,
	Head_Form		= 0,
	Life_Time		= 60.0,
	Nr_max			= 50,
	v_min			= 140.0,
	v_mid			= 350.0,
	Mach_max		= 2.7,
	t_b				= 0.0,
	t_acc			= 5.0,
	t_marsh			= 0.0,
	Range_max		= 14000.0,
	H_min_t			= 1.0,
	Fi_start		= 1.57,
	Fi_rak			= 3.14152,
	Fi_excort		= 1.57,
	Fi_search		= 0.09,
	OmViz_max		= 1.10,
	-- own warhead table: DCS's enhanced_a2a_warhead() is not available to this mod
	warhead =
	{
		mass				= 17.0,
		expl_mass			= 17.0,
		piercing_mass		= 3.4,
		other_factors		= {1, 1, 1},
		obj_factors			= {1, 1},
		concrete_factors	= {1, 1, 1},
		cumulative_factor	= 0,
		concrete_obj_factor	= 0.0,
		cumulative_thickness = 0.0,
		caliber				= 152,
	},
	exhaust			= {0.7, 0.7, 0.7, 0.08},
	X_back			= -1.37,
	Y_back			= 0.0,
	Z_back			= 0.0,
	Reflection		= 0.035,
	KillDistance	= 8,
	SeekerGen		= 4,
	SeekerSensivityDistance = 22000,
	ccm_k0			= 0.3,
	SeekerCooled	= true,
	PN_gain			= 5,
	smoke_opacity_type = 1,
	supersonic_A_coef_skew = 0.3,
	nozzle_exit_area = 0.0068,

	shape_table_data =
	{
		{
			name	 = "A29B_MAA1B",
			file	 = "A29B_MAA1B",
			life	 = 1,
			fire	 = {0, 1},
			username = "MAA-1B",
			index	 = WSTYPE_PLACEHOLDER,
		},
	},

	ModelData =
	{
		58,		-- number of parameters that follow
		0.4,	-- characteristic area
		-- drag: subsonic, wave peak, front slope, supersonic, slope after the peak, polar
		0.04, 0.08, 0.02, 0.05, 1.2, 1.0,
		-- lift: subsonic, supersonic, slope; max trim angle (rad), thrust vectoring
		1.2, 0.8, 1.0, 0.4, 0.0,
		-- motor: start, boost, accelerate, march, inertial, break, end
		-1.0, -1.0, 5.2, 0.0, 0.0, 0.0, 1.0e9,		-- stage time, s
		0.0, 0.0, 5.5, 0.0, 0.0, 0.0, 0.0,			-- fuel flow, kg/s
		0.0, 0.0, 12400.0, 0.0, 0.0, 0.0, 0.0,		-- thrust, N
		1.0e9,	-- self-destruct timer, s
		60.0,	-- power supply, s
		0,		-- self-destruct altitude, m
		0.4,	-- control delay after launch, s
		1.0e9, 1.0e9, 0.0,	-- loft (not used)
		30.0,	-- fuze arming acceleration
		0.0,	-- ejection speed
		1.19, 1.0, 2.0,		-- autopilot filter K0, K1, bandwidth
		-- launch zone shown to the pilot: speed derivatives, then ranges (head-on, tail) at 5000, 10000 and 1000 m
		9.0, -13.0, -2.1,
		15500.0, 5500.0, 27000.0, 10000.0, 10500.0, 3500.0,
		2500.0, 0.55, -0.01, 0.5,
	},
}
declare_weapon(MAA1B)

declare_loadout({
	category			= CAT_AIR_TO_AIR,
	CLSID				= "{A29B_MAA1B}",
	Picture				= "A29B_MAA1B.png",
	PictureBlendColor	= "0xffffffff",
	displayName			= _("LAU-7 - MAA-1B Piranha IR AAM"),
	wsTypeOfWeapon		= MAA1B.wsTypeOfWeapon,
	attribute			= {4, 4, 32, 111},	-- LAU-7, as DCS's own Sidewinders
	Cx_pil				= 0.0002 + 1.2 / 4096.0,
	Count				= 1,
	Weight_Empty		= LAU7_MASS,
	Weight				= LAU7_MASS + MAA1B_MASS,
	Elements =
	{
		{ShapeName = "aero-3b", IsAdapter = true},
		{ShapeName = "A29B_MAA1B", connector_name = "Point"},	-- height set by the AttachPoint inside the model
	},
})

-- AGM-114K for the A-29B: airframe, motor and autopilot of DCS's own missile, with a wider seeker.
-- DCS's seeker sees only 8 degrees around the nose and expects the aircraft to point it at the target. This avionics
-- cannot do that, so in level flight the laser spot (some 20 degrees below the nose) was never seen.
local function hellfire_warhead()
	if predefined_warhead then return predefined_warhead("AGM_114K") end
	return {
		mass = 9.0, expl_mass = 9.0, piercing_mass = 1.8, caliber = 178,
		other_factors = {1, 1, 1}, obj_factors = {1, 1}, concrete_factors = {1, 1, 1},
		cumulative_factor = 10.0, concrete_obj_factor = 0.0, cumulative_thickness = 0.9,
	}
end

local HELLFIRE =
{
	category		= CAT_MISSILES,
	name			= "A29B_AGM_114K",
	display_name 	= _('AGM-114K Hellfire (A-29B)'),
	display_name_short = "AGM-114",
	user_name		= _("AGM-114K (A-29B)"),
	scheme			= "AGM-114K",
	class_name		= "wAmmunitionLaserHoming",
	model			= "agm-114K",

	wsTypeOfWeapon 	= {wsType_Weapon,wsType_Missile,wsType_AS_Missile,WSTYPE_PLACEHOLDER},

	shape_table_data =
	{
		{
			file  = "agm-114K";
			life  = 1;
			fire  = {0, 1};
			name  	 = "A29B_AGM114K";
			username = "A29B_AGM114K";
			index 	 = WSTYPE_PLACEHOLDER,
		},
	},

    Escort = 1,
    Head_Type = 4,
	sigma = {4, 4, 4},
	mass = 45.3,
    M = 45.3,
    H_max = 3600.0,
    H_min = -1,
    Diam = 178.0,
    Cx_pil = 2,
    D_max = 9000.0,
    D_min = 500.0,
    Head_Form = 1,
    Life_Time = 45.0,
	Nr_max = 15,
	v_min = 0,
	v_mid = 250.0,
	Mach_max = 1.4,
	t_b = 0.0,
	t_acc = 2.5,
	t_marsh = 0.0,
	Range_max = 9000.0,
	H_min_t = 0.0,
	Fi_start = 0.44,
	Fi_rak = 3.14152,
	Fi_excort = 0.8,
	Fi_search = 99.9,
	OmViz_max = 99.9,
	exhaust = {0.9, 0.9, 0.85, 0.1};
	X_back = -0.88,
	Y_back = 0.0,
	Z_back = 0.0,
	Reflection = 0.03,
	KillDistance = 0.0,

	warhead		= hellfire_warhead(),
	warhead_air = hellfire_warhead(),

	controller = {
		boost_start = 0,
		march_start = 0,
	},

	boost = {
		impulse								= 0,
		fuel_mass							= 0,
		work_time							= 0.1,
		nozzle_position						= {{-1.9, 0, 0}},
		nozzle_orientationXYZ				= {{0.0, 0.0, 0.0}},
		nozzle_exit_area 					= 0.0132,
		tail_width							= 0.4,
		smoke_color							= {0.8, 0.8, 0.8},
		smoke_transparency					= 0.03,
		custom_smoke_dissipation_factor		= 0.2,
	},

	march = {
		impulse								= 228,
		fuel_mass							= 9.3,
		work_time							= 2.5,
		nozzle_position						= {{-0.88, 0, 0}},
		nozzle_orientationXYZ				= {{0.0, 0.0, 0.0}},
		nozzle_exit_area 					= 0.0132,
		tail_width							= 0.4,
		smoke_color							= {0.8, 0.8, 0.8},
		smoke_transparency					= 0.1,
		custom_smoke_dissipation_factor		= 0.2,
		smoke_opacity_type 					= 2,
	},

	fm = {
		mass				= 45.4,
		caliber				= 0.178,
		wind_sigma			= 0.0,
		wind_time			= 0.0,
		tail_first			= 0,
		fins_part_val		= 0,
		rotated_fins_inp	= 0,
		delta_max			= math.rad(20),
		draw_fins_conv		= {math.rad(90),1,1},
		L					= 0.178,
		S					= 0.0248,
		Ix					= 0.24,
		Iy					= 9.8,
		Iz					= 9.8,

		Mxd					= 0.04 * 57.3,
		Mxw					= -15.8,

		table_scale	= 0.2,
		table_degree_values = 1,
	--	Mach	  | 0.0		0.2		0.4		0.6		0.8		1.0		1.2		1.4		1.6		1.8		2.0		2.2	  |
		Cx0 	= {	0.289,	0.289,	0.289,	0.289,	0.306,	0.542,	0.712,	0.751,	0.751,	0.736,	0.719,	0.706 },
		CxB 	= {	0.038,	0.038,	0.038,	0.038,	0.04,	0.126,	0.162,	0.154,	0.144,	0.132,	0.122,	0.114 },
		K1		= { 0.00041,0.00041,0.00041,0.00041,0.00041,0.00052,0.00044,0.00042,0.0004,0.0003,0.0002,0.00015 },
		K2		= {-0.00024,-0.00024,-0.00024,-0.00024,-0.00018,0.00005,0.0001,0.0001,0.0001,0.0001,0.0001,0.0001 },
		Cya		= { 0.209,	0.209,	0.209,	0.209,	0.209,	0.244,	0.224,	0.205,	0.191,	0.178,	0.169,	0.161 },
		Cza		= { 0.209,	0.209,	0.209,	0.209,	0.209,	0.244,	0.224,	0.205,	0.191,	0.178,	0.169,	0.161 },
		Mya		= {-0.185,	-0.185,	-0.185,	-0.185,	-0.19,	-0.2,	-0.211,	-0.21,	-0.2,	-0.19,	-0.17,	-0.15 },
		Mza		= {-0.185,	-0.185,	-0.185,	-0.185,	-0.19,	-0.2,	-0.211,	-0.21,	-0.2,	-0.19,	-0.17,	-0.15 },
		Myw		= {-15.556,	-15.556,-15.556,-15.556,-16.321,-19.722,-19.702,-19.65,-19.515,-18.88,-17.748,-16.224 },
		Mzw		= {-15.556,	-15.556,-15.556,-15.556,-16.321,-19.722,-19.702,-19.65,-19.515,-18.88,-17.748,-16.224 },
		A1trim	= { 14.1,	14.1,	14.1,	14.1,	14.1,	15.1,	12.6,	10.8,	9.8,	9.1,	8.6,	8.3 },
		A2trim	= { 14.1,	14.1,	14.1,	14.1,	14.1,	15.1,	12.6,	10.8,	9.8,	9.1,	8.6,	8.3 },

		model_roll = math.rad(45),
		fins_stall = 0,
	},

	sensor = {
		FOV					= math.rad(60),	-- 8 in the DCS missile
		max_seeker_range	= 16000,
	},

	gimbal = {
		delay				= 0,
		op_time				= 95,
		pitch_max			= math.rad(30),
		yaw_max				= math.rad(30),
		max_tracking_rate	= math.rad(15),
		tracking_gain		= 50,
	},

	autopilot = {
		delay				= 0.2,
		op_time				= 45,
		dV_dt				= 25,
		Knav				= 4,
		Kbias				= 2,
		Kloft				= 2,
		Kloss				= 2,
		Tf					= 0.2,
		Kd					= 200,
		Ki					= 2,
		Kdx					= 0.2,
		Kix					= 0.8,
		null_roll			= math.rad(45),
		gload_limit			= 16,
		fins_limit			= math.rad(15),
		fins_limit_x		= math.rad(10),
	},

	actuator = {
		Tf					= 0.005,
		D					= 250.0,
		T1					= 0.002,
		T2					= 0.006,
		max_omega			= math.rad(400),
		max_delta			= math.rad(20),
		fin_stall			= 1,
		sim_count			= 4,
	},
}
declare_weapon(HELLFIRE)

local M272_MASS = 64.0
declare_loadout({
	category			= CAT_MISSILES,
	CLSID				= "{A29B_AGM114Kx2}",
	Picture				= "agm114.png",
	displayName			= _("M272 - 2 x AGM-114K Hellfire (laser guided)"),
	wsTypeOfWeapon		= HELLFIRE.wsTypeOfWeapon,
	attribute			= {wsType_Weapon,wsType_Missile,wsType_Container,WSTYPE_PLACEHOLDER},
	Cx_pil				= 0.002,
	Count				= 2,
	Weight_Empty		= M272_MASS,
	Weight				= M272_MASS + 2 * HELLFIRE.mass,
	shape_table_data =
	{
		{name = "A29B_M272", file = "M272", life = 1, fire = {0, 1}, username = "A29B_M272", index = WSTYPE_PLACEHOLDER},
	},
	Elements =
	{
		{ShapeName = "A29B_M272", IsAdapter = true},
		{ShapeName = "A29B_AGM114K", connector_name = "Point001"},
		{ShapeName = "A29B_AGM114K", connector_name = "Point003"},
	},
})
