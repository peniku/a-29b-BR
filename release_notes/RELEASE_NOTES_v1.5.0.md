# A-29B Super Tucano by Pipo — Release Notes (`v1.5.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.4.1`](https://github.com/peniku/a-29b-BR/releases/tag/v1.4.1) and earlier.

## In short
- **Radar warning receiver:** contacts on the `EW` page, with lock and launch alarms.
- **SAM sites on the map**, with a ring for the maximum range of each one.
- **AGM-114K Hellfire**, guided by the laser of the FLIR turret.
- **Voice and tone alarms:** stall, over G, speed, landing gear, bingo and more.
- **`ADHSI` page with three views:** split, attitude only or map only.
- **Damage you can see:** a wing breaks off above its G limit, and the propeller stays bent after it hits the ground.

**If you use AGM-114 in a saved mission, load it again:** the missile is a new item.

## Radar warning receiver
- Turn it on with **`RWR`** on the `EW` page. Contacts appear nose up, with the strongest signals near the centre.
- `RNG` changes between `FAR`, `MED` and `NEAR`. The receiver measures signal strength, not distance.
- `LOCK` and `LAUNCH` appear after the name of the radar, each one with its own alarm.
- **The alarm goes on until you press the `WARNING` button.** It returns if the threat gets worse, or if a new one appears.

## SAM rings on the `HSD` and `ADHSI` pages
- Enemy SAM sites of the mission appear with their name and a ring for their maximum range.
- `INT` on the `DCTL` page hides them. On the `ADHSI`, `DCLT` hides them.
- The picture is the one known before take-off: moved or destroyed sites are not updated, and groups hidden in the mission are not shown.

## `ADHSI` page
- **`VIEW`** (left side of the display) changes between `SPLIT`, `ADI` and `HSI`, separately on each display.
- The arrows beside `RAD` change the range of the map, from 10 to 80 NM.

## AGM-114K Hellfire
Two missiles on each of the four wing pylons (1, 2, 4 and 5).
1. `MASS` **LIVE**, `LATE ARM` **ON**, **A/G** mode, AGM-114 selected on the `SMS` page.
2. Track the target with the FLIR (**TDC Depress**) and turn the laser on (`LASR`).
3. Point the nose close to the target and press **Weapon Release**.
4. Keep the laser on the target until impact.

## Alarms
- **Voice:** pull up, stall, over G, speed, landing gear, minimum and decision altitude (`DA/H`), autopilot off, bingo and joker. Synthetic voice, made with Microsoft Zira.
- **Tones** for warnings, cautions, radar lock and missile launch.
- The `VOLUME` knob changes them, but never below 40%.

## Damage
| Stores | Alarm and shaking | A wing breaks off |
|---|---|---|
| Up to 300 kg | +7.0 / -3.5 G | +9.45 / -4.73 G |
| More than 300 kg | +5.5 / -2.5 G | +7.43 / -3.38 G |

- The wing breaks when the limit is passed for more than 0.35 s, or with more than 385 KCAS for 1.5 s. Its weapons fall with it.
- **Propeller:** after a hard strike it stops, with bent blades. Repair brings everything back.
- **Mission editor failures** that now work: engine, `HYDRO` and `AUTOPILOT`.

## Systems
- **Fuel:** `TRANSFER` at `OFF` keeps the fuel in the external tanks. The main pump must be on `AUTO` to start the engine. New `FUEL PRESS` and `FUEL XFER` cautions.
- **UFCP:** `CRUS` (endurance and range), `TK/L` (speeds for the present weight), `ACAL` and the cartridge points now show data. `MARK` and `FIX` accept the FLIR point and the HUD.
- **CMFD:** `PFL` lists the active failures and `BIT` the state of the systems. `MSMD RST` and `SG RST` work.
- **Countermeasures program:** new key, 5 pairs of chaff and flares, 1 s apart.
- **Cockpit:** seat height and emergency speed brake switches work.

## Fixed
- The `HSD` was drawn on top of the `ADHSI`, with two compasses, and was missing from its own page.
- The `DEP`/`CTR` button of the `HSD` gave an error. It now moves the centre of the map.
- A home point on an empty waypoint stopped both displays.
- The last flare and the last chaff could not be dropped.

## Known issues
- SAM rings may not appear for multiplayer clients. This was not tested.
- Other players do not see the lost wing or the bent propeller.
- The lost wing disappears, with no debris.
- `FIX` shows the distance to the waypoint but does not correct the navigation.
- Tracks from an AWACS (data link) are not available.
- If the mission stops loading at `Spawn Objects`, set `RWR_INSTALLED = false` in `Cockpit/Scripts/device_init.lua` and report it.
- The other known issues of [`v1.4.1`](https://github.com/peniku/a-29b-BR/releases/tag/v1.4.1) still apply.

## Installation
1. Download **`A-29B-v1.5.0.zip`** below. It is the full module, not a patch.
2. **Delete the previous `A-29B` folder** first.
3. Extract the new folder into `Saved Games\DCS\Mods\aircraft\`.
