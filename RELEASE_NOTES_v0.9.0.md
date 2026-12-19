# A-29B Super Tucano by Pipo — v0.9.0

> **Project Identity:** This release is part of **A-29B Super Tucano by Pipo** (`peniku/a-29b-BR`), built upon the original community module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

## Highlights in `v0.9.0`

### Flight Model (`bin/A29B_EFM.dll`) & Performance Calibration
- **PT6A-68C Thrust & Takeoff Roll Calibration (#7):** Replaced the flat low-speed thrust cap with a smooth momentum-theory induced velocity curve (`~16.1 kN` static thrust, `T/W ~ 0.42`), delivering realistic takeoff acceleration while preserving stall/vertical-climb behavior with zero hover.
- **35,000 ft Service Ceiling & 320 KTAS Clean Envelope (#7):** Tuned altitude power lapse (`109 fpm` max RoC at `35,000 ft`) and clean `CD0 = 0.0218` (`318.8 KTAS` clean at `10,000 ft`).
- **External Stores Parasite Drag (#7):** Added `cd_stores` proportional to payload weight above clean aircraft mass (up to `+0.014 CD0` / `~50 kt` penalty on heavy combat loads).
- **Takeoff Spiraling Slipstream (#7):** Added realistic low-speed left-yaw tendency at high power (`+My`), requiring gentle right rudder on the takeoff roll.
- **Realistic Structural Limits & Progressive Buffet (#7):**
  - Clean `+7.0 / -3.5 G` (loaded `>300 kg` stores: `+5.5 / -2.5 G`) with progressive warning buffet above limit and wing structural failure at `1.35x` sustained (`>0.35s`).
  - `Vne` flutter buffet above `340 KCAS` and wing failure above `385 KCAS` (`>1.5s`).
  - `Vfe` / `Vlo` warning above `150 KCAS` and flap/gear overspeed jam/damage above `175 KCAS` (respects immortal mode; resets on repair).
- **Right Main Wheel Rotation Fixed (`arg 103`):** Integrated ground-speed wheel phase in `A29B_EFM.cpp` with smooth airborne spin-down.
- **Propeller Blur Halo Fixed:** `ED_FM_PROPELLER_1_PITCH` now returns radians (`DEG2RAD`) for DCS `3ARG_PROC_BLUR`, eliminating the oversized translucent halo at high throttle.

### Autopilot
- **Functional HDG Hold (`PNT_432`):** Enabled the clickable **AP Heading** button in `clickabledata.lua` and wired `AP_HDG_ERR` (`ADHSI_HDG_SEL` vs. `get_avionics_hdg()`) from `autopilot.lua` to `A29B_EFM.cpp`, banking smoothly up to `±25°` along the shortest turn (works standalone or combined with `ALT`).
- **Smooth `ALT` / `HDG` / `RP` Engagement:** Added rate-limited AP servo filters and softened altitude-capture gains to eliminate abrupt pitch jerks on engagement.

### Stability, Cockpit 3D, Screens & Lights (included since `v0.8.5`)
- **DCS 2.9 MT `Spawn Objects` Hang Fix (#15):** Serialized `CMFD`, `HUD`, and `UFCP` `page_subsets` to eliminate the multi-threaded race condition in `ccIndicator::initPages`.
- **Cockpit 3D & Textures (#3, #6, #20):** New 3D stick grip, pedal linkage, open pedal windows, recessed floor plates, metal `PROP` switch, FAB `FS 36231` front panel PBR, high-contrast VSI dial, CMFD glass, LCD backlight, and softer symbology.
- **External Lights (#10):** Bypassed G-buffer emissive clamp for Landing, Taxi, Nav, Strobe, and Search lamps.

## Installation
1. Download **`A-29B-v0.9.0.zip`** below.
2. Remove any previous `A-29B` folder from `Saved Games\DCS\Mods\aircraft\` (or `Saved Games\DCS.openbeta\Mods\aircraft\`).
3. Extract `A-29B-v0.9.0.zip` into `Saved Games\DCS\Mods\aircraft\` so that `entry.lua` is located at `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`.

## Credits
- **Original Author:** Luiz Renault (`luizrenault/a-29b-community`)
- **A-29B Super Tucano by Pipo Maintainer:** Pipo (`peniku/a-29b-BR`)
