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
