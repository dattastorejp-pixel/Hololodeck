class_name SpinResolver
extends Node

## Proposed Hololodeck phase order; not asserted to match Hell Deck internals.
signal phase_started(phase_name: StringName)
signal phase_finished(phase_name: StringName)
signal pulse_completed(pulse_index: int)

enum Phase { BEFORE_PULSE, BOARD_PLACEMENT, SKILLS, ATTACKS, DEATH_AND_TRANSFORM, AFTER_PULSE, LAST_ORDER }

var pulse_index: int = 0
var is_resolving: bool = false

func resolve_pulse() -> bool:
	if is_resolving:
		return false
	is_resolving = true
	pulse_index += 1
	for phase: int in Phase.values():
		var phase_name: StringName = StringName(Phase.keys()[phase].to_snake_case())
		phase_started.emit(phase_name)
		await _resolve_phase(phase)
		phase_finished.emit(phase_name)
	is_resolving = false
	pulse_completed.emit(pulse_index)
	return true

func _resolve_phase(_phase: Phase) -> void:
	## Systems connect to phase signals and perform their work.
	await get_tree().process_frame
