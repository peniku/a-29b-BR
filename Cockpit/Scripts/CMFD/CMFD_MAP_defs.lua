-- Map of the HSD and ADHSI pages. Shared by Systems/CMFD/map.lua, Indicator/CMFD_MAP.lua and Indicator/CMFD_ADHSI.lua.
-- Screen units: 1 is half the width of the CMFD.
CMFD_MAP = {
    LINES = 320,            -- shared by all the circles of one CMFD
    CIRCLES = 21,
    WAYPOINTS = 24,

    LEGS = 79,              -- lines of the route on the HSD: waypoints 00 to 79

    HSD_ROSE = 0.42,                            -- compass rose of the HSD: the map goes past it, to the limits of the page
    HSD_DEP_Y = -0.16, HSD_DEP_RADIUS = 1.26,   -- centre of the HSD and size of the selected range. Depressed: more of what is ahead, rose at 1/3 of the range
    HSD_CTR_Y = 0.29, HSD_CTR_RADIUS = 0.98,    -- centred: the same in all directions
    HSD_SIDE = 0.98, HSD_TOP = 1.28, HSD_BOTTOM = -0.70,        -- limits of the map: page and line above the data
    SPLIT_Y = -0.61, SPLIT_RADIUS = 0.445,      -- lower half of the ADHSI
    HSI_Y = 0, HSI_RADIUS = 0.68,               -- full page
    ADHSI_EDGE = 1.42,                          -- in radii: keeps the map below the dividing line
}

ADHSI_VIEW_IDS = {SPLIT = 0, ADI = 1, HSI = 2}
