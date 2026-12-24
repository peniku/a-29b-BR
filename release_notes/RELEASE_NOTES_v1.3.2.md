# A-29B Super Tucano by Pipo — Release Notes (`v1.3.2`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.3.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.3.0) and earlier. There is no `v1.3.1`.

## Pictures

*Blender renders of the released cockpit and missile models, not in-game screenshots.*

![Front cockpit seen from the pilot's head position](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-cockpit.jpg)

| | |
| :---: | :---: |
| ![Left wall with document pocket, cables, throttle and canopy rail](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-left-side.jpg)<br>**Left side** | ![Canopy rail with bolts, latch bar, hooks, wiring and pull loop](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-canopy-rail.jpg)<br>**Canopy rail** |
| ![Canopy handle with ribbed grip and OPEN/LOCK placard, cables entering a flange below](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-canopy-handle.jpg)<br>**Canopy handle** and cable entry | ![Ejection seat head with padded headrest, straps and red placards](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-ejection-seat.jpg)<br>**Ejection seat** |
| ![Stick tube with cable, collars and rubber boot, and the ribbed heel plates](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-stick-floor.jpg)<br>**Stick and floor** | ![White MAA-1B missile on its rail under the wing](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.2-piranha.jpg)<br>**MAA-1B Piranha** |

## Highlights

### Front Cockpit
- **Ejection seat:** parachute box, padded headrest, rails, shoulder harness, cartridge tubes, oxygen bottle and readable placards.
- **Stick and floor:** dark stick tube with cable and rubber boot, and ribbed heel plates.
- **Side walls:** cables that enter the wall through bolted flanges, stiffeners, a document pocket and an air hose.
- **Left canopy rail:** the rod with springs is gone. The new bolted strip, latch bar, hooks, wiring, pull loop and safety pin follow Brazilian Air Force photos.
- **Canopy handle:** ribbed grip on a pivot, with an OPEN/LOCK placard.
- **Paint:** even matte grey with small chips and scratches. Knobs are cream and no longer turn white in sunlight.

### New Weapons
- **MAA-1B Piranha:** Brazilian infrared air-to-air missile on pylons 1 and 5. Its performance is a game estimate, not real data. The 3D model and textures were supplied by their author, with permission.
- **APKWS laser-guided rockets:** pods of 7, with M151 or M282 warheads, on pylons 1, 2, 4 and 5. They use the weapon that DCS already includes.

### New Livery
- **Colombian Aerospace Force, FAC 3106** ([#32](https://github.com/peniku/a-29b-BR/issues/32)).

## How to use the APKWS
1. Load the rockets and the **FLIR Star Safire**. The FLIR cannot be carried together with a load on the centre pylon.
2. Bind **FLIR Laser On/Off** in the controls, category FLIR. It has no default key.
3. In flight, turn the FLIR on, track the target and switch the laser on. The laser code is 1688.
4. In CCIP mode, with Master Arm and Late Arm on, select `AGR20` (M151) or `AGR20M` (M282).
5. Point the nose at the target, fire, and keep the laser on until impact.

## Known issues
- **APKWS launch and laser guidance have not been confirmed in the game yet.** Selection, aiming and firing were only checked with a simulated weapon panel. Reports are welcome.
- The rear cockpit still has the older seat head, stick, panel and consoles. It comes next.
- At full `MAX`, the throttle grip still touches the `ENG` panel switches.
- The cockpit model has about 14 % more triangles than in `v1.3.0`.

## Installation
1. Download **`A-29B-v1.3.2.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*The front cockpit and the Piranha were tried in DCS World before this release. The flight model is unchanged.*
