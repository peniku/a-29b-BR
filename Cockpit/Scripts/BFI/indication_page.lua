dofile(LockOn_Options.script_path.."BFI/definitions.lua")

dofile(LockOn_Options.script_path.."BFI/BFI_BRT_defs.lua")

-- REAR/BFI_page.lua has its own brightness
local BRIGHTNESS = "BFI_brightness"..(BFI_SEAT or "")
local BRT_STEP = "BFI_BRT_STEP"..(BFI_SEAT or "")

SetScale(METERS)

-- dofile(LockOn_Options.script_path.."Scripts/symbols.lua")

	-- IBM_NO_WRITECOLOR						= 0, -- element will be rendered only to stencil buffer
	-- IBM_REGULAR								= 1, -- regular work with write mask set to RGBA
	-- IBM_REGULAR_ADDITIVE_ALPHA				= 2, -- regular work with write mask set to RGBA , additive alpha for HUD 
	-- IBM_REGULAR_RGB_ONLY					= 3, -- regular work with write mask set to RGB (without alpha)
	-- IBM_REGULAR_RGB_ONLY_ADDITIVE_ALPHA		= 4, -- regular work with write mask set to RGB (without alpha) , additive alpha for HUD 
	-- IBM_ONLY_ALPHA							= 5, -- write mask set only for alpha

-- alignment options:
--"RightBottom"
--"LeftTop"
--"RightTop"
--"LeftCenter"
--"RightCenter"
--"CenterBottom"
--"CenterTop"
--"CenterCenter"
--"LeftBottom"
--[[
SetScale  have generalized form input value : 
SetScale(MILLYRADIANS)
SetScale(FOV)
SetScale(METERS)

in case of FOV , GetScale()  will return half width of your indicator 

MILLYRADIANS :  0.001 * viewDistance , where viewDistance is default distance from pilot eye to indicator projection plane

text_using_parameter
move_up_down_using_parameter
move_left_right_using_parameter
rotate_using_parameter
parameter_in_range

]]--
-------MATERIALS-------
-- materials = {}   
-- materials["WHITE"]  = {255, 255, 255, 255}
-- materials["GREEN"]   = {0, 255, 0, 255}
-- materials["YELLOW"]   = {243, 116, 13, 255}
-- materials["RED"]    = {255, 0, 0, 255}
-- materials["BLACK"]    = {0, 0, 0, 255}
-- materials["AMBER"]    = {255, 194, 0, 255}

-- local aspect       = GetAspect() -- GetHalfHeight()/GetHalfWidth()
local width  	   = 0.088
local height 	   = width * GetAspect()
local initpixelposx
local initpixelposy
local imagepixelsizex
local imagepixelsizey

--------------------------------------------------------------------------------------------------------------------------------------------Flight_Data

-- local Flight_Data_origin	         = CreateElement "ceSimple"
-- Flight_Data_origin.name 		     = "Flight_Data_origin"
-- Flight_Data_origin.init_pos        = {0,0}
-- Flight_Data_origin.element_params   = {
								-- "HDD002_Flight_Data",
										   -- } 
-- Flight_Data_origin.controllers 	   = {
								-- {"parameter_in_range",0,0.95,1.05},
								-- }
-- AddElement(Flight_Data_origin)

-- local Flight_Data_Back	    = CreateElement "ceTexPoly"
-- Flight_Data_Back.name 		= "Flight_Data_Back"
-- Flight_Data_Back.material   = "Flight_Data"   
-- Flight_Data_Back.vertices = {{-width, height},
					  -- { width, height},
					  -- { width,-height},
					  -- {-width,-height}}
-- Flight_Data_Back.indices			= default_box_indices	
-- Flight_Data_Back.tex_coords = {{0,0},{1,0},{1,1},{0,1}}
-- Flight_Data_Back.init_pos   = {0,0} 
-- Flight_Data_Back.element_params   = {
							-- "hdd_002_brightness",
						-- } 
-- Flight_Data_Back.controllers 	   = {
								-- BCont[1],BCont[2],BCont[3],BCont[4],BCont[5],BCont[6],BCont[7],BCont[8],BCont[9],BCont[10],
							-- }
-- Flight_Data_Back.blend_mode = blend_mode.IBM_REGULAR_RGB_ONLY
-- Flight_Data_Back.parent_element = Flight_Data_origin.name
-- AddElement(Flight_Data_Back)

--------------------------------------------------------------------------------------------------------------------------------------------Engine_Status

