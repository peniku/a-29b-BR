# A-29B Super Tucano by Pipo — Release Notes (`v1.2.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.1.3`](https://github.com/peniku/a-29b-BR/releases/tag/v1.1.3) and earlier.

## Highlights

### New Propeller ([#25](https://github.com/peniku/a-29b-BR/issues/25)) — by FellOmega-Rep
- New blades with their own textures, both spinning and parked.
- The blades feather at shutdown and the propeller coasts down in about 28 seconds.
- On engine start the propeller now begins turning and gains speed. Before, it jumped straight to full blur.

### Automatic Engine Start and Shutdown — by FellOmega-Rep
- **`Win + Home`** starts the engine and **`Win + End`** shuts it down. Both can also be bound to a joystick.
- It moves the real cockpit switches and waits for the real engine speed: about 30 seconds to start and 12 to shut down.
- Set the throttle to idle first. Shutdown works only on the ground, and the parking brake is left ON after a start.

### Throttle and Left Quadrant Rebuilt
- New rounded throttle grip, buttons, covers and quadrant plate, with much sharper textures and relief.
- The `MAX / IDLE / ST / CUT OFF` marks now match the lever position.
- The flap knob is now an upright paddle, as on the real aircraft, and lines up with `UP` and `DN`.
- Signs of use on the throttle and stick buttons.

### Canopy and Glareshield ([#28](https://github.com/peniku/a-29b-BR/issues/28))
- Smooth canopy bow without facets or shoulder kinks, and gaps at the mirror brackets and ceiling strip closed.
- Each side of the glareshield is now one closed sheet with a rubber seal, without see-through holes.
- The air ducts beside the displays are no longer see-through, and two small light leaks were closed.

## Known issues
- At full `MAX`, the throttle grip still touches the `ENG` panel switches.
- The propeller speed (NP) on the EICAS page is still calculated from engine speed, so it reads about 49 % at ground idle instead of 60 %.
- After a ground strike the propeller could keep spinning on the 3D model in `v1.1.3` ([#27](https://github.com/peniku/a-29b-BR/issues/27)). This was not checked again with the new propeller.
- The nose drops in knife-edge flight ([#24](https://github.com/peniku/a-29b-BR/issues/24)).

## Installation
1. Download **`A-29B-v1.2.0.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*The propeller and the canopy, glareshield and throttle were tried in DCS World separately. The final flap knob, the stick button wear and the complete package have not been flown yet. All 28 offline flight model checks passed.*
