# A-29B Super Tucano by Pipo — Release Notes (`v1.1.1`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.1.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.1.0) and earlier.

## Highlights

### Canopy Arch & Side Rails — Real Painted Surface Matched to the Cockpit Frame ([#28](https://github.com/peniku/a-29b-BR/issues/28))
- **Frame-matched canopy paint (`Cockpit_A-29B.EDM`, `a29b_canopy_v12.png`, `_RoughMet`, `_lm`):**
  - Previously, all 5,472 grey triangles of the movable canopy arch and side rails (`M57`) sampled a single flat swatch colour that looked noticeably smoother, darker, and greener than the neighbouring cockpit frame (`a29b_frame_int.dds`).
  - Rebuilt the grey arch and side-rail UV islands (~900 px/m) and expanded the `a29b_canopy_v12*` texture set to `4096×2048` (preserving the original atlas unchanged on the left half) with a seamless 3D-baked painted surface on the right half.
  - Now matches the neighbouring cockpit frame grey with soft tonal variation, fine paint speckle, light edge wear along sharp corners, and subtle grime/dirt around rivets, cables, and inner corners.
- **Right lock plate clipping fix:**
  - The canopy skin previously poked up to `0.6 mm` through the front end of the right-rail lock plate (previously masked by the flat colour). The lock plate, its window, and mounting screws were tilted by up to `1 mm` so they sit cleanly above the surface.

## Known minor items
- Carried over from `v1.1.0`: a small groove at the outer corner of the windshield seam below the side fairing, and the exterior hull slightly overlapping the outer rail near the front elbow.

## Installation
1. Download **`A-29B-v1.1.1.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*Tested and approved in DCS World; EDM verification and ModelViewer2 validation passed.*
