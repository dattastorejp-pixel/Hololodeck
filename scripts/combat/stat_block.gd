class_name StatBlock
extends RefCounted

## Clean-room stat model. Formula is a Hololodeck design choice pending
## confirmation of the reference game's exact modifier ordering.
var base_values: Dictionary = {
	&"health": 10.0,
	&"attack": 1.0,
	&"attack_speed": 1.0,
	&"attack_range": 1.0,
	&"aoe_range": 0.0
}
var additive_modifiers: Dictionary = {}
var multiplicative_modifiers: Dictionary = {}

func set_base(stat: StringName, value: float) -> void:
	base_values[stat] = value

func add_flat(stat: StringName, amount: float) -> void:
	additive_modifiers[stat] = float(additive_modifiers.get(stat, 0.0)) + amount

func multiply(stat: StringName, factor: float) -> void:
	multiplicative_modifiers[stat] = float(multiplicative_modifiers.get(stat, 1.0)) * factor

func get_value(stat: StringName) -> float:
	var base: float = float(base_values.get(stat, 0.0))
	var flat: float = float(additive_modifiers.get(stat, 0.0))
	var multiplier: float = float(multiplicative_modifiers.get(stat, 1.0))
	return maxf(0.0, (base + flat) * multiplier)

func clear_modifiers() -> void:
	additive_modifiers.clear()
	multiplicative_modifiers.clear()
