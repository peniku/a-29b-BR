-- Map of the HSD and ADHSI pages. Shared by Systems/CMFD/map.lua, Indicator/CMFD_MAP.lua and Indicator/CMFD_ADHSI.lua.
-- Screen units: 1 is half the width of the CMFD.
CMFD_MAP = {
    LINES = 320,            -- shared by all the circles of one CMFD
    CIRCLES = 21,
    WAYPOINTS = 24,

    HSD_DEP_Y = -0.33, HSD_CTR_Y = 0,           -- centre of the HSD: depressed or centred
    HSD_RADIUS = 0.3, HSD_EDGE = 0.95,
    HSD_BOTTOM = -0.71,                         -- line above the message area
    SPLIT_Y = -0.61, SPLIT_RADIUS = 0.445,      -- lower half of the ADHSI
    HSI_Y = 0, HSI_RADIUS = 0.68,               -- full page
    ADHSI_EDGE = 1.42,                          -- in radii: keeps the map below the dividing line
}

ADHSI_VIEW_IDS = {SPLIT = 0, ADI = 1, HSI = 2}
