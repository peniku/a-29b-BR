-- Digital clock indicator, drawn on the CENTER_CLK / DOWN_CLK / RIGHT_CLK connectors
dofile(LockOn_Options.common_script_path.."devices_defs.lua")

indicator_type = indicator_types.COMMON
purposes       = {render_purpose.GENERAL}

-- Single page_subset on purpose: parallel subsets hang DCS 2.9 MT (Issue #15)
page_subsets = {
    [1] = LockOn_Options.script_path.."CLOCK/page.lua",
}
pages = {
    [1] = {1},
}
init_pageID = 1
