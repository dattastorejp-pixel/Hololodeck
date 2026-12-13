class_name BattleSimulator
extends Node

## Clean-room prototype simulation. All combat numbers and fusion recipes here
## are original tuning placeholders, not copied game data.

signal board_updated
signal battle_updated
signal wave_started(wave_number: int)
signal wave_finished(wave_number: int)
signal reward_updated
signal battle_lost

const BOARD_COLUMNS := 4
const BOARD_ROWS := 4
const WAVE_DURATION := 12.0
const ENEMY_LIMIT := 100
const ENEMY_SPAWN_INTERVAL := 1.5
const ENEMY_MOVE_INTERVAL := 0.8
const REWARD_REROLL_COST := 20

const CARD_POOL: Array[Dictionary] = [
	{"id":"starlight_scout","name":"Starlight Scout","hp":12,"attack":3,"speed":1.0,"range":2,"role":"RANGED","description":"A steady ranged attacker.","fusion_id":"star_guardian"},
	{"id":"comet_lancer","name":"Comet Lancer","hp":16,"attack":5,"speed":1.0,"range":1,"role":"MELEE","description":"A sturdy close-range fighter.","fusion_id":"comet_vanguard"},
	{"id":"pocket_healer","name":"Pocket Healer","hp":10,"attack":1,"speed":1.0,"range":1,"role":"SUPPORT","description":"Heals an adjacent ally after each pulse.","fusion_id":""},
	{"id":"star_guardian","name":"Star Guardian","hp":30,"attack":8,"speed":1.2,"range":2,"role":"RANGED","description":"A fused guardian with stronger shots.","fusion_id":""},
	{"id":"comet_vanguard","name":"Comet Vanguard","hp":38,"attack":12,"speed":0.8,"range":1,"role":"MELEE","description":"A fused frontline champion.","fusion_id":""},
	{"id":"ember_fox","name":"Ember Fox","hp":9,"attack":4,"speed":1.6,"range":2,"role":"RANGED","description":"Fast attacks apply burn.","fusion_id":""},
	{"id":"moon_bard","name":"Moon Bard","hp":14,"attack":2,"speed":0.8,"range":2,"role":"SUPPORT","description":"Supports nearby performers.","fusion_id":""},
	{"id":"thunder_sprite","name":"Thunder Sprite","hp":8,"attack":7,"speed":0.7,"range":3,"role":"RANGED","description":"Slow, long-range strikes.","fusion_id":""},
	{"id":"void_mimic","name":"Void Mimic","hp":18,"attack":2,"speed":0.9,"range":1,"role":"MASCOT","description":"Devours an adjacent ally to grow stronger.","fusion_id":""},
	{"id":"mire_witch","name":"Mire Witch","hp":11,"attack":3,"speed":1.0,"range":2,"role":"RANGED","description":"Attacks apply poison over time.","fusion_id":""}
]

var deck: Array[Dictionary] = []
var board: Dictionary = {}
var enemies: Array[Dictionary] = []
var reward_choices: Array[Dictionary] = []
var wave_number := 0
var wave_time_left := 0.0
var escaped_enemies := 0
var total_kills := 0
var souls := 0
var is_wave_active := false
var is_game_over := false
var is_rewarding := false
var game_speed := 1.0
var last_event := "Ready"

var _spawn_clock := 0.0
var _move_clock := 0.0
var _attack_clocks: Dictionary = {}
var _enemy_attack_clocks: Dictionary = {}
var _next_enemy_id := 1
var _next_unit_id := 1
var _support_clock := 0.0
var _path: Array[Vector2i] = []
var _reroll_used := false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_build_perimeter_path()
	_build_starter_deck()

func _process(delta: float) -> void:
	if not is_wave_active or is_game_over or is_rewarding:
		return
	var step: float = delta * game_speed
	wave_time_left = maxf(0.0, wave_time_left - step)
	_spawn_clock += step
	_move_clock += step
	if _spawn_clock >= ENEMY_SPAWN_INTERVAL:
		_spawn_clock = fmod(_spawn_clock, ENEMY_SPAWN_INTERVAL)
		_spawn_enemy()
	if _move_clock >= ENEMY_MOVE_INTERVAL:
		_move_clock = fmod(_move_clock, ENEMY_MOVE_INTERVAL)
		_move_enemies()
	_process_unit_attacks(step)
	_process_enemy_attacks(step)
	_process_status_effects(step)
	_support_clock += step
	if _support_clock >= 1.0:
		_support_clock = fmod(_support_clock, 1.0)
		_process_support_units()
		_process_devour_units()
	_process_fusions()
	battle_updated.emit()
	if escaped_enemies >= ENEMY_LIMIT:
		is_wave_active = false
		is_game_over = true
		last_event = "Defeat: 100 enemies escaped."
		battle_lost.emit()
	elif wave_time_left <= 0.0:
		_end_wave()

