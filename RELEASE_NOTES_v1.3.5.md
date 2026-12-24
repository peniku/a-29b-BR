# A-29B Super Tucano by Pipo — Release Notes (`v1.3.5`)

> **Project Identity:** Community evolution of the **A-29B Super Tucano for DCS World** (*by Pipo*), built upon the original open-source module created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).
>
> Includes everything from [`v1.3.2`](https://github.com/peniku/a-29b-BR/releases/tag/v1.3.2) and earlier. There is no `v1.3.3` or `v1.3.4`.

## In short
- The **exterior** is now modeled in 3D almost everywhere: panels, doors, latches, grilles, pylons, antennas and lamps that used to be paint.
- The **rear cockpit** has a full 3D panel, consoles, stick, throttle and pedals.
- **Four new liveries**, and 3D side armor for the two Afghan ones.
- A real **rotating beacon**, a clear throttle at `MAX`, and several paint fixes.

## Pictures

*Blender renders of the released models, not in-game screenshots.*

![Three-quarter view of the Afghan YA-1408 livery with side armor](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-exterior.jpg)

| | |
| :---: | :---: |
| ![Two armor plates beside the cockpit with bevelled edges, slotted screws and danger triangles](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-armor.jpg)<br>**Side armor** (Afghan liveries) | ![Engine cowling with panel gaps, latches, doors and grille](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-nose.jpg)<br>**Nose:** cowling gaps, latches and doors |
| ![Top of the left wing with gun bay doors, fuel cap and access panels](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-wing-top.jpg)<br>**Wing top** | ![Underside of the left wing with access panels, louvers and pylons](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-wing-bottom.jpg)<br>**Wing underside and pylons** |
| ![Rear cockpit with panel, displays, stick, throttle and side consoles](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-rear-cockpit.jpg)<br>**Rear cockpit** | ![Red beacon dome with the rotating lamp inside](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/v1.3.5-beacon.jpg)<br>**Rotating beacon** |

### All liveries

*Taken in DCS World while this version was being made. The Afghan pictures are from before the 3D armor.*

![The 10 liveries of the A-29B Super Tucano by Pipo, each with its name](https://raw.githubusercontent.com/peniku/a-29b-BR/main/docs/screenshots/liveries-all.jpg)

## Exterior

### Nose and engine
- **Engine cowling:** the panel seams are real gaps, about 3 mm wide, on both sides.
- **Latches and doors:** six cowling latches, oil filler door with two levers, control door, and round and oval covers.
- **Grilles:** both cooling grilles have solid slats and a screwed frame. There are new slatted slots under the exhausts, plus round and twin louvers.
- **Nose lamp:** real reflector, bulb and glass in place of a picture.
- **Spinner and exhausts:** the spinner tip is up to 9.5 cm longer, to match a scale plan. The exhausts are smoother, with a thicker rounded lip and a flange around each one.

### Fuselage and tail
- **Service doors** with gaps, handles, locks and screws, static ports and tail panels.
- **Emergency handle** in 3D on the left side.
- **Rear air outlet:** framed opening with 11 slats and a dark duct.
- **Antennas and fins:** dorsal, ventral and forward blade antennas, two small fins under the tail, GPS plate with two domes, and the air scoop on the spine.
- **Vertical stabilizer:** access panels, static port and small covers.

### Wings and pylons
- **Top:** gun bay doors with latches, fuel caps and access panels with screws.
- **Underside:** tank access panels, louvers, case ejection slots and drains.
- **Four wing pylons:** access panel, locks, connector and screws on both sides.
- Panels are attached to the matching wing section, so they should break off with it.

### Surface
- **Panel lines and rivets** now have visible depth, at twice the previous texture resolution.
- **The crooked line** above the wing root is gone from every livery that uses the shared textures.

### Lights
- **Rotating beacon:** red dome with a lamp that turns and sweeps its light, 90 flashes per minute. Before, it only blinked. AI aircraft keep the simple blink.

## Liveries
- **New** (from [#32](https://github.com/peniku/a-29b-BR/issues/32)):
  - **FAB 5910 "Senta a Pua"**, Brazilian commemorative scheme.
  - **Ecuadorian Air Force FAE 1017**, digital camouflage.
  - **Embraer Prototype PP-ZTF**.
  - **Embraer Demonstrator PT-ZZM**, two-grey camouflage with shark mouth.
- **Afghan Air Force YA-1408 and 13-2006:** bolted armor plates beside both cockpits, traced from a photo of the real aircraft, 28 mm thick with bevelled edges and 14 large screws per side. They appear only with these two liveries and are visual only: no weight, drag or protection. Old drawing leftovers were removed from the paint.
- **Black strip on the wing leading edge:** straight edge in the Afghan, Colombian, Ecuadorian, FAB 5910, PP-ZTF and PT-ZZM liveries.
- **USAF AFSOC:** the stick grip is no longer white with a chrome trim switch. Downloaded liveries can no longer cause this either.

## Cockpit
- **Rear cockpit:** panel, consoles, stick, throttle, pedals, switches and needles in 3D, moving together with the front ones. The layout is a copy of the front cockpit, not taken from photos of a real rear cockpit.
- **Bulkhead behind the front seat:** closes the view into the rear panel, where parts seemed to float.
- **Throttle:** at `MAX` the grip no longer touches the `ENG` panel switches. The smallest gap is 8.5 mm.

## Loadout menu
- The external tank now shows its capacity: **`A-29B Fuel Tank 230 kg / 508 lb (~287 L)`**. Saved missions keep working.

## Known issues
- **More detail to draw:** the exterior model has about 355,000 triangles and the rear cockpit adds about 600,000. Frame rate was not measured. Please report any drop.
- **Rear cockpit:** the large displays stay dark and the controls cannot be clicked.
- **Loss of energy in tight turns:** users report that too little speed is lost in very tight turns. It is under study, and the flight model is unchanged in this version.
- **APKWS** launch and laser guidance have still not been confirmed in the game.
- **Afghan liveries:** small light patches remain beside the fin lights. The right armor mirrors the left, because the photo shows one side.
- **New liveries:** painted from few photos, so the sides and wing tops that they do not show are interpretation.
- The seam across the top of the cowling and the outline of the windshield base are still texture.

## Installation
1. Download **`A-29B-v1.3.5.zip`** below.
2. Delete any previous `A-29B` folder, then extract the new one into `Saved Games\DCS\Mods\aircraft\`.

*Tried in DCS World by Pipo in several rounds while it was being made, and approved for release.*
