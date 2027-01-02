# DCS World A-29B Super Tucano – DCSBrasil

**💬 Join us on Discord:** <https://discord.gg/4BHUXV7B5c> — news, help with the installation, bug reports and liveries.

> **This is the A-29B Super Tucano for DCS World – DCSBrasil** — a community fork dedicated to evolving and fixing the module with a brand-new **open-source 6-DOF External Flight Model (`A29B_EFM.dll`)**, cockpit systems fixes, autopilot improvements, realistic external lighting, DCS 2.9 Multi-Threading stability fixes, and extensive 3D/PBR cockpit upgrades.
>
> **Authors and contributors**
>
> **2026/2027 version, in production by:** Pipo (aka peniku), 1Retalha, FellOmega-Rep, obasso-dcs.
>
> **Original module by:** Luiz Renault, Milaré, PaKo, Malamem, Athos, Dino, Jorge Rodrigues, Paoladelf, Farias, Skypork, CubeBoy, Rudel\_chw, EDAV, Urbi, Nosajthedevil, GOA -\_Max\_, gheoss, and others, who started this free A-29B module at [`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community) and shared it with the DCS World community.
>
> **Attribution:** When sharing, testing, or referencing this modified build, please identify it as **A-29B Super Tucano – DCSBrasil**, and credit the authors and contributors listed above.
>
> **THIS MATERIAL IS NOT MADE OR SUPPORTED BY EAGLE DYNAMICS SA.** Contact the authors on [Discord](https://discord.gg/4BHUXV7B5c).

---

## Screenshots

### Liveries

*Taken in DCS World while `v1.3.5` was being made. The Afghan pictures are from before the 3D armor.*

![The 10 liveries of the A-29B Super Tucano – DCSBrasil, each with its name](docs/screenshots/liveries-all.jpg)

### New in `v1.3.5`

*Blender renders of the released models, not in-game screenshots.*

![Three-quarter view of the Afghan YA-1408 livery with side armor](docs/screenshots/v1.3.5-exterior.jpg)

| | |
| :---: | :---: |
| ![Two armor plates beside the cockpit with bevelled edges, slotted screws and danger triangles](docs/screenshots/v1.3.5-armor.jpg)<br>**Side armor** (Afghan liveries) | ![Engine cowling with panel gaps, latches, doors and grille](docs/screenshots/v1.3.5-nose.jpg)<br>**Nose:** cowling gaps, latches and doors |
| ![Top of the left wing with gun bay doors, fuel cap and access panels](docs/screenshots/v1.3.5-wing-top.jpg)<br>**Wing top** | ![Underside of the left wing with access panels, louvers and pylons](docs/screenshots/v1.3.5-wing-bottom.jpg)<br>**Wing underside and pylons** |
| ![Rear cockpit with panel, displays, stick, throttle and side consoles](docs/screenshots/v1.3.5-rear-cockpit.jpg)<br>**Rear cockpit** | ![Red beacon dome with the rotating lamp inside](docs/screenshots/v1.3.5-beacon.jpg)<br>**Rotating beacon** |

### New in `v1.3.2`

*Blender renders of the released cockpit and missile models, not in-game screenshots.*

![Front cockpit seen from the pilot's head position](docs/screenshots/v1.3.2-cockpit.jpg)

| | |
| :---: | :---: |
| ![Left wall with document pocket, cables, throttle and canopy rail](docs/screenshots/v1.3.2-left-side.jpg)<br>**Left side** | ![Canopy rail with bolts, latch bar, hooks, wiring and pull loop](docs/screenshots/v1.3.2-canopy-rail.jpg)<br>**Canopy rail** |
| ![Canopy handle with ribbed grip and OPEN/LOCK placard, cables entering a flange below](docs/screenshots/v1.3.2-canopy-handle.jpg)<br>**Canopy handle** and cable entry | ![Ejection seat head with padded headrest, straps and red placards](docs/screenshots/v1.3.2-ejection-seat.jpg)<br>**Ejection seat** |
| ![Stick tube with cable, collars and rubber boot, and the ribbed heel plates](docs/screenshots/v1.3.2-stick-floor.jpg)<br>**Stick and floor** | ![White MAA-1B missile on its rail under the wing](docs/screenshots/v1.3.2-piranha.jpg)<br>**MAA-1B Piranha** |

### In game

*Taken in DCS World with `v1.3.0`.*

![A-29B Super Tucano in Brazilian Air Force livery on the ground](docs/screenshots/v1.3.0-exterior.jpg)

| | |
| :---: | :---: |
| ![Front panel with both large displays and the centre instruments](docs/screenshots/v1.3.0-front-panel.jpg)<br>**Front panel:** displays and centre instruments | ![UFC with its keys, knobs and display, above the top display](docs/screenshots/v1.3.0-ufc.jpg)<br>**UFC** and top display |
| ![Left console switches for exterior lights and engine start](docs/screenshots/v1.3.0-left-panels.jpg)<br>**Left console:** exterior lights and engine start | ![Right console with switches, guards and circuit breakers](docs/screenshots/v1.3.0-right-console.jpg)<br>**Right console** and circuit breakers |

![Nose and main landing gear with the nose lights on](docs/screenshots/v1.3.0-landing-gear.jpg)
**New landing gear** by FellOmega-Rep

---

## Summary of Improvements

> **Latest Release:** [`v3.1.1`](https://github.com/peniku/a-29b-BR/releases/tag/v3.1.1) — Download `A-29B-v3.1.1.zip` from [GitHub Releases](https://github.com/peniku/a-29b-BR/releases).
>
> **Quick guides:** [active display, FLIR and GBU-12 in CCRP](docs/GBU-12_FLIR_CCRP_GUIDE.md), and [radar warning receiver](docs/RWR_GUIDE.md).
>
> **To silence the RWR, click the `WARNING` light on the instrument panel**, even when it is not flashing.

### Multi-crew (two players)
| Improvement | Version |
| :--- | :---: |
| **Fully functional multi-crew:** two players in the same aircraft, and either of them can take the control (`J`) | `v3.0.0` |
| **Shared systems:** radios, FLIR, laser, master mode, weapons, `SMS`, autopilot, waypoints, switches and alarms (`bin/A29B_sync.dll`) | `v3.0.0` |
| **Hellfire and Piranha seen by both players**, on the wing and in flight | `v3.0.0` |
| **No more crash when the cockpit is released** (eject, change of aircraft, end of mission) | `v3.0.0` |

### Flight Model (`bin/A29B_EFM.dll`) & Aircraft Physics
| Improvement | Version |
| :--- | :---: |
| **Open-source 6-DOF EFM (`A29B_EFM.dll`)** replacing the legacy closed-source SFM, eliminating uncontrollable rudder yaw-spin and vertical-climb air-freeze | `v0.8.1-efm` |
| Realistic inertia tensor (`{5800, 14500, 11500}`), symmetric main landing gear suspension, and flight-control tuning (roll rate, pitch damping, q-limiting) | `v0.8.1-efm` / `v0.8.2-efm` |
| Fixed stability-to-body moment rotation signs (eliminating artificial adverse yaw during high-AoA rolls) | `v0.8.4` |
| Added **Landing Gear Weight-on-Wheels (WOW) interlock** preventing gear retraction on the ground | `v0.8.4` |
| **Real A-29B / PT6A-68C performance calibration:** `16.1 kN` takeoff thrust curve, `319 KTAS` clean max speed @ 10,000 ft, `35,000 ft` service ceiling (`~109 fpm`), external stores parasite drag, takeoff spiraling slipstream, and `+7.0 / -3.5 G` limits | `v0.9.0` |
| **Progressive structural limits & buffet:** over-G, `Vne` overspeed flutter/failure, and `Vfe`/`Vlo` flap & gear overspeed jam/damage (repairable) | `v0.9.0` |
| Fixed **right main wheel rotation (`arg 103`)** on the ground with smooth airborne spin-down | `v0.9.0` |
| Fixed **oversized propeller blur halo** by returning `ED_FM_PROPELLER_1_PITCH` in radians for DCS `3ARG_PROC_BLUR` | `v0.9.0` |
| **Ground Propeller Reverse / Beta pitch (`LAlt + R` / HOTAS)** for short-field braking (ground-only, auto-disengages airborne) | `v0.9.1` |
| **PT6A-68C thermal (`T5`/ITT) & torque limits** (`ENG LMTS` warning + progressive power degradation if held `> 180 s`) + **Combat Damage (`ed_fm_on_damage`)** for wings, control surfaces, and engine | `v0.9.1` |
| **Realistic Cold-Start propeller spin-up** (`3ARG_PROC_BLUR` `rad/s` + progressive free-turbine ramp) and **clean PT6A-68C exhaust** (removed white smoke streaks beside canopy/prop) | `v0.9.1` |
| **Progressive hydraulic wheel brake curve** (`0.15x + 0.85x^2.2`) & calibrated brake torque (`4,800 N·m` per wheel) for smooth taxi modulation | `v0.9.1-hotfix1` |
| **Working landing gear struts & brake torque fix ([#7](https://github.com/peniku/a-29b-BR/issues/7)):** the gear settings are now part of the flight model table, with springs, damping and strut travel (`15 cm`) set for the real weight, true wheel radii and brake torque recalculated for them (`2,400 N·m` per wheel, `~0.45 G` target) | `v1.1.2` |
| **Stall & high-alpha drag calibrated on a published EMB-314 flight test:** stall speeds, buffet warning and gentle wing rock follow the real aircraft, and pulling full aft stick in a turn now costs speed | `v1.1.3` |
| **Propeller feathering, coast-down and real propeller speed for the blur ([#25](https://github.com/peniku/a-29b-BR/issues/25)):** the blades feather at shutdown, stop after about 28 s and start turning before they blur (by FellOmega-Rep) | `v1.2.0` |
| **Steady landing gear when parked:** the drawn struts no longer shake; suspension forces are unchanged (by FellOmega-Rep) | `v1.3.0` |
| **Knife-edge flight and propeller drag ([#24](https://github.com/peniku/a-29b-BR/issues/24)):** full top rudder holds knife edge from about 230 kt while losing speed, and an idling, feathered or broken propeller now slows the aircraft | `v1.3.0` |
| **Whole flight model adjusted** to be closer to the real aircraft, with feedback from people who have flown the A-29: drag of each store, engine power with altitude and heat, stall, climb, glide, fuel and airbrake | `v3.0.0` |
| **Speed warning from 320 kt** and a stall voice closer to the stall | `v3.0.0` |

### Damage Model
| Improvement | Version |
| :--- | :---: |
| **Breakable airframe (`a-29b.EDM`):** wings (root / mid-span / tip), tail, fin, stabilizers and all control surfaces tear off, with broken ribs and spars inside | `v1.0.0` |
| **Real collision model (`A-29B-collision.EDM`):** 35 damage cells built from the A-29B geometry, replacing one inherited from another aircraft | `v1.0.0` |
| **17 matching debris models** (`A-29B-oblomok-*.edm`) replacing files DCS 2.9 rejected, and **fire points** on the real tank, wing and engine positions | `v1.0.0` |
| **Breakup physics (`A29B_EFM.dll`):** 50% lift loss and unrecoverable roll without a wing, zero authority for destroyed surfaces, instability without tail or fin, and wing tank **fuel leaks** | `v1.0.0` |
| **Propeller ground strike ([#27](https://github.com/peniku/a-29b-BR/issues/27), partial):** a light brush costs thrust and causes vibration; a hard strike or belly landing breaks the propeller and stops the engine until repair | `v1.1.3` |

### Autopilot & Cockpit Systems
| Improvement | Version |
| :--- | :---: |
| Restored **Landing Gear lever animation** (`arg 821`) and all 4 gear indicator lights (3 green + in-transit red) | `v0.8.3` |
| Bidirectional **Flaps lever sync** between cockpit clicks and HOTAS/keyboard | `v0.8.3` |
| Single-source-of-truth **Gear & Flap lever sync** directly from `A29B_EFM.dll` (reverts lever if WOW blocks retraction) | `v0.8.4` |
| Fixed **3D cockpit stick** full travel and pitch/roll axis directions + restored **3D rudder & brake pedal animations** | `v0.8.4` |
| Removed broken `PNT_851` / `PNT_861` clickables (`0` log errors) and added **Landing Gear Emergency Down** keyboard/HOTAS bindings (`LCtrl+LShift+G`) | `v0.8.5` |
| **Functional Autopilot `HDG` Hold (`PNT_432`)** tracking the ADHSI heading bug (`±25°` bank, standalone or with `ALT`) + **silky-smooth `ALT`/`HDG`/`RP` servo engagement** | `v0.9.0` |
| **Autopilot `NAV` (`PNT_435`) & ILS `APR`/`GS` (`PNT_436`, `PNT_437`)** tracking UFCP/CMFD waypoints and ILS localizer/glideslope | `v0.9.1` |
| **Landing Gear & Flaps Warnings:** airborne low-throttle `LDG GEAR` warning + functional `BEEP SUPPRESS`, plus on-screen messages & **Master Warning** on gear/flaps overspeed damage | `v0.9.1` |
| **Built-in 3-page Kneeboard (`RShift + K`)** with Checklists, V-Speeds/G-Limits/PT6A-68C Envelope, and Autopilot/Controls/Weapons Guide | `v0.9.1` |
| **Working digital clock / chronometer** on the front panel: mission time, elapsed time, time setting, display test and 60-segment seconds ring, with clickable and bindable `SEL` / `CTRL` buttons | `v1.1.0` |
| **Automatic engine start (`Win+Home`) and shutdown (`Win+End`)** moving the real cockpit switches and waiting for the real engine speed (by FellOmega-Rep) | `v1.2.0` |
| **Throttle axis for self-centering sticks**, for gamepads: the throttle stays where the stick is released (by FellOmega-Rep) | `v1.3.0` |
| **FLIR page that works:** zoom, polarity, track, fast cage, laser, code entry, three slew speeds, and a HUD mark where the FLIR points | `v1.4.0` |

### Stability (DCS 2.9 Multi-Threading)
| Improvement | Version |
| :--- | :---: |
| Eliminated `1,123` `COCKPITBASE` font-type errors (`ceStringSLine` vs. `ceTexPolyFont`) across CMFD/HUD indicators | `v0.8.3` |
| **Fixed intermittent `Spawn Objects` freeze** by serializing `CMFD`, `HUD`, and `UFCP` `page_subsets` to eliminate the DCS 2.9 MT race condition in `ccIndicator::initPages` | `v0.8.6` |

### Cockpit 3D, Displays & PBR Textures (1st-Version FAB A-29B)
| Improvement | Version |
| :--- | :---: |
| Smoothed low-poly **canopy arch, windshield frame, and glass** (`1,098 → 4,760` tris) + 3D rivets and clean rubber seals | `v0.8.3` |
| Overhauled **right console, 3D circuit breakers, worn 4K panel plates, metal toggle switches, knobs, guards, screws, and glareshield tabs** | `v0.8.3` |
| Compact **HUD layout** + lowered **heading box and heading scale** cleanly inside the combiner glass while keeping all conformal symbology 1:1 | `v0.8.3` / `v0.8.5` |
| Authentic **FAB `FS 36231` front panel PBR**, satin glareshield, and **high-contrast matte VSI dial** | `v0.8.6` |
| **CMFD glass reflection, subtle LCD backlight vignette, and softer symbology** | `v0.8.6` |
| Fixed **`PROP` switch** metal material (`ICE PROT` panel), recessed floor plates, stick module & boot, and **new 3D stick grip + visible pedal linkage** | `v0.8.6` / `v0.8.7` |
| **Livery-proof inner canopy frame (`A29B_frame_int`)** with dedicated interior textures + **4K EDA livery & DXT5 mipmapped `a29b_01` RoughMet maps** fixing pitch-black shaded fuselage skins | `v0.9.1` |
| **Cockpit v10 & v11 3D overhaul:** milky-white backlit gear handle, larger domed gear lights, black T-cap on `LDG` switch, real 3D bolted sheet-metal leg/console/pedestal/seat plates with recesses, real gaps, **213 screws & 108 rivets**, and painted fake black lines removed (v11.1 canopy-open screw binding fix) | `v0.9.1` / `v0.9.1-hotfix1` |
| **Cockpit v12 movable canopy bow & interior hardware rebuild ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** 3-step steel canopy bow and rigid side rails with continuous outer fin, straight windshield seam (`±0.5 mm`), slim tapered side fairing, symmetric clickable rearview mirrors, functional 360° backlit standby magnetic compass (`arg 757`), Embraer wire harness with markers & subtle G-load flex (`arg 758`), canopy breaker grip, rounded left grab handle, utility spotlights, and side-rail lock hardware bound to the movable canopy (`arg 26`) | `v1.0.1` |
| **Straight solid-metal canopy side rails ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** both rails now run as one straight block from the rear splice to the front elbow, with rivets, wire loom, clips and lock hardware re-seated on the new surface | `v1.0.2` |
| **4K Liveries Pack Expansion:** refreshed **4K EDA** livery (`4096×4096` DXT5, 13 mipmaps) and two new **4K Afghan Air Force** liveries — **`Afghan Air Force (YA-1408)`** and **`Afghan Air Force / USAF FMS (13-2006)`** using shared 4K `a29b_01_RoughMet` | `v1.0.2` |
| **Cockpit v13 Throttle, Left Console, Floor Wear & Canopy Polish ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** sculpted satin-black Embraer L-head throttle grip + billet CNC mount, braided HOTAS wire loom, pleated gaiter, red idle/cutoff trigger, detent gate, 17 animated chrome left-console toggles, dual-tone red/hazard MIL-SPEC shutoff guard, coiled ICS cable, centered smooth `SALVO` collar & concave button, 3 MIL-SPEC green gear lamps (`DIM → / PRESS TO TEST` non-glowing bezel + glowing concave scratched emerald lens), F-5E-inspired weathered side plates, black rubber heel-scuff wear on both rudder floor tracks, closed canopy glass seam (`M43`), smooth circular canopy bow arch, Bishop-frame rail cables & left grab handle, surface-mounted chrome wire grommets, Embraer canopy lock placard & mechanical latch guide | `v1.1.0` |
| **Canopy arch & side-rail matched paint ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** replaced flat single-colour arch/rail paint with a seamless 3D-baked `4096×2048` painted PBR surface matching the neighbouring cockpit frame grey, with soft tonal variation, fine speckle, light edge wear, and subtle dirt around rivets/cables, plus a `≤ 1 mm` tilt fix eliminating skin clipping on the right lock plate | `v1.1.1` |
| **Smooth canopy bow and one-piece glareshield ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** no facets or shoulder kinks, closed gaps, sealed glareshield sheets, and air ducts that are no longer see-through | `v1.2.0` |
| **Throttle grip and left quadrant rebuilt:** rounded grip, buttons, covers and deck plate with `4096×4096` textures and normal map, scale marks matched to the lever, upright flap paddle, and worn throttle and stick buttons | `v1.2.0` |
| **Front panel rebuilt:** centre instruments, CMFD bezels, UFC, radio, GPS, ELT, FUEL and autopilot modules, thicker panel plates and side sheets, with `4096×4096` textures | `v1.3.0` |
| **New seat cushions and harness**, front and rear | `v1.3.0` |
| **Brighter gear lights and handle light, mirrors with an image in every livery**, levers that no longer sink into their base, and a new red guard on the FUEL/HYDR/BLEED switch | `v1.3.0` |
| **Front cockpit detail pass:** ejection seat head with rails, harness, tubes and placards, new stick tube with rubber boot, ribbed heel plates, and side walls with cables, stiffeners and a document pocket | `v1.3.2` |
| **Left canopy rail and handle rebuilt from Brazilian Air Force photos ([#28](https://github.com/peniku/a-29b-BR/issues/28)):** bolted strip, latch bar with hooks, wiring, pull loop, safety pin, and a ribbed handle with an OPEN/LOCK placard | `v1.3.2` |
| **Matte interior paint** without clouds or streaks, with small chips and scratches, and cream knobs that no longer turn white in sunlight | `v1.3.2` |
| **Colombian Aerospace Force livery** (`FAC 3106`, [#32](https://github.com/peniku/a-29b-BR/issues/32)) | `v1.3.2` |
| **Rear cockpit in 3D:** panel, consoles, stick, throttle, pedals, switches and needles that move with the front ones; displays stay dark | `v1.3.5` |
| **Bulkhead behind the front seat, and a throttle that clears the `ENG` switches at `MAX`** | `v1.3.5` |

### Exterior 3D & Liveries
| Improvement | Version |
| :--- | :---: |
| **Nose in 3D:** cowling panel gaps, latches, service doors, grilles, louvers, nose lamp, longer spinner and thicker exhaust lips with flanges | `v1.3.5` |
| **Fuselage and tail in 3D:** service doors, emergency handle, rear air outlet, antennas, air scoop, small fins, and panels on the vertical stabilizer | `v1.3.5` |
| **Wings and pylons in 3D:** gun bay doors, fuel caps, access panels, louvers, ejection slots, and details on the four wing pylons | `v1.3.5` |
| **Panel lines and rivets with visible depth** in an `8192×8192` normal map, without the crooked line above the wing root | `v1.3.5` |
| **Four new liveries ([#32](https://github.com/peniku/a-29b-BR/issues/32)):** FAB 5910 "Senta a Pua", Ecuadorian FAE 1017, Embraer PP-ZTF and Embraer PT-ZZM | `v1.3.5` |
| **3D side armor on the two Afghan liveries**, traced from a photo, with bevelled edges and large screws; visual only | `v1.3.5` |
| **Straight panel gaps cut into the skin**, rebuilt wing pylons, wing guns with perforated jackets, and sharp text on the main gear doors | `v1.4.0` |
| **Lighter on the graphics card:** BC7 textures (5.0 GB to 2.0 GB of video memory with the cockpit), fewer triangles and five exterior levels of detail | `v1.4.0` |
| **Livery paint fixes:** straight black strip on the wing leading edge in seven liveries, cleaner Afghan paint, and no more white stick grip with USAF AFSOC | `v1.3.5` |
| **Portuguese Air Force livery** (`FAP 25303`), repainted Afghan liveries and a Dirty version of each | `v3.1.0` |
| **Canopy hinges in 3D on every livery**, with a canopy that turns about their pins | `v3.1.0` |
| **One-piece right armor plate on the Afghan liveries**, as on the real aircraft | `v3.1.0` |
| **Dark metal exhausts, shorter wing walk strips and complete flap warnings** | `v3.1.0` |

### External Lights & Weapons
| Improvement | Version |
| :--- | :---: |
| Fixed **Pylon 3 vs. FLIR (Pylon 6) 3D clipping** via official DCS `forbidden` mutual-exclusion rules | `v0.8.4` |
| Fixed external light draw args (Strobe, Formation, Taxi `AUTO` on WOW) + bypassed G-buffer emissive clamp for **daylight-visible Landing, Taxi, Nav, Strobe, and Search 3D bulbs** | `v0.8.4` – `v0.8.6` |
| **Rotating beacon:** red dome and a lamp that turns and sweeps its light, 90 flashes per minute | `v1.3.5` |
| **External tank name shows its capacity:** 230 kg / 508 lb / ~287 L | `v1.3.5` |
| **GBU-12 in CCRP on the point tracked by the FLIR**, with no waypoint ([guide](docs/GBU-12_FLIR_CCRP_GUIDE.md)) | `v1.4.0` |
| **Weapons use the laser code typed by the pilot** (`1111` to `1788`), instead of always `1688` | `v1.4.0` |
| **FLIR keeps the picture and the laser over and behind the aircraft**, with a faster turret and working `2X` zoom steps | `v1.4.1` |
| **Autopilot `ALT` holds only the altitude** and leaves the heading free | `v1.4.1` |
| **MAA-1B Piranha**, the Brazilian infrared air-to-air missile, on pylons 1 and 5 | `v1.3.2` |
| **APKWS laser-guided rockets** (M151 and M282) on pylons 1, 2, 4 and 5, guided by the FLIR turret's laser | `v1.3.2` |
| **Radar warning receiver** with the `EW` page and lock and launch alarms | `v1.5.0` |
| **SAM sites of the mission on the `HSD` and `ADHSI`**, with their maximum range | `v1.5.0` |
| **AGM-114K Hellfire** on the four wing pylons, guided by the FLIR turret's laser | `v1.5.0` |
| **Voice and tone alarms:** stall, over G, speed, landing gear, altitude, bingo and more | `v1.5.0` |
| **`ADHSI` views:** split, attitude only or map only | `v1.5.0` |
| **A wing breaks off above its G limit, and the propeller stays bent after a ground strike** | `v1.5.0` |
| **Working mission editor failures** (engine, `HYDRO`, `AUTOPILOT`), external fuel transfer switch, `PFL`, `BIT` and UFCP pages | `v1.5.0` |
| **Playable rear seat** with live displays and clickable controls | `v2.0.0` |
| **Independent rear CMFDs**, with `IND` to repeat the front ones | `v2.0.0` |
| **Switches of its own in each cockpit:** the aircraft obeys the last one moved | `v2.0.0` |
| **Cockpit phone:** SA map, checklists, airfields, weapons guide, notepad and map waypoint | `v2.0.0` |
| **The FLIR uses the AN/AAQ-28 Litening stock of the base**, with our own model kept (for bases with limited munitions; multiplayer test pending) | `v2.1.0` |
| **FLIR to a waypoint and track type buttons** (`WPT`, `TYPE`), and a start-up message while the camera cools | `v2.1.0` |
| **Autopilot lights by state** (red, yellow, green), HDG bug that keeps moving while held, and tighter turns on the ground | `v2.1.0` |
| **FLIR turret in step with the picture**, a laser that does not overheat or wear out, and messages that say why it stopped | `v2.1.1` |
| **Rudder centred, straight and as thick as the fin at the joint** | `v2.1.1` |
| **Own engine and propeller sounds**, outside and in the cockpit, instead of the P-51 propeller and the Su-25 jet | `v2.1.2` |
| **`HSD` page for navigation:** larger map, route lines, waypoint data, ground speed, track and wind | `v2.2.0` |
| **`HUD` page of the CMFDs with a copy of the HUD**, in the front and rear cockpits | `v2.2.0` |
| **Propeller reverse takes 3 seconds**, with thrust that follows the engine | `v2.2.0` |
| **HUD symbols stay inside the glass**, and the bomb fall line is correct in a dive with crosswind | `v2.2.0` |
| **CMFD fixes:** waypoint distances, wind, `DTE`, `SMS` and `MENU 1` buttons | `v2.2.0` |
| **FLIR turret in grey**, as in photos of the real aircraft | `v2.2.0` |
| **Open canopy sound:** louder propeller, exhaust and turbine, and wind if the canopy is lost in flight | `v2.2.0` |
| **CCIP piper over the real impact point**, and a range circle for rockets and gun ([#55](https://github.com/peniku/a-29b-BR/issues/55)) | `v3.0.0` |
| **Ventral fuel tank** (224 kg), and wing tanks with 243 kg each | `v3.0.0` |
| **EICAS fuel totalizer that counts down**, with a joker at half of the total fuel | `v3.1.0` |
| **A sound for each engine phase:** starter, igniters, run-down, reverse and more | `v3.1.0` |
| **Correct bomb time to impact and maximum range cue** on the HUD (by `guiguifraga`) | `v3.1.1` |
| **FLIR laser that works after a cold start**, and waits for the FLIR to be ready | `v3.1.1` |
| **Parking brake and autopilot lights that stay off without power** | `v3.1.1` |
| **RWR tones that stop when the threat ends**, a beep for a new radar and a `WARNING` light that flashes on a missile launch ([guide](docs/RWR_GUIDE.md)) | `v3.1.1` |
| **AIM-9M on a LAU-7 rail**, clear of the lowered flap ([#83](https://github.com/peniku/a-29b-BR/issues/83)), and no more GBU-16 | `v3.1.1` |

---

## Roadmap (After `v1.0.0`)

Remaining items, tracked in **[Issue #22](https://github.com/peniku/a-29b-BR/issues/22)**:

- **Damage Model:** bullet-hole visuals on the nose and fuselage, a separating canopy, and hit-point tuning from flight feedback.
- **Cold Start & Quality of Life:** full cockpit Cold Start audit with `A29B_EFM.dll`, and more ready-to-fly Caucasus QuickStart missions.
- **Visuals & Night Ops:** Night/NVG cockpit & external lighting audit, plus remaining 3D/PBR cockpit upgrades (left console & Martin-Baker Mk.10LCX seat).

---

This is a free open source EFM A-29B independent module for DCS World. By independent it is meant that it does not require any other modules to work.

The development is in a very early stage, but the author has decided on releasing it in hopes it will help others on the implementation of modern aircraft systems using EFM/SFM.

All aircraft systems implemented in Lua can be freely used in other non-paid DCS World Modules.
All aircraft systems implemented in C++ can be freely used in other non-paid public open-source DCS World Modules on request.

# Download

[Livery Pack](https://mega.nz/file/UAxUmYAY#0PyL3pO6i5x2QTrBWEkE5LsqeKFW5IuSJG_Er42PAas)

**Stream Deck profile (optional):** [`A-29B-StreamDeck.zip`](https://github.com/peniku/a-29b-BR/releases/latest/download/A-29B-StreamDeck.zip), a separate file in each release. For the Stream Deck XL, with pages for start, lights, flight and both displays, whose texts appear on the keys. Installation in [`README.txt`](./StreamDeck/README.txt).

# Tutorial videos 

(Pt-BR by [Lucas Orsi](https://www.youtube.com/user/lucaoorsi)) - English subtitles now available.
- [Startup](https://www.youtube.com/watch?v=9XkSzbTcajE&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=1)
- [Taxi, takeoff and navigation](https://www.youtube.com/watch?v=zL0vY9_0fGU&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=3)
- [Visual landing](https://www.youtube.com/watch?v=0UId68gH33M&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=4)
- [Cutoff](https://www.youtube.com/watch?v=RPF_G8d9tMI&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=2)
- [Waypoints](https://www.youtube.com/watch?v=ZrFa4Mv7TUA&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=5&t=3s)
- [A/G Attack](https://www.youtube.com/watch?v=TyX-CzaA5FM)
- [A/A Attack](https://www.youtube.com/watch?v=m_SypnfGmYI&t=84s)
- [Selective Jettison](https://www.youtube.com/watch?v=TpYuuaqGLNk&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=9)
- [Manual Waypoint Navigation](https://www.youtube.com/watch?v=-cCLETzwebo&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=10&t=9s)
- [CCRP A/G Mode](https://www.youtube.com/watch?v=pwJYzBodbko&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=11)
- [CCRP A/G Mode CBU-97](https://www.youtube.com/watch?v=pQjlXoj7K1I&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=11)
- [HUD Modes](https://www.youtube.com/watch?v=VxT5uo5PYAg&list=PL-ajZ7qxQPDTFGGIr4x7eqEffvYifZbfA&index=12)

(En by [Grim Reapers](https://www.youtube.com/channel/UCZuXjkFY00p1ga3UyCBbR2w))
- [Install, Setup, Startup, Cockpit, Pages, Nav & Weapons Guide](https://youtu.be/gATHRMtI_vM)

(En by [311Gryphon](https://www.youtube.com/channel/UCR0ojtQ0Srh2y2O4pelFrDA))
- [Startup](https://www.youtube.com/watch?v=QbKsh-kPhIA)
- [Adding Waypoints via UFCP](https://www.youtube.com/watch?v=w6eE9TJt06U&list=PLo5YmN6D-iCADAvM0M1KvUKSfJjQYg4gF&index=2)
- [Selective Jettison](https://www.youtube.com/watch?v=OTM4-N1nNzE&list=PLo5YmN6D-iCADAvM0M1KvUKSfJjQYg4gF&index=3)
- [Air to Air Weapons](https://www.youtube.com/watch?v=TumUprFdE6M&list=PLo5YmN6D-iCADAvM0M1KvUKSfJjQYg4gF&index=4)
- [CCIP Weapons](https://www.youtube.com/watch?v=-2gN9zJngLE&list=PLo5YmN6D-iCADAvM0M1KvUKSfJjQYg4gF&index=5)

(En by [sidekick65](https://www.youtube.com/channel/UC4kJt_8Jw9ByL10ar6b8rQg))
- [First Impressions](https://www.youtube.com/watch?v=c6yp--xPpaA)

# ED Forum

[A-29 Super Tucano](https://forums.eagle.ru/topic/265017-a-29-super-tucano/)

# For server owners

Your DCS server can have its own app in the A-29B cockpit phone, with your name and icon: players online, zones, missions, events and the pilot's rank and credits. You need a small web API (`https`) that gives this data.

*Needs a version newer than `v3.1.1`, for you and your pilots.*

**How to add it:** [`docs/PHONE_SERVER_APP.md`](docs/PHONE_SERVER_APP.md). Questions? Ask on our [Discord](https://discord.gg/4BHUXV7B5c).

# Changelog

## Version 3.1.1 - 30 Dec 2026

Full notes in [`RELEASE_NOTES_v3.1.1.md`](./release_notes/RELEASE_NOTES_v3.1.1.md). Includes everything from `v3.1.0`.

### Added
- Beep for a new radar and flashing `WARNING` light on a missile launch.
- Optional profile for the Stream Deck XL, as a separate download.

### Changed
- AIM-9M on a LAU-7 rail. Old missions keep the old one until the payload is changed and saved.

### Fixed
- Bomb time to impact and maximum range cue on the HUD.
- FLIR laser that did not work after a cold start.
- Parking brake and autopilot lights on without power.
- RWR lock and launch tones that did not stop when the threat ended.
- AIM-9M clipping through the lowered flap.

### Removed
- GBU-16, which clipped through the lowered flap.

## Version 3.1.0 - 29 Dec 2026

Full notes in [`RELEASE_NOTES_v3.1.0.md`](./release_notes/RELEASE_NOTES_v3.1.0.md). Includes everything from `v3.0.0`.

### Added
- Portuguese Air Force livery (`FAP 25303`), and a Dirty version of each Afghan livery.
- Canopy hinges in 3D on every livery.
- Sounds for each engine phase.

### Changed
- Afghan liveries repainted, with a one-piece armor plate on the right side.
- Exhausts in dark metal, and wing walk strips that stop before the flap.
- Ejection seat triangles lower on `FAB 5910`, `FAC 3106` and `PP-ZTF`.

### Fixed
- EICAS fuel totalizer that did not count down, and joker and bingo that ignored the external tanks.
- Flickering broken propeller.

## Version 3.0.0 - 28 Dec 2026

Full notes in [`RELEASE_NOTES_v3.0.0.md`](./release_notes/RELEASE_NOTES_v3.0.0.md). Includes everything from `v2.2.0`.

### Added
- **Fully functional multi-crew:** both seats share radios, FLIR, laser, weapons, `SMS`, autopilot, navigation, switches and alarms (`bin/A29B_sync.dll`, source in `SYNC/src`).
- Range circle for rockets and gun on the HUD, and a ventral fuel tank.

### Changed
- Whole flight model adjusted to be closer to the real aircraft, with feedback from people who have flown the A-29 (`A29B_EFM.dll`).
- Only the player with the control moves the stick, throttle and pedals.
- Speed warning and buffet from 320 kt, flap limit 180 kt, and a stall voice about 4 kt before the stall.

### Fixed
- Hellfire and Piranha not seen by the other player.
- CCIP piper beyond the real impact point ([#55](https://github.com/peniku/a-29b-BR/issues/55)).
- DCS closed by itself when the cockpit was released.
- Rear cockpit: missing gear knob and lights, trembling stick, flickering broken propeller.

## Version 2.2.0 - 27 Dec 2026

Full notes in [`RELEASE_NOTES_v2.2.0.md`](./release_notes/RELEASE_NOTES_v2.2.0.md). Includes everything from `v2.1.2`.

### Added
- `HSD`: route lines, half range ring, heading, selected heading, ground track, waypoint data, ground speed and wind.
- `HUD` page of the CMFDs: copy of the HUD symbols, loaded from the HUD itself.
- Cockpit sound with the canopy open or lost (`Systems/airframe_sound.lua`).

### Changed
- `HSD`: compass rose up to three times larger, smallest range 10 NM. Thin aircraft symbol on the `HSD` and `ADHSI`.
- Propeller reverse takes 3 seconds in each direction (`A29B_EFM.dll`).
- FLIR turret in grey.

### Fixed
- Waypoints 15 % too far on the `HSD`, also the selected one on the `ADHSI`, and drawn over the button labels.
- HUD symbols outside of the glass, and the flight path marker in a dive with crosswind.
- Wind on the `NAV` page, false failures and disk reads of the `DTE`, `SMS` buttons 25 and 26, `MSMD RST` and `SG RST` of `MENU 1`.

## Version 2.1.2 - 27 Dec 2026

Full notes in [`RELEASE_NOTES_v2.1.2.md`](./release_notes/RELEASE_NOTES_v2.1.2.md). Includes everything from `v2.1.1`.

### Added
- Own engine, propeller and turbine sounds, outside and in the cockpit (`Sounds/Sounders/Aircraft/Planes/A-29B.lua`, `sounderName` in `A-29B.lua`).
- Cockpit sounds for wind, buffet before the stall and at high G, and the air around gear and flaps (`Systems/airframe_sound.lua`).

### Fixed
- DCS played the P-51 propeller outside and the Su-25 jet engine in the cockpit.

## Version 2.1.1 - 27 Dec 2026 (hotfix)

Full notes in [`RELEASE_NOTES_v2.1.1.md`](./release_notes/RELEASE_NOTES_v2.1.1.md). Includes everything from `v2.1.0`.

### Changed
- The laser of the FLIR no longer overheats or wears out (`bin/avSimplest.dll`).
- `LASER MASKED` was replaced by messages with the reason: `FLIR NOT READY`, `FLIR FAILED`, `LASER NOT READY`, `LASER OFF: CAGE`, `LASER OFF: LOOK`, `LASER STOPPED`.

### Fixed
- The FLIR turret model turned only half of the angle of the picture (`bin/avSimplest.dll`).
- Rudder off centre, turned by 1.4 degrees, thinner than the fin and with a step in the trailing edge (`Shapes/a-29b.EDM`, its LODs and `A-29B-oblomok-rudder.edm`).

## Version 2.1.0 - 27 Dec 2026 (hotfix)

Full notes in [`RELEASE_NOTES_v2.1.0.md`](./release_notes/RELEASE_NOTES_v2.1.0.md).

### Added
- **`WPT` and `TYPE` buttons on the FLIR page (`Systems/CMFD/flir.lua`, `CMFD/Indicator/CMFD_FLIR.lua`)** and the command `FLIR to Waypoint`.
- **`FLIR COOLING / PLEASE WAIT`** while the camera starts (`CMFD/Indicator/CMFD_FLIR.lua`).
- **Phone:** typed coordinates in the map waypoint app and a `FLIR to a waypoint` guide.

### Changed
- **FLIR stock (`loadout.lua`, `bin/avSimplest.dll`):** the FLIR uses the AN/AAQ-28 stock of the base. Aimed at the "not available" message on servers; not tested in multiplayer yet.
- **Tighter turns on the ground below 16 kt (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`).**
- **Autopilot lights by state (`Systems/autopilot.lua`)**, continuous movement of the heading bug (`Systems/CMFD/adhsi.lua`) and slower FLIR slew with TDC buttons.