local fontHeight=GetHalfHeight()*0.25
local fontWidth=GetHalfWidth()*0.175
local fontSpacing=-fontWidth/2.0
local smallFontWidth=fontWidth*0.5
local smallFontHeight=fontHeight*0.5
local smallFontSpacing=-smallFontWidth*0.5



local BFI_origin          = CreateElement "ceMeshPoly"
BFI_origin.name 			= "BFI_origin"
BFI_origin.material			= "BFI_Base"
BFI_origin.primitivetype	= "triangles"
BFI_origin.init_pos   		= {0,0} 
BFI_origin.h_clip_relation 	= h_clip_relations.INCREASE_IF_LEVEL -- this element will sit on level(.level + 1)
BFI_origin.level			= DISPLAY_DEFAULT_LEVEL
BFI_origin.isvisible      	= false -- IMPORTANT: do not show this MeshPoly, used as mask poly
BFI_origin.vertices 		= {{-GetHalfWidth(), GetHalfHeight()}, { GetHalfWidth(), GetHalfHeight()}, { GetHalfWidth(),-GetHalfHeight()}, {-GetHalfWidth(),-GetHalfHeight()}}
BFI_origin.indices			= default_box_indices	
BFI_origin.element_params  = {BRIGHTNESS, "ELEC_EMERGENCY_RESERVE_OK"} 
BFI_origin.controllers 	 = 	{
								{"opacity_using_parameter", 0},
								{"parameter_compare_with_number",1,1}
							}
BFI_origin.use_mipfilter    = true
Add(BFI_origin)


-- local BFI_origin	         		 = CreateElement "ceSimple"
-- BFI_origin.name 		     = "BFI_origin"
-- BFI_origin.init_pos        = {0,0}
-- BFI_origin.element_params  = {"BFI",} 
-- BFI_origin.controllers 	 = {
-- 											{"parameter_in_range",0,0.95,1.05},
-- 									   }
-- AddElement(BFI_origin)

local left=GetHalfWidth()
local top=GetHalfHeight()


local BFI_Horiz_origin          = CreateElement "ceMeshPoly"
BFI_Horiz_origin.name 			= "BFI_Horiz_origin"
BFI_Horiz_origin.init_pos   	= {-0.067*GetHalfWidth(),0} -- centre of the attitude window
BFI_Horiz_origin.element_params  = {"BFI","BFI_ROLL"} 
BFI_Horiz_origin.controllers 	 = {{"parameter_in_range",0,0.95,1.05},{"rotate_using_parameter",1, 1 }}
BFI_Horiz_origin.parent_element 	= "BFI_origin"
BFI_Horiz_origin.level			= DISPLAY_DEFAULT_LEVEL+1
BFI_Horiz_origin.h_clip_relation  = h_clip_relations.COMPARE
BFI_Horiz_origin.use_mipfilter    = true

Add(BFI_Horiz_origin)


for step = 0, BFI_BRT_STEPS do		-- opaque, one for each step of BRT
	local BFIhorizon	    	= CreateElement "ceTexPoly"
	BFIhorizon.name 			= "BFIhorizon_"..step
	BFIhorizon.material   		= bfi_dimmed_material("BFI_Horizon", step)
	BFIhorizon.vertices 		= {{-1.5*GetHalfWidth(), 5*GetHalfHeight()}, { 1.5*GetHalfWidth(), 5*GetHalfHeight()}, { 1.5*GetHalfWidth(),-5*GetHalfHeight()}, {-1.5*GetHalfWidth(),-5*GetHalfHeight()}}
	BFIhorizon.indices			= default_box_indices	
	BFIhorizon.tex_coords 		= {{0,0},{1,0},{1,1},{0,1}}
	BFIhorizon.init_pos   		= {0,0} 
	-- BFIhorizon.blend_mode 		= blend_mode.IBM_NO_WRITECOLOR
	BFIhorizon.parent_element 	= "BFI_Horiz_origin"
	BFIhorizon.element_params 	= {BRT_STEP, "BFI_PITCH"}
	BFIhorizon.controllers 		= {{"parameter_compare_with_number", 0, step}, {"move_up_down_using_parameter",1,-0.0291910*GetHalfHeight()*180/math.pi}}
	BFIhorizon.use_mipfilter    = true
	BFIhorizon.additive_alpha   = true
	BFIhorizon.h_clip_relation = h_clip_relations.COMPARE
	BFIhorizon.level			= DISPLAY_DEFAULT_LEVEL+1
	-- BFIhorizon.blend_mode 		= blend_mode.IBM_REGULAR
	BFIhorizon.collimated 		= true
	Add(BFIhorizon)
end

