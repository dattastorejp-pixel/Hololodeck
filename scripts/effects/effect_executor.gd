class_name EffectExecutor
extends Node

signal effect_started(effect_id: StringName)
signal effect_finished(effect_id: StringName)

var _execution_counts: Dictionary = {}

func begin_pulse() -> void:
	_execution_counts.clear()

func can_execute(effect: EffectDefinition) -> bool:
	if effect == null:
		return false
	if effect.execution_limit_per_pulse <= 0:
		return true
	return int(_execution_counts.get(effect.effect_id, 0)) < effect.execution_limit_per_pulse

func execute_effect(effect: EffectDefinition, source: Node, targets: Array[Node], context: Dictionary = {}) -> bool:
	if not can_execute(effect):
		return false
	_execution_counts[effect.effect_id] = int(_execution_counts.get(effect.effect_id, 0)) + 1
	effect_started.emit(effect.effect_id)
	for action: EffectAction in effect.actions:
		if action != null:
			action.apply(source, targets, context)
	effect_finished.emit(effect.effect_id)
	return true
