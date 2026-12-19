# A-29B Super Tucano by Pipo (v0.8.6)

> **Project Identity:** This release is part of **A-29B Super Tucano by Pipo** (`peniku/a-29b-BR`), built upon the original community module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

## What's New in `v0.8.6`

### CMFD Displays (#6)
- **Real glass:** both CMFDs now have their own glass material that reflects the cockpit and changes as you move your head. The HUD, UFCP and standby instruments are unchanged.
- **LCD backlight:** the pure black background is now a very dark grey with a soft shadow along the bezel. It follows the brightness knob and goes dark with the display off.
- **Softer symbols:** smoother text edges with a faint glow, slightly fuller lines, and less saturated green, red, yellow, cyan, sky and ground colours.

### Cockpit 3D Model
- **Floor (#3):** the flat floor was replaced by separate perforated plates set over a dark sub-floor, with 41 real holes and screws on each side plate.
- **Stick (#3):** new raised module with ribs, a screwed frame and a stitched black leather boot, plus a slimmer light-grey stick tube. The boot stays closed at full stick deflection.
- **Pedals (#3):** new painted pedals with four recessed windows and a worn foot pad, using the same animations as before.
- **PROP switch (#20):** the ICE PROT `PROP` switch now uses the same metal texture as the other toggles.
- **Front panel (#6):** repainted in FS 36231 grey with new surface detail, and a sharper vertical speed indicator dial.

### External Lights (#10)
- **Visible lamps:** the Landing, Taxi, Nav, Strobe and Search lamps now look lit on the 3D model. DCS was capping the brightness of their opaque materials.

### Stability (#15)
- **Freeze at `Spawn Objects`:** the display pages now load one after another instead of in parallel, to avoid the intermittent freeze while loading a mission. The issue stays open until more repeated loads confirm it. If you still see the freeze, please comment on #15.
- **Display page fixes:** restored the backup flight instrument (BFI) scaling and stopped settings from one CMFD page leaking into the next.

## Known Issues
- The Beacon and Formation lamps did not receive the new lamp brightness fix (#10).
- The cockpit model has about 14% more triangles than in `v0.8.5`.

## Installation
1. Download **`A-29B-v0.8.6.zip`** below.
2. Remove any previous `A-29B` folder from `Saved Games\DCS\Mods\aircraft\` (or `Saved Games\DCS.openbeta\Mods\aircraft\`).
3. Extract `A-29B-v0.8.6.zip` into `Saved Games\DCS\Mods\aircraft\` so that `entry.lua` is located at `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`.

## Credits
- **Original Author:** Luiz Renault (`luizrenault/a-29b-community`)
- **Maintainer:** Pipo (`peniku/a-29b-BR`)