func start_next_wave() -> void:
	if is_game_over or is_wave_active or is_rewarding:
		return
	wave_number += 1
	wave_time_left = WAVE_DURATION
	_spawn_clock = 0.0
	_move_clock = 0.0
	_reroll_used = false
	_populate_board()
	is_wave_active = true
	last_event = "Wave %d started." % wave_number
	wave_started.emit(wave_number)
	board_updated.emit()
	battle_updated.emit()

func _end_wave() -> void:
	is_wave_active = false
	is_rewarding = true
	_generate_rewards()
	last_event = "Wave %d cleared. Choose a reward." % wave_number
	wave_finished.emit(wave_number)
	reward_updated.emit()
	battle_updated.emit()

func choose_reward(index: int) -> bool:
	if not is_rewarding or index < 0 or index >= reward_choices.size():
		return false
	var chosen: Dictionary = reward_choices[index].duplicate(true)
	_add_card_to_deck(chosen)
	is_rewarding = false
	reward_choices.clear()
	last_event = "Added %s to the reserve." % chosen.name
	reward_updated.emit()
	battle_updated.emit()
	return true

func reroll_rewards() -> bool:
	if not is_rewarding or _reroll_used or souls < REWARD_REROLL_COST:
		return false
	souls -= REWARD_REROLL_COST
	_reroll_used = true
	_generate_rewards()
	last_event = "Reward choices rerolled."
	reward_updated.emit()
	battle_updated.emit()
	return true

func skip_rewards() -> bool:
	if not is_rewarding:
		return false
	is_rewarding = false
	reward_choices.clear()
	last_event = "Reward skipped."
	reward_updated.emit()
	battle_updated.emit()
	return true

func set_game_speed(multiplier: float) -> void:
	game_speed = clampf(multiplier, 0.5, 3.0)
	battle_updated.emit()

func _generate_rewards() -> void:
	reward_choices.clear()
	var pool: Array[Dictionary] = []
	for card: Dictionary in CARD_POOL:
		pool.append(card)
	pool.shuffle()
	for index in range(3):
		var option: Dictionary = pool[index].duplicate(true)
		option["reward_uid"] = "%d_%d_%d" % [wave_number, index, _rng.randi()]
		reward_choices.append(option)

func _add_card_to_deck(card: Dictionary) -> void:
	var instance: Dictionary = card.duplicate(true)
	instance["instance_id"] = "unit_%d" % _next_unit_id
	_next_unit_id += 1
	instance["hp_now"] = int(instance.hp)
	instance["max_hp"] = int(instance.hp)
	instance["burn"] = 0.0
	instance["poison"] = 0.0
	instance["revives_left"] = 1
	deck.append(instance)

func _build_starter_deck() -> void:
	for copy_index in range(2):
		for card_index in range(3):
			_add_card_to_deck(CARD_POOL[card_index])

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
	var shuffled_deck: Array[Dictionary] = []
	for card: Dictionary in deck:
		shuffled_deck.append(card.duplicate(true))
	shuffled_deck.shuffle()
	var cells: Array[Vector2i] = []
	for y in range(BOARD_ROWS):
		for x in range(BOARD_COLUMNS):
			cells.append(Vector2i(x, y))
	cells.shuffle()
	var count: int = mini(shuffled_deck.size(), BOARD_COLUMNS * BOARD_ROWS)
	for index in range(count):
		var unit: Dictionary = shuffled_deck[index]
		unit["hp_now"] = mini(int(unit.get("hp_now", unit.hp)), int(unit.hp))
		var cell: Vector2i = cells[index]
		board[cell] = unit
		_attack_clocks[unit.instance_id] = 0.0

func _spawn_enemy() -> void:
	var hp := 12 + (wave_number - 1) * 3
	var kind := "Grunt"
	if wave_number % 5 == 0 and _rng.randf() < 0.18:
		kind = "Elite"
		hp *= 3
	enemies.append({
		"id": _next_enemy_id, "kind": kind, "hp": hp, "max_hp": hp,
		"path_index": 0, "attack_clock": 0.0, "burn": 0.0, "poison": 0.0,
		"stun": 0.0, "slow": 0.0, "burn_tick": 0.0, "poison_tick": 0.0
	})
	_enemy_attack_clocks[_next_enemy_id] = 0.0
	_next_enemy_id += 1

