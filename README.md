# Hololodeck

An original, Hololive-inspired ecosystem roguelike autobattler for Android, built with Godot 4 and typed GDScript.

The project takes high-level structural inspiration from Hell Deck's compact-grid ecosystem, synergies, sacrifice/transformation loops, and automated wave combat. It does not copy proprietary code, character art, names, audio, or UI assets.

## Project status

- [x] Godot 4 Android-first project scaffold
- [x] Typed unit definition, stat modifier, board, and effect foundations
- [x] Clean-room reverse-engineering notes and reference asset inventory
- [x] Phase 1 source implementation: 4x4 deployment, reserve deck, randomized wave setup, perimeter enemies, automatic attacks, 12-second wave loop, and 100-escape defeat condition
- [ ] Run and validate Phase 1 in Godot 4
- [ ] Add enemy attacks against units, unit health/death, and survival interactions
- [ ] Add wave-end reward pause, card drafting, reroll, and skip
- [ ] Add fusion, sacrifice, transformations, and status effects
- [ ] Add route progression, shops, relics, blessings, cursor abilities, and consumables
- [ ] Add automated headless validation and Android export pipeline
- [ ] Build and test Android APK on a real device

## Reference material

The supplied IL2CPP dump and native binary are used only to understand architecture and mechanics. Gameplay video references and the user's wave-loop observations are recorded separately from dump.cs declarations; video footage has not yet been independently reviewed. See [docs/REVERSE_ENGINEERING.md](docs/REVERSE_ENGINEERING.md), [docs/REFERENCE_ASSET_INVENTORY.md](docs/REFERENCE_ASSET_INVENTORY.md), and [docs/PHASE_1_CORE_BATTLE.md](docs/PHASE_1_CORE_BATTLE.md).

Reference Unity asset files are research-only. Their object metadata may be inspected for technical structure, but original images, artwork, audio, and other expressive assets must not be reused or committed.

## Run

Open the repository in Godot 4.3 or newer and run `scenes/main.tscn`.

The current main scene runs the Phase 1 automatic battle prototype. The source has not yet been executed in Godot in this environment; no engine validation or Android APK export is claimed.

## Design principles

- Portrait-first, touch-first Android UI with responsive containers.
- Data-driven content under `data/` and reusable Godot Resources under `scripts/`.
- Explicit evidence labels for mechanics derived from the reference.
- Original names, art, sounds, UI, and game content.
- No credentials, signing keys, or private build material committed to Git.
