extends Node2D
## Chemistry Level 1 - Element Matching Memory Game

const PAIRS_COUNT = 6
const CARD_SIZE = Vector2(130, 160)
const GRID_COLUMNS = 4
const GRID_START = Vector2(200, 120)
const CARD_SPACING = Vector2(150, 180)

# Element pairs: [name, symbol]
var elements = [
	["Hydrogen", "H"],
	["Oxygen", "O"],
	["Carbon", "C"],
	["Nitrogen", "N"],
	["Gold", "Au"],
	["Iron", "Fe"]
]

var cards: Array = []
var flipped_cards: Array = []
var matched_pairs: int = 0
var can_flip: bool = true
var move_count: int = 0

@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var cards_container: Node2D = $CardsContainer

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/chemistryselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	hud.set_label_text("Pairs: 0/" + str(PAIRS_COUNT))
	_setup_cards()

func _setup_cards() -> void:
	var card_data = []
	
	# Create pairs of cards
	for element in elements:
		card_data.append({"text": element[0], "match_id": element[0], "type": "name"})
		card_data.append({"text": element[1], "match_id": element[0], "type": "symbol"})
	
	# Shuffle cards
	card_data.shuffle()
	
	# Create card visuals
	for i in range(card_data.size()):
		var card = _create_card(card_data[i], i)
		var row = i / GRID_COLUMNS
		var col = i % GRID_COLUMNS
		card.position = GRID_START + Vector2(col * CARD_SPACING.x, row * CARD_SPACING.y)
		cards_container.add_child(card)
		cards.append({
			"node": card,
			"data": card_data[i],
			"flipped": false,
			"matched": false
		})

func _create_card(data: Dictionary, index: int) -> Control:
	var card = Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.size = CARD_SIZE
	
	# Back style (hidden state)
	var back_style = StyleBoxFlat.new()
	back_style.bg_color = Color(0.2, 0.5, 0.7)
	back_style.corner_radius_top_left = 12
	back_style.corner_radius_top_right = 12
	back_style.corner_radius_bottom_left = 12
	back_style.corner_radius_bottom_right = 12
	back_style.border_width_left = 3
	back_style.border_width_top = 3
	back_style.border_width_right = 3
	back_style.border_width_bottom = 3
	back_style.border_color = Color(0.3, 0.6, 0.8)
	
	card.add_theme_stylebox_override("normal", back_style)
	card.add_theme_stylebox_override("hover", back_style)
	card.add_theme_stylebox_override("pressed", back_style)
	
	card.text = "?"
	card.add_theme_font_size_override("font_size", 48)
	card.add_theme_color_override("font_color", Color.WHITE)
	
	card.set_meta("index", index)
	card.set_meta("front_text", data["text"])
	card.pressed.connect(_on_card_pressed.bind(index))
	
	return card

func _on_card_pressed(card_index: int) -> void:
	if not can_flip:
		return
	
	var card = cards[card_index]
	if card["flipped"] or card["matched"]:
		return
	
	# Flip the card
	_flip_card(card_index, true)
	flipped_cards.append(card_index)
	
	# Check for match if two cards flipped
	if flipped_cards.size() == 2:
		can_flip = false
		move_count += 1
		_check_match()

func _flip_card(card_index: int, show_front: bool) -> void:
	var card = cards[card_index]
	var button = card["node"] as Button
	
	card["flipped"] = show_front
	
	if show_front:
		# Show front
		var front_style = StyleBoxFlat.new()
		if card["data"]["type"] == "name":
			front_style.bg_color = Color(0.2, 0.7, 0.4)
		else:
			front_style.bg_color = Color(0.7, 0.5, 0.2)
		front_style.corner_radius_top_left = 12
		front_style.corner_radius_top_right = 12
		front_style.corner_radius_bottom_left = 12
		front_style.corner_radius_bottom_right = 12
		front_style.border_width_left = 3
		front_style.border_width_top = 3
		front_style.border_width_right = 3
		front_style.border_width_bottom = 3
		front_style.border_color = Color(1, 0.9, 0.3)
		
		button.add_theme_stylebox_override("normal", front_style)
		button.add_theme_stylebox_override("hover", front_style)
		button.add_theme_stylebox_override("pressed", front_style)
		button.text = card["data"]["text"]
		button.add_theme_font_size_override("font_size", 32 if card["data"]["type"] == "name" else 48)
	else:
		# Show back
		var back_style = StyleBoxFlat.new()
		back_style.bg_color = Color(0.2, 0.5, 0.7)
		back_style.corner_radius_top_left = 12
		back_style.corner_radius_top_right = 12
		back_style.corner_radius_bottom_left = 12
		back_style.corner_radius_bottom_right = 12
		back_style.border_width_left = 3
		back_style.border_width_top = 3
		back_style.border_width_right = 3
		back_style.border_width_bottom = 3
		back_style.border_color = Color(0.3, 0.6, 0.8)
		
		button.add_theme_stylebox_override("normal", back_style)
		button.add_theme_stylebox_override("hover", back_style)
		button.add_theme_stylebox_override("pressed", back_style)
		button.text = "?"
		button.add_theme_font_size_override("font_size", 48)

func _check_match() -> void:
	var card1 = cards[flipped_cards[0]]
	var card2 = cards[flipped_cards[1]]
	
	if card1["data"]["match_id"] == card2["data"]["match_id"]:
		# Match found!
		SoundManager.play_correct()
		card1["matched"] = true
		card2["matched"] = true
		matched_pairs += 1
		hud.set_label_text("Pairs: " + str(matched_pairs) + "/" + str(PAIRS_COUNT))
		
		# Gray out matched cards
		_mark_matched(flipped_cards[0])
		_mark_matched(flipped_cards[1])
		
		flipped_cards.clear()
		can_flip = true
		
		if matched_pairs >= PAIRS_COUNT:
			_win_game()
	else:
		# No match
		SoundManager.play_wrong()
		await get_tree().create_timer(1.0).timeout
		_flip_card(flipped_cards[0], false)
		_flip_card(flipped_cards[1], false)
		flipped_cards.clear()
		can_flip = true

func _mark_matched(card_index: int) -> void:
	var button = cards[card_index]["node"] as Button
	button.modulate = Color(0.7, 0.7, 0.7, 0.8)
	button.disabled = true

func _win_game() -> void:
	var stars = 3
	if move_count > 10: stars = 2
	if move_count > 15: stars = 1
	
	var fact = "The periodic table has 118 elements, and scientists are still discovering more!"
	var next_scene = "res://scenes/levels/chemistry/chem_level_2.tscn"
	level_complete.set_stars(stars)
	level_complete.show_complete("chem_1", next_scene, "res://scenes/ui/selectors/chemistryselector.tscn", fact)

func _on_pause_pressed() -> void:
	pause_menu.show_pause()
