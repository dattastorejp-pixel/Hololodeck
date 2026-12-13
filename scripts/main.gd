extends Control

const BOARD_SIZE := 9
const STARTING_ENEMY_HP := 45

var board: Array = []
var hand: Array[Dictionary] = []
var selected_hand_index := -1
var enemy_hp := STARTING_ENEMY_HP
var coins := 0
var spin_count := 0

var board_grid: GridContainer
var hand_row: HBoxContainer
var enemy_label: Label
var enemy_bar: ProgressBar
var status_label: Label
var log_view: RichTextLabel
var spin_button: Button

var card_pool: Array[Dictionary] = [
	{"name": "Scout", "power": 4, "kind": "Attack", "color": Color("#69a9d8")},
	{"name": "Lancer", "power": 7, "kind": "Pierce", "color": Color("#d58b70")},
	{"name": "Medic", "power": 2, "kind": "Heal", "color": Color("#75bd91")},
	{"name": "Mage", "power": 5, "kind": "Burst", "color": Color("#a98bd8")},
	{"name": "Guard", "power": 3, "kind": "Shield", "color": Color("#c6ad69")}
]

func _ready() -> void:
	board.resize(BOARD_SIZE)
	for i in range(BOARD_SIZE):
		board[i] = null
	hand = [card_pool[0].duplicate(true), card_pool[1].duplicate(true), card_pool[2].duplicate(true)]
	_build_interface()
	_draw_hand()
	_log("Welcome to Hololodeck. Choose a card, place it on the board, then spin.")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#111522")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "HOLODECK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "CARD • BOARD • BATTLE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#aab5cc"))
	layout.add_child(subtitle)

	var enemy_panel := PanelContainer.new()
	_apply_panel_style(enemy_panel, Color("#292338"))
	layout.add_child(enemy_panel)
	var enemy_box := VBoxContainer.new()
	enemy_box.add_theme_constant_override("separation", 6)
	enemy_panel.add_child(enemy_box)
	enemy_label = Label.new()
	enemy_label.text = "TRAINING SLIME  •  HP %d / %d" % [enemy_hp, STARTING_ENEMY_HP]
	enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_label.add_theme_font_size_override("font_size", 19)
	enemy_box.add_child(enemy_label)
	enemy_bar = ProgressBar.new()
	enemy_bar.max_value = STARTING_ENEMY_HP
	enemy_bar.value = enemy_hp
	enemy_bar.show_percentage = false
	enemy_box.add_child(enemy_bar)

	status_label = Label.new()
	status_label.text = "SPIN 0     •     COINS 0"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color("#f4d58d"))
	layout.add_child(status_label)

	var board_title := Label.new()
	board_title.text = "YOUR BOARD — SELECT A CARD, THEN A TILE"
	board_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_title.add_theme_font_size_override("font_size", 15)
	board_title.add_theme_color_override("font_color", Color("#c6cce0"))
	layout.add_child(board_title)

	board_grid = GridContainer.new()
	board_grid.columns = 3
	board_grid.add_theme_constant_override("h_separation", 9)
	board_grid.add_theme_constant_override("v_separation", 9)
	board_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(board_grid)
	for i in range(BOARD_SIZE):
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(190, 112)
		tile.text = "+\nEMPTY"
		tile.add_theme_font_size_override("font_size", 17)
		tile.pressed.connect(_on_tile_pressed.bind(i))
		board_grid.add_child(tile)

	var hand_title := Label.new()
	hand_title.text = "HAND — TAP TO SELECT"
	hand_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hand_title.add_theme_font_size_override("font_size", 15)
	hand_title.add_theme_color_override("font_color", Color("#c6cce0"))
	layout.add_child(hand_title)

	hand_row = HBoxContainer.new()
	hand_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_row.add_theme_constant_override("separation", 10)
	layout.add_child(hand_row)

	spin_button = Button.new()
	spin_button.text = "SPIN  ▶"
	spin_button.custom_minimum_size = Vector2(0, 72)
	spin_button.add_theme_font_size_override("font_size", 26)
	spin_button.add_theme_color_override("font_color", Color("#171522"))
	var spin_style := StyleBoxFlat.new()
	spin_style.bg_color = Color("#f4d58d")
	spin_style.set_corner_radius_all(14)
	spin_button.add_theme_stylebox_override("normal", spin_style)
	spin_button.pressed.connect(_on_spin_pressed)
	layout.add_child(spin_button)

	log_view = RichTextLabel.new()
	log_view.custom_minimum_size = Vector2(0, 105)
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.scroll_following = true
	log_view.bbcode_enabled = true
	log_view.add_theme_color_override("default_color", Color("#c6cce0"))
	layout.add_child(log_view)

