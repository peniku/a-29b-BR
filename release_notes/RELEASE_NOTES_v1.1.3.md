# A-29B Super Tucano by Pipo — Release Notes (`v1.1.3`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.1.2`](https://github.com/peniku/a-29b-BR/releases/tag/v1.1.2) and earlier.

## Highlights

### Realistic Stall and Turn Performance
- **Problem:** with full aft stick, the aircraft held very tight turns while losing little speed.
- **Cause:** drag dropped when the wing stalled, and maximum lift was too high.
- **Fix:** both are now calibrated on a published [EMB-314 flight test](https://www.flightglobal.com/flight-test-embraer-emb-314-super-tucano-amazon-warrior/42032.article) (Flight International, 2002).

| Offline check | Real aircraft | v1.1.2 | v1.1.3 |
|---|---|---|---|
| Clean stall, full aft stick | 94 kt | 90 kt | 96 kt |
| Clean buffet at 1 G | 100 kt | no warning before the stall | 99 kt |
| Stall with gear and flaps | ~84 kt | 78 kt | 84 kt |
| Level turn, full aft stick, sea level | no data | 146 kt, 2.6 G | 128 kt, 1.8 G |

- The stall stays gentle, with about 10 degrees of wing rock. The best sustained turn (about 2.9 G at 200 kt), cruise, climb and top speed are unchanged.
- Full flaps give less lift than before: fly the approach about 5 kt faster.

### Propeller Ground Strike ([#27](https://github.com/peniku/a-29b-BR/issues/27), partial)
- A light brush damages the blades: less thrust and vibration, but the engine keeps running.
- A hard strike or belly landing breaks the propeller and stops the engine. It cannot be restarted until repair.
- Immortal mode is respected.

## Known issues
- **After a strike, the propeller keeps spinning on the 3D model** although the engine is destroyed ([#27](https://github.com/peniku/a-29b-BR/issues/27)).
- No fire, smoke or bent blades yet, and strikes on buildings or ship decks are not detected ([#27](https://github.com/peniku/a-29b-BR/issues/27)).
- The nose drops in knife-edge flight ([#24](https://github.com/peniku/a-29b-BR/issues/24)).
- Carried over from `v1.1.0`: a small groove at the outer corner of the windshield seam below the side fairing, and the exterior hull slightly overlapping the outer rail near the front elbow.

## Installation
1. Download **`A-29B-v1.1.3.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*Tested in DCS World by the owner. All 25 offline flight model checks passed.*
