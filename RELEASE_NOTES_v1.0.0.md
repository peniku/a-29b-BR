# A-29B Super Tucano by Pipo — Release Notes (`v1.0.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v0.9.1-hotfix1`](https://github.com/peniku/a-29b-BR/releases/tag/v0.9.1-hotfix1) and earlier.

---

## Highlights in `v1.0.0` — Full Damage Model

### 1. The aircraft now breaks apart (`Shapes/a-29b.EDM`)
- **Wings** can be torn off at the root, mid-span or tip. The **tail cone, fin, rudder, stabilizers, elevators, ailerons and flaps** can also separate.
- Every break line has a jagged torn edge with ribs, broken spars and stringers visible inside.
- Landing gear, pylons and lights go with the part they are mounted on.
- The undamaged aircraft looks exactly as before (0.0 mm vertex deviation).

### 2. Real collision model (`Shapes/A-29B-collision.EDM`)
- Replaces a collision model inherited from another aircraft with **35 damage cells built from the real A-29B geometry**, so hits register where they land.
- Wheel contact points are unchanged.

### 3. Matching debris (17 new or replaced `Shapes/A-29B-oblomok-*.edm`)
- Falling parts are the A-29B's own wings, tail and control surfaces. The previous debris files were in an old format that DCS 2.9 rejected.

### 4. Breakup physics and fuel leaks (`bin/A29B_EFM.dll`)
- **Losing a wing** removes 50% of the lift and rolls the aircraft towards the missing side with more force than the remaining aileron can hold in level flight.
- **Destroyed control surfaces** have zero authority (they used to keep 25–35%).
- **Losing the tail or the fin** makes the aircraft unstable in pitch or yaw.
- **Holed wing tanks leak** up to 150 kg/min, limited to that side's half of the internal fuel. *Unlimited Fuel* and *Immortal* are respected, and ground repair restores everything.

### 5. Fire in the right places (`A-29B.lua`)
- Fire points repositioned on the fuselage, inner / center / outer wings, PT6A-68C exhausts and engine bay.

## Also in this release
- **EDA livery (`Liveries/A-29B/EDA/a29b_01.dds`):** updated markings (`FAB 5944`, `A-07`), detailed stars in the national roundels and refreshed colors.
- **Module version** shown by DCS corrected (`entry.lua` still reported `0.8.7`).

---

## Known limitations
- Hits on the nose, cabin and fuselage count as damage but do not draw bullet holes yet.
- The canopy disappears when destroyed, but does not fall as a separate part.
- Hit points per part are estimates based on comparable aircraft and may be tuned with feedback.

---

## Installation
1. Download **`A-29B-v1.0.0.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into your DCS Saved Games directory:
   `Saved Games\DCS\Mods\aircraft\A-29B`.

*Tested in DCS 2.9 MT by the author with no damage-model errors in `dcs.log`. Physics unit tests (`FM/src/test_physics.cpp`): 18/18 checks PASS.*
