-- Rear backup instrument: repeats the front one, with a brightness of its own
dofile(LockOn_Options.script_path.."functions.lua")
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
dofile(LockOn_Options.script_path.."BFI/materials.lua")

indicator_type = indicator_types.COMMON
purposes       = {render_purpose.GENERAL}
page_subsets   = {[1] = LockOn_Options.script_path.."REAR/BFI_page.lua"}   -- a single one (Issue #15)
pages          = {[1] = {1}}
init_pageID    = 1
