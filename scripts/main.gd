extends Control

const CELL_SIZE := Vector2(154, 102)

var simulator: BattleSimulator
var board_grid: GridContainer
var wave_label: Label
var timer_label: Label
var enemy_label: Label
var deck_label: Label
var souls_label: Label
var status_label: Label
var start_button: Button
var speed_button: Button
var reward_panel: PanelContainer
var reward_buttons: Array[Button] = []
var reroll_button: Button
var skip_button: Button
var log_view: RichTextLabel
var cell_buttons: Array[Button] = []

func _ready() -> void:
	simulator = BattleSimulator.new()
	add_child(simulator)
	simulator.board_updated.connect(_refresh_board)
	simulator.battle_updated.connect(_refresh_hud)
	simulator.wave_started.connect(_on_wave_started)
	simulator.wave_finished.connect(_on_wave_finished)
	simulator.reward_updated.connect(_refresh_rewards)
	simulator.battle_lost.connect(_on_battle_lost)
	_build_interface()
	_refresh_board()
	_refresh_hud()
	_refresh_rewards()
	_log("Ready. Deploy your reserve and survive the waves.")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#101522")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "HOLODECK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "AUTOMATIC ECOSYSTEM BATTLE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color("#aab5cc"))
	layout.add_child(subtitle)

	var hud := HBoxContainer.new()
	hud.alignment = BoxContainer.ALIGNMENT_CENTER
	hud.add_theme_constant_override("separation", 12)
	layout.add_child(hud)
	wave_label = _hud_label("WAVE 0")
	timer_label = _hud_label("12.0s")
	enemy_label = _hud_label("ENEMIES 0")
	souls_label = _hud_label("SOULS 0")
	for label in [wave_label, timer_label, enemy_label, souls_label]:
		hud.add_child(label)
	deck_label = _hud_label("RESERVE 6")
	deck_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(deck_label)

	var board_title := Label.new()
	board_title.text = "4 × 4 BOARD  •  OUTER ENEMY TRACK"
	board_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_title.add_theme_color_override("font_color", Color("#d4d9e8"))
	layout.add_child(board_title)
	board_grid = GridContainer.new()
	board_grid.columns = 4
	board_grid.add_theme_constant_override("h_separation", 4)
	board_grid.add_theme_constant_override("v_separation", 4)
	board_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(board_grid)
	for index in range(16):
		var tile := Button.new()
		tile.custom_minimum_size = CELL_SIZE
		tile.text = "EMPTY"
		tile.add_theme_font_size_override("font_size", 11)
		tile.focus_mode = Control.FOCUS_NONE
		board_grid.add_child(tile)
		cell_buttons.append(tile)

	status_label = Label.new()
	status_label.text = "Waiting to start"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(status_label)

	var controls := HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 10)
	layout.add_child(controls)
	start_button = Button.new()
	start_button.text = "START WAVE 1"
	start_button.custom_minimum_size = Vector2(220, 54)
	start_button.pressed.connect(_on_start_pressed)
	controls.add_child(start_button)
	speed_button = Button.new()
	speed_button.text = "SPEED 1×"
	speed_button.custom_minimum_size = Vector2(130, 54)
	speed_button.pressed.connect(_on_speed_pressed)
	controls.add_child(speed_button)

	reward_panel = PanelContainer.new()
	reward_panel.visible = false
	var reward_layout := VBoxContainer.new()
	reward_layout.add_theme_constant_override("separation", 8)
	reward_panel.add_child(reward_layout)
	var reward_title := Label.new()
	reward_title.text = "WAVE CLEAR — CHOOSE ONE"
	reward_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward_title.add_theme_font_size_override("font_size", 18)
	reward_title.add_theme_color_override("font_color", Color("#f4d58d"))
	reward_layout.add_child(reward_title)
	var reward_row := HBoxContainer.new()
	reward_row.add_theme_constant_override("separation", 6)
	reward_layout.add_child(reward_row)
	for index in range(3):
		var reward := Button.new()
		reward.custom_minimum_size = Vector2(190, 105)
		reward.add_theme_font_size_override("font_size", 11)
		reward.pressed.connect(_on_reward_selected.bind(index))
		reward_row.add_child(reward)
		reward_buttons.append(reward)
	var reward_controls := HBoxContainer.new()
	reward_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_layout.add_child(reward_controls)
	reroll_button = Button.new()
	reroll_button.text = "REROLL — 20 SOULS"
	reroll_button.pressed.connect(_on_reroll_pressed)
	reward_controls.add_child(reroll_button)
	skip_button = Button.new()
	skip_button.text = "SKIP REWARD"
	skip_button.pressed.connect(_on_skip_pressed)
	reward_controls.add_child(skip_button)
	layout.add_child(reward_panel)

	var explanation := Label.new()
	explanation.text = "Enemies attack nearby units. Keep your team alive, fuse adjacent duplicates, and collect souls."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explanation.add_theme_font_size_override("font_size", 11)
	explanation.add_theme_color_override("font_color", Color("#aab5cc"))
	layout.add_child(explanation)
	log_view = RichTextLabel.new()
	log_view.custom_minimum_size = Vector2(0, 80)
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.scroll_following = true
	log_view.bbcode_enabled = true
	log_view.add_theme_color_override("default_color", Color("#c6cce0"))
	layout.add_child(log_view)

