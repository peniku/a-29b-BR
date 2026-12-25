# FLIR and Laser (by Pipo)

User guide: [`docs/GBU-12_FLIR_CCRP_GUIDE.md`](./docs/GBU-12_FLIR_CCRP_GUIDE.md). **Status: CCRP on the FLIR point confirmed in DCS by Pipo (2026-12-24). The patched `avSimplest.dll` (weapon code and cage) was tested in DCS by Pipo the same day; the cage was then changed from a jump to a fast turn, which has not been tested in DCS yet.**

## Goal
Make the FLIR page buttons work, speed up the slew, enable the track command and allow the laser code to be edited.

## Findings
- The FLIR is the C++ device `avSimplestFLIR` in `bin/avSimplest.dll` (no source). Lua can send it `flir_commands` and call `set_laser_code(n)`.
- Working commands: slew, NFOV, WFOV, Cage, IPHH, Power, Polarity, GainUp/Down, FocusIn/Out, TrackBrk, LaserOn. No action in the DLL: Menu, Hook, Lock, Freeze, LevelUp/Down, AutoGain.
- The turret takes a new slew speed only when it starts from rest. With an analog TDC the first small value fixed the speed close to zero, which is why it felt so slow.
- `Keys.TDC_Depress` was never listened to, so track could not be commanded.
- `RDY` never went away because of a typo (`stats` instead of `status`).
- `nav.lua` defines a global `update_flir()` that replaced the one in `Systems/CMFD/flir.lua`. The new function is `update_flir_page()`.
- HOTAS commands with the HUD as DOI indexed a nil CMFD table. Now guarded.
- **`avSimplest.dll` always gives code 1688 to the released weapon**, whatever the FLIR code is. Lua cannot change it. It overwrites the code right after the release (`setLaserCode`, rva 0x16759), so a code set on the bomb in the Mission Editor or at rearming is lost too.

## Changes
| File (`Cockpit/Scripts/`) | Change |
|---|---|
| `FLIR/flir_config.lua` (new) | slew rates, dead zone, default code, code validation |
| `Systems/CMFD/flir.lua` | buttons, slew, code entry, laser and range texts, RDY fix |
| `CMFD/Indicator/CMFD_FLIR.lua` | labels, boxes, code entry format |
| `Systems/CMFD/cmfd_text.lua` | two text ids |
| `Systems/UFCP/flir.lua` | `LSR` code field |
| `Systems/cmfds.lua` | page update, HUD DOI guard |

### FLIR page
| Button | Action |
|---|---|
| OSS 1 WIDE / OSS 2 NRW | one zoom step out / in (six steps) |
| OSS 3 POL | white hot / black hot |
| OSS 4 TRK | track / break track, same as TDC Depress; boxed while tracking |
| OSS 5 CAGE | cage / uncage; boxed while caged |
| OSS 6 LASR | laser on / off; boxed while firing. `LASER FIRING` over the picture while it fires, `LASER MASKED` if the turret refuses (airframe in the way or no power) |
| OSS 13 CODE | shows the code and opens the entry |
| OSS 14 SLEW | LOW / MED / HGH |
| CMFD GAIN knob | sensor gain up / down |

Code entry uses the buttons of the SMS and HSD number entry: digits on the sides, OSS 1 back, OSS 2 CLR, OSS 3 ENT. The picture stays on. The same code can be typed on the UFCP: MENU, 0 (MISC), 9 (FLIR), joystick up to `LSR`, four digits.
Accepted codes: 1111 to 1788, second digit 1-7, third and fourth digits 1-8.
`WPN 1688` in yellow means that the FLIR code differs from the code of the aircraft's own weapons.
The laser code procedure of the real A-29 was not found in public sources; this layout is our own.

### HUD mark (2026-12-24, not tested in DCS)
`Systems/hud.lua` (`update_flir_mark`) and `HUD/Indicator/HUD_GRID.lua` draw a diamond where the FLIR looks: `F`, or `L` while the laser fires. It stops at the HUD edge with a cross when the FLIR looks outside the HUD, and hides when the FLIR is off or caged. If it moves to the wrong side, set `hud_az_sign = -1` in `FLIR/flir_config.lua` (the DLL does not make the azimuth direction explicit).

### GBU-12 release (existing behaviour, not changed)
- The GBU-12 uses the unguided bomb logic of `weapon_system.lua`. With the CCIP impact point below the HUD, pressing Weapon Release only starts a delayed release at the ground point under the mark. The steering line and the release cue appear only after the press, the cue comes down, and the bomb leaves at zero. Letting go of the button before that cancels it.
- CCIP height comes from the selected waypoint (or OAP); CCIP_R uses the radar altimeter.
- In level flight the CCIP mark at the bottom of the HUD can fall about 9 km ahead (163 kt, 4,000 ft), so the button would have to be held for about 90 s. Without a waypoint, CCRP had no target and never released.