### Fixed
- The FLIR stayed locked after `LOOK` / `WPT` of the UFCP.
- HUD symbols were drawn on the CMFDs, and OSS 22 of the right CMFD was under OSS 21.
- Smears around the bolt holes of the HUD support, and the compass bracket without texture and with visible triangles (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_canopy_v12*.dds`).

## Version 2.0.0 - 26 Dec 2026

Full notes in [`RELEASE_NOTES_v2.0.0.md`](./release_notes/RELEASE_NOTES_v2.0.0.md).

### Added
- **Playable rear seat (`A-29B.lua`, `Views.lua`, `Cockpit/Scripts/REAR/`, `Systems/crew.lua`, `Cockpit/Shape/Cockpit_A-29B.EDM`)** with displays, clickable controls and keys to change seat and request control.
- **Independent rear CMFDs (`Systems/cmfds.lua`, `REAR/CMFD_*.lua`)**, each with its own pages, brightness and FLIR picture.
- **Switches of its own in each cockpit (`REAR/REAR_switches.lua`).** The start and electrical panels are only in front.
- **Cockpit phone (`Cockpit/Scripts/PHONE/`, `Systems/PHONE/`)** with six apps.

### Fixed
- The Mission Editor kept showing the previous aircraft after the A-29B was selected (`A-29B.lua`).

## Version 1.5.0 - 25 Dec 2026

Full notes in [`RELEASE_NOTES_v1.5.0.md`](./release_notes/RELEASE_NOTES_v1.5.0.md).

### Added
- **Radar warning receiver (`Cockpit/Scripts/Systems/rwr.lua`, `Systems/CMFD/ew.lua`, `Systems/alarm_rwr.lua`)** with the `EW` page and lock and launch alarms.
- **SAM sites on the map (`Systems/CMFD/threats.lua`, `Systems/CMFD/map.lua`, `CMFD/Indicator/CMFD_MAP.lua`).**
- **AGM-114K Hellfire (`missiles.lua`, `A-29B.lua`).**
- **Voice and tone alarms (`Systems/alarm_voice.lua`, `Sounds/`).**
- **`ADHSI` views (`CMFD/Indicator/CMFD_ADHSI.lua`).**
- **Wing torn off by G, bent propeller, mission editor failures and fuel transfer (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`, `Shapes/a-29b*.EDM`).**
- **UFCP pages** `CRUS`, `TK/L`, `ACAL` and cartridge points, and a countermeasures program key.

