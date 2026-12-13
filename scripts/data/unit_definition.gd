class_name UnitDefinition
extends Resource

## Authoring data for a performer, mascot, or enemy.
enum UnitRole { PERFORMER, MASCOT, ENEMY }

@export var unit_id: StringName
@export var display_name: String
@export_multiline var description: String
@export var role: UnitRole = UnitRole.PERFORMER
@export var faction: StringName = &"independent"
@export var tags: Array[StringName] = []
@export_range(0, 9999, 1) var base_health: int = 10
@export_range(0, 9999, 1) var base_attack: int = 1
@export_range(0.05, 100.0, 0.05) var attacks_per_pulse: float = 1.0
@export_range(0, 99, 1) var attack_range: int = 1
@export var effect_ids: Array[StringName] = []
@export var portrait: Texture2D
