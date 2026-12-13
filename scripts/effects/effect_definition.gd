class_name EffectDefinition
extends Resource

enum Trigger { BEFORE_STAGE_PULSE, AFTER_STAGE_PULSE, ON_HIT, ON_KILL, ON_CREATED, ON_DESTROYED, ON_ECHO_CHANGED, LAST_ORDER }
enum TargetMode { SELF, ADJACENT, ADJACENT_AND_DIAGONAL, RANDOM_ADJACENT, ALL_PERFORMERS, ALL_ENEMIES, SAME_ROW, SAME_DIAGONAL }

@export var effect_id: StringName
@export var display_name: String
@export var trigger: Trigger = Trigger.AFTER_STAGE_PULSE
@export var target_mode: TargetMode = TargetMode.SELF
@export_range(0, 999, 1) var execution_limit_per_pulse: int = 0
@export var include_destroyed_targets: bool = false
@export var actions: Array[EffectAction] = []