func _apply_panel_style(panel: PanelContainer, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)

func _draw_hand() -> void:
	for child in hand_row.get_children():
		child.queue_free()
	for i in range(hand.size()):
		var card: Dictionary = hand[i]
		var button := Button.new()
		button.custom_minimum_size = Vector2(185, 105)
		button.text = "%s\n%s  •  %d" % [card.name, card.kind, card.power]
		button.add_theme_font_size_override("font_size", 16)
		var style := StyleBoxFlat.new()
		style.bg_color = card.color if i != selected_hand_index else Color("#f4d58d")
		style.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_color_override("font_color", Color("#171522"))
		button.pressed.connect(_on_hand_pressed.bind(i))
		hand_row.add_child(button)

func _on_hand_pressed(index: int) -> void:
	selected_hand_index = index
	status_label.text = "SELECTED: %s — CHOOSE AN EMPTY TILE" % hand[index].name.to_upper()
	_draw_hand()
	_refresh_board()

func _on_tile_pressed(index: int) -> void:
	if selected_hand_index < 0:
		_log("Select a card from your hand first.")
		return
	if board[index] != null:
		_log("That tile is occupied. Choose an empty tile.")
		return
	board[index] = hand[selected_hand_index]
	hand.remove_at(selected_hand_index)
	selected_hand_index = -1
	_draw_hand()
	_refresh_board()
	status_label.text = "SPIN %d     •     COINS %d" % [spin_count, coins]
	_log("Placed %s on tile %d." % [board[index].name, index + 1])

func _refresh_board() -> void:
	for i in range(BOARD_SIZE):
		var tile := board_grid.get_child(i) as Button
		if board[i] == null:
			tile.text = "+\nEMPTY"
			tile.disabled = false
		else:
			var card: Dictionary = board[i]
			tile.text = "%s\n%s  •  %d" % [card.name, card.kind, card.power]
			tile.disabled = true

func _on_spin_pressed() -> void:
	if enemy_hp <= 0:
		_log("Enemy defeated! A fresh training enemy appears.")
		enemy_hp = STARTING_ENEMY_HP
		_refresh_enemy()
		return
	var total_damage := 0
	var healing := 0
	var cards_on_board := 0
	for i in range(BOARD_SIZE):
		if board[i] == null:
			continue
		cards_on_board += 1
		var card: Dictionary = board[i]
		match card.kind:
			"Heal":
				healing += card.power
				_log("%s converts %d power into coins." % [card.name, card.power])
			"Shield":
				coins += 1
				_log("%s earns 1 coin." % card.name)
			_:
				total_damage += card.power
				_log("%s deals %d damage." % [card.name, card.power])
	if cards_on_board == 0:
		_log("Place cards on the board before spinning.")
		return
	spin_count += 1
	enemy_hp = maxi(0, enemy_hp - total_damage)
	coins += healing
	status_label.text = "SPIN %d     •     COINS %d" % [spin_count, coins]
	_refresh_enemy()
	_log("Spin %d resolved: %d total damage." % [spin_count, total_damage])
	if enemy_hp == 0:
		coins += 5
		_log("Enemy defeated! +5 bonus coins.")
		status_label.text = "SPIN %d     •     COINS %d" % [spin_count, coins]

func _refresh_enemy() -> void:
	enemy_bar.value = enemy_hp
	enemy_label.text = "TRAINING SLIME  •  HP %d / %d" % [enemy_hp, STARTING_ENEMY_HP]

func _log(message: String) -> void:
	if log_view:
		log_view.append_text("• " + message + "\n")
