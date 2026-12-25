-- Sequential loader for all CMFD page subsets (Issue #15).
-- In DCS 2.9 MT, loading 19 page_subsets concurrently inside ccIndicator::initPages
-- triggers a C++ data race in CockpitBase.dll (fictional_value::operator= infinite loop
-- or ACCESS_VIOLATION in ccIndicatorPage::load). Loading all 19 subsets sequentially
-- in a single page_subset preserves 100% identical behavior with zero MT race condition.
--
-- IMPORTANT: Reset indicator globals before each sub-page so default_parent /
-- default_controllers / default_material never leak from one page into the next!
-- All the pages share one list of names: a name used as parent_element must not repeat in another page,
-- or the children go to the wrong page.

local cmfd_page_path = LockOn_Options.script_path .. "CMFD/Indicator/"

local function load_cmfd_page(filename)
    DEFAULT_LEVEL          = nil
    default_parent         = nil
    default_material       = nil
    default_element_params = nil
    default_controllers    = nil
    additive_alpha         = nil
    collimated             = nil
    stroke_font            = nil
    stroke_material        = nil
    stroke_thickness       = nil
    stroke_fuzziness       = nil
    object                 = nil
    mesh_poly              = nil
    dofile(cmfd_page_path .. filename)
end

load_cmfd_page("FULL_BASE.lua")
load_cmfd_page("CMFD_OFF.lua")
load_cmfd_page("CMFD_NOAUX.lua")
load_cmfd_page("CMFD_Menu1.lua")
load_cmfd_page("CMFD_Menu2.lua")
load_cmfd_page("CMFD_DTE.lua")
load_cmfd_page("CMFD_FLIR.lua")
load_cmfd_page("CMFD_DVR.lua")
load_cmfd_page("CMFD_CHECKLIST.lua")
load_cmfd_page("CMFD_PFL.lua")
load_cmfd_page("CMFD_BIT.lua")
load_cmfd_page("CMFD_NAV.lua")
load_cmfd_page("CMFD_HSD.lua")
load_cmfd_page("CMFD_HUD.lua")
load_cmfd_page("CMFD_SMS.lua")
load_cmfd_page("CMFD_EW.lua")
load_cmfd_page("CMFD_UFCP.lua")
load_cmfd_page("CMFD_EICAS.lua")
load_cmfd_page("CMFD_ADHSI.lua")
load_cmfd_page("CMFD_MAP.lua")