local BFIbank	    	= CreateElement "ceTexPoly"
BFIbank.name 			= "BFIbank"
BFIbank.material   		= "BFI_Bank"   
BFIbank.vertices 		= {{-GetHalfWidth(), GetHalfHeight()}, { GetHalfWidth(), GetHalfHeight()}, { GetHalfWidth(),-GetHalfHeight()}, {-GetHalfWidth(),-GetHalfHeight()}}
BFIbank.indices			= default_box_indices	
BFIbank.tex_coords 		= {{0,0},{1,0},{1,1},{0,1}}
BFIbank.init_pos   		= {0,0} 
-- BFIbank.blend_mode 		= blend_mode.IBM_REGULAR_RGB_ONLY
BFIbank.parent_element 	= "BFI_Horiz_origin"
BFIbank.level			= DISPLAY_DEFAULT_LEVEL
BFIbank.element_params 	= {BRIGHTNESS}
BFIbank.controllers 		= {{"opacity_using_parameter", 0}}
BFIbank.use_mipfilter    = true
Add(BFIbank)


local HDD001_PFD	    = CreateElement "ceTexPoly"
HDD001_PFD.name 		= "BFIbase"
HDD001_PFD.material   = "BFI_Back"   
HDD001_PFD.vertices = {{-left, top},
					  { left, top},
					  { left,-top},
					  {-left,-top}}
HDD001_PFD.indices			= default_box_indices	
HDD001_PFD.tex_coords = {{0,0},{1,0},{1,1},{0,1}}
HDD001_PFD.init_pos   = {0,0} 
-- HDD001_PFD.blend_mode = blend_mode.IBM_REGULAR_RGB_ONLY
HDD001_PFD.level			= DISPLAY_DEFAULT_LEVEL
HDD001_PFD.h_clip_relation  = h_clip_relations.REWRITE_LEVEL
HDD001_PFD.parent_element = "BFI_origin"
HDD001_PFD.element_params 	= {BRIGHTNESS}
--HDD001_PFD.controllers 		= {{"opacity_using_parameter", 0}}
HDD001_PFD.use_mipfilter    = true
Add(HDD001_PFD)

-- Moving airspeed and altitude tapes. Drawn over the black side bands and under the fixed symbols,
-- which hide them on the top and bottom strips and behind the read-out boxes.
local tapeStep = 0.33361*GetHalfHeight()	-- one label step (20 kt / 200 ft)
local tapeHalf = 4*tapeStep

local function Add_BFI_Tape(name, material, x0, x1, ofs)
	local tape				= CreateElement "ceTexPoly"
	tape.name				= name
	tape.material			= material
	tape.vertices			= {{x0, tapeHalf}, {x1, tapeHalf}, {x1,-tapeHalf}, {x0,-tapeHalf}}
	tape.indices			= default_box_indices
	tape.tex_coords			= {{0,0},{1,0},{1,1},{0,1}}
	tape.init_pos			= {0,0}
	tape.parent_element		= "BFI_origin"
	tape.element_params		= {BRIGHTNESS, ofs}
	tape.controllers		= {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1,-tapeStep}}
	tape.level				= DISPLAY_DEFAULT_LEVEL
	tape.h_clip_relation	= h_clip_relations.COMPARE
	tape.use_mipfilter		= true
	Add(tape)
end

local function Add_BFI_Tape_Labels(prefix, x, height, width)
	for i = 1, 7 do
		local label				= CreateElement "ceStringPoly"
		label.name				= prefix.."_LABEL_"..i
		label.material			= "font_Arial_white"
		label.alignment			= "RightCenter"
		label.formats			= {"%.0f"}
		label.stringdefs		= {height, width, -width/2.0, 0}
		label.init_pos			= {x - width/2.0, (i-3)*tapeStep}
		label.parent_element	= "BFI_origin"
		label.element_params	= {BRIGHTNESS, prefix.."_L"..i, prefix.."_OFS"}
		label.controllers		= {
			{"opacity_using_parameter",0},
			{"text_using_parameter",1,0},
			{"parameter_in_range",1,-0.5,99999},
			{"move_up_down_using_parameter",2,-tapeStep},
		}
		label.level				= DISPLAY_DEFAULT_LEVEL
		label.h_clip_relation	= h_clip_relations.COMPARE
		label.use_mipfilter		= true
		label.additive_alpha	= true
		label.collimated		= false
		Add(label)
	end
end

