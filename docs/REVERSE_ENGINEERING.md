# Hell Deck reference analysis (clean-room)

This document records architecture-level observations from the supplied IL2CPP dump and native binary, plus user-reported gameplay observations. It is a design reference, not copied source code. No original code or assets are included.

## Evidence labels
- **Confirmed declaration**: directly represented by a type, field, enum, or method declaration in dump.cs.
- **User gameplay report**: details supplied by the user from reviews/descriptions/gameplay observation; not independently verified unless separately noted.
- **Native-confirmed behavior**: established by analysis of the native GameAssembly implementation.
- **Inference**: plausible interpretation; do not implement as fact.
- **Open question**: requires more disassembly or gameplay observation.

## Confirmed architecture

### Wave and board orchestration
- `GameSceneSystem` declares separate event streams: `OnStartSpin`, `OnEndSpin`, `OnActionAfterSpin`, `OnStartWave`, and `OnEndWave`.
- It exposes `RunNextWave(bool startingWave)`, `PutCardsAndShuffleAsync()`, `SpinBoard(List<CardTable>, RewardSelectCardInfo)`, `ShuffleBoard(bool triggerAfterSpin, bool forceAfterSpin, object caller)`, and `BeforeSpin()`.
- It tracks separate `IsSpin` and `IsShuffle` flags. This confirms that the original codebase has internal spin/shuffle concepts, but does **not** imply a player-facing Spin button.
- `WaveTable` declares `WaveIdx`, `IsBossWave`, `IsEliteWave`, enemy HP/speed/experience/spawn-count fields, `WaveTime`, and `DelayTime`.
- `WaveTimerComponent` exposes `RemainingWaveTime`, `CurrentWave`, `currentPassedTime`, and `IsPause`, plus `StartComponent(WaveTable)`.
- `RewardComponent` maintains a queue of `RewardSelectCardInfo` and exposes reward pause/state, skip-selection count, guaranteed-card queue, and reward-sequence processing.
- These declarations establish distinct wave, shuffle/spin, timer, and reward systems. They do not alone establish exact ordering, duration, or user-facing controls.

### Cards and units
- CardTable stores identity, tier, name, attack type, features, base damage, attack speed, attack range, multi-attack range, and availability/removal/stacking flags.
- CardDefinition and CardDefinitionDatabase separate definitions from runtime instances.
- CardSkillTable stores skill priority, keywords, descriptions, values, targets, and cast-together configuration.
- BaseCard contains runtime stats, statuses/features, attack cooldown state, board position/fix state, and destruction state.
- ModularCardFactory exposes creation by table or string ID.

### Effects
- EffectData contains trigger, target-selection type, action list, comparisons, execution limit, and destruction-related settings.
- IEffectAction supports ExecuteOncePerEffect, OnlyOnLastApplication, Execute, and Clone.
- EffectBasedSpinSkillAbility subscribes to card, enemy, consumable, and money event paths.
- EffectTrigger includes BeforeSpin, AfterSpin, OnHitEnemy, OnKillEnemy, OnCreated, OnDestroyed, OnMoneyChanged, OnAfterSpinAndBoardPlacement, OnAfterSpinSkillActivated, and LastOrderSpin.
- EffectType includes self, adjacent, counted adjacent, random adjacent, all/target enemy, target/all symbols, same-type line/diagonal, adjacent empty, near-enemy, and related selectors.

### Stats and attacks
- Declared stat types: AttackDamage, AttackSpeed, AttackRange, AoeRange, EnemyHP, None.
- BaseStat exposes organic, fixed, and cached value concepts.
- MeleeAttackAbility and RangedAttackAbility are separate implementations.
- Target priorities include closest, lowest health, and highest health.

### Board and removal
- TileController stores X/Y coordinates and a card reference and exposes occupancy/set/unset/disable operations.
- BaseCard stores board/position/fixed/destruction state.
- CardRemovalType includes DestroyByCard, Fusion, Predation, Transformation, and shop/event/relic/item-related reasons.

### Progression
- RelicManager, BaseRelic, BlessingComponent, and BaseBlessing declarations exist.
- GameSessionStats tracks stage, victory, enemy totals, money gained, session time, highest DPS, relic IDs, blessing ID, upgrades, and card statistics.
- OnMoneyChanged is a declared effect trigger.

## User-reported gameplay specification

The following details were supplied by the user from gameplay/review descriptions. They are the current design target, but are **not yet independently verified against the video footage or native method bodies**.

