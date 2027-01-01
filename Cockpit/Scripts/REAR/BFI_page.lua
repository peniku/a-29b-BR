dofile(LockOn_Options.script_path.."REAR/page_tools.lua")
rear_page_begin()
dofile(LockOn_Options.script_path.."BFI/definitions.lua")

-- Same background as BFI/base_page.lua, but in metres: that page uses another scale and could not share this page
SetScale(METERS)
local HALF = 0.025      -- m, from CENTER_BFI_PNT to RIGHT_BFI_PNT
local width, height = HALF, HALF * GetAspect()
local back = CreateElement "ceMeshPoly"
back.name            = "rear_bfi_back"
back.material        = MakeMaterial(nil, {0, 0, 0, 255})
back.vertices        = {{-width, height}, {width, height}, {width, -height}, {-width, -height}}
back.indices         = {0, 1, 2, 0, 2, 3}
back.element_params  = {"DC"}
back.controllers     = {{"parameter_in_range", 0, 22, 28.05}}
back.level           = DISPLAY_DEFAULT_LEVEL
back.h_clip_relation = h_clip_relations.REWRITE_LEVEL
back.blend_mode      = blend_mode.IBM_NO_WRITECOLOR
back.isvisible       = true
Add(back)

BFI_SEAT = "_REAR"      -- its own brightness
dofile(LockOn_Options.script_path.."BFI/indication_page.lua")
rear_page_end()
