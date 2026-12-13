# Phase 1 — Core automatic battle

## Scope

This is the first playable-simulation milestone for Hololodeck. It establishes a 4x4 deployment board, a reserve deck, randomized per-wave deployment, perimeter enemy movement, automatic unit attacks, a configurable 12-second prototype wave, and the 100-escaped-enemy defeat condition.

## Implemented in this milestone

- A six-unit original placeholder reserve deck (two copies each of three starter archetypes).
- Random deployment of up to 16 reserve units at each wave start.
- A 4x4 board model.
- A 16-position perimeter route around the board.
- Periodic enemy spawning and movement.
- Automatic target acquisition using Manhattan distance and each unit's prototype attack range.
- Automatic attacks using the prototype attack/speed values.
- Enemy kills, escaped-enemy tracking, and defeat at 100 escapes.
- A Godot UI showing board occupancy, wave timer, enemy count, reserve count, kills, and wave controls.

## Explicit prototype assumptions

The following are tuning placeholders, not reverse-engineered constants: enemy spawn interval (1.5s), enemy movement interval (0.8s), starting enemy HP (12), HP increase per wave (+3), and the simplified Manhattan range/attack resolution. The 12-second wave target is supported by the inspected WaveTable rows and the user's observation, but is kept as a constant for this first simulation and should become table-driven in a later pass.

This milestone does not yet implement enemy attacks against units, unit HP/death, fusion, healing, status effects, reward drafting, or map progression. The next milestone should add enemy interaction and then the reward pause/selection loop.

## Validation

The source changes have not been run in Godot in this environment. Do not treat this milestone as engine-validated or Android-device-tested until the project is opened and exercised in Godot.
