# Phases 2–5 — Rewards, combat interactions, interface, and validation harness

## Phase 2: reward loop
- Wave completion freezes combat and opens three card choices.
- Choosing a card adds a distinct instance to the reserve deck.
- One reroll per wave costs 20 prototype souls.
- Skipping closes the draft without changing the deck.
- Existing enemies persist into the next wave.

## Phase 3: unit and enemy interactions
- Enemies attack nearby deployed units; units have current/max HP.
- Friendly units can revive once at half health.
- Pocket Healers restore adjacent allies.
- Adjacent duplicate Scouts fuse into a Star Guardian; duplicate Lancers fuse into a Comet Vanguard.
- Void Mimic devours an adjacent ally, consuming it to gain health and attack.
- Comet Lancer death deals a small nearby enemy burst.
- Ember Fox applies burn, Mire Witch applies poison, Thunder Sprite applies stun, and Moon Bard slows enemies.

## Phase 4: playable touch interface
- Portrait-first 4x4 board and battle HUD.
- Current unit health and combat stats shown on board tiles.
- Wave start, 1x/2x speed, reward choice, reroll, and skip controls.
- Status/event log and soul/deck/escape counters.
- Original text-and-color placeholder presentation only; no reference-game art is used.

## Phase 5: validation
A headless smoke-test script is included at `tests/test_battle_simulator.gd`. Run from the repository root with:

```sh
godot --headless --path . --script res://tests/test_battle_simulator.gd
```

The test covers initial deck size, deployment, 12-second wave timing, reward pause, three choices, deck addition, reroll cost/limit, skip, fusion, devouring, poison ticks, revival, and the 100-escape defeat condition.

## Known limitations / validation status
These phases are a broad first-pass prototype, not feature parity. Enemy and unit combat rates, HP scaling, reward cost, fusion recipes, status durations, and revival rules are provisional tuning values. The UI is a functional placeholder and may need layout adjustment at device resolution. No Godot engine run, headless test execution, APK export, or physical Android test is claimed unless recorded separately after execution. A review/fix pass is still required for parser/runtime errors and edge cases.