### Fixed
- The `HSD` was drawn on top of the `ADHSI` and was missing from its own page.
- The `DEP`/`CTR` button of the `HSD`, the last flare and chaff, and `MARK` and `FIX` on the UFCP.

## Version 1.4.1 - 24 Dec 2026 (hotfix)

Full notes in [`RELEASE_NOTES_v1.4.1.md`](./release_notes/RELEASE_NOTES_v1.4.1.md).

### Fixed
- **FLIR lost the target when flying over it (`bin/avSimplest.dll`):** the A-10C Litening rules that stopped the laser and blanked the picture no longer apply, and the turret tracks at up to 360 degrees per second.
- **FLIR `2X` zoom steps (`Cockpit/Scripts/FLIR/device.lua`)** zoomed out instead of in.
- **Autopilot `ALT` (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`)** also held the heading. It now holds only the altitude.

## Version 1.4.0 - 24 Dec 2026

Full notes in [`RELEASE_NOTES_v1.4.0.md`](./release_notes/RELEASE_NOTES_v1.4.0.md).

### Added
- **CCRP on the FLIR point (`Cockpit/Scripts/Systems/weapon_system.lua`)**, with no waypoint.
- **FLIR page functions (`Cockpit/Scripts/Systems/CMFD/flir.lua`, `CMFD/Indicator/CMFD_FLIR.lua`, `FLIR/flir_config.lua`):** buttons, track, laser code entry, slew speeds and laser messages.
- **FLIR mark on the HUD (`Cockpit/Scripts/Systems/hud.lua`, `HUD/Indicator/HUD_GRID.lua`).**
- **Exterior levels of detail (`Shapes/a-29b_lod1.EDM` to `a-29b_lod4.EDM`).**
- **Quick guide (`docs/GBU-12_FLIR_CCRP_GUIDE.md`).**

### Changed
- **`bin/avSimplest.dll`:** patched so that weapons get the FLIR laser code and the cage turns the turret six times faster.
- **Textures:** PNG and uncompressed DDS converted to BC7 DDS, at the same resolution.
- **Models (`Cockpit_A-29B.EDM`, `a-29b.EDM`):** redundant triangles removed.
- **Panel gaps, wing pylons and wing guns (`Shapes/a-29b.EDM`)** rebuilt.

### Fixed
- TDC slew almost stopped with an analog control, and TDC Depress not connected.
- CCRP never releasing without a waypoint.
- Hole in the right cowling seam, and blurred text on the main gear doors.

## Version 1.3.5 - 24 Dec 2026

Full notes in [`RELEASE_NOTES_v1.3.5.md`](./release_notes/RELEASE_NOTES_v1.3.5.md).

### Added
- **Exterior parts (`Shapes/a-29b.EDM`):** cowling gaps, latches, doors, grilles, louvers, nose lamp, antennas, air scoop, emergency handle, fin and wing panels, and pylon details.
- **Rear cockpit and bulkhead (`Cockpit/Shape/Cockpit_A-29B.EDM`):** 3D panel, consoles and moving controls, copied from the front cockpit.
- **Rotating beacon (`Shapes/a-29b.EDM`, `Cockpit/Scripts/Systems/extlights.lua`, `Textures/a29b_beacon_*.png`).**
- **Side armor (`Shapes/a-29b.EDM`, `Textures/a29b_armor_*`):** shown only by the liveries `AAF YA-1408` and `AAF 13-2006`, through argument 1470.
- **Liveries `FAB 5910`, `FAE 1017`, `PP-ZTF` and `PT-ZZM`.**

### Changed
- **Panel relief (`Textures/a29b_01_nrm.dds`, `a29b_01_RoughMet.dds`):** visible depth, `8192×8192` normal map.
- **Spinner and exhausts:** smoother, with a longer spinner tip and thicker exhaust lips.
- **External tank name (`loadout.lua`):** shows kilograms, pounds and litres.

### Fixed
- Crooked line above the wing root, and the ragged black strip on the wing leading edge.
- White stick grip with chrome trim switch in the `USAFAFSOC` livery.
- Throttle grip touching the `ENG` panel switches at `MAX`.
- Rear cockpit parts that seemed to float when looking back from the front seat.

## Version 1.3.2 - 23 Dec 2026

Full notes in [`RELEASE_NOTES_v1.3.2.md`](./release_notes/RELEASE_NOTES_v1.3.2.md).

### Added
- **MAA-1B Piranha (`missiles.lua`, `Shapes/A29B_MAA1B.edm`, `Textures/af1mb_piranha_*.dds`):** pylons 1 and 5.
- **APKWS rockets (`A-29B.lua`, `Cockpit/Scripts/Systems/weapon_system*.lua`):** the M151 and M282 versions included in DCS, on pylons 1, 2, 4 and 5, with an aiming point on the HUD.
- **Front cockpit parts (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Cockpit/Textures/a29b_cabin_v1*.png`):** seat head, stick tube and boot, heel plates, side wall details, canopy rail and handle.
- **Livery `FAC 3106`:** Colombian Aerospace Force.