### CCRP on the FLIR point (2026-12-24, confirmed in DCS)
`Systems/weapon_system.lua`: with a point locked by the FLIR, CCRP aims at it (steering line, target box, release cue and release time). Without a lock it uses the waypoint or OAP as before. If the lock drops while the button is held, the last point is kept. CCRP now also gives the target altitude to the bomb computer. `ccrp_flir = false` in `FLIR/flir_config.lua` turns it off. Checked with `teste_ccrp.py`: simulated drops land within 3 m when the aircraft flies over the target (simple bomb without drag).

### Patched `avSimplest.dll` (2026-12-24)
Two changes, 186 bytes, no change in file size. Original SHA-256 `fb473c7e...`, patched `fcbd1106...`.

| Change | Where | How |
|---|---|---|
| The weapon gets the FLIR code | `set_laser_code` Lua binding, rva 0x4B2B, new code at 0x2CAF0 | also writes the code to the weapon system object (pointer at rva 0x66AC8, field +0xAC8), which `setLaserCode` reads at release |
| Fast cage | cage command, rva 0x7807 and 0x781D, new code at 0x2CB20 and 0x2CB50 | after `cage()`, the azimuth and elevation motors run at 120 deg/s (default 20 deg/s); after `uncage()` they return to their default speed |

`weapon_code_linked = true` in `FLIR/flir_config.lua` hides the `WPN 1688` warning. Set it back to `false` with the original DLL.
Checked outside the game by running the changed functions with the real turret motor code of `CockpitBase.dll`: codes 1111, 1564, 1688 and 1788 reach the weapon object and nothing else in it changes; the cage from 143 degrees takes 1.2 s (7.2 s with the original); the original DLL keeps 1688 in the same test.

## Crash fixed (2026-12-24, first DCS test)
Typing the fourth digit of the code on the CMFD crashed DCS (`_itoa` / `vsprintf` under `ccIndicator::text_using_parameter`). A param set to the text `"1512"` becomes a number, and the element drew it with `"%s"`. The crash dump still held `156_`, the text before the last digit.
Fix: the text is shown in brackets, `[1512]`, so it is never a number.
**Rule:** never show a text that can look like a number with `text_using_parameter` and `"%s"`. Use a numeric format or add a non-numeric character.

## Checked outside the game
All CMFD pages load; button, slew, code entry, validation (0000-9999) and UFCP logic run with DCS's own `lua.dll` and a simulated turret; no overlapping texts in the drawn page.

## Test in DCS
1. FLIR page: every button above, on both CMFDs.
2. Slew in WIDE and NRW, slowly and at full deflection, and reversing. Note which rate feels right.
3. TDC Depress on a vehicle: `AREA` / `POINT`.
4. Laser on with 1688, then GBU-12 and APKWS.
5. Change the code on the CMFD and on the UFCP. `WPN 1688` must appear. Check the code with an A-10C or another spot tracker, or a second player's bomb.
6. HUD as DOI and TDC moved: no Lua error in `dcs.log`.

## Audit of missing functions
**Update 2026-12-25 (branch `pipo/systems-v1`, not tested in DCS):** alarms with voice, PFL, BIT, and MARK / FIX on the FLIR point are done. See `FM_INVESTIGATION.md`.

**Empty or partly done CMFD pages:** EW, HUD, PFL and BIT have no logic; most DVR sources are not connected; MENU OSS 2 and 4 (resets) do nothing; FLIR `COMP`, `BRT/C`, and the fixed `HI/HI/EN`, `DAY`, `AGN`, `MOD` texts.
**UFCP:** C/F, PARA and FTI are empty (ACAL, CRUS, TK/L, TAC CTLN and TAC AVOID done on 2026-12-25); FIX does not update the navigation; MARK ignores the designate button; LMT and minimum altitude alarms do not sound; TIP is not drawn on the HUD; wind does not move the piper; FLIR SCR/SCW values are not used by the DLL.
**Suggested order:** (1) weapon follows the laser code (DLL); (2) FLIR point as waypoint or mark; (3) LMT and minimum altitude alarms; (4) PFL and BIT with real failures; (5) TK/L and CRUS calculations; (6) EW page.

## FLIR loses the target when passing over it (2026-12-24)
The bomb misses in low passes because the laser stops and the track drops. Two causes, both measured by running the functions of the installed `CockpitBase.dll`:

