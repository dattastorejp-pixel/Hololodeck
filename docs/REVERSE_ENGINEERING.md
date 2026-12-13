# Hell Deck reference analysis (clean-room)

This document records architecture-level observations from the supplied IL2CPP dump and native binary. It is a design reference, not copied source code. No original code or assets are included.

## Evidence labels
- **Confirmed declaration**: directly represented by a type, field, enum, or method declaration in dump.cs.
- **Native-confirmed behavior**: established by analysis of the native GameAssembly implementation.
- **Inference**: plausible interpretation; do not implement as fact.
- **Open question**: requires more disassembly or gameplay observation.

## Confirmed architecture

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

## Open questions — do not guess
1. Exact board dimensions and whether dimensions vary by stage or mode.
2. Legal placement rules, movement restrictions, and occupancy edge cases.
3. Exact spin phase ordering, priority ties, event re-entrancy, and cancellation.
4. Target inclusion/exclusion rules for destroyed, temporary, fixed, or newly spawned units.
5. Attack cooldown timing, attack frequency, projectile hit timing, and AOE boundary behavior.
6. Stat modifier stacking order, rounding, clamping, and cache invalidation.
7. Wave spawn schedules, enemy spawn ordering, and wave completion conditions.
8. Relic/blessing roll weights, stacking rules, and persistence.
9. Currency gain/spend formulas and reward tables.
10. Save/load handling for counters, effect limits, and in-progress battles.

## Clean-room implementation policy
- Use original identifiers, data, art, audio, and UI.
- Recreate high-level mechanics using independently authored GDScript.
- Keep reference observations separate from implementation decisions.
- Add regression tests for confirmed edge cases.
- Never claim native-confirmed behavior without disassembly or gameplay evidence.

## Current prototype decisions
- Android-first Godot 4 project, portrait-first responsive UI.
- Board dimensions are configurable; 3x3 is a temporary prototype default only.
- Stage Pulse is the original name for automated combat resolution.
- Performers and mascots are original content categories.

## User-supplied gameplay video references

- Video: https://youtu.be/rmBrmSHqtHA
- Playlist: https://youtube.com/playlist?list=PLNhSYO6yzgPU

The links are recorded as authorized visual/gameplay references. The video page could not be retrieved by the available browsing interface during this pass, so no video-specific mechanic, timestamp, or UI detail is claimed from it yet. Review the footage before treating any visual observation as confirmed.
