-- BRT and SYM rockers of the CMFDs: the systems side (Systems/cmfds.lua), the materials and the pages use these values.
CMFD_BRT_STEPS = 10                 -- steps of BRT from maximum to minimum
CMFD_SYM_STEPS = 6                  -- steps of SYM from maximum to minimum
CMFD_DIM_STEP  = 0.6                -- light left after each step
CMFD_SYMBOLS_AT_MIN_BRT = 0.06      -- light of the symbols with BRT at minimum and SYM at maximum: faint, but legible

-- Large areas (background, sky, ground) must stay opaque: a transparent one lets the lit surface of the display show through it,
-- and the screen gets paler when it should get darker. So each one is drawn once for each step of BRT, in a darker colour.
-- The materials are <material>_<step> (CMFD/materials.lua).
CMFD_DIMMED_MATERIALS = {"cmfd_tex_lcd", "cmfd_mesh_sky", "cmfd_mesh_gnd"}

function cmfd_dimmed_material(material, step)
    return step == 0 and material or material .. "_" .. step
end
