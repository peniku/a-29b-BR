-- Sequential loader for HUD page subsets (Issue #15 — prevents DCS 2.9 MT initPages race condition).
local hud_page_path = LockOn_Options.script_path .. "HUD/Indicator/"
dofile(hud_page_path .. "HUD_BASE.lua")
dofile(hud_page_path .. "HUD_GRID.lua")
