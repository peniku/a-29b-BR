# A-29B Super Tucano by Pipo — Release Notes (`v1.4.1`, hotfix)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.4.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.4.0) and earlier.

## Why this hotfix
In `v1.4.0` **the FLIR lost the target when you flew over it**: the picture went blank and the laser stopped. A GBU-12 released from low height could lose its laser before impact.

Our FLIR is built on the A-10C Litening pod code of DCS, and inherited its rules about where the aircraft blocks the view. They make no sense for the A-29B turret, which turns all the way around under the fuselage. There were two separate rules:

1. one **stopped the laser** when the turret looked more than about 65 degrees down, or far to the rear;
2. the other **blanked the picture** past 90 degrees down, exactly over the target, and when looking behind.

## Fixed
- **FLIR over and behind the aircraft:** the picture and the laser stay on while you fly over the target and away from it.
- **Faster turret while tracking:** up to 360 degrees per second instead of 20, so it keeps up in low passes. `CAGE` keeps its own speed.
- **FLIR zoom:** the three `2X` steps were inverted and zoomed out. Each press of `NRW` now zooms in, and the closest view has twice the magnification of `v1.4.0`.
- **Autopilot `ALT`:** it now holds only the altitude. Before, it also held the heading. Bank the aircraft and it turns while keeping the altitude. Use `HDG` together with `ALT` to hold a heading.

| Zoom step | `v1.4.0` | `v1.4.1` |
|---|---|---|
| `WIDE` | 30° | 30° |
| `2XWIDE` | 60° | **15°** |
| `MED` | 5.7° | 5.7° |
| `2XMED` | 11.4° | **2.85°** |
| `NRW` | 1.4° | 1.4° |
| `2XNRW` | 2.8° | **0.7°** |

A smaller angle means more zoom.

## Good to know
- The FLIR fix was confirmed in DCS.
- Passing exactly over the target, the turret has to turn around and may leave it for up to half a second.
- Looking up or behind, part of the aircraft may appear in the picture. The airframe no longer blocks the FLIR or the laser in any direction.
- With only `ALT` on, the aircraft may bank slowly by itself, because nothing holds the wings level.
- The other known issues of [`v1.4.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.4.0) still apply.

**How to use the FLIR and the GBU-12:** [quick guide](https://github.com/peniku/a-29b-BR/blob/main/docs/GBU-12_FLIR_CCRP_GUIDE.md).

## Installation
1. Download **`A-29B-v1.4.1.zip`** below. It is the full module, not a patch.
2. **Delete the previous `A-29B` folder** first.
3. Extract the new folder into `Saved Games\DCS\Mods\aircraft\`.
