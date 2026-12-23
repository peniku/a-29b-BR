# A-29B Super Tucano by Pipo — Release Notes (`v1.3.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.2.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.2.0) and earlier.

## Highlights

### Front Panel and Displays Rebuilt
- New centre instruments: standby horizon, climb gauge and top display, with moving speed and altitude tapes.
- New bezels, keys and knobs on both large displays (CMFDs).
- New UFC, radio, GPS, ELT, FUEL and autopilot modules. Autopilot legends are centred on their half of each button.

### Seats, Panels and Switches
- New seat cushions and harness, front and rear.
- Thicker black panel plates and pressed side sheets beside the main panel.
- Levers no longer sink into their base when moved up.
- The FUEL/HYDR/BLEED switch has a new red guard and no longer passes through it.
- The TAXI switch has a red boot, and the knob without a function has a handwritten "INOP" tape.
- The canopy cables now enter their eyelets.

### New Landing Gear — by FellOmega-Rep
- Remodeled legs, wheels, bays, nose lights and nose doors, with tires that bulge under load.
- The folding braces stay joined while the gear moves.
- The gear no longer shakes on the 3D model when parked.

### Throttle Axis for Self-Centering Sticks — by FellOmega-Rep
- New joystick axis `Throttle Rate (self-centering stick)`, for gamepads: the throttle stays where you release the stick. It is unbound by default, and the normal `Thrust` axis works as before.

## Fixes
- **Mirrors without an image:** they now work with every livery. Four missions that used liveries missing from the mod were corrected too.
- **Gear lights:** the three greens and the gear handle light are much brighter when on and dark when off.
- **Standby horizon:** the OFF flag showed with power on; it is now the other way around.

## Known issues
- At full `MAX`, the throttle grip still touches the `ENG` panel switches.
- The warning text on the main gear doors is still blurred.
- The rear cockpit panel and consoles still use the old textures.
- The propeller speed (NP) on the EICAS page is still calculated from engine speed, so it reads about 49 % at ground idle instead of 60 %.
- The nose drops in knife-edge flight ([#24](https://github.com/peniku/a-29b-BR/issues/24)).

## Installation
1. Download **`A-29B-v1.3.0.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*The cockpit and the landing gear were tried together in DCS World before this release. The self-centering throttle axis and the nose door text with each livery have not been confirmed in the game yet. All 30 offline flight model checks passed.*
