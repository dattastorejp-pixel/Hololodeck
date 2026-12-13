# Hololodeck

An original, Hololive-inspired ecosystem roguelike autobattler for Android, built with Godot 4 and typed GDScript.

The project takes high-level structural inspiration from Hell Deck's compact-grid ecosystem, synergies, sacrifice/transformation loops, and automated wave combat. It does not copy proprietary code, character art, names, audio, or UI assets.

## Project status

- [x] Godot 4 Android-first project scaffold and prototype UI
- [x] Git ignore rules for generated files and Android signing material
- [x] Typed unit definition resource
- [x] Runtime stat modifier model
- [x] Configurable board model with adjacency queries
- [x] Data-driven effect definitions and execution limits
- [x] Central Stage Pulse phase coordinator
- [x] Original starter roster JSON
- [x] Clean-room reverse-engineering notes and unresolved behavior list
- [x] Reference asset inventory and strict no-original-artwork reuse policy
- [ ] Connect the new systems to the playable scene
- [ ] Implement concrete attacks, status effects, sacrifice, fusion, and transformation actions
- [x] Record the 4x4 board and randomized per-wave placement as the current reference target (user-reported; native verification pending)
- [ ] Replace the manual-spin prototype with automatic 4x4 wave setup, timed auto-combat, and post-wave card drafting
- [ ] Add perimeter enemy movement, carry-over pressure, cursor abilities, consumables, route progression, relics, blessings, and economy
- [ ] Add automated headless validation and Android export pipeline
- [ ] Build and test Android APK on a real device

## Reference material

The supplied IL2CPP dump and native binary are used only to understand architecture and mechanics. Gameplay video references and the user's wave-loop observations are recorded separately from dump.cs declarations in the reverse-engineering notes; video footage has not yet been independently reviewed. See [docs/REVERSE_ENGINEERING.md](docs/REVERSE_ENGINEERING.md) and [docs/REFERENCE_ASSET_INVENTORY.md](docs/REFERENCE_ASSET_INVENTORY.md).

Reference Unity asset files are research-only. Their object metadata may be inspected for technical structure, but original images, artwork, audio, and other expressive assets must not be reused or committed.

## Run

Open the repository in Godot 4.3 or newer and run `scenes/main.tscn`.

The current main scene remains the initial visual prototype. New typed systems are being added as independent foundations before they are connected to the scene. No Android APK has been built or verified yet.

## Design principles

- Portrait-first, touch-first Android UI with responsive containers.
- Data-driven content under `data/` and reusable Godot Resources under `scripts/`.
- Deterministic, centralized Stage Pulse resolution.
- Explicit evidence labels for mechanics derived from the reference.
- Original names, art, sounds, UI, and game content.
- No credentials, signing keys, or private build material committed to Git.