### Changed
- **Interior paint (20 textures):** even matte grey with small wear marks, and cream knobs.

### Removed
- The rod with springs and blocks on the left canopy rail.

## Version 1.3.0 - 22 Dec 2026

Full notes in [`RELEASE_NOTES_v1.3.0.md`](./release_notes/RELEASE_NOTES_v1.3.0.md).

### Added
- **New landing gear (`Shapes/a-29b.EDM`, `Textures/a29b_main_gear*.dds`, `a29b_nose_gear*.dds`, `a29b_gear_bay*.dds`):** remodeled legs and wheels, tires that bulge under load, and new bay textures. By FellOmega-Rep.
- **New nose lights and nose doors (`Shapes/a-29b.EDM`, `Textures/a29b_nose_lamp.dds`, `a29b_nose_text.dds`):** round lamps with reflector and bulb, door ribs and sharp warning text. By FellOmega-Rep.
- **Throttle axis for self-centering sticks (`bin/A29B_EFM.dll`):** for gamepads; the throttle stays where the stick is released. By FellOmega-Rep.
- **Seat cushions and harness (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Cockpit/Textures/a29b_seat_v1*.png`):** front and rear.
- **INOP tape** above the knob without a function, and a **red boot** on the TAXI switch.

### Changed
- **Front panel (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Cockpit/Textures/a29b_*_v1*.png`):** rebuilt centre instruments, CMFD bezels, UFC, radio, GPS, ELT, FUEL and autopilot modules, panel plates and side sheets.
- **Top display (`Cockpit/Scripts/BFI`):** redrawn pages with moving speed and altitude tapes.
- **Gear lights:** the three greens and the handle light are brighter when on and dark when off.
- **Rudder and side force (`bin/A29B_EFM.dll`):** full top rudder holds knife edge from about 230 kt, and sideslips at high speed need more bank.

