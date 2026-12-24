# Onboarding — A-29B Super Tucano by Pipo

Start here if you (or your AI assistant) are new to this repository. It explains how to set up, how we work, and the mistakes already paid for. The original module was created by **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)); this fork is **by Pipo**.

## 1. Reading order

1. [`AGENTS.md`](./AGENTS.md) — mandatory rules and known traps.
2. This file.
3. [`FM_INVESTIGATION.md`](./FM_INVESTIGATION.md) — before touching the flight model, landing gear, engine or damage. Newest entries are at the end.
4. [`COCKPIT_3D_TEXTURES.md`](./COCKPIT_3D_TEXTURES.md) — before touching 3D models, textures, displays or cockpit animations. Newest entries are at the end.
5. [`README.md`](./README.md) and the [open issues](https://github.com/peniku/a-29b-BR/issues) — what is released and what is pending.

Both diaries are long. Search them for the part, file or issue you are working on, then read those entries completely. Some early sections were superseded by later ones: **the newest entry and the current code win**.

## 2. Setup

The folder must be `Saved Games\DCS\Mods\aircraft\A-29B`. Either clone there directly:

```powershell
git clone https://github.com/peniku/a-29b-BR.git "$env:USERPROFILE\Saved Games\DCS\Mods\aircraft\A-29B"
```

or clone elsewhere and make a junction to that path. Notes:

- The Saved Games folder may have been moved, or be called `DCS.openbeta`. Check first.
- Do not keep a second copy of the mod under `Mods\aircraft`. Move an old one out, do not delete it.
- With this setup **every saved file is live in the game**. Close DCS before replacing models, textures or DLLs, and restart it to test.
- The log is `Saved Games\DCS\Logs\dcs.log`. Check it after each test.

| Tool | Needed for |
| :--- | :--- |
| Git, GitHub CLI (`gh`) | Everything |
| Python 3.11 + `numpy`, `scipy`, `Pillow`, `shapely` | EDM and texture scripts |
| Blender 4.5 | Unwrapping, baking, preview renders |
| Zig (`winget install --id zig.zig`) | Building `A29B_EFM.dll` |
| `ModelViewer2.exe` (in the DCS `bin` folder) | Checking EDM files before the game |

Flying and Lua-only changes need none of the last four.

## 3. Map of the project

| Path | Contents |
| :--- | :--- |
| `entry.lua` | Plugin entry point, **version number**, flight model selection |
| `A-29B.lua`, `loadout.lua`, `weapons.lua` | Aircraft definition, damage cells, stores |
| `FM/config.lua` | Mass, inertia, landing gear suspension and brakes |
| `FM/src/A29B_EFM.cpp` | Our flight model source. Build with `FM/src/build.ps1` → `bin/A29B_EFM.dll` |
| `bin/avSimplest.dll` | Avionics from the original project. **Binary only, no source** |
| `Cockpit/Scripts/` | Systems, displays, clickable controls |
| `Cockpit/Shape/Cockpit_A-29B.EDM` | Cockpit 3D model (binary) |
| `Shapes/` | External, collision and debris models |
| `Textures/` | Cockpit and external textures |
| `Input/A-29B/` | Keyboard and joystick bindings |

**Not in Git:** `Dev/` (generator scripts, Blender files, backups) and `Referencias/` (reference photos and drawings). Ask the owner for them. You need `Dev/` to regenerate cockpit parts, but not to fly or to edit Lua and C++. Many scripts contain absolute paths of the owner's PC (`E:/Projetos/a-29b-BR`, `Y:\DCS World`, `M:\Saved Games`): fix the paths before running, and read a script before running it, because most of them overwrite the live model.

## 4. How we work

- **Language:** everything on GitHub (issues, comments, commits, release notes, docs) in English. Chat with the user in the language they use.
- **Branches:** one branch per task, then a pull request. Pull `main` before starting.
- **Binary files (`.EDM`, `.dll`, `.png`, `.dds`) cannot be merged.** Announce on the GitHub issue before changing `Cockpit_A-29B.EDM` or `a-29b.EDM`. Only one person edits each at a time.
- **Commits:** add files by name. Never `git add -A`; `Referencias/` must stay out.
- **Do not commit, push or release unless the user asks.**
- **Document every change** in the matching diary: goal, files, result seen in DCS, next step. Say plainly when something was not tested in the game.
- **Back up** an EDM and its textures before patching, and leave a way to roll back.
- `gh` points to the original repository by default. Always pass `-R peniku/a-29b-BR`.

### Cycle for a change

1. Search the diaries and issues. It may have been tried already.
2. Back up, then change one thing.
3. Check offline: read the file back, open it in ModelViewer2, or run the unit test.
4. Restart DCS, test, read `dcs.log`.
5. Record the result, including failures.

### Release (owner only, or when the owner asks)

1. Bump `version` in `entry.lua`, add `release_notes/RELEASE_NOTES_vX.Y.Z.md`, update `README.md` (Latest Release, table, Changelog).
2. Commit, push, tag `vX.Y.Z`, push the tag.
3. Build the zip:

```powershell
git archive --format=zip --prefix=A-29B/ -o Dev/A-29B-vX.Y.Z.zip vX.Y.Z -- . ':!.vscode' ':!.gitignore' ':!AGENTS.md'
```

4. Create the GitHub release with the zip, then comment on the related issues.

## 5. Lessons already paid for

`AGENTS.md` has the traps that freeze DCS at `Spawn Objects`. In addition:

- **Indicator elements in Lua are C++ objects.** Reading a table field (such as `vertices`) returns a copy. Build a plain table and assign it once, otherwise nothing is drawn. This is how the clock first came out blank.
- **Cockpit mesh `M57` (canopy) was repainted in `v1.1.1`** with a new UV layout and 4096x2048 textures. The v12/v13 scripts write the old layout. If you rebuild `M57` with them, run the `Dev/canopy_paint_v14` steps again or the paint is lost.
- **Copied values are suspect.** Parts of the module came from other aircraft (the landing gear numbers closely match the A-4E-C). Check them against the A-29B before trusting them.
- **A Blender render is not a DCS test.** Lighting, animations and clipping differ. The owner approves in the game.
- **Do not reverse engineer `avSimplest.dll`.** The decision was to replace it piece by piece.

## 6. Where things stand

This changes often, so check instead of trusting a list here:

```powershell
gh issue list -R peniku/a-29b-BR --state open
```

Then read the last entries of both diaries for work in progress.
