extends Control

const CELL_SIZE := Vector2(150, 112)

var simulator: BattleSimulator
var board_grid: GridContainer
var wave_label: Label
var timer_label: Label
var enemy_label: Label
var deck_label: Label
var status_label: Label
var start_button: Button
var log_view: RichTextLabel
var cell_buttons: Array[Button] = []

func _ready() -> void:
	simulator = BattleSimulator.new()
	add_child(simulator)
	simulator.board_updated.connect(_refresh_board)
	simulator.battle_updated.connect(_refresh_hud)
	simulator.wave_started.connect(_on_wave_started)
	simulator.wave_finished.connect(_on_wave_finished)
	simulator.battle_lost.connect(_on_battle_lost)
	_build_interface()
	_refresh_board()
	_refresh_hud()
	_log("Ready. Start a wave to deploy your reserve units automatically.")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#101522")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "HOLODECK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "AUTOMATIC WAVE BATTLE PROTOTYPE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color("#aab5cc"))
	layout.add_child(subtitle)

	var hud := HBoxContainer.new()
	hud.alignment = BoxContainer.ALIGNMENT_CENTER
	hud.add_theme_constant_override("separation", 18)
	layout.add_child(hud)
	wave_label = _make_hud_label("WAVE 0")
	hud.add_child(wave_label)
	timer_label = _make_hud_label("12.0s")
	hud.add_child(timer_label)
	enemy_label = _make_hud_label("ENEMIES 0")
	hud.add_child(enemy_label)

	var counter_row := HBoxContainer.new()
	counter_row.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(counter_row)
	deck_label = _make_hud_label("RESERVE 6")
	counter_row.add_child(deck_label)

	var board_title := Label.new()
	board_title.text = "4 × 4 DEPLOYMENT BOARD"
	board_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_title.add_theme_color_override("font_color", Color("#d4d9e8"))
	layout.add_child(board_title)

	board_grid = GridContainer.new()
	board_grid.columns = 4
	board_grid.add_theme_constant_override("h_separation", 6)
	board_grid.add_theme_constant_override("v_separation", 6)
	board_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(board_grid)
	for index in range(16):
		var tile := Button.new()
		tile.custom_minimum_size = CELL_SIZE
		tile.text = "EMPTY"
		tile.add_theme_font_size_override("font_size", 13)
		tile.focus_mode = Control.FOCUS_NONE
		board_grid.add_child(tile)
		cell_buttons.append(tile)

	status_label = Label.new()
	status_label.text = "Waiting to start"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(status_label)

	start_button = Button.new()
	start_button.text = "START FIRST WAVE"
	start_button.custom_minimum_size = Vector2(0, 62)
	start_button.add_theme_font_size_override("font_size", 21)
	start_button.pressed.connect(_on_start_pressed)
	layout.add_child(start_button)

	var explanation := Label.new()
	explanation.text = "Enemies travel around the outside lane. Units attack automatically when targets enter range."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explanation.add_theme_font_size_override("font_size", 12)
	explanation.add_theme_color_override("font_color", Color("#aab5cc"))
	layout.add_child(explanation)

	log_view = RichTextLabel.new()
	log_view.custom_minimum_size = Vector2(0, 110)
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.scroll_following = true
	log_view.bbcode_enabled = true
	log_view.add_theme_color_override("default_color", Color("#c6cce0"))
	layout.add_child(log_view)

func _make_hud_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color("#f4d58d"))
	return label

func _on_start_pressed() -> void:
	if simulator.is_game_over or simulator.is_wave_active:
		return
	simulator.start_next_wave()

func _on_wave_started(wave_number: int) -> void:
	start_button.disabled = true
	start_button.text = "WAVE IN PROGRESS"
	status_label.text = "Wave %d — automatic combat" % wave_number
	_log("Wave %d started. Reserve units deployed randomly." % wave_number)
	_refresh_board()
	_refresh_hud()

func _on_wave_finished(wave_number: int) -> void:
	start_button.disabled = false
	start_button.text = "START WAVE %d" % (wave_number + 1)
	status_label.text = "Wave complete — ready for next wave"
	_log("Wave %d complete. Survivors remain on the perimeter." % wave_number)
	_refresh_hud()

func _on_battle_lost() -> void:
	start_button.disabled = true
	start_button.text = "BATTLE LOST"
	status_label.text = "Defeat — 100 enemies escaped"
	_log("Defeat: the escaped-enemy limit was reached.")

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
				tile.text = "%s\nATK %d  RNG %d\nSPD %.1f" % [unit["name"], unit["attack"], unit["range"], unit["speed"]]
				tile.add_theme_color_override("font_color", Color("#f3e8c8"))

func _refresh_hud() -> void:
	wave_label.text = "WAVE %d" % simulator.wave_number
	timer_label.text = "%.1fs" % (simulator.wave_time_left if simulator.wave_number > 0 else BattleSimulator.WAVE_DURATION)
	enemy_label.text = "ENEMIES %d" % simulator.get_enemy_count()
	deck_label.text = "RESERVE %d  •  ESCAPED %d  •  KILLS %d" % [simulator.deck.size(), simulator.escaped_enemies, simulator.total_kills]

func _log(message: String) -> void:
	if log_view:
		log_view.append_text("• " + message + "\n")