### Fixed
- **Shaking landing gear when parked (`bin/A29B_EFM.dll`, `FM/config.lua`):** visual only, the suspension is unchanged.
- **Speed held too easily (`bin/A29B_EFM.dll`):** an idling, feathered or broken propeller now causes drag.
- **Folding braces (`Shapes/a-29b.EDM`):** both bars stay on the shared pin while the gear moves, on all three legs.
- **Mirrors without an image (`Liveries/Cockpit_A-29B`, four missions):** linked for every livery.
- **Levers sinking into their base, and the FUEL/HYDR/BLEED switch passing through its guard (`Cockpit/Shape/Cockpit_A-29B.EDM`).**
- **Standby horizon OFF flag (`Cockpit/Scripts/mainpanel_init.lua`):** it showed with power on.
- **Canopy cables (`Cockpit/Shape/Cockpit_A-29B.EDM`):** they now enter their eyelets.

## Version 1.2.0 - 22 Dec 2026

Full notes in [`RELEASE_NOTES_v1.2.0.md`](./release_notes/RELEASE_NOTES_v1.2.0.md).

### Added
- **New propeller (`Shapes/a29b_blade.FBX`, `Shapes/a-29b.EDM`, `Textures/a29b_prop_blade*.dds` — #25):** new spinning and parked blades, feathering at shutdown and a slow coast-down. By FellOmega-Rep.
- **Automatic engine start and shutdown (`Cockpit/Scripts/Systems/autostart.lua`):** `Win+Home` and `Win+End`, also bindable to a joystick. By FellOmega-Rep.
- **Wear on the throttle and stick buttons.**

### Changed
- **Throttle grip and left quadrant (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_throttle_v14*.png`):** rebuilt with rounded shapes and sharper textures; scale marks match the lever.
- **Flap lever:** upright paddle with a shorter swing, aligned with `UP` and `DN`.
- **Canopy bow and glareshield (#28):** smoother bow and one-piece glareshield sides.

### Fixed
- **Propeller blur on engine start (`bin/A29B_EFM.dll` — #25):** DCS now receives the propeller speed instead of the engine speed.
- **See-through air ducts, glareshield holes and light leaks in the cockpit (#28).**

## Version 1.1.3 - 22 Dec 2026

Full notes in [`RELEASE_NOTES_v1.1.3.md`](./release_notes/RELEASE_NOTES_v1.1.3.md).

### Fixed
- **Tight turns without losing speed (`bin/A29B_EFM.dll`):** drag no longer drops in the stall. It keeps rising with angle of attack, so full aft stick bleeds speed.
- **Stall (`bin/A29B_EFM.dll`):** maximum lift, stall speeds and buffet warning calibrated on a published EMB-314 flight test. Full flaps add less lift than before.

### Added
- **Propeller ground strike (`bin/A29B_EFM.dll` — #27, partial):** the propeller breaks and the engine stops in a belly landing or hard strike.

### Known issue
- After a strike, the propeller keeps spinning on the 3D model although the engine is destroyed (#27).

## Version 1.1.2 - 22 Dec 2026

Full notes in [`RELEASE_NOTES_v1.1.2.md`](./release_notes/RELEASE_NOTES_v1.1.2.md).

### Fixed
- **Rigid landing gear and bouncing on touchdown (`FM/config.lua`, `A-29B.lua` — #7):** the gear settings were defined but were not part of the table given to the flight model. They are now, with spring, damping and strut travel set for about `3,900 kg` and the travel of the 3D model.
- **Wheel brakes (`FM/config.lua` — #7):** wheel diameters were entered as radii. Corrected the radii and recalculated the brake torque (`4,800 -> 2,400 N·m` per wheel) to keep the `~0.45 G` target.
- **Right main wheel animation (`bin/A29B_EFM.dll` — #7):** it turned at half the correct speed.

## Version 1.1.1 - 21 Dec 2026

Full notes in [`RELEASE_NOTES_v1.1.1.md`](./release_notes/RELEASE_NOTES_v1.1.1.md).

### Changed / Fixed
- **Canopy arch & side-rail paint matched to the cockpit frame (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_canopy_v12*.png` — #28):**
  - Rebuilt the `M57` grey arch and side-rail UVs and expanded `a29b_canopy_v12*.png` to `4096×2048` with a seamless 3D-baked painted surface matching the neighbouring cockpit frame (`a29b_frame_int.dds`), adding soft tonal clouds, fine speckle, light edge wear, and subtle dirt around rivets, cables, and inner corners.
  - Tilted the right lock plate, its window, and screws by up to `1 mm` so the canopy skin no longer clips through its front end.

## Version 1.1.0 - 21 Dec 2026

Full notes in [`RELEASE_NOTES_v1.1.0.md`](./release_notes/RELEASE_NOTES_v1.1.0.md).

### Added
- **Digital clock / chronometer:** the front-panel clock now works. `SEL` switches between clock (`C`) and elapsed time (`ET`); `CTRL` starts, stops and resets the elapsed time. Includes time setting, display test and `Clock SEL` / `Clock CTRL` bindings.
- **Cockpit v13 Throttle & Left Console 3D/PBR Overhaul (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_throttle_v13*.png`, `Textures/a29b_gear_lamp_v13*.png`, `Textures/a29b_plates_v13*.png`):**
  - Sculpted Embraer A-29B L-head throttle grip with seamless cylindrical satin-black PBR finish, CNC billet mount, Allen clamp bolts, stainless torsion spring, parallel-transport braided HOTAS wire loom, rubber accordion gaiter, ribbed red idle/cutoff trigger (`arg 50`), stepped stainless detent guide, weathered slate graduation deck (`MAX/IDLE/ST/CUT OFF`, `FRICTION`, `FLAP UP/DN`), matte friction wheel, dark-slate Flaps wedge (`arg 912`), and all 8 animated HOTAS caps (`args 32, 40, 60, 61, 63, 90, 100, 300`).
  - Left console 3D overhaul: 17 animated chrome lathe-revolved toggle switches + hex locknuts (preserving the v10 `LDG` T-cap `arg 938`), dual-tone red + yellow/black hazard MIL-SPEC Fuel/Hydr/Bleed Shutoff safety guard (`arg 871`), and coiled black ICS headset cable.
  - **Centered smooth `SALVO` assembly (`arg 811`):** 48-segment machined guard collar and 40-segment concave red pushbutton aligned dead-center (`+6.05 mm` Z fix) on the hazard plate.
  - **3 MIL-SPEC green landing gear indicator lamps (`args 209–211`):** refined `7.8 mm` diameter with 32-flute knurled dark barrels, non-glowing engraved gunmetal `DIM → / PRESS TO TEST` bezels, and recessed concave emerald glass lenses with unique micro-scratches that illuminate only inside the lens.
  - **Weathered cockpit surfaces:** F-5E-inspired operational wear on `a29b_plates_v13` side plates, plus dedicated 2K PBR black rubber combat-boot heel-scuff wear & bare-aluminum rub tracks on both left and right perforated rudder floor plates.

### Changed / Fixed
- **Canopy arch, glass seam & side-rail hardware polish (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_canopy_v12*.png` — #28):**
  - Closed the `2–7.3 mm` translucent white glass gap above the canopy bow by extending the `M43` bubble canopy front boundary cleanly inside the metal bow channel, and faired the `M57` outer fin into a continuous `C²` circular arch.
  - Rebuilt both side-rail twin black cable looms and the left canopy grab handle with zero-twist Bishop-frame tubes seated cleanly inside all 6 cream P-clips, removed 6 half-buried side-rail rivets and 2 stray console-gap screws, added 4 surface-mounted machined chrome wire pass-through grommets on both elbows, moved the clipping right-rail vertical block flush inward, straightened and centered the right latch-box cover plate, and added authentic Embraer `CAUTION — CANOPY LOCK SYSTEM` placard and `CANOPY LATCH GUIDE` mechanical track textures.

## Version 1.0.2 - 21 Dec 2026

Full notes in [`RELEASE_NOTES_v1.0.2.md`](./release_notes/RELEASE_NOTES_v1.0.2.md).

### Added
- **4K liveries:** `Afghan Air Force (YA-1408)`, `Afghan Air Force / USAF FMS (13-2006)` and a refreshed 4K `EDA` livery (`4096x4096` DXT5 with mipmaps).

### Changed
- **Movable canopy side rails (#28):** straight solid-metal block on both sides from the rear splice to the front elbow; attached details follow the new surface.

## Version 1.0.1 - 20 Dec 2026

Full notes in [`RELEASE_NOTES_v1.0.1.md`](./release_notes/RELEASE_NOTES_v1.0.1.md).

### Added
- **Cockpit v12 Movable Canopy Bow & Interior Hardware (`Cockpit/Shape/Cockpit_A-29B.EDM`, `Textures/a29b_canopy_v12*.png`, `Cockpit/Scripts/mainpanel_init.lua` — #28):**
  - Rebuilt 3-step steel canopy bow and rigid flat-faced side rails with a continuous outer fin tapering smoothly into the elbows, matching the original interior grey (`RGB 134, 144, 150`) and splicing cleanly onto the rear canopy at `Y = 0.015`.
  - **Functional 360° standby magnetic compass (`arg 757`):** 2-part backlit sphere inside a matte-black housing with recessed spherical glass, white lubber line, visor hood, and diagonal-bolted metal bracket.
  - **Embraer right-side wire harness (`arg 758`):** twin blue heat-shrink connectors, off-white zip-ties, curved black cables with printed MIL-SPEC yellow markers (`W001-0875-22`, `SP1P25`, `SP1P26`), C-clamp, and subtle G-load flex.
  - **Side-rail interior details:** twin articulated utility spotlights, right-side lock box with hazard placard and stainless pushrod, left-side lock track, canopy breaker grip, left groove cable, and rounded tubular left grab handle.
  - **Slim tapered exterior side fairing** and straight seam alignment (`±0.5 mm`) against the fixed windshield post (`M40`).

### Fixed
- **Canopy binding & alignment:** bound the entire v12 bow, rails, mirrors, compass, and wire harness to the movable canopy (`arg 26`) with `0.000 mm` drift against the rear canopy at every open angle.
- **Rearview mirrors:** rebuilt symmetric curved mirrors, fixed right-mirror face winding so both mirrors render properly, and moved clickable connectors onto the new mirror glass.
- **Cockpit finish:** eliminated z-fighting on small fittings, bevelled hard-edged brackets, removed the redundant static red lock lever where the working canopy handle sits, and removed the old square compass box and rail lamps.

## Version 1.0.0 - 20 Dec 2026

Full notes in [`RELEASE_NOTES_v1.0.0.md`](./release_notes/RELEASE_NOTES_v1.0.0.md).

### Added
- **Full damage model:** wings, tail, fin, stabilizers and control surfaces break off in flight with torn-edge structure (`Shapes/a-29b.EDM`) and 17 matching debris models (`Shapes/A-29B-oblomok-*.edm`).
- **Breakup physics (`FM/src/A29B_EFM.cpp`):** per-side wing, aileron, stabilizer and elevator damage, lift loss and roll from torn wings, instability without tail or fin, and wing tank fuel leaks.

### Changed
- **Collision model (`Shapes/A-29B-collision.EDM`):** rebuilt with 35 official DCS damage cells in real A-29B dimensions.
- **Damage tables (`A-29B.lua`):** `Damage` uses official cell names, `DamageParts` drops the matching debris and `fires_pos` follows the DCS order with real positions.
- **EDA livery:** updated markings (`FAB 5944`, `A-07`) and roundel stars.

### Fixed
- `Corrupt damage model`, `No property record` and `Wrong version of model file` errors in `dcs.log`.
- Destroyed control surfaces kept 25–35% of their authority.
- Module version in `entry.lua` (was still `0.8.7`).

## Version 0.9.1-hotfix1 - 20 Dec 2026

Full notes in [`RELEASE_NOTES_v0.9.1-hotfix1.md`](./release_notes/RELEASE_NOTES_v0.9.1-hotfix1.md).

### Fixed
- **Cockpit screws moving with the canopy (`Cockpit/Shape/Cockpit_A-29B.EDM`, v11.1):** rebound fixed cockpit screws and rivets in mesh `59` from canopy node `7` to static node `33` so they stay in place when opening the canopy.
- **Overly sensitive wheel brakes (`FM/src/A29B_EFM.cpp`, `FM/config.lua`, `Input/A-29B/joystick/default.lua`):** added a blended hydraulic brake curve (`0.15x + 0.85x^2.2`) and calibrated `brake_moment_main` (`8,000 -> 4,800 N·m` per wheel) for smooth taxi modulation while preserving full landing braking; removed duplicate `Wheel Brake Right` axis binding.

## Version 0.9.1 - 19 Dec 2026

Full notes in [`RELEASE_NOTES_v0.9.1.md`](./release_notes/RELEASE_NOTES_v0.9.1.md).

### Added
- **Autopilot `NAV`, `APR` & `GS` (`PNT_435`, `PNT_436`, `PNT_437`):** waypoint steering from active UFCP/CMFD Fly-To bearing and coupled ILS localizer + glideslope approach.
- **Ground Propeller Reverse / Beta Pitch (`LAlt + R` / HOTAS):** ground-only braking thrust (`-3.5` to `-7.3 kN`) that auto-disengages airborne.
- **PT6A-68C Thermal (`T5`/ITT) & Torque Limits + Combat Damage (`ed_fm_on_damage`):** `ENG LMTS` warning above `98.5% TQ` / `845 °C` with progressive power loss beyond `180 s`, plus aerodynamic/engine battle damage (restored on repair).
- **Landing Gear & Flaps Warnings:** airborne low-throttle `LDG GEAR` warning with working `BEEP SUPPRESS`, plus on-screen overspeed messages and **Master Warning** (`GEAR OVSPD` / `FLAPS OVSPD`) until acknowledged.
- **Built-in Kneeboard (`RShift + K`):** 12 built-in checklist pages (`Cockpit/Scripts/KNEEBOARD/pages/`): cold start, hot start, takeoff and landing, limits, autopilot and keys, and each weapon. A night version is in `docs/kneeboard/night/`: close DCS and copy page 01 over the one in `Cockpit/Scripts/KNEEBOARD/` and the other 11 over the ones in `pages/`. PDF files of both versions are in `docs/kneeboard/`. The open page is also on the left leg of the pilots, as in the DCS aircraft: `[` and `]` change it, and it shows and hides with the pilot body (`RShift + P`, or the DCS option **Show Pilot Body in Cockpit**, which decides how the flight starts).
- **Cockpit v10 & v11 3D Overhaul (`Cockpit/Shape/Cockpit_A-29B.EDM`):** milky-white backlit landing gear handle with red transit lamp, larger domed green gear lights (`5.5 -> 8.7 mm`), black T-cap on the `LDG` switch, rounded console edges, and 3D bolted sheet-metal plates beside the legs, consoles, center pedestal, and seat with pressed recesses, real panel gaps, **213 Phillips screws, and 108 rivets** (painted black lines removed/faded).

### Fixed
- **Livery-proof inner canopy frame (`A29B_frame_int`):** separated interior canopy frame meshes (`40`/`42`) from exterior `a29b_01.bmp` so external liveries no longer recolor the inside of the cockpit bow.
- **Pitch-black shaded exterior skins & 4K EDA livery:** upgraded `EDA/a29b_01.dds` to `4096×4096` DXT5 (13 mipmaps) and regenerated `a29b_01` RoughMet maps (`EDA` 4K, base 4K, `USAFAFSOC` 2K) as DXT5 with full mipmap chains.
- **Clean PT6A-68C exhaust (`A-29B.lua`):** set `smokiness_level = 0.0` to eliminate white smoke streaks passing beside the propeller and canopy.
- **Cold-start propeller spin-up (`A29B_EFM.cpp`):** removed manual `arg 407` overwrite and converted `ED_FM_PROPELLER_1_RPM` to `rad/s` with progressive free-turbine spool-up for smooth visible blade acceleration.

## Version 0.9.0 - 19 Dec 2026

Full notes in [`RELEASE_NOTES_v0.9.0.md`](./release_notes/RELEASE_NOTES_v0.9.0.md).

### Added
- Real A-29B / PT6A-68C EFM performance calibration (`16.1 kN` takeoff thrust, `319 KTAS` clean @ 10,000 ft, `35,000 ft` service ceiling, external stores drag, takeoff slipstream, `+7.0/-3.5 G` limits).
- Progressive structural limits & buffet (over-G, `Vne` overspeed, `Vfe`/`Vlo` flap & gear overspeed jam/damage, repairable).
- Functional Autopilot `HDG` Hold (`PNT_432`) tracking the ADHSI heading bug + smooth rate-limited `ALT`/`HDG`/`RP` engagement.

### Fixed
- Right main wheel rotation (`arg 103`) on the ground.
- Oversized propeller blur halo at high throttle (`ED_FM_PROPELLER_1_PITCH` in radians for `3ARG_PROC_BLUR`).

## Version 0.8.7 - 19 Dec 2026

Full notes in [`RELEASE_NOTES_v0.8.7.md`](./release_notes/RELEASE_NOTES_v0.8.7.md).

### Added
- New 3D stick grip with button colours matched to the real cockpit. Grip model by an anonymous contributor, used with permission.
- Pedal linkage behind the pedals, visible through real openings.

## Version 0.8.6 - 19 Dec 2026

Full notes in [`RELEASE_NOTES_v0.8.6.md`](./release_notes/RELEASE_NOTES_v0.8.6.md).

### Added
- CMFD glass with live reflections, and an LCD backlight behind the pages.
- 3D perforated floor plates, stick module with leather boot, and new pedals.

### Changes
- Softer CMFD text, lines and colours.
- Front panel repainted in FS 36231 grey, with a sharper vertical speed indicator.

### Fixes
- Landing, Taxi, Nav, Strobe and Search lamps now look lit on the 3D model.
- `PROP` switch texture.
- Display pages load one at a time to avoid the freeze at `Spawn Objects` (issue #15, still being confirmed).

## Version 0.8.3 - 19 Dec 2026

Full notes in [`RELEASE_NOTES_v0.8.3.md`](./release_notes/RELEASE_NOTES_v0.8.3.md).

### Added
- 3D circuit breaker panel, canopy frame rivets, metal toggles, fluted knobs, panel screws and left glareshield tab.

### Changes
- Repainted cockpit interior and worn black panel plates.
- More compact peripheral HUD symbology.

### Fixes
- Landing gear lever and lights, flap lever sync and external lights.

### Known issues
- Intermittent freeze at `Spawn Objects` while loading (issue #15). Restart DCS and load again.

## Version 0.8.0 - 05 Jun 2026

### Added
- New CMFD HUD camera pages for the simplified FLIR display path.
- New quick start mission.

### Changes
- FM and other upgrades for DCS 2.9.26.23303 compatibility.
- Updated CMFD, FLIR, and MAP indicator wiring for the new render-target flow.
- Moved flight model tuning into `FM/config.lua` and refreshed gear parameters.

### Fixes
- MAP page now renders visibly in cockpit.

## Version 0.7.0 - 10 Sep 2024

### Fixes
- FLIR in DCS MT
- FLIR camera position stutter

### Added
- Rocket CCIP cue distance indicator

## Version 0.6.0 - 30 Oct 2023

### Fixes
- DCS 2.9.0.47168 Open Beta compatibility
- Removed debug dialogs

## Version 0.5.5 - 06 Mai 2023

### Fixes
- Engine response time.
- Rudder and Elevator prop wash effect.

## Version 0.5.4 - 23 Apr 2023

### Added
- External Flight Model.

## Version 0.5.3 - 18 Mar 2023

### Fixes
- DCS 2.8.3.37854.1 Open Beta.
- Crashing when releasing weapons.

## Version 0.5.2 Hotfix - 12 Mar 2023

### Fixes
- DCS 2.8.3.37556 Open Beta.

## Version 0.5.2 - 25 Jan 2023

### Fixes
- DCS 2.8.2.35632 Open Beta Compatibility. From now on Will have one update per DCS version.


### Fixes
- DCS 2.8 Compatibility. No longer works with 2.7.

## Version 0.5.1 - 30 Oct 2022

### Fixes
- DCS 2.8 Compatibility. No longer works with 2.7.

## Version 0.5 - 23 Jul 2022

### Added
- Working FLIR (Star Safire specs)
- New front panel and instruments 3d model.

## Version 0.4 - 20 Jul 2022

### Added
- Avoid areas on HSD
- Contact lines on HSD
- Flight areas on HSD
- HSD decluttering
- ADF, AVD_AREAS, COMM1, COMM2, CNT_LINE, FLT_AREA, IFF, WAYPOINT and VOR data transfer.

### Changes
- Renamed the Mission folder to DTC.

### Fixes

## Version 0.3.1b - 15 Nov 2021

### Added
- ILS on HUD.

### Changes

### Fixes
- CMFD and BFI brightness adjustments for NVG compatibility.

## Version 0.3.0b - 15 Nov 2021

### Added
- OAP UFCP menu and HUD cue.
- WPT UTM format. 
- JTAC communication.
- In game Radio.
- CCIP Delayed Mode.
- CCIP Cluster Bomb calculations
- CCIP High Drag Bomb calculations
- QCHK and interactive OSSes to CMFD DTE.
- CMFD FLIR dummy page.
- Working CMFD DVR page.
- Blank submenu pages to checklist.
- UFCP FUEL format.
- Alarm test.
- Time to Impact for bombing.
- A/G mode select with Stick Step button.
- Going out and back to A/G mode uses last selection.
- GBU12, MK20RE, MK81 and MK82SE.

### Changes
- CCIP Bomb calculations for better precision.
- CCIP Rocket calculations for better precision.
- CCIP GUN calculations for better precision.
- Limited CCIP to HUD FOV.
- Set FWD LCMFD as default DOI.
- OSS Stroke Box can now have a width.
- CMFD DTE QCHK will show the loaded values in the aircraft.
- DTE will now look for theatre specific mission files.
- Auto-rudder Engage position is now momentary.
- RALT can now be turned on/off.
- Electric system enhancements:
    - ACFT INTC will show an advice when conditions meet.
    - GEN CAUT will not turn on with aircraft on the ground and engine off.
    - Main Bus and Main Avionics Bus gets disconnected when aircraft is airborne and engine is off.
    - Flaps will only be commanded/change position when Main Bus is connected.
    - Avionics will turn off when there is no Master MDP.
    - Left CMFD will stay on if Right CMFD is off and Avionics Master is off.
    - The MDPs will now take time to warm up.
    - ELEC OVRD switch will now force the electric system into the emergency mode.
- V/UHF Guard will switch the COM frequencies to 121.5 and 243.0.
- Taxi lights should only turn on on auto when in air.
- HSD:
    - Zoom can now be set in manual.
    - Added shortcut to ADHSI format.
    - FYTs are displayed by filled circles and WPs by outlined circles
    - HSD displays the original FYT position when DTK is on.
- ADHSI:
    - FYTs are displayed by filled circles and WPs by outlined circles
    - FYT label is D when DTK is active.

### Fixes
- Remade the UFCP WPT.
- FPM calculation was a little off with high roll angles.
- UFCP LMTs not being highlighted when edited.
- CCIP cue and bomb fall line.
- UFCP COM2 data editing.

### TODO
- Thrust tables of FM
- A/G Profiles
- FIX is only cosmetic because currently there is only pure EGI/GPS navigation.
- Create the alarms for the parameters in the LMT format.
- Set the AA DGFT piper size relative to UFCP_WS (target wingspan in metres)
- EGI state dictates NAV conditions.
- Instant Action for sceneries other than Caucasus missing.
- Warning msg when starting from Instant Action
- Low res interior texture.
- Strobe light in the wingtips has a black glare, while the lights do not glare when on.
- Pilot change when ejecting?
- Stall is weird (freezes in space), same when flying inverted, on apex of looping, etc.
- Stall speeds too high? Even with low fuel and little load, stalls happen above 100 knots
- Stall alarm not working
- Roll speed too low ?
- Parking brake without keyboard binding
- Taxi light turns off when steering/not following nose gear movement
- Taxing too stiff while turning? No effect of different weight loads.
- Night/day switch not working
- Light alarm test not working
- Battery never runs out of juice, generator inoperative 
- fuel pump switch inoperative, start works even when it is "off"
- Gear light indicator too weak (gear maneuvering red light too bright at night)
- Ground effect missing?
- Storm light comes out nowhere/illuminates outside, but not visible when looking from outside view
- Differential brake not working

## Version 0.2.1b - 08 May 2021

### Added
- Several key bindings.
- Added placeholder pages to CMFD.
- Added template CMFD system pages.
- Added UFCP format to CMFD.
- Added DTE format to CMFD.
- HSD Prototype.

### Changes
- Updated BFI.

### Fixes
- DA/H UFCP format will now show the correct QNH.

## Version 0.2.0b - 01 May 2021

### Added
- BARO / RALT submode now remembered with mode changes.
- Cabin Altitude pressurized down to 7000 ft. 
- New CMFD Texture.
- BAL, NAV MISC, EGI, FIX, TIP, LMT, WS, and DTK UFCP formats.
- DTK - Desired Track.
- New Normal Map and RoughMet (by Cubeboy)
- New experimental sounds for canopy, buttons, knobs and switches.
- UFCP EGI-INS format.
- EGI states and alignment timings.
- New Throttle x RPM curve.
- New RPM x Thrust curve.
- New RPM x FF curve.
- New aerodynamic flight model parameters.
- Throttle ST and CUT OFF positions.
- Engine Cutoff key binding.
- Mirrors.
- New DCS propeller technology for AI.

### Changed
- NVG Switch only disables storm light.
- Wingtip position for animation.
- Rockets and Guns CCIP doesn't take wind into consideration.
- Np around 100% when NG > 64%.
- T5 adjustments.
- Several EICAS transient values.
- A/G Weapon selection order now allows any stores combinations.
- Startup procedure: (Throttle CUT OFF -> ST on Ng=13%, ST -> Idle on Np = 40%)
- Propeller rotation animation to match Np.
- Minor tweaks to UFCP formats.
- Lights Bano.
- Brakes efficiency increased.

### Fixes
- UFCP WYPT menu minor bugs.
- Guns reloads to 500 rounds upon rearm.
- Altimeter pressure initial adjustment.
- Flaps, Audio Normal/Bkp and Bleed/Cutoff left/right click behavior.
- "Brake on" indicator still illuminated after battery is set to "off".

## Version 0.1.8b - 04 April 2021 - Happy Easter

### Added
- SRS Integration capability.
- COM 1 and COM 2 UFCP menus.
- COM 1, COM 2, COM 3 volume knobs working.
- UFCP Backlight.
- Night vision goggles (some lights are not compatible yet).
- Autopilot R/P and Alt modes.
- Cold start, Waypoint navigation and VFR Landing training missions (by Rudel_chw)
- UFCP DA/H and Time menus.
- RT and SW time modes on UFCP Main format.
- New UFCP textures.
- UFCP and CMFD key bindings.
- Engine will cut off randomly from 60 to 90kg of fuel.

### Changed
- Brakes efficiency now working as it should, based on velocity and pedal position.
- New Throttle and Stick texture.
- Altitude and Baro adjustments synchronized with DCS.
- UFCP WPT menu can edit data as WP or FYT.
- New FM according to specs for AoA vs KTAS.

### Fixes
- Salvo button now changes to SMS EJ format on CMFD 1.
- Gear Switch LMB/RMB behavior.
- CMFD EICAS Brightness adjustment.
- Fuel flow now more realistic.
- AI can take off, perform mission and land.


## Version 0.1.7b - 24 March 2021

### Added
- A/G CCRP mode.
- A/G Ripple Pulses (RP) and Impact Separation (IS)
- UFCP, throttle handle and stick textures.
- UFCP VV/VAH format.
- UFCP VV/VAH now syncs with CMFD ADHSI.
- Livery template (by Cubeboy)
- Argentina liveries (by GOA -_Max_)
- Several UFCP format placeholders
- Livery pack (by Urbi, gheoss)
- Cold start training mission (by Rudel_chw)
- Pylons are now removable
- New external 3d model with new animations
- New propeller animation
- New suspension parameters
- New external lights (working with AI)
- Speed break now working
- Livery pack download link included

### Changed
- A/G Weapon selection order (External Pylons > Internal Pylons > Ventral Pylon. Left first.)
- Roll rate reduced.
- VV/VAH default state is now off.
- Cold Start ECS switch default position to MAN.
- Cold Start Avionics Master switch default position to Off.
- Cold Start Emer Speed Break switch default position to Normal.
- Cold Start Flaps switch default position to Down.
- Cold Start Rec switch default position to Stop.
- Cold Start UFCP Brightness knob default position to Max Brt.
- Cold Start EGI switch default position to Off.
- Hot Air/Ground EGI switch default position to Nav.
- Gear drag increased.
- SFM parameters according to pilot feedbacks (PaKo, Leno, Malamem, EDAV, and others).

### Fixes
- FYT 0 selected when no route is pre-loaded on mission.
- Warn and Caut lights now turns off when pressed.
- UFCP Increase Brightness knob rotation to CW.
- UFCP power source is now avionics master main dc bus.
- BFI power source is now the backup battery.
- Rearm / Refuel now sets Fuel Init quantity.
- Battery and generator voltages.
- Gear down mapping now working.
- SJ JET and A/A or A/G RDY overlap.
- CHMD NAV A/C TRK no longer oscillates when stopped.
- FYT out of screen side.
- UFCP joystick interaction points.
- E/W buttons for coordinates.

## Version 0.1.6b - 07 March 2021

### Added
- CMFD SMS A/G format partially implemented.
- A/G launch options SGL, PAIR and SALVO.
- HUD A/G Gun piper.

### Fixes
- TTD is now limited to 99:59.
- GEN, MDP 1, MDP 2, AVIONICS MASTER, SMS, BKP, PMU and IGN switches initial positions on cold start.
- Roll rate increased.
- UFCP Up/Down connector size.

## Version 0.1.5b - 06 March 2021

### Added
- UFCP MENU and NAV formats. Now can set NAV MODE and time to destination display mode.
- HUD speed cue for ETA and DT time to destination modes and time to destination for ETA, DT or TTD modes.
- NAV MODE AUTO.

### Fixes
- A/G mode now selects DRIFT C/O.
- A/G CCIP and CCIP R are working as expected.

## Version 0.1.4b - 05 March 2021

### Added
- UFCP Main format.
- UFCP FYT/WPT format.
- Now is possible to insert and edit waypoints and use them for navigation.
- CMFD NAV MARK, A/C and AFLD formats, which completes CMFD NAV format.

### Fixes
- EDA livery name.
- Texture names to avoid integrity check fail.

## Version 0.1.3b - 01 March 2021

### Added
- EGI waypoint navigation.
- CMFD NAV FYT and ROUT formats.

## Version 0.1.2b - 27 February 2021

### Added
- A/G CCIP Bomb and Missile cues.
- CBU-97.
- CMFDs brightness adjustment.

## Version 0.1.1b - 25 February 2021

### Added
- HUD DGFT modes.
- HUD VV/VAH modes.
- HUD INT modes.
- Weapon related throttle handle buttons and axis.

## Version 0.1.0b - 21 February 2021

### Added
- MK82.

### Fixes
- Wheel brakes
- Firing A/A no longer fires A/G.
- Nose wheel steering limited to 20 degrees
- Selective Jettison Emergency Jettison now can jettison containers / racks.
- Flaps drag reduced.
- External fuel tank weight.
- Fuel consumption reduced to one third.
- .50 bullet weight.
- .50 fire rate.

## Version 0.0.7a - 20 February 2021

### Added
- Trim indication on EICAS is now working.
- A/A INT mode with Sidewinder seek and lock tones.
- A/A DOGFT mode with Sidewinder and guns.
- Simplified A/G mode with bombs, missiles and rockets.
- Selective and Emergency (Salvo) Jettison modes.
- Axis for Wheel Brakes.
- Joystick mapping for all Stick Buttons.

### Changed
- SMS and Weapons systems code refactory.
- Instant Action missions minor changes.
- Rearm/Refuel menu aircraft image.

### Fixed
- Liveries and external cockpit textures.
- Guns pointing elevation.


## Version 0.0.6a - 17 February 2021

### Added
- Landing gear warning.
- Landing gear handle and indication lights.
- HUD WARN message and UFCP WARN RST behavior.
- Smoke pylon with different color options.
- ADHSI CMFD format almost finished.
- SMS CMFD format preview.
- Avionics System and API.

### Changed
- CMFD library.
- Instant action mission details.

### Fixed
- External lights behavior.
- Animations for Multiplayer.


## Version 0.0.5a - 13 February 2021

### Added
- Warning, Caution, Fire and Parking Brakes lights
- Warning, Caution and Advice messages on EICAS.
- Alarm API for warning, caution and advice status update.
- HUD brightness adjust knob working.
- Windshield Deice working

### Changed
- Electric system API better implemented.
- Default texture.

### Fixed
- Some night lights were incorrectly displayed.
- Pitot Pri and Sec heat switches electric behavior.

## Version 0.0.4a - 10 February 2021

### Added
- New instrument textures.
- NAV and NAV LANDING HUD modes almost completed.
- UFCP animations.
- Guns working.
- Ground Crew Comm menu working (Rearm and Refuel).

### Changed
- More tunning on the SFM.

### Fixed
- Throttle and other panels scales.

## Version 0.0.3a - 07 February 2021

### Added
- First version of the HUD. NAV mode partially implemented with VV/VAH > Off. Viewing angle is good for VR, but clipped for monitors. Need to move pilot forward (not zooming in).
- Free flight instant action mission.

### Changed
- Throttle scale. Still need to be fixed.

## Version 0.0.2a - 04 February 2021

### Added
- New 3D Models: CMFD #1 and #2.
- CMFD #1 and #2 working properly.
    - EICAS format finished. Not all values are shown properly because the aircraft systems are not implemented yet.
- ADHSI format as a static image. Will be implemented soon.

### Changed
- BFI background color from blue to black.
- ASI, VSI, BFI, Throttle, Warning, Caution, Fire and Brake indicators 3D models by new ones.
- Flight model tunning but far from ideal.
- Flaps with only two positions UP and DOWN (20 deg).

### Deprecated

  

### Removed

  

### Fixed

- Left mirror texture.
- VSI scale.
- Backlight color to green
- Front glass missing frame. 


## Version 0.0.1a - 27 January 2021

### Added

- Added 3D model for aircraft and cockpit based on [Tim Conrad's A-29 FSX module](https://flyawaysimulation.com/downloads/files/24093/fsx-tim-conrad-embraer-29b-super-tucano-updated/).
- Refactor of lua files based on A-29B DCS Mod provided by Malamen, and several other DCS modules.
- Added new cockpit instruments by Milaré.
- Basic textures for new cockpit instruments.
- Basic aircraft controls working - Aileron, Elevator, Throttle, Flaps, Gear, Brakes, Parking Brakes.
- Ground Cold, Ground Hot or Air Hot start modes working correctly.
- Simplified startup procedure: Batt -> On; Main Fuel Pump -> Auto; PMU -> Auto; Ignition -> Auto; Fuel Shutoff -> Off; Starter -> On.
- External lights are working but with wrong visual representations.
- Internal lights are working but maybe with wrong colors.
- BFI (Basic Flight Instruments) partially implemented.
- ASI (Attitude Standby Indicator) partially implemented.
- VSI( Vertical Velocity Indicator) partially implemented (wrong scale).
- Canopy animations.
- Currently working clickable cockpit panels: 
    - Gear;
    - External Lights;
    - Flaps;
    - Engine;
    - Electrical;
    - Internal Lights;
    - Fuel;
    - Avionics;
    - BFI;
    - Clock;
- All other switches and indicator are only cosmetic at the time:
    - Late Arm / Mass;
    - Salvo;
    - ELT / PICNAV;
    - GPS;
    - Audio;
    - HF Radio;
    - CMFD #1 and #2;
    - Brakes, Fire, Warning and Caution indicators;
    - UFCP;
    - TRIMS;
- Simplified Flight Model with some real parameters. TODO: Add real engine and aerodynamics coefficients.
- Throttle and Stick are inconsistent with the real ones;

### Contributors
- Stick grip 3D model (v0.8.7): anonymous contributor, used with permission.
- Pipo, 1Retalha, FellOmega-Rep, obasso-dcs, Luiz Renault, Milaré, PaKo, Malamem, Athos, Dino, Jorge Rodrigues, Paoladelf, Farias, Skypork, CubeBoy, Rudel\_chw, EDAV, Urbi, Nosajthedevil, GOA -\_Max\_, gheoss, and others.


### Changed

  

### Deprecated

  

### Removed

  

### Fixed