Add_BFI_Tape("BFI_IAS_TAPE", "BFI_Ias", -0.7808*GetHalfWidth(), -0.6782*GetHalfWidth(), "BFI_IAS_OFS")
Add_BFI_Tape("BFI_ALT_TAPE", "BFI_Alt",  0.5442*GetHalfWidth(),  0.6467*GetHalfWidth(), "BFI_ALT_OFS")
Add_BFI_Tape_Labels("BFI_IAS", -0.79*GetHalfWidth(), GetHalfHeight()*0.15, GetHalfWidth()*0.105)
Add_BFI_Tape_Labels("BFI_ALT",  0.98*GetHalfWidth(), GetHalfHeight()*0.15, GetHalfWidth()*0.105)

for step = 0, BFI_BRT_STEPS do		-- opaque, one for each step of BRT
	HDD001_PFD	    = CreateElement "ceTexPoly"
	HDD001_PFD.name 		= "BFIbackground_"..step
	HDD001_PFD.material   = bfi_dimmed_material("BFI_Background", step)   
	HDD001_PFD.vertices = {{-left, top},
						  { left, top},
						  { left,-top},
						  {-left,-top}}
	HDD001_PFD.indices			= default_box_indices	
	HDD001_PFD.tex_coords = {{0,0},{1,0},{1,1},{0,1}}
	HDD001_PFD.init_pos   = {0,0} 
	-- HDD001_PFD.blend_mode = blend_mode.IBM_REGULAR_RGB_ONLY
	HDD001_PFD.level			= DISPLAY_DEFAULT_LEVEL
	HDD001_PFD.h_clip_relation  = h_clip_relations.REWRITE_LEVEL
	HDD001_PFD.parent_element = "BFI_origin"
	HDD001_PFD.element_params 	= {BRT_STEP}
	HDD001_PFD.controllers 		= {{"parameter_compare_with_number", 0, step}}
	HDD001_PFD.use_mipfilter    = true
	Add(HDD001_PFD)
end

Add_Object_Text_(hPa, "hPa", BFI_origin.name,
					"font_Arial_green",--objectmaterial
					"RightCenter",--objectalignment
					{"hPa"},--format_value
					{smallFontHeight,smallFontWidth,  smallFontSpacing, 0},--stringdefs_value
					GetHalfWidth(),--initpixelposx
					GetHalfHeight()-fontHeight*0.5-(fontHeight-smallFontHeight)/4.0,--initpixelposy
					{--params
						BRIGHTNESS,
						"",
					},
					{--controllers
						{"opacity_using_parameter",0},
						{"text_using_parameter",1,0},
					}
				)
Add_Object_Text_(hPaValue, "hPaValue", BFI_origin.name,
				"font_Arial_green",--objectmaterial
				"RightCenter",--objectalignment
				{"%04.0f"},--format_value
				{fontHeight,fontWidth,  fontSpacing, 0},--stringdefs_value
				GetHalfWidth()-(smallFontWidth+smallFontSpacing)*3.5,--initpixelposx
				GetHalfHeight()-fontHeight*0.5,--initpixelposy
			{--params
					BRIGHTNESS,
					"BFI_MB",
				},
				{--controllers
					{"opacity_using_parameter",0},
					{"text_using_parameter",1,0},
				}
			)

Add_Object_Text_(hdg, "hdg", BFI_origin.name,
		"font_Arial_red",--objectmaterial
		"CenterCenter",--objectalignment
		{"HDG"},--format_value
		{fontHeight,fontWidth,  fontSpacing, 0},--stringdefs_value
		0,--initpixelposx
		GetHalfHeight()-fontHeight*0.5,--initpixelposy
		{--params
			BRIGHTNESS,
			"",
		},
		{--controllers
			{"opacity_using_parameter",0},
			{"text_using_parameter",1,0},
		}
	)


Add_Object_Text_(IAS, "IAS", BFI_origin.name,
"font_Bold_Arial_white",--objectmaterial
"RightCenter",--objectalignment
{"%03.0f"},--format_value
{fontHeight*0.8,fontWidth*0.8,  fontSpacing*0.8, 0},--stringdefs_value
-0.70*GetHalfWidth(),--initpixelposx
0,--initpixelposy
{--params
	BRIGHTNESS,
	"IAS",
},
{--controllers
	{"opacity_using_parameter",0},
	{"text_using_parameter",1,0},
}
)

Add_Object_Text_(ALT, "ALT", BFI_origin.name,
"font_Bold_Arial_white",--objectmaterial
"RightCenter",--objectalignment
{"%04.0f"},--format_value
{fontHeight*0.7,fontWidth*0.7,  fontSpacing*0.7, 0},--stringdefs_value
GetHalfWidth(),--initpixelposx
0,--initpixelposy
{--params
	BRIGHTNESS,
	"ALT",
},
{--controllers
	{"opacity_using_parameter",0},
	{"text_using_parameter",1,0},
}
)





