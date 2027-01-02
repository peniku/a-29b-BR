# Quick guide: FLIR, active display and GBU-12 in CCRP (`v1.4.1`)

*A-29B Super Tucano – DCSBrasil. Simulation use only.*

## 1. Controls to bind first
These have **no default key**. Bind them in `Options > Controls > A-29B`, category `HOTAS`:

| Control | Use |
|---|---|
| `DMS Left - CMFD #1`, `DMS Right - CMFD #2`, `DMS Fwd - HUD` | choose the active display |
| `TDC Slew` (left, right, up, down, or the two axes) | move the FLIR |
| `TDC Depress` | track the target / break the track |
| `Cage / Uncage` | point the FLIR straight ahead |

Already bound on the keyboard: **A/G mode** `2`, **NAV mode** `1`, **Weapon Release** `RAlt + Space`.

## 2. Choose the active display
The TDC only moves the FLIR when the display with the FLIR page is the active one, called the *Display of Interest* (DOI).

- **DMS Left:** left display. **DMS Right:** right display. **DMS Fwd:** HUD.
- Or press the **fourth button from the left on the bottom row** of the display you want.
- An **arrow** beside that button marks the active display. No arrow on either display means that the HUD is active.

A second DMS press to the same side swaps the two pages of that display. If the FLIR does not move, check the arrow first.

## 3. FLIR page
To open it, press the bottom button of the page already shown, then pick `FLIR` in the menu.

| Button | Action |
|---|---|
| `WIDE` / `NRW` | zoom out / in, one step per press. Six steps: `WIDE`, `2XWIDE`, `MED`, `2XMED`, `NRW`, `2XNRW` (closest) |
| `POL` | changes the legend white hot / black hot; the picture does not invert yet |
| `TRK` | track / break track, same as TDC Depress |
| `TYPE` | track type: `AREA`, `POINT`, `INR` |
| `WPT` | points the FLIR at the selected waypoint (its number is on the button) |
| `CAGE` | turns the turret straight ahead, in about a second; press again to uncage |
| `LASR` | laser on / off |
| `CODE` | type the laser code |
| `SLEW` | TDC speed: `LOW`, `MED`, `HGH`. With TDC buttons instead of axes the FLIR moves slower |

`LASER FIRING` means that the laser is on. If it is refused or stops, the page says why: `FLIR NOT READY` (still cooling down), `FLIR FAILED` (damaged), `LASER NOT READY`, `LASER OFF: CAGE`, `LASER OFF: LOOK` (looking at a waypoint) or `LASER STOPPED`. Press `LASR` again to fire. Since `v1.4.1` the airframe no longer blocks the FLIR.

### Before you start
- The FLIR takes one **AN/AAQ-28 Litening** from the stock of the base. If the base has none, the FLIR is not available.
- After power on, the camera takes about 2 minutes. The page shows `FLIR COOLING / PLEASE WAIT` until the picture appears. In an air start it is ready at once.
- The FLIR starts caged, looking straight ahead (`CAGE` boxed). Press `CAGE` to move it with the TDC, or `WPT` to send it to the waypoint.

### Point the FLIR at a waypoint
1. Select the waypoint (UFCP up / down).
2. Press `WPT` on the FLIR page, or the key `FLIR to Waypoint` (no default key). The laser goes off and a cage or track is released.
3. `WPT` is boxed while the FLIR moves. When the box goes away, the FLIR is tracking the ground there. Fine-tune with the TDC.

To stop the movement: `WPT` again, TDC, `TRK`, `TYPE` or `CAGE`. Messages: `NO WAYPOINT` (none selected), `WPT NOT VISIBLE` (hidden by the aircraft, or not reached in 10 s), `FLIR NOT READY` (no power or still starting).

## 4. Laser code
1. Press `CODE`. The side buttons become digits.
2. Type four digits. `CLR` erases, `ENT` confirms.
3. Valid codes: `1111` to `1788`, second digit 1 to 7, third and fourth digits 1 to 8. The default is `1688`.

**Only the `CODE` on the FLIR page counts.** At release, the aircraft writes that code to the bomb. The code set on the bomb when rearming or in the Mission Editor has no effect.

- **Set `CODE` before you drop.** Your laser and your bomb then always match.
- **Do not change `CODE` until impact.** The bomb has already left with the old code.
- **At spawn, `CODE` is `1688`.** If you do not touch it, everything uses `1688`.
- **Someone else is lasing the target?** Type the code of their laser in your `CODE` before you drop, and leave your own laser off.

## 5. Drop a GBU-12 in CCRP
No waypoint is needed.

1. `MASS` to **LIVE** and `LATE ARM` to **ON**.
2. Select **A/G** (`2`). On the `SMS` page, select the GBU-12 with the top left side button.
3. Still on `SMS`, press the second button of the top row (it shows the current mode) and choose **`CCRP`**.
4. Make the FLIR display active, put the crosshair on the target and press **TDC Depress**. The page shows `AREA` or `POINT`, and `TARGET` shows coordinates.
5. Turn the **laser on**.
6. Follow the **steering line** on the HUD to the target.
7. **Press and hold Weapon Release** until the bomb leaves by itself. Letting go early cancels the drop.
8. Keep the laser on and the target tracked **until impact**. You can fly over the target: the FLIR keeps looking at it behind you.

Without a FLIR track, CCRP aims at the selected waypoint or OAP, as before.

## 6. HUD marks
A **diamond** shows where the FLIR points: `F`, or `L` while the laser fires. A cross at the HUD edge means that the FLIR is looking outside the HUD.

## 7. If something does not work

| Problem | Check |
|---|---|
| The FLIR does not move | the arrow (section 2), and `CAGE` not boxed |
| The bomb does not leave | `MASS` LIVE, `LATE ARM` ON, `CCRP` on the SMS page, target tracked, button **held** |
| The bomb leaves but misses | laser on until impact, no `LASER STOPPED`, code not changed after release |
| CCIP takes too long to release | in level flight the button may have to be held for more than a minute; use CCRP |