### Battle loop
- The board is 4x4 (16 tiles), surrounded by an outer perimeter path used by enemies.
- At the start of each wave, owned deck cards are randomly selected/shuffled and placed across the board.
- This is an automatic board-population step, not a manual slot-machine button.
- During the active wave, units automatically attack enemies travelling around the perimeter.
- The player can adjust game speed, use cursor/hover abilities, and activate consumables while combat runs.
- After a wave, combat pauses and presents three card choices: draft one, reroll, or skip.
- A battle contains a set of waves; clearing the battle returns the player to a branching run map.

### Deck, rewards, and economy
- The deck is the reserve pool; there is no conventional auto-chess bench.
- A deck larger than 16 cards dilutes which cards appear on the 16-tile board in a given wave.
- Between waves, the player may draft one of three cards, reroll the offer, or skip adding a card.
- Shops/events may allow spending Souls to remove cards, buy relics/items, reroll offers, or upgrade cards.
- The reported relic capacity is four slots.

### Units and enemies
- Units have distinct attack damage, speed, range, and area-of-effect stats.
- Units can attack perimeter enemies and can interact with friendly units through devouring, sacrifice, merging, and conversion effects.
- Merging, transformation, permanent stat growth, death effects, and revival are reported mechanics.
- Enemies spawn in waves and travel around the outside track. Some can remain alive between battles.
- The reported loss condition is reaching 100 live enemies on the track.
- Enemy compositions include ordinary enemies, support/summoner types, elites with board-altering effects, and bosses.

### Board interaction
- Default placement is randomized each wave.
- A repositioning/placement ticket is reported as a consumable that can move units.
- Some elite/boss effects can destroy board tiles.
- Position matters because attack range and adjacency are affected by tile location.

### Timing
- The user estimates a wave at approximately 13 seconds, but explicitly notes this is not confirmed.
- `WaveTable.WaveTime` and `DelayTime` plus `WaveTimerComponent` confirm configurable wave timing exists. Exact default durations and whether all waves share a duration remain open.

## Open questions — do not guess
1. Exact board dimensions in every mode and whether any stage modifies the 4x4 layout.
2. Exact number of cards placed each wave when the deck contains fewer than 16 cards.
3. Whether all deck cards are eligible every wave or selection uses additional weights/filters.
4. Exact shuffle timing and relationship between `PutCardsAndShuffleAsync`, `SpinBoard`, and `ShuffleBoard`.
5. Whether the internal spin phase occurs once per wave or at other times, and its exact event ordering.
6. Exact wave durations, delay semantics, pause behavior, and game-speed scaling.
7. Exact card reward count/weights and reroll/skip costs.
8. Legal repositioning rules and occupancy edge cases.
9. Target inclusion/exclusion rules for destroyed, temporary, fixed, or newly spawned units.
10. Attack cooldown timing, projectile hit timing, and AOE boundary behavior.
11. Stat modifier stacking order, rounding, clamping, and cache invalidation.
12. Wave spawn schedules, enemy spawn ordering, and wave completion conditions.
13. Enemy carry-over rules and the reported 100-enemy loss threshold.
14. Relic/blessing roll weights, stacking rules, and persistence.
15. Currency gain/spend formulas and reward tables.
16. Save/load handling for counters, effect limits, and in-progress battles.

## Clean-room implementation policy
- Use original identifiers, data, art, audio, and UI.
- Recreate high-level mechanics using independently authored GDScript.
- Keep reference observations separate from implementation decisions.
- Add regression tests for confirmed edge cases.
- Never claim native-confirmed behavior without disassembly or gameplay evidence.

## Current prototype decisions
- Android-first Godot 4 project, portrait-first responsive UI.
- Board dimensions must be changed from the scaffold's temporary 3x3 to a 4x4 target.
- Remove the prototype's manual Spin button; wave start should automatically populate/shuffle the board.
- Use a wave state machine: board population -> active auto-combat -> three-card reward/draft phase -> next wave.
- The approximately 13-second duration is a tunable placeholder until exact timing is extracted.
- Stage Pulse remains an internal implementation term only; do not expose it as a player-facing Spin button.
- Performers and mascots are original content categories.

## User-supplied gameplay video references
- Video: https://youtu.be/rmBrmSHqtHA
- Video: https://youtu.be/j8eZyPT_vDw
- Playlist: https://youtube.com/playlist?list=PLNhSYO6yzgPU

The links are recorded as authorized visual/gameplay references. The available browsing interface could not retrieve the footage during this pass, so no timestamped visual observation is claimed from the videos.
