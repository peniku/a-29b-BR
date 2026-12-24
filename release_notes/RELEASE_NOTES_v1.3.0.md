# A-29B Super Tucano by Pipo — Release Notes (`v1.3.0`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.2.0`](https://github.com/peniku/a-29b-BR/releases/tag/v1.2.0) and earlier.

## Screenshots

*Taken in DCS World with `v1.3.0`.*

![A-29B Super Tucano in Brazilian Air Force livery on the ground](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-exterior.jpg)

| | |
| :---: | :---: |
| ![Front panel with both large displays and the centre instruments](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-front-panel.jpg)<br>**Front panel:** displays and centre instruments | ![UFC with its keys, knobs and display, above the top display](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-ufc.jpg)<br>**UFC** and top display |
| ![Left console switches for exterior lights and engine start](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-left-panels.jpg)<br>**Left console:** exterior lights and engine start | ![Right console with switches, guards and circuit breakers](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-right-console.jpg)<br>**Right console** and circuit breakers |

![Nose and main landing gear with the nose lights on](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.0-landing-gear.jpg)
**New landing gear** by FellOmega-Rep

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

### Knife-Edge Flight and Speed Loss
- **Knife edge:** with full power and full top rudder, the aircraft now holds knife-edge flight from about 230 kt while losing speed. Slower, or with half rudder, the nose drops ([#24](https://github.com/peniku/a-29b-BR/issues/24)).
- **Propeller drag:** an idling, feathered or broken propeller now slows the aircraft. Before, it lost speed more slowly without a propeller than at idle.
- The rudder is stronger at high speed, so sideslips need more bank.

## Fixes
- **Mirrors without an image:** they now work with every livery. Four missions that used liveries missing from the mod were corrected too.
- **Gear lights:** the three greens and the gear handle light are much brighter when on and dark when off.
- **Standby horizon:** the OFF flag showed with power on; it is now the other way around.

## Known issues
- At full `MAX`, the throttle grip still touches the `ENG` panel switches.
- The warning text on the main gear doors is still blurred.
- The rear cockpit panel and consoles still use the old textures.
- The propeller speed (NP) on the EICAS page is still calculated from engine speed, so it reads about 49 % at ground idle instead of 60 %.

## Installation
1. Download **`A-29B-v1.3.0.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*The cockpit and the landing gear were tried together in DCS World before this release. The self-centering throttle axis and the nose door text with each livery have not been confirmed in the game yet. All 32 offline flight model checks passed.*

> **Updated on 22 Dec 2026:** `A-29B-v1.3.0.zip` was replaced to add the knife-edge and propeller drag changes. If you downloaded it before this update, download it again.
