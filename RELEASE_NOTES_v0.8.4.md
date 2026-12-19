# A-29B Super Tucano — Versão do Pipo (v0.8.4)

> **Project Identity:** This release is part of **A-29B Super Tucano — Versão do Pipo** (`peniku/a-29b-BR`), built upon the original community module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

## What's New in `v0.8.4`

### Flight Model (`bin/A29B_EFM.dll`)
- **Fixed stability-to-body moment rotation signs (#12):** Corrected the inverted sine terms in `compute_aerodynamics` (`Mx` and `My`), eliminating artificial adverse yaw during high-AoA rolls. Verified by unit test #5 and in-flight DCS 2.9 testing.
- **Added landing gear Weight-on-Wheels (WOW) interlock (#13):** `Gear Toggle` (`G`) and `Gear Up` are now blocked while any landing gear strut has weight on wheels; `Gear Down` remains always allowed. Verified by unit test #6 and in-sim DCS 2.9 testing.

### Cockpit Controls & Animations
- **3D Cockpit Stick fixed (#19):** Fixed the legacy SFM `{-100, 100}` input scale and inverted pitch/roll axes in `Cockpit/Scripts/mainpanel_init.lua`. `A29B_EFM.dll` now publishes `EFM_STICK_PITCH` and `EFM_STICK_ROLL` in `[-1, 1]` for full, smooth travel in the correct directions.
- **3D Cockpit Rudder & Brake Pedals animated (#18):** `A29B_EFM.dll` now publishes `EFM_RUDDER_PEDAL` in `[-1, 1]` alongside `LEFT_BRAKE_PEDAL` and `RIGHT_BRAKE_PEDAL`, restoring full 3D pedal movement in the cockpit.
- **Single-source-of-truth Gear & Flap levers (#14):** `A29B_EFM.dll` publishes `EFM_READY`, `EFM_GEAR_TARGET`, and `EFM_FLAPS_TARGET`. `Cockpit/Scripts/Systems/gear.lua` and `flaps.lua` now sync the 3D cockpit levers directly from the DLL at 50 Hz (automatically snapping the gear lever back to `DOWN` if WOW blocks retraction) and remove dead `nil` HOTAS branches.

### Weapons & External Systems
- **Pylon 3 vs. FLIR mutual exclusion (#8):** Added official DCS `forbidden` tables symmetrically between Pylon 3 (all bombs + centerline tank) and Pylon 6 (`{FLIR-STAR-SAFIRE}`) in `A-29B.lua`, preventing 3D clipping in the Mission Editor and Rearm/Refuel menu.
- **External lights PBR update (#10 — in progress):** Added DCS 2.9 `spotlight`/`omnilight` `lamp_prototypes.*` entries to `A-29B.lua` on the external light connectors (ground illumination active; daytime 3D bulb glow still being refined).

## Installation
1. Download **`A-29B-v0.8.4.zip`** below.
2. Remove any previous `A-29B` folder from `Saved Games\DCS\Mods\aircraft\` (or `Saved Games\DCS.openbeta\Mods\aircraft\`).
3. Extract `A-29B-v0.8.4.zip` into `Saved Games\DCS\Mods\aircraft\` so that `entry.lua` is located at `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`.

## Credits
- **Original Author:** Luiz Renault (`luizrenault/a-29b-community`)
- **Versão do Pipo Maintainer:** Pipo (`peniku/a-29b-BR`)
