-- Each tank is two stores. Players who join later only see the second one right.
-- 1. The store of the pylon: weight and fuel (DCS counts fuel only in type 1, 3, 43). Its number is fixed
--    and has no model, so nothing is drawn.
-- 2. {A-29B TANK MODEL}: a rail on a station of its own (8 to 10) that only shows the tank. DCS sends a
--    rail by the name of its model, as the rack of the Hellfire. A-29B.lua ties it to the tank.
local function fuel_tank(clsid, name, fuel, number)
declare_loadout({
	category		 = CAT_FUEL_TANKS,
	CLSID			 = clsid,
	attribute		 =  {wsType_Air,wsType_Free_Fall,wsType_FuelTank,number},


	LandRWCategories = 
    {
        [1] = { Name = "AircraftCarrier",},
        [2] = { Name = "AircraftCarrier With Catapult",}, 
        [3] = { Name = "AircraftCarrier With Tramplin",}, 
    }, -- end of LandRWCategories
    TakeOffRWCategories = 
    {
        [1] = {Name = "AircraftCarrier",},
        [2] = {Name = "AircraftCarrier With Catapult",}, 
        [3] = { Name = "AircraftCarrier With Tramplin",}, 
    }, -- end of TakeOffRWCategories

	Picture			 = "ptb2.png",
	displayName		 = _(name),
	Weight_Empty	 = 41.3,		-- and 1 kg of the model
	Weight			 = 41.3 + fuel,
	Cx_pil			 = 0.002,
	Elements	= 
	{
		{
			ShapeName	= "A-29B TANK",
			IsAdapter	= true,
		}, 
	}, 
})
end
-- Only registers the model, no pylon uses it
declare_loadout({
	category		 = CAT_FUEL_TANKS,
	CLSID			 = "{A-29B TANK SHAPE}",
	attribute		 =  {wsType_Air,wsType_Free_Fall,wsType_FuelTank,WSTYPE_PLACEHOLDER},
	Picture			 = "ptb2.png",
	displayName		 = _("A-29B Wing Fuel Tank 243 kg / 536 lb (~310 L)"),
	Weight_Empty	 = 42.3,
	Weight			 = 42.3 + 243,
	Cx_pil			 = 0.002,
	shape_table_data = 
	{
		{
			name 	= "A-29B TANK",
			file	= "A-29B TANK";
			life	= 1;
			fire	= { 0, 1};
			username	= "A-29B TANK";
			index	= WSTYPE_PLACEHOLDER;
		},
	},
	Elements		 = { { ShapeName = "A-29B TANK" } },
})

declare_loadout({
	category		 = CAT_FUEL_TANKS,
	CLSID			 = "{A-29B TANK MODEL}",
	attribute		 = {4, 4, 32, WSTYPE_PLACEHOLDER},
	wsTypeOfWeapon	 = {1, 3, 43, 71},
	Picture			 = "Weaponx.png",		-- the X that comes with DCS: nothing to do here
	displayName		 = _("NO USE (added with the fuel tank)"),
	Count			 = 1,
	Weight_Empty	 = 1,
	Weight			 = 1,
	Cx_pil			 = 0,
	Elements		 = { { ShapeName = "A-29B TANK", IsAdapter = true } },
})

fuel_tank("{A-29B TANK}", "A-29B Wing Fuel Tank 243 kg / 536 lb (~310 L)", 243, 7343)
fuel_tank("{A-29B TANK VENTRAL}", "A-29B Ventral Fuel Tank 224 kg / 494 lb (~285 L)", 224, 7344)     -- station 3 only

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-WHITE-A29B}",
		Picture	= "fumo.png",
		PictureBlendColor= '0xffffffff',		
		displayName		= _("White Smoke"),
		
		attribute	=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 180,
			r  = 255,
			g  = 255,
			b  = 255,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "A29B_SMOKE-POD",
				file	= "A29B_SMOKE-POD";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_WHITE_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"A29B_SMOKE-POD", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-RED-A29B}",
		Picture	= "fumo.png",
		PictureBlendColor= '0xc81e1eff',	
		displayName		= _("Red Smoke"),
		
		attribute	=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 180,
			r  = 204,
			g  = 0,
			b  = 51,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "A29B_SMOKE-POD",
				file	= "A29B_SMOKE-POD";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_RED_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"A29B_SMOKE-POD", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-GREEN-A29B}",
		Picture	= "fumo.png",
		PictureBlendColor= '0x228b22ff',
		displayName		= _("Green Smoke"),
		
		attribute	=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 180,
			r  = 34,
			g  = 139,
			b  = 34,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "A29B_SMOKE-POD",
				file	= "A29B_SMOKE-POD";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_GREEN_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"A29B_SMOKE-POD", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)