func _move_enemies() -> void:
	for index in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[index]
		if float(enemy.stun) > 0.0:
			continue
		var movement: int = 0 if float(enemy.slow) > 0.0 else 1
		enemy.path_index = int(enemy.path_index) + movement
		enemy.slow = maxf(0.0, float(enemy.slow) - ENEMY_MOVE_INTERVAL)
		if int(enemy.path_index) >= _path.size():
			enemies.remove_at(index)
			escaped_enemies += 1
			_enemy_attack_clocks.erase(int(enemy.id))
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
		clock = fmod(clock, interval)
		_attack_clocks[unit_id] = clock
		var target_index := _find_target(cell, int(unit.range))
		if target_index < 0:
			continue
		var target: Dictionary = enemies[target_index]
		target.hp = int(target.hp) - int(unit.attack)
		if unit.id == "ember_fox":
			target.burn = maxf(float(target.burn), 3.0)
		if unit.id == "thunder_sprite":
			target.stun = maxf(float(target.stun), 0.6)
		if unit.id == "moon_bard":
			target.slow = maxf(float(target.slow), 1.2)
		if unit.id == "mire_witch":
			target.poison = maxf(float(target.poison), 3.0)
		if int(target.hp) <= 0:
			_kill_enemy(target_index)
		else:
			enemies[target_index] = target

func _find_target(cell: Vector2i, attack_range: int) -> int:
	var best_index := -1
	var best_distance := 999
	for index in range(enemies.size()):
		var enemy: Dictionary = enemies[index]
		var enemy_cell: Vector2i = _path[int(enemy.path_index)]
		var distance: int = absi(cell.x - enemy_cell.x) + absi(cell.y - enemy_cell.y)
		if distance <= attack_range + 1 and distance < best_distance:
			best_distance = distance
			best_index = index
	return best_index

func _kill_enemy(index: int) -> void:
	if index < 0 or index >= enemies.size():
		return
	enemies.remove_at(index)
	total_kills += 1
	souls += 2
	last_event = "Enemy defeated. +2 souls."

func _process_enemy_attacks(delta: float) -> void:
	for enemy_index in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[enemy_index]
		var enemy_cell: Vector2i = _path[int(enemy.path_index)]
		var target_cell := Vector2i(-1, -1)
		var nearest := 999
		for cell_variant: Variant in board.keys():
			var cell: Vector2i = cell_variant
			var distance: int = absi(cell.x - enemy_cell.x) + absi(cell.y - enemy_cell.y)
			if distance < nearest:
				nearest = distance
				target_cell = cell
		if target_cell.x < 0 or nearest > 2:
			continue
		var enemy_id: int = int(enemy.id)
		var clock: float = float(_enemy_attack_clocks.get(enemy_id, 0.0)) + delta
		if clock < 1.4:
			_enemy_attack_clocks[enemy_id] = clock
			continue
		_enemy_attack_clocks[enemy_id] = 0.0
		var unit: Dictionary = board[target_cell]
		unit.hp_now = int(unit.hp_now) - (4 if enemy.kind == "Elite" else 2)
		if int(unit.hp_now) <= 0:
			_handle_unit_death(target_cell, unit)
		else:
			board[target_cell] = unit
		board_updated.emit()

func _handle_unit_death(cell: Vector2i, unit: Dictionary) -> void:
	if int(unit.get("revives_left", 0)) > 0:
		unit.revives_left = int(unit.revives_left) - 1
		unit.hp_now = maxi(1, int(unit.max_hp) / 2)
		board[cell] = unit
		last_event = "%s revived!" % unit.name
	else:
		board.erase(cell)
		_attack_clocks.erase(str(unit.instance_id))
		last_event = "%s was defeated." % unit.name
		if unit.id == "comet_lancer":
			for enemy_index in range(enemies.size() - 1, -1, -1):
				var enemy: Dictionary = enemies[enemy_index]
				var enemy_cell: Vector2i = _path[int(enemy.path_index)]
				if absi(cell.x - enemy_cell.x) + absi(cell.y - enemy_cell.y) <= 2:
					enemy.hp = int(enemy.hp) - 6
					if int(enemy.hp) <= 0:
						_kill_enemy(enemy_index)
					else:
						enemies[enemy_index] = enemy
	board_updated.emit()

