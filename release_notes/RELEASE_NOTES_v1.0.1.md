# A-29B Super Tucano by Pipo — Release Notes (`v1.0.1`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.0.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.0.0) and earlier.

---

## Highlights in `v1.0.1` — Cockpit v12 Canopy Bow & Interior Hardware Rebuild ([#28](https://github.com/peniku/a-29b-BR/issues/28))

### 1. Rebuilt 3-Step Movable Canopy Bow & Rigid Side Rails (`Cockpit/Shape/Cockpit_A-29B.EDM`)
- **Bound to the movable canopy (`arg 26`):** the rebuilt front bow, side rails, rearview mirrors, standby compass, and wire harness all open rigidly with the canopy (`0.000 mm` drift against the rear canopy across the entire travel).
- **Rigid steel geometry:** flat-faced side rails (`0.0 mm` deviation along the straight run) with rounded edges, a continuous outer fin ("aba") tapering smoothly from rail to rail through the elbows, and a clean rear splice at `Y = 0.015`.
- **Windshield seam & side fairing:** follows the measured straight rear edge of the fixed windshield post (`M40`) within `±0.5 mm`, paired with a straight, slim tapered side fairing cone.
- **Color & finish:** matched to the original interior frame tone (`RGB 134, 144, 150`) with dedicated 2K PBR textures (`Textures/a29b_canopy_v12.png`, `_RoughMet.png`, `_lm.png`), bevelled small parts, and zero z-fighting.

### 2. Symmetric Clickable Rearview Mirrors
- Rebuilt both mirrors with symmetric curved profiles, thin rubber bezels, and 2-screw chamfered side brackets.
- Fixed mirror face winding so both left and right mirrors render properly in DCS, and relocated clickable connectors directly onto the new mirror glass.

### 3. Functional 360° Backlit Standby Magnetic Compass (`arg 757`)
- Two-part 360° magnetic compass card (`controllers.base_gauge_MagneticHeading`) rotating inside a matte-black housing with recessed spherical glass, fixed white lubber line, visor hood, night backlight, and diagonal-bolted metal bracket.
- Removed the legacy square compass box and old rail lamps.

### 4. Embraer Wire Harness & Side-Rail Interior Details
- **Right-side Embraer wire harness (`arg 758`):** twin blue heat-shrink connectors, off-white zip-ties, curved black cables with printed MIL-SPEC yellow markers (`W001-0875-22`, `SP1P25`, `SP1P26`), C-clamp, and subtle vertical-G flex (`controllers.base_gauge_VerticalAcceleration`).
- **Side-rail hardware:** twin articulated utility spotlights, right-side lock box with hazard placard and stainless pushrod, left-side lock track, canopy breaker grip, left groove cable, and rounded tubular left grab handle.

---

## Known minor items
- A `~6 mm` groove remains at the outer corner of the seam below the side fairing (`z < 0.55`) from the bevel of the original fixed windshield post (`M40`).
- Front glass edges sit up to `2 mm` inside the bow at the rails.
- The exterior cockpit hull pokes up to `19 mm` into the outer rail near `Y = 0.60–0.62`.

---

## Installation
1. Download **`A-29B-v1.0.1.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into your DCS Saved Games directory:
   `Saved Games\DCS\Mods\aircraft\A-29B`.

*Verified with mesh fold checks (0 crease edges), EDM patch self-checks (`ALL_EDM_SELF_CHECKS_PASSED`), DCS `ModelViewer2.exe`, and in-game testing in DCS World 2.9 MT.*
