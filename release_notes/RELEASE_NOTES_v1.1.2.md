# A-29B Super Tucano by Pipo — Release Notes (`v1.1.2`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.1.1`](https://github.com/peniku/a-29b-BR/releases/tag/v1.1.1) and earlier.

## Highlights

### Working Landing Gear Struts ([#7](https://github.com/peniku/a-29b-BR/issues/7))
- **Problem:** the struts were rigid and the aircraft shook and bounced on touchdown.
- **Cause:** the gear settings in `FM/config.lua` were not part of the table given to the flight model. The values were also close to those of a much heavier aircraft.
- **Fix:** the settings are now connected, with new springs and damping for about `3,900 kg`. Strut travel is `15 cm`, the same as in the 3D model.

### Wheel Brakes
- The wheel diameters had been entered as radii. The radii are now correct (`0.2815 m` main, `0.2165 m` nose).
- Brake torque was recalculated for them (`4,800 -> 2,400 N·m` per wheel), keeping the target of about `0.45 G`. The progressive pedal curve is unchanged.

### Right Main Wheel Animation
- The right main wheel turned at half the correct speed. `A29B_EFM.dll` was rebuilt with the real wheel radius.

## Known minor items
- Carried over from `v1.1.0`: a small groove at the outer corner of the windshield seam below the side fairing, and the exterior hull slightly overlapping the outer rail near the front elbow.

## Installation
1. Download **`A-29B-v1.1.2.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*Tested and approved in DCS World by the owner. All 18 offline flight model checks passed.*
