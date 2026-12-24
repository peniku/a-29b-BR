# A-29B Super Tucano by Pipo — Release Notes (`v1.1.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.0.2`](https://github.com/peniku/a-29b-BR/releases/tag/v1.0.2) and earlier.

## Highlights

### Cockpit v13 — Throttle, Left Console, Floor Wear & Gear Lamps 3D/PBR Overhaul
- **Embraer A-29B L-Head Throttle & Quadrant:**
  - Sculpted rounded L-head throttle grip with a seamless cylindrical satin-black PBR finish, screwed inboard switch faceplate, and all 8 animated HOTAS controls (`args 32, 40, 60, 61, 63, 90, 100, 300`).
  - Heavy CNC billet throttle mount with Allen clamp bolts, stainless torsion return spring, zero-twist braided HOTAS wire loom entering a pleated rubber accordion gaiter, ribbed red idle/cutoff trigger (`arg 50`), stepped stainless detent guide, weathered slate graduation deck (`MAX / IDLE / ST / CUT OFF`, `FRICTION`, `FLAP UP / DN`), scalloped matte friction wheel, and dark-slate chamfered Flaps wedge (`arg 912`).
- **Left Console 3D Overhaul:**
  - 17 animated chrome lathe-revolved toggle switches with hex locknuts aligned to panel normals (preserving the v10 `LDG` T-cap on `arg 938`), dual-tone red + yellow/black hazard MIL-SPEC `FUEL / HYDR / BLEED SHUTOFF` guard (`arg 871`), and coiled black ICS cable.
- **Centered Smooth `SALVO` Button (`arg 811`):**
  - 48-segment machined guard collar, dark base bushing, and 40-segment concave red pushbutton aligned dead-center (`+6.05 mm` Z correction) on the hazard faceplate.
- **3 MIL-SPEC Green Landing Gear Indicator Lamps (`args 209–211`):**
  - Refined `7.8 mm` housing with 32-flute knurled dark barrels, non-glowing gunmetal `DIM → / PRESS TO TEST` engraved bezels, and recessed concave emerald glass lenses with unique micro-scratch orientations that illuminate bright green only inside the glass lens.
- **Operational Cockpit Weathering:**
  - F-5E-inspired operational patina, crevice grime, and subtle edge wear on cockpit side plates (`a29b_plates_v13`).
  - Dedicated 2K PBR black rubber combat-boot heel-scuff wear, fine grit scratches, and subtle bare-aluminum rub tracks on both left and right perforated rudder floor plates.

### Canopy Arch, Glass Seam & Side-Rail Hardware Polish ([#28](https://github.com/peniku/a-29b-BR/issues/28))
- **Closed canopy glass gap & smooth circular bow arch:** extended the `M43` bubble canopy front boundary cleanly inside the metal bow channel to eliminate the translucent white band above the arch, and faired the `M57` outer arch fin into a continuous `C²` circular contour.
- **Side-rail rebuild & details:** rebuilt both left/right twin black rail cable looms and the left canopy grab handle with smooth zero-twist Bishop-frame tubes seated inside all 6 cream P-clips, removed 6 half-buried side-rail rivets and 2 stray console-gap screws, added 4 surface-mounted machined chrome bulkhead wire grommets on both elbows, re-seated the clipping right-rail vertical block flush inward, straightened and centered the right lock-box cover plate, and added authentic Embraer `CAUTION — CANOPY LOCK SYSTEM` placard and `CANOPY LATCH GUIDE` recessed mechanical track textures.

### Working digital clock / chronometer
The front-panel clock was a blank disc with dead buttons. It now works:

| Action | Result |
| :--- | :--- |
| `SEL` | Switch between clock (`C`) and elapsed time (`ET`) |
| `CTRL` in `ET` | Start, stop, reset |
| Hold `CTRL` for 2 s in `C` (or press `SEL` + `CTRL` together) | Set the time: `CTRL` changes the flashing digit, `SEL` moves to the next one |
| Hold `SEL` for 3 s | Display test |

- Shows mission local time, seconds, and a marker moving around the 60-segment ring.
- The elapsed time keeps counting while the clock is shown, and through a power loss.
- Brightness follows the panel light knob.
- New `Clock SEL` and `Clock CTRL` bindings for keyboard and joystick (unassigned by default).

## Known minor items
- No manual of the real A-29 clock was found: button logic follows the similar Davtron M880A, and holding `CTRL` for 2 s to set the time was added for mouse use.
- Carried over from `v1.0.1`: a small groove at the outer corner of the windshield seam below the side fairing, and the exterior hull slightly overlapping the outer rail near the front elbow.

## Installation
1. Download **`A-29B-v1.1.0.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*Tested and approved in DCS World; EDM self-checks and ModelViewer2 validation passed.*