-----------------------------------------SMOKE DIANA 61------------------------------------------------------
declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-BLACK-A29B}",
		Picture	= "fumo.png",
		PictureBlendColor= '0x000000ff',	
		displayName		= _("Black Smoke"),
		
		attribute	=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 100,
			r  = 0,
			g  = 0,
			b  = 20,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "A29B_SMOKE-POD",
				file	= "A29B_SMOKE-POD";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_BLACK_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"A29B_SMOKE-POD", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-ORANGE-A29B}",	--"{SMOKE-ORANGE-MB339}",
		Picture	= "fumo.png",
		PictureBlendColor= '0xfc9600ff',		
		displayName		= _("Orange Smoke"),
		
		attribute		=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 180,
			r  = 255,
			g  = 108,
			b  = 0,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "smoke-pod",
				file	= "smoke_pod";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_ORANGE_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"smoke_pod", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{SMOKE-YELLOW-A29B}",
		Picture	= "fumo.png",
		PictureBlendColor= '0xffff00ff',		
		displayName		= _("Yellow Smoke"),
		
		attribute		=	{4,	15,	50,	WSTYPE_PLACEHOLDER},			
		Smoke  = {
			alpha = 180,
			r  = 255,
			g  = 218,
			b  = 0,
			dx = -1.455,
			dy = -0.062
		},
		
		shape_table_data = 
		{
			{
				name 	= "smoke-pod",
				file	= "smoke_pod";
				life	= 1;
				fire	= { 0, 1};
				username	= "SMOKE_YELLOW_A29B";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		Weight			= 1,
		Count 			= 1,
		Cx_pil			= 0.0,--0.001313754,
		Elements		={{
							ShapeName	=	"smoke_pod", 
							Position	=	{0,- 0.059317,0}, 
							DrawArgs	=	{[3] = {3,0.1}}
						}}
	}
)

declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{FLIR-STAR-SAFIRE-SHAPE}",
		attribute		= {4,	15,	44,	WSTYPE_PLACEHOLDER},			
		Weight			= 47.2 + 11.1 + 1.1 + 2.1, 
		Count 			= 1,
		Cx_pil			= 0.0005949,
		Picture			= "starsafire.png",
		PictureBlendColor= '0xffffffff',		
		displayName		= _("FLIR Star Safire Turret"),
		shape_table_data = 
		{
			{
				file	= "FLIR-STAR-SAFIRE";
				life	= 1;
				fire	= { 0, 1};
				username	= "FLIR-STAR-SAFIRE";
				index	= WSTYPE_PLACEHOLDER;
			},
		},
		
		Elements		={
			{
				ShapeName	=	"FLIR-STAR-SAFIRE", 
			}
		},
		Sensors	 = 
		{
			OPTIC  = {"FLIR Star Safire"},
		},
	}
)

-- The FLIR of the aircraft (by Pipo): declared as a rail with the AN/AAQ-28 as its load, as the pods on the
-- rail of the F-14. The stock is the one of the AN/AAQ-28, the model is ours. Needs the avSimplest.dll that
-- accepts a rail on the FLIR station. The entry above only registers the model, no pylon uses it. See FLIR_LASER.md
declare_loadout(
	{
		category		= CAT_PODS,
		CLSID			= "{FLIR-STAR-SAFIRE}",
		attribute		= {4,	4,	32,	111},
		wsTypeOfWeapon	= {4,	15,	44,	101},
		Weight			= 47.2 + 11.1 + 1.1 + 2.1,
		Count 			= 1,
		Cx_pil			= 0.0005949,
		Picture			= "starsafire.png",
		PictureBlendColor= '0xffffffff',
		displayName		= _("FLIR Star Safire Turret"),
		Elements		= { { ShapeName = "FLIR-STAR-SAFIRE", IsAdapter = true, } },
		Sensors			= { OPTIC  = {"FLIR Star Safire"}, },
	}
)
