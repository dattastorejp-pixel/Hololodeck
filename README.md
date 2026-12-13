# Hololodeck

An original, Hololive-inspired ecosystem roguelike autobattler for Android, built with Godot 4 and typed GDScript.

The project takes high-level structural inspiration from Hell Deck's compact-grid ecosystem, synergies, sacrifice/transformation loops, and automated wave combat. It does not copy proprietary code, character art, names, audio, or UI assets.

## Project status

- [x] Godot 4 Android-first project scaffold
- [x] Typed unit definition, stat modifier, board, and effect foundations
- [x] Clean-room reverse-engineering notes and reference asset inventory
- [x] Phase 1: 4x4 deployment, reserve deck, perimeter enemies, automatic attacks, 12-second waves, and escape defeat condition
- [x] Phase 2: three-card reward draft, deck addition, paid reroll, and skip
- [x] Phase 3: enemy attacks, unit HP/death/revival, adjacent healing, fusion, devouring, and status effects
- [x] Phase 4: portrait touch UI, wave/speed controls, reward choices, and battle HUD
- [x] Phase 5: headless smoke-test script added
- [ ] Run smoke tests in Godot 4 and fix any parser/runtime issues
- [ ] Tune combat balance and validate on Android hardware
- [ ] Add route progression, shops, relics, blessings, cursor abilities, consumables, and full roster
- [ ] Build and test Android APK on a real device

## Reference material

The supplied IL2CPP dump and native binary are used only to understand architecture and mechanics. Gameplay video references and the user's wave-loop observations are recorded separately from dump.cs declarations; video footage has not yet been independently reviewed. See [docs/REVERSE_ENGINEERING.md](docs/REVERSE_ENGINEERING.md), [docs/REFERENCE_ASSET_INVENTORY.md](docs/REFERENCE_ASSET_INVENTORY.md), [docs/PHASE_1_CORE_BATTLE.md](docs/PHASE_1_CORE_BATTLE.md), and [docs/PHASES_2_TO_5.md](docs/PHASES_2_TO_5.md).

Reference Unity asset files are research-only. Their object metadata may be inspected for technical structure, but original images, artwork, audio, and other expressive assets must not be reused or committed.

## Run

Open the repository in Godot 4.3 or newer and run `scenes/main.tscn`.

To run the smoke tests from the repository root:

```sh
godot --headless --path . --script res://tests/test_battle_simulator.gd
```

The new phases have been committed as source, but the Godot executable is not available in the current execution environment. No parser validation, test execution, APK export, or Android device test is claimed.

## Design principles

- Portrait-first, touch-first Android UI with responsive containers.
- Data-driven content under `data/` and reusable Godot Resources under `scripts/`.
- Explicit evidence labels for mechanics derived from the reference.
- Original names, art, sounds, UI, and game content.
- No credentials, signing keys, or private build material committed to Git.

Android debug builds run through `.github/workflows/android-debug.yml`; toolchain diagnostics are emitted before export to identify CI configuration failures.
