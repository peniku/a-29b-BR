-- Sequential loader for UFCP page subsets (Issue #15 — prevents DCS 2.9 MT initPages race condition).
local ufcp_page_path = LockOn_Options.script_path .. "UFCP/Indicator/"
dofile(ufcp_page_path .. "UFCP_BASE.lua")
dofile(ufcp_page_path .. "UFCP_MAIN.lua")
dofile(ufcp_page_path .. "UFCP_OFF.lua")
