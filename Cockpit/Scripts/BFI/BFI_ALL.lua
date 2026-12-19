-- Sequential loader for BFI page subsets (Issue #15 — prevents DCS 2.9 MT initPages race condition).
dofile(LockOn_Options.script_path .. "BFI/base_page.lua")
dofile(LockOn_Options.script_path .. "BFI/indication_page.lua")
