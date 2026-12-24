# A-29B Super Tucano by Pipo — Release Notes (`v1.4.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.3.5`](https://github.com/peniku/a-29b-BR/releases/tag/v1.3.5) and earlier.

## In short
- **The FLIR works as a targeting pod:** page buttons, faster slew, track, laser code entry and a mark on the HUD.
- **GBU-12 in CCRP on the point tracked by the FLIR,** with no waypoint.
- **The bomb follows the laser code you type.** Before, it always used `1688`.
- **Much less video memory:** 5.0 GB down to 2.0 GB for the cockpit, with the same picture.
- **Exterior fixes:** straight panel gaps, new pylons and wing guns.

**New here? Read the [quick guide: active display, FLIR and GBU-12 in CCRP](https://github.com/peniku/a-29b-BR/blob/main/docs/GBU-12_FLIR_CCRP_GUIDE.md).**

## How to drop a GBU-12 in CCRP
1. `MASS` **LIVE**, `LATE ARM` **ON**.
2. **A/G** mode (`2`), GBU-12 selected on the `SMS` page, mode **`CCRP`**.
3. Make the display with the FLIR page active: **DMS Left** or **DMS Right**. An arrow on the bottom row marks the active display.
4. Move the FLIR with the **TDC** and press **TDC Depress** to track the target.
5. `LASR` to turn the laser on.
6. Follow the steering line and **hold Weapon Release** until the bomb leaves.
7. Keep the laser on the target until impact.

DMS and TDC have no default key: bind them in `Options > Controls > A-29B`.

## FLIR and laser
- **Working buttons:** `WIDE`, `NRW`, `POL`, `TRK`, `CAGE`, `LASR`, `CODE`, `SLEW` and the `GAIN` knob.
- **Slew:** three speeds, and the same feel at any zoom. Before, an analog TDC could leave it almost stopped.
- **Track:** `TDC Depress` or `TRK`. This command was never connected before.
- **Cage:** the turret turns straight ahead at 120 degrees per second instead of 20.
- **Laser code:** typed on the display (`CODE`) or on the UFCP (`MENU`, `0`, `9`, field `LSR`), from `1111` to `1788`.
- **Messages:** `LASER FIRING` and `LASER MASKED`, plus the distance to the point.
- **HUD mark:** a diamond where the FLIR points, `F` or `L` with the laser on.

## Weapons
- **CCRP** aims at the point tracked by the FLIR. Without a track, it uses the waypoint or OAP as before. If the track drops while the button is held, the last point is kept.
- **Laser code on the weapon:** the code shown on the FLIR page is given to the weapon at release. **The code set on the bomb when rearming or in the Mission Editor has no effect.** Set `CODE` before you drop and do not change it until impact. It starts at `1688`. This is a small patch to `bin/avSimplest.dll`, whose source code is not available.

## Performance
Made after reports from VR users. Texture resolution is the same, except for four one-colour light maps.

| | Before | `v1.4.0` |
|---|---|---|
| Video memory with the cockpit loaded (ModelViewer2) | 5,009 MB | **1,959 MB** |
| Cockpit triangles | 1,376,499 | 1,132,551 |
| Exterior, up to 60 m | 354,727 | 356,492 |
| Exterior, 60 to 250 m | 354,727 | 187,456 |
| Exterior, 250 m to 1 km | 354,727 | 75,906 |
| Exterior, 1 to 3 km / farther | 354,727 | 45,220 / 35,719 |

- PNG textures were loaded uncompressed. They are now BC7 DDS files, the format used by DCS itself.
- "Before" is `v1.3.5`. The new exterior parts of this version would have taken the model to 437,423 triangles; the clean-up kept it at the `v1.3.5` level up close.
- The exterior now has five levels of detail. It had one, drawn in full at any distance.

## Exterior
- **Panel gaps** cut into the skin along straight lines: cowling, fuselage, tail and wings. The hole in the right cowling seam is gone.
- **Wing pylons** rebuilt to follow the wing, and **wing guns** with real perforated jackets and open muzzles.
- **Main gear doors** with sharp warning text.
- **Glareshields, windshield, canopy arches and front seat** look rounder from outside.

## Known issues
- **Frame rate was not measured** in DCS or in VR. Please report your headset, graphics card and FPS compared with `v1.3.5`.
- **CCIP** with bombs can need the button held for more than a minute in level flight. Use CCRP.
- **The fast cage turn** was tested only outside the game. CCRP and the laser code on the bomb were confirmed in DCS. Please report anything odd when you press `CAGE`.
- **APKWS** laser guidance has still not been confirmed in the game.
- **Loss of energy in tight turns:** still under study; the flight model is unchanged.
- **Rear cockpit:** the large displays stay dark and the controls cannot be clicked.
- The download is slightly larger (about 660 MB), and the installed folder takes more disk space, because DDS files are larger than PNG.

## Installation
1. Download **`A-29B-v1.4.0.zip`** below.
2. **Delete the previous `A-29B` folder** first. Old PNG textures left behind could be loaded in place of the new ones.
3. Extract the new folder into `Saved Games\DCS\Mods\aircraft\`.