1. **Mask of the A-10C Litening pod.** `avSimplestFLIR` inherits `eqLitening_TGP`, and its `update_mask` treats the view as blocked below 65 degrees of depression, and beyond about 112 degrees of azimuth at the horizon (value read from the code; the map, in 30 degree steps, shows it blocked from 120). When masked, it pauses the laser and ends the track. In level flight the mask starts before the target: 137 m before it at 300 m of height, and 694 m before it at 1,500 m. The `az` and `el` limits in `FLIR/device.lua` (180 and -120 degrees) do not change this.
2. **Turret speed of 20 deg/s, also while tracking.** At 110 m/s the turret lags by up to 65 degrees at 300 m of height, 37 at 600 m and 11 at 1,500 m. At 120 deg/s the lag is 8.5, 1.8 and 0 degrees.

The pod sits under the nose of the A-29, so the Litening mask does not match this aircraft. Tool: `Dev/flir_mask/m.cpp`.

### Fix (`bin/avSimplest.dll`, SHA-256 `6429a00d...`, first half of the fix, `v1.4.1`)
| Change | Where | How |
|---|---|---|
| No Litening mask | `avSimplestFLIR` update, rva 0x45F6 and 0x460A, new code at 0x2CB80 and 0x2CBE0 | the master mode is 4 instead of 2 only during the base `update`. In the current `CockpitBase.dll`, only `update_mask` tells 2 from 4: with 4 it applies no mask and never pauses the laser |
| Fast tracking | same code | both turret motors run at 360 deg/s while the FLIR follows the ground or a track (modes 2 to 4) and is not caged; default speed otherwise. `CAGE` stays at 120 deg/s |

Simulated pass at 110 m/s, 5% to the side of the target, with the real mask, pointing and motor functions:

| Height | Laser cut before | Largest lag before | Laser cut now | Largest lag now |
|---|---|---|---|---|
| 100 m | 3.8 s | 102 deg | none | 8.4 deg, off target for 0.34 s |
| 300 m | 21 s | 65 deg | none | 0.2 deg |
| 600 m | 46 s | 37 deg | none | 0.0 deg |

Straight over the target the turret must turn 180 degrees, and it is off target for up to 0.5 s.

- **Checked:** all combinations of modes 0 to 6, master modes 0 to 3 and cage; no other field of the object changes. Laser code and `CAGE` tests pass again.
- **Not simulated:** the DCS track itself, which can still drop for other reasons (building, terrain, target out of view).
- **Side effect:** the airframe no longer blocks the view or the laser, so `LASER MASKED` should only appear without power.
- **If a DCS update changes `CockpitBase.dll`**, check `update_mask` again.

## Zoom steps were inverted (2026-12-24, `v1.4.1`)
`avSimplest.dll` builds the zoom list by multiplying each `fov` by each `digital_zoom` value (rva 0x7A90). With `digital_zoom = {1, 2}` in `FLIR/device.lua`, every 2X step doubled the field of view instead of halving it. Now it is `{1, 0.5}`. Values read from the code and the config, not measured in the game.

| Step | Before | Now |
|---|---|---|
| WIDE | 30 deg | 30 deg |
| 2XWIDE | 60 deg | 15 deg |
| MED | 5.7 deg | 5.7 deg |
| 2XMED | 11.4 deg | 2.85 deg |
| NRW | 1.4 deg | 1.4 deg |
| 2XNRW (last) | 2.8 deg | 0.7 deg |

## The picture still went blank over the target: second mask (2026-12-24, confirmed in DCS, `v1.4.1`)
DCS test of the fix above (DLL `6429a00d...`): the picture was still lost right over the target. The new DLL was loaded in the game, and the live object had the right travel limits (az +/-180, el -120 to +30 deg) and the 360 deg/s speed.

- **Cause:** `eqLitening_TGP::get_screen` calls `masked_by_self`, a check separate from `update_mask`. It returns screen condition 6 (blank) when the turret looks past 90 deg down, or behind about 112 deg of azimuth. Measured with the real `CockpitBase.dll`: `Dev/flir_mask/tela.cpp`.
- **Fix:** both calls to `get_screen` in `bin/avSimplest.dll` (rva 0x17898 and 0x1A169) go through new code at 0x2CB50. Condition 6 is kept while the camera starts (status 2 or 3); otherwise it becomes the normal picture, 1 for TV and 7 for infrared (the initial value of `preffered_IR_effect`).
- **Also changed:** the uncage patch at 0x7807 is back to the original code, because the update patch at 0x2CB80 already restores the turret speed.
- **Checked:** 297,600 combinations of power, status, spot tracker, master mode, video type and angles against the original function: only the masked cases change. Overflight, laser code and `CAGE` tests pass again.
- **SHA-256:** `67f7c9d9...`. Build and tests: `Dev/dll_v4`.
