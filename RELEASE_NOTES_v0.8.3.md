# A-29B Super Tucano — Versão do Pipo (DCS World) — Release `v0.8.3`

> **Versão do Pipo — Renewed cockpit (3D and textures), compact HUD, external lights, gear and flap levers**
> *Based on the original community project started by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).*

> **Known issue:** DCS may occasionally freeze on the loading screen at `Spawn Objects`. The freeze is intermittent and its cause has not been found yet ([Issue #15](https://github.com/peniku/a-29b-BR/issues/15)). If it happens, close DCS and load the mission again.

---

## What changed since `v0.8.2-efm`

### 3D cockpit (Issues #2 and #3)
- **Toggle switches:** 39 metal levers in two sizes, with metal washers, hex nuts and collars.
- **White knobs:** 5 fluted knobs with a skirt and a position mark.
- **Red guards:** rounded edges and a glossy finish.
- **Screws:** Phillips screws with washers at the plate corners, plus recessed black screws.
- **Circuit breaker panel:** 42 breakers modelled in 3D on the right wall.
- **Glareshield:** one-piece right tab and a new left tab, screwed on top of the `SALVO` box.
- **Canopy:** smoothed arch and 301 modelled rivets on the inner frame.
- **Finish:** round right air vent and 85 parts with softened edges.

### Cockpit textures (Issue #3)
- Interior repainted at 8192 px: seat, belts, floor, walls and consoles.
- Black panel plates at 4096 px, with sharper lettering, worn edges, fine scratches and signs of use.

### HUD (Issue #11)
- Tapes, side texts and roll scale reduced to 80% so they fit inside the glass.
- Shorter long horizon line.
- Flight path marker, pitch ladder spacing, CCIP/CCRP and pipers remain at true scale.

### Systems
- **Landing gear (Issue #4):** animated 3D lever and four working panel lights.
- **Flaps (Issue #5):** cockpit lever synchronized with HOTAS and keyboard.
- **External lights (Issue #10, partial):** switches now drive the lights. The landing, taxi and nav bulbs on the 3D model still do not look lit in daylight.

### Stability (Issues #9 and #15)
- Fixed 1,123 font errors raised while the indicators load. This did **not** eliminate the intermittent freeze described above.

---

## What was tested
- This version of the cockpit loaded in DCS 2.9 and its look was approved by the user.
- With the very same files, DCS froze once at `Spawn Objects` and loaded on a later attempt.
- The FPS impact was not measured. The cockpit model now has about 206,000 triangles.

## Limitations
- Circuit breaker labels and ratings, and the position of the black screws, are illustrative.
- The throttle still uses the old model.
- Pedals are not animated (Issue #18); the stick has little travel and inverted axes (Issue #19).

---

## How to install

1. Download **`A-29B-v0.8.3.zip`** from this release's *Assets*.
2. **Delete the old folder** `Saved Games\DCS\Mods\aircraft\A-29B` (if it exists).
3. Extract the `.zip` into:
   ```text
   Saved Games\DCS\Mods\aircraft\
   ```
   *(Expected final path: `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`)*

---

## What to test and report

- **[Issue #15 (freeze)](https://github.com/peniku/a-29b-BR/issues/15):** how many times it loaded and how many it froze, with the `dcs.log` of the failure.
- **[Issue #3 (cockpit)](https://github.com/peniku/a-29b-BR/issues/3):** look, switch and guard movement, and plate lighting at night.
- **[Issue #11 (HUD)](https://github.com/peniku/a-29b-BR/issues/11):** whether all texts are fully visible inside the glass.
