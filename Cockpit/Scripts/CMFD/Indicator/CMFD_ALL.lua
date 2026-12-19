-- Sequential loader for all CMFD page subsets (Issue #15).
-- In DCS 2.9 MT, loading 19 page_subsets concurrently inside ccIndicator::initPages
-- triggers a C++ data race in CockpitBase.dll (fictional_value::operator= infinite loop
-- or ACCESS_VIOLATION in ccIndicatorPage::load). Loading all 19 subsets sequentially
-- in a single page_subset preserves 100% identical behavior with zero MT race condition.

local cmfd_page_path = LockOn_Options.script_path .. "CMFD/Indicator/"

dofile(cmfd_page_path .. "FULL_BASE.lua")
dofile(cmfd_page_path .. "CMFD_OFF.lua")
dofile(cmfd_page_path .. "CMFD_NOAUX.lua")
dofile(cmfd_page_path .. "CMFD_Menu1.lua")
dofile(cmfd_page_path .. "CMFD_Menu2.lua")
dofile(cmfd_page_path .. "CMFD_DTE.lua")
dofile(cmfd_page_path .. "CMFD_FLIR.lua")
dofile(cmfd_page_path .. "CMFD_DVR.lua")
dofile(cmfd_page_path .. "CMFD_CHECKLIST.lua")
dofile(cmfd_page_path .. "CMFD_PFL.lua")
dofile(cmfd_page_path .. "CMFD_BIT.lua")
dofile(cmfd_page_path .. "CMFD_NAV.lua")
dofile(cmfd_page_path .. "CMFD_HSD.lua")
dofile(cmfd_page_path .. "CMFD_HUD.lua")
dofile(cmfd_page_path .. "CMFD_SMS.lua")
dofile(cmfd_page_path .. "CMFD_EW.lua")
dofile(cmfd_page_path .. "CMFD_ADHSI.lua")
dofile(cmfd_page_path .. "CMFD_UFCP.lua")
dofile(cmfd_page_path .. "CMFD_EICAS.lua")