func _hud_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color("#f4d58d"))
	return label

func _on_start_pressed() -> void:
	simulator.start_next_wave()

func _on_speed_pressed() -> void:
	var next_speed := 2.0 if simulator.game_speed < 1.5 else 1.0
	simulator.set_game_speed(next_speed)
	speed_button.text = "SPEED %.0f×" % next_speed

func _on_wave_started(number: int) -> void:
	start_button.disabled = true
	start_button.text = "WAVE IN PROGRESS"
	status_label.text = "Wave %d — automatic combat" % number
	_log("Wave %d started. Units redeployed from reserve." % number)
	_refresh_board()
	_refresh_hud()

func _on_wave_finished(number: int) -> void:
	start_button.disabled = true
	start_button.text = "CHOOSE A REWARD"
	status_label.text = "Wave %d cleared — reward selection paused the battle." % number
	_log("Wave %d cleared. Choose one card, reroll, or skip." % number)
	_refresh_rewards()
	_refresh_hud()

func _on_reward_selected(index: int) -> void:
	if simulator.choose_reward(index):
		_log(simulator.last_event)
		_resume_after_reward()

func _on_reroll_pressed() -> void:
	if not simulator.reroll_rewards():
		_log("Reroll unavailable: need 20 souls and an unused reroll.")
	else:
		_log("Reward options rerolled.")
	_refresh_rewards()

func _on_skip_pressed() -> void:
	if simulator.skip_rewards():
		_log("Reward skipped.")
		_resume_after_reward()

func _resume_after_reward() -> void:
	reward_panel.visible = false
	start_button.disabled = false
	start_button.text = "START WAVE %d" % (simulator.wave_number + 1)
	status_label.text = "Ready for the next wave."
	_refresh_hud()
	_refresh_board()

func _on_battle_lost() -> void:
	start_button.disabled = true
	start_button.text = "BATTLE LOST"
	status_label.text = "Defeat — 100 enemies escaped."
	_log("Defeat: the escape limit was reached.")

func _refresh_rewards() -> void:
	reward_panel.visible = simulator.is_rewarding
	for index in range(reward_buttons.size()):
		if index < simulator.reward_choices.size():
			var card: Dictionary = simulator.reward_choices[index]
			reward_buttons[index].text = "%s\nATK %d • HP %d • RNG %d\n%s" % [card.name, card.attack, card.hp, card.range, card.description]
			reward_buttons[index].disabled = false
		else:
			reward_buttons[index].text = "—"
			reward_buttons[index].disabled = true
	reroll_button.disabled = not simulator.is_rewarding or simulator.souls < BattleSimulator.REWARD_REROLL_COST
	reroll_button.text = "REROLL — 20 SOULS (%d)" % simulator.souls

func _refresh_board() -> void:
	for y in range(4):
		for x in range(4):
			var index: int = y * 4 + x
			var unit: Dictionary = simulator.get_board_unit(Vector2i(x, y))
			var tile: Button = cell_buttons[index]
			if unit.is_empty():
				tile.text = "EMPTY"
				tile.add_theme_color_override("font_color", Color("#858da2"))
			else:
				tile.text = "%s\nHP %d/%d\nATK %d • RNG %d" % [unit.name, unit.hp_now, unit.max_hp, unit.attack, unit.range]
				tile.add_theme_color_override("font_color", Color("#f3e8c8"))

func _refresh_hud() -> void:
	wave_label.text = "WAVE %d" % simulator.wave_number
	timer_label.text = "%.1fs" % (simulator.wave_time_left if simulator.wave_number > 0 else BattleSimulator.WAVE_DURATION)
	enemy_label.text = "ENEMIES %d" % simulator.get_enemy_count()
	souls_label.text = "SOULS %d" % simulator.souls
	deck_label.text = "RESERVE %d  •  ESCAPED %d  •  KILLS %d" % [simulator.deck.size(), simulator.escaped_enemies, simulator.total_kills]
	if simulator.is_wave_active:
		status_label.text = simulator.last_event
	_refresh_rewards()

func _log(message: String) -> void:
	if log_view:
		log_view.append_text("• " + message + "\n")
