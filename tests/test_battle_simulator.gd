extends SceneTree

const SIMULATOR_SCRIPT = preload("res://scripts/battle/battle_simulator.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var sim = SIMULATOR_SCRIPT.new()
	root.add_child(sim)
	await process_frame
	_check(sim.deck.size() == 6, "starter deck contains six cards")
	sim.start_next_wave()
	_check(sim.is_wave_active, "wave starts")
	_check(sim.board.size() == 6, "six units deploy onto board")
	_check(sim.wave_time_left == 12.0, "wave timer starts at twelve seconds")
	sim._process(12.0)
	_check(sim.is_rewarding, "wave end pauses for reward draft")
	_check(sim.reward_choices.size() == 3, "three reward choices are generated")
	_check(not sim.is_wave_active, "battle is paused during reward selection")
	var before: int = sim.deck.size()
	_check(sim.choose_reward(0), "reward choice succeeds")
	_check(sim.deck.size() == before + 1, "chosen card joins reserve")
	_check(not sim.is_rewarding, "reward selection resumes state")
	sim.souls = 20
	sim.is_rewarding = true
	sim._generate_rewards()
	_check(sim.reroll_rewards(), "paid reroll succeeds")
	_check(sim.souls == 0, "reroll deducts twenty souls")
	_check(not sim.reroll_rewards(), "only one reroll per wave")
	_check(sim.skip_rewards(), "skip closes reward draft")
	sim.is_rewarding = false
	sim.board.clear()
	var scout_a: Dictionary = sim.CARD_POOL[0].duplicate(true)
	scout_a["instance_id"] = "test_scout_a"
	scout_a["hp_now"] = 12
	scout_a["max_hp"] = 12
	var scout_b: Dictionary = scout_a.duplicate(true)
	scout_b["instance_id"] = "test_scout_b"
	sim.board[Vector2i(1, 1)] = scout_a
	sim.board[Vector2i(1, 2)] = scout_b
	sim._process_fusions()
	_check(sim.board.size() == 1, "adjacent duplicate Scouts fuse")
	_check(sim.board[Vector2i(1, 1)].id == "star_guardian", "Scout fusion creates Star Guardian")
	sim.escaped_enemies = 100
	sim.is_wave_active = true
	sim._process(0.01)
	_check(sim.is_game_over, "one hundred escapes ends battle")
	sim.queue_free()
	print("PHASE 2-5 SMOKE TESTS PASSED")
	quit(0)

func _check(condition: bool, description: String) -> void:
	if not condition:
		push_error("FAILED: " + description)
		quit(1)