func _process_status_effects(delta: float) -> void:
	for index in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[index]
		if float(enemy.burn) > 0.0:
			enemy.burn = maxf(0.0, float(enemy.burn) - delta)
			enemy.burn_tick = float(enemy.burn_tick) + delta
			if float(enemy.burn_tick) >= 1.0:
				enemy.hp = int(enemy.hp) - 2
				enemy.burn_tick = 0.0
		if float(enemy.poison) > 0.0:
			enemy.poison = maxf(0.0, float(enemy.poison) - delta)
			enemy.poison_tick = float(enemy.poison_tick) + delta
			if float(enemy.poison_tick) >= 1.0:
				enemy.hp = int(enemy.hp) - 1
				enemy.poison_tick = 0.0
		enemy.stun = maxf(0.0, float(enemy.stun) - delta)
		if int(enemy.hp) <= 0:
			_kill_enemy(index)
		else:
			enemies[index] = enemy

func _process_support_units() -> void:
	for cell_variant: Variant in board.keys():
		var cell: Vector2i = cell_variant
		var unit: Dictionary = board[cell]
		if unit.id != "pocket_healer":
			continue
		for ally_cell_variant: Variant in board.keys():
			var ally_cell: Vector2i = ally_cell_variant
			if ally_cell == cell:
				continue
			if absi(ally_cell.x - cell.x) + absi(ally_cell.y - cell.y) <= 1:
				var ally: Dictionary = board[ally_cell]
				ally.hp_now = mini(int(ally.max_hp), int(ally.hp_now) + 1)
				board[ally_cell] = ally


func _process_devour_units() -> void:
	for cell_variant: Variant in board.keys():
		var cell: Vector2i = cell_variant
		if not board.has(cell):
			continue
		var unit: Dictionary = board[cell]
		if unit.id != "void_mimic":
			continue
		var target_cell := Vector2i(-1, -1)
		var lowest_hp := 999999
		for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var candidate: Vector2i = cell + direction
			if not board.has(candidate):
				continue
			var ally: Dictionary = board[candidate]
			if int(ally.hp_now) < lowest_hp:
				lowest_hp = int(ally.hp_now)
				target_cell = candidate
		if target_cell.x < 0:
			continue
		var consumed: Dictionary = board[target_cell]
		board.erase(target_cell)
		_attack_clocks.erase(str(consumed.instance_id))
		unit.hp_now = int(unit.hp_now) + maxi(1, int(consumed.max_hp) / 2)
		unit.max_hp = int(unit.max_hp) + maxi(1, int(consumed.max_hp) / 2)
		unit.attack = int(unit.attack) + 2
		board[cell] = unit
		last_event = "Void Mimic devoured %s and grew stronger." % consumed.name
		board_updated.emit()

func _process_fusions() -> void:
	var handled: Dictionary = {}
	for cell_variant: Variant in board.keys():
		var cell: Vector2i = cell_variant
		if not board.has(cell):
			continue
		var unit: Dictionary = board[cell]
		var fusion_id: String = str(unit.get("fusion_id", ""))
		if fusion_id.is_empty() or handled.has(str(unit.instance_id)):
			continue
		var partner_cell := _find_adjacent_duplicate(cell, str(unit.id))
		if partner_cell.x < 0:
			continue
		var result := _find_card_definition(fusion_id)
		if result.is_empty():
			continue
		var partner: Dictionary = board[partner_cell]
		var fused: Dictionary = result.duplicate(true)
		fused["instance_id"] = "unit_%d" % _next_unit_id
		_next_unit_id += 1
		fused["hp_now"] = int(fused.hp)
		fused["max_hp"] = int(fused.hp)
		fused["revives_left"] = 1
		fused["burn"] = 0.0
		fused["poison"] = 0.0
		board.erase(partner_cell)
		board[cell] = fused
		_attack_clocks.erase(str(unit.instance_id))
		_attack_clocks.erase(str(partner.instance_id))
		_attack_clocks[fused.instance_id] = 0.0
		handled[str(fused.instance_id)] = true
		last_event = "%s fused into %s." % [unit.name, fused.name]
		board_updated.emit()

func _find_adjacent_duplicate(cell: Vector2i, unit_id: String) -> Vector2i:
	for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var candidate: Vector2i = cell + direction
		if board.has(candidate) and str(board[candidate].id) == unit_id:
			return candidate
	return Vector2i(-1, -1)

func _find_card_definition(card_id: String) -> Dictionary:
	for card: Dictionary in CARD_POOL:
		if str(card.id) == card_id:
			return card
	return {}

func get_board_unit(cell: Vector2i) -> Dictionary:
	return board.get(cell, {})

func get_enemy_count() -> int:
	return enemies.size()

func get_active_unit_count() -> int:
	return board.size()
