class_name BattleSimulator
extends Node

## First playable-loop simulation. Combat timings and enemy tuning are
## prototype parameters, not claims about the reference game's exact formulas.

signal board_updated
signal battle_updated
signal wave_started(wave_number: int)
signal wave_finished(wave_number: int)
signal battle_lost

const BOARD_COLUMNS := 4
const BOARD_ROWS := 4
const WAVE_DURATION := 12.0
const ENEMY_LIMIT := 100
const ENEMY_SPAWN_INTERVAL := 1.5
const ENEMY_MOVE_INTERVAL := 0.8

var deck: Array[Dictionary] = []
var board: Dictionary = {}
var enemies: Array[Dictionary] = []
var wave_number := 0
var wave_time_left := 0.0
var escaped_enemies := 0
var total_kills := 0
var is_wave_active := false
var is_game_over := false

var _spawn_clock := 0.0
var _move_clock := 0.0
var _attack_clocks: Dictionary = {}
var _next_enemy_id := 1
var _path: Array[Vector2i] = []

func _ready() -> void:
	_build_perimeter_path()
	_build_starter_deck()

func _process(delta: float) -> void:
	if not is_wave_active or is_game_over:
		return
	wave_time_left = maxf(0.0, wave_time_left - delta)
	_spawn_clock += delta
	_move_clock += delta
	if _spawn_clock >= ENEMY_SPAWN_INTERVAL:
		_spawn_clock = 0.0
		_spawn_enemy()
	if _move_clock >= ENEMY_MOVE_INTERVAL:
		_move_clock = 0.0
		_move_enemies()
	_process_unit_attacks(delta)
	battle_updated.emit()
	if escaped_enemies >= ENEMY_LIMIT:
		is_wave_active = false
		is_game_over = true
		battle_lost.emit()
	elif wave_time_left <= 0.0:
		is_wave_active = false
		wave_finished.emit(wave_number)

func start_next_wave() -> void:
	if is_game_over or is_wave_active:
		return
	wave_number += 1
	wave_time_left = WAVE_DURATION
	_spawn_clock = 0.0
	_move_clock = 0.0
	_populate_board()
	is_wave_active = true
	wave_started.emit(wave_number)
	board_updated.emit()
	battle_updated.emit()

func _build_starter_deck() -> void:
	var starters: Array[Dictionary] = [
		{"id": "starlight_scout", "name": "Starlight Scout", "hp": 12, "attack": 3, "speed": 1.0, "range": 2, "role": "RANGED"},
		{"id": "comet_lancer", "name": "Comet Lancer", "hp": 16, "attack": 5, "speed": 1.0, "range": 1, "role": "MELEE"},
		{"id": "pocket_healer", "name": "Pocket Healer", "hp": 10, "attack": 1, "speed": 1.0, "range": 1, "role": "SUPPORT"}
	]
	for copy_index in range(2):
		for entry: Dictionary in starters:
			var unit: Dictionary = entry.duplicate(true)
			unit["instance_id"] = "%s_%d" % [entry.id, copy_index]
			deck.append(unit)

func _build_perimeter_path() -> void:
	_path.clear()
	for x in range(BOARD_COLUMNS):
		_path.append(Vector2i(x, -1))
	for y in range(BOARD_ROWS):
		_path.append(Vector2i(BOARD_COLUMNS, y))
	for x in range(BOARD_COLUMNS - 1, -1, -1):
		_path.append(Vector2i(x, BOARD_ROWS))
	for y in range(BOARD_ROWS - 1, -1, -1):
		_path.append(Vector2i(-1, y))

func _populate_board() -> void:
	board.clear()
	_attack_clocks.clear()
	var shuffled_deck: Array[Dictionary] = deck.duplicate(true)
	shuffled_deck.shuffle()
	var count: int = mini(shuffled_deck.size(), BOARD_COLUMNS * BOARD_ROWS)
	var cells: Array[Vector2i] = []
	for y in range(BOARD_ROWS):
		for x in range(BOARD_COLUMNS):
			cells.append(Vector2i(x, y))
	cells.shuffle()
	for index in range(count):
		var unit: Dictionary = shuffled_deck[index]
		var cell: Vector2i = cells[index]
		board[cell] = unit
		_attack_clocks[unit.instance_id] = 0.0

func _spawn_enemy() -> void:
	var hp := 12 + (wave_number - 1) * 3
	enemies.append({
		"id": _next_enemy_id,
		"hp": hp,
		"max_hp": hp,
		"path_index": 0
	})
	_next_enemy_id += 1

func _move_enemies() -> void:
	for index in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[index]
		enemy.path_index = int(enemy.path_index) + 1
		if int(enemy.path_index) >= _path.size():
			enemies.remove_at(index)
			escaped_enemies += 1
		else:
			enemies[index] = enemy

func _process_unit_attacks(delta: float) -> void:
	for cell_variant: Variant in board.keys():
		var cell: Vector2i = cell_variant
		var unit: Dictionary = board[cell]
		var unit_id: String = str(unit.instance_id)
		var interval: float = 1.0 / maxf(0.1, float(unit.speed))
		var clock: float = float(_attack_clocks.get(unit_id, 0.0)) + delta
		if clock < interval:
			_attack_clocks[unit_id] = clock
			continue
		clock -= interval
		_attack_clocks[unit_id] = clock
		var target_index := _find_target(cell, int(unit.range))
		if target_index < 0:
			continue
		var target: Dictionary = enemies[target_index]
		target.hp = int(target.hp) - int(unit.attack)
		if int(target.hp) <= 0:
			enemies.remove_at(target_index)
			total_kills += 1
		else:
			enemies[target_index] = target

func _find_target(cell: Vector2i, attack_range: int) -> int:
	var best_index := -1
	var best_distance := 999
	for index in range(enemies.size()):
		var enemy: Dictionary = enemies[index]
		var enemy_cell: Vector2i = _path[int(enemy.path_index)]
		var distance: int = absi(cell.x - enemy_cell.x) + absi(cell.y - enemy_cell.y)
		if distance <= attack_range and distance < best_distance:
			best_distance = distance
			best_index = index
	return best_index

func get_board_unit(cell: Vector2i) -> Dictionary:
	return board.get(cell, {})

func get_enemy_count() -> int:
	return enemies.size()

func get_active_unit_count() -> int:
	return board.size()
