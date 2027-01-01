-- BRT button of the BFI: the systems side (Systems/externalanimations.lua), the materials and the page use these values.
BFI_BRT_STEPS = 9           -- steps from maximum to minimum; one more click goes back to maximum
BFI_MIN_LIGHT = 0.06        -- light at minimum: faint, but legible

function bfi_light(step)
    return BFI_MIN_LIGHT ^ (step / BFI_BRT_STEPS)
end

-- Large areas must stay opaque: a transparent one lets the lit surface of the display show through it, and the sky and the ground
-- turn grey. So each one is drawn once for each step, in a darker colour. The materials are <material>_<step> (materials.lua).
BFI_DIMMED_MATERIALS = {"BFI_Horizon", "BFI_Background"}

function bfi_dimmed_material(material, step)
    return step == 0 and material or material .. "_" .. step
end
