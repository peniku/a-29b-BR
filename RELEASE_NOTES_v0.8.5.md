# A-29B Super Tucano — Versão do Pipo (v0.8.5)

> **Project Identity:** This release is part of **A-29B Super Tucano — Versão do Pipo** (`peniku/a-29b-BR`), built upon the original community module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

## What's New in `v0.8.5`

### HUD & Cockpit Systems
- **HUD Heading Box & Scale Clipping Fixed (#21, #11):** Lowered `HUD_Hdg_origin` (`95 -> 78`), `HUD_HdgScale_origin` (`97 -> 72`), and `HUD_HeadingScaleIndex` (`10 -> 7`) in `Cockpit/Scripts/HUD/Indicator/HUD_GRID.lua` so the heading box and heading scale sit cleanly inside the combiner glass with generous top margin, while keeping all conformal symbols (FPM, pitch ladder, CCIP/CCRP, targets) untouched at 1:1. Verified in DCS 2.9.
- **Missing Clickable Connectors Fixed + Emergency Gear Down Binding (#16):** Removed the two non-existent clickable entries (`PNT_851`, `PNT_861`) from `Cockpit/Scripts/clickabledata.lua` (eliminating both `ERROR COCKPITBASE: Wrong connector name` lines in `dcs.log`) and added **Landing Gear Emergency Down** bindings for keyboard (`LCtrl + LShift + G`) and joystick/HOTAS. Verified in DCS 2.9.

### External Lights
- **Daylight 3D Bulb HDR Boost (#10 — in progress):** Boosted the `selfIlluminationValue` peak floats in `Shapes/a-29b.EDM` for daylight visibility in DCS 2.9 HDR (`Landing`, `Taxi`, `Search` `-> 1200.0`; `Strobe` `-> 600.0`; `Nav Green/Red` `-> 250.0`), validated in `ModelViewer2.exe`.

### Documentation
- **Status & Rule Cleanup (#17):** Updated `COCKPIT_3D_TEXTURES.md` and `AGENTS.md` to reflect all verified fixes and mark the EDM `itype` rule as an unconfirmed precaution.

## Installation
1. Download **`A-29B-v0.8.5.zip`** below.
2. Remove any previous `A-29B` folder from `Saved Games\DCS\Mods\aircraft\` (or `Saved Games\DCS.openbeta\Mods\aircraft\`).
3. Extract `A-29B-v0.8.5.zip` into `Saved Games\DCS\Mods\aircraft\` so that `entry.lua` is located at `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`.

## Credits
- **Original Author:** Luiz Renault (`luizrenault/a-29b-community`)
- **Versão do Pipo Maintainer:** Pipo (`peniku/a-29b-BR`)
