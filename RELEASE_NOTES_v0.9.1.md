# A-29B Super Tucano by Pipo — Release Notes (`v0.9.1`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

---

## Highlights in `v0.9.1`

### 1. Autopilot Expansion (`NAV`, `APR` & `GS`)
- Enabled clickable cockpit buttons **`NAV` (`PNT_435`)**, **`APR` (`PNT_436`)**, and **`GS` (`PNT_437`)**.
- **`NAV` mode:** smoothly tracks the active UFCP / CMFD Fly-To waypoint bearing (`CMFD_NAV_FYT_DTK_BRG`).
- **`APR` & `GS` modes:** couple smoothly to tuned ILS localizer (`NAV_ILS_LOC_DEV`) and glideslope (`NAV_ILS_GS_DEV`) beams.

### 2. PT6A-68C Realism, Ground Reverse & Combat Damage (`bin/A29B_EFM.dll`)
- **Ground Propeller Reverse / Beta Pitch (`LAlt + R` / HOTAS bindable):** toggleable on the ground (`WOW > 0`) for short-field braking (`-3.5` to `-7.3 kN`, negative blade pitch), automatically disengaging if airborne.
- **Engine Thermal (`T5`/ITT) & Torque Limits:** triggers `ENG LMTS` cockpit warning above `98.5% TQ` or `845 °C`, with progressive power degradation if held continuously for `> 180 s`.
- **Combat Damage Integration (`ed_fm_on_damage`):** maps DCS damage cells (wings, ailerons, flaps, fin/rudder, stabilizer/elevator, engine) to asymmetric lift/roll, drag, control authority loss, and engine degradation; fully restored on ramp repair (`ed_fm_repair`).
- **Realistic Cold-Start Propeller Spin-Up:** progressive free-turbine ramp (`spool_tau = 7.5 s`, `np_tau = 3.2 s`), removed conflicting manual `arg 407` overwrite, and converted `ED_FM_PROPELLER_1_RPM` to `rad/s` for DCS `3ARG_PROC_BLUR`.
- **Clean PT6A-68C Exhaust (`A-29B.lua`):** set `smokiness_level = 0.0` on both nose exhaust nozzles, removing unrealistic white smoke streaks beside the propeller and canopy.

### 3. Cockpit Warnings & Built-in Kneeboard
- **Landing Gear Unsafe Warning + `BEEP SUPPRESS`:** triggers `LDG GEAR` when airborne with gear up, throttle `< 25%`, IAS `< 125 kt`, and RALT `< 500 m`; clickable `BEEP SUPPRESS` silences until gear down or throttle `>= 30%`.
- **Gear & Flaps Overspeed Notifications:** exceeding `Vlo`/`Vfe` (`> 175 KIAS`) displays an on-screen alert (`LANDING GEAR OVERSPEED — GEAR DAMAGED!` / `FLAPS OVERSPEED — FLAPS JAMMED!`) and illuminates **Master Warning** (`GEAR OVSPD` / `FLAPS OVSPD`) until acknowledged.
- **Built-in 3-Page Kneeboard (`RShift + K`):** automatically loaded from `Cockpit/Scripts/KNEEBOARD/pages/` (Checklists, V-Speeds/G-Limits/PT6A-68C Envelope, and Autopilot/Controls/Weapons Guide).

### 4. Cockpit 3D Overhaul (v9 → v10 → v11) & 4K Livery/PBR Fixes
- **Livery-Proof Inner Canopy Frame (v9):** decoupled interior canopy frame meshes (`40`/`42`) from exterior `a29b_01.bmp` onto dedicated material `A29B_frame_int` so external skins never recolor the inside of the cockpit arch.
- **Milky-White Backlit Gear Handle, Domed Lights & `LDG` T-Cap (v10 + v11):** off-white milky egg-shaped gear handle with panel-lit interior glow (`arg 201`) and red transit lamp (`arg 212`), larger domed green gear lights (`5.5 -> 8.7 mm`), and black T-cap on the `LDG` switch (`arg 938`).
- **Real 3D Bolted Sheet-Metal Plates & Hardware (v11):** separate 3D sheet-metal plates beside the legs, console tops, side walls, center pedestal, and seat with pressed recesses, realistic subtle misfit and real 2 mm panel gaps, **213 Phillips screws and 108 rivets**, rounded console edges, and painted fake black lines removed/faded.
- **4K EDA Livery & Pitch-Black Shadow Fix:** upgraded `Liveries/A-29B/EDA/a29b_01.dds` to `4096×4096` DXT5 (13 mipmaps) and regenerated `a29b_01` RoughMet maps (`EDA` 4K, base 4K, `USAFAFSOC` 2K) as DXT5 with full mipmap chains, eliminating pitch-black shaded fuselage sides under side sunlight.

---

## Installation
1. Download **`A-29B-v0.9.1.zip`** below.
2. Extract the `A-29B` folder into your DCS Saved Games directory:
   `Saved Games\DCS\Mods\aircraft\A-29B` (or `DCS.openbeta`).
3. Replace any previous version cleanly.

*Verified in DCS 2.9 MT (`bin/A29B_EFM.dll`, 9/9 physics unit tests PASS).*
