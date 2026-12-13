class_name EffectAction
extends Resource

## Base class for original Hololodeck effect actions.
@export var action_id: StringName

func apply(_source: Node, _targets: Array[Node], _context: Dictionary) -> void:
	push_warning("EffectAction.apply() is abstract; implement a concrete action resource.")
