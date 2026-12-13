# Reference data inventory and clean-room asset policy

Last updated: 2026-12-13

This document records the reference files available for research and the boundaries for using them. It contains no extracted proprietary artwork, audio, or original game assets.

## Available reference inputs

| File | Role | Research status |
|---|---|---|
| `dump.cs` | IL2CPP managed type, field, enum, and method declarations | Previously inspected for architecture and native method RVAs |
| `GameAssembly.dll` | Windows x64 IL2CPP native implementation | Previously inspected selectively; deeper method tracing remains |
| `global-metadata.dat` | IL2CPP metadata used to resolve types and methods | Available in the research source set |
| `resources.assets` | Unity serialized asset/object metadata and references | Uploaded; deeper parsing pending |
| `resources.assets.resS` | Streamed binary payloads referenced by serialized assets | Uploaded; deeper parsing pending |

The uploaded Unity serialized asset file identifies Unity version `6000.3.18f1` and serialized-file format version `22`. This is a file-header observation, not a claim that every asset has been parsed.

## Clean-room asset boundary

**Do not reuse original game images or artwork.** The reference asset files may be inspected only to understand non-expressive structure and technical relationships, such as:

- object and prefab names, identifiers, and hierarchy;
- serialized field names, types, and references;
- UI layout structure and interaction flow;
- animation/state-machine metadata and timing relationships;
- configuration values and links to gameplay systems.

Do not copy, export for use, embed, commit, or recreate from extracted original artwork, character illustrations, icons, sprites, textures, logos, audio, or other expressive assets. Hololodeck must use independently created original art, UI, names, audio, and content. Do not commit the binary reference files or extracted original assets to this repository.

## Gameplay data already recovered from text tables

The following observations came from the reference CSV tables, not from the pending Unity asset parse:

- `WaveTable` includes a `WaveTime` field; the inspected rows show a value of `12`. `DelayTime` varies by row. Treat wave duration as table-driven; do not assume every possible wave or mode is identical without checking all records and runtime selection.
- `StageTable` contains stage IDs 0–15 with separate `AscensionMultiplier` and `HPmultiplier` values. Their runtime application formula is not fully traced.
- `CardTable` and `CardSkillTable` contain corresponding card identity, combat-stat, skill-description, priority, value, and target fields.
- The table descriptions support fusion examples: three adjacent Bone Shards create a Skeleton, and four adjacent Skeletons create a Skeleton Army. Exact adjacency/count implementation still requires code tracing.
- `BattleRewardTable` varies reward configuration by difficulty. The inspected Normal row has three card choices; this is not evidence that every reward screen always offers three cards.
- `CursorTable` stores per-cursor unit/enemy values. Preserve the arrays and their ordering; only interpret individual slots where code mappings are known.
- `RelicTable`, `ItemTable`, `EnemyAbilityTable`, and `CardUpgradeSkillTable` are additional data sources for future structured recovery.

The original table files remain research inputs and should be transformed into clean-room, independently authored Hololodeck data definitions rather than copied wholesale with proprietary presentation content.

## Next inspection tasks

1. Parse the serialized object directory and type metadata from `resources.assets` without exporting image/audio payloads.
2. Identify prefab and UI object hierarchies relevant to board, wave, reward selection, card, and shop systems.
3. Record serialized field names, component relationships, and references to streamed data in `resources.assets.resS`.
4. Cross-reference those structures with `dump.cs` and native method bodies.
5. Extract only non-expressive configuration facts needed to implement original systems.
6. Keep every finding labelled as declaration, table observation, native-confirmed behavior, user observation, or inference.

## Validation status

No full parse of `resources.assets` or `resources.assets.resS` has been completed yet. No original game image or artwork has been incorporated into Hololodeck. No Godot build or Android export is claimed by this inventory.
