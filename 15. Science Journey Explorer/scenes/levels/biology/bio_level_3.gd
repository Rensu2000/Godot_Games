extends Node2D
## Biology Level 3 - Sliding Puzzle Game

const GRID_SIZE = 3
const TILE_SIZE = 160
const GRID_OFFSET = Vector2(296, 120)

var tiles: Array = []
var empty_pos: Vector2i = Vector2i(2, 2)
var move_count: int = 0
var game_active: bool = true

# Biology images from existing assets
var tile_textures: Array = []

@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var tiles_container: Node2D = $TilesContainer
@onready var move_label: Label = $MoveLabel

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/biologyselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	hud.set_label_text("Moves: 0")
	_setup_puzzle()
	_shuffle_puzzle()

func _setup_puzzle() -> void:
	# Create numbered tiles representing a biology grid
	var tile_colors = [
		Color(0.3, 0.7, 0.4), Color(0.4, 0.8, 0.5), Color(0.2, 0.6, 0.3),
		Color(0.5, 0.8, 0.4), Color(0.3, 0.7, 0.5), Color(0.4, 0.7, 0.3),
		Color(0.2, 0.8, 0.4), Color(0.3, 0.6, 0.5), Color(0.1, 0.1, 0.1)  # Last is empty
	]
	
	var tile_labels = ["CELL", "DNA", "LEAF", "HEART", "BRAIN", "BONE", "EYE", "LUNG", ""]
	
	tiles.clear()
	for child in tiles_container.get_children():
		child.queue_free()
	
	for i in range(GRID_SIZE * GRID_SIZE):
		var tile_data = {
			"index": i,
			"correct_pos": Vector2i(i % GRID_SIZE, i / GRID_SIZE),
			"current_pos": Vector2i(i % GRID_SIZE, i / GRID_SIZE)
		}
		
		if i < 8:  # Not the empty tile
			var tile = _create_tile(tile_colors[i], tile_labels[i], i)
			tile.position = _grid_to_screen(tile_data["current_pos"])
			tiles_container.add_child(tile)
			tile_data["node"] = tile
		else:
			tile_data["node"] = null
		
		tiles.append(tile_data)

func _create_tile(color: Color, label_text: String, index: int) -> Control:
	var tile = Button.new()
	tile.custom_minimum_size = Vector2(TILE_SIZE - 10, TILE_SIZE - 10)
	tile.size = Vector2(TILE_SIZE - 10, TILE_SIZE - 10)
	
	# Style
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(1, 1, 0.8)
	tile.add_theme_stylebox_override("normal", style)
	tile.add_theme_stylebox_override("hover", style)
	tile.add_theme_stylebox_override("pressed", style)
	
	tile.text = label_text
	tile.add_theme_font_size_override("font_size", 28)
	tile.add_theme_color_override("font_color", Color.WHITE)
	
	tile.pressed.connect(_on_tile_pressed.bind(index))
	
	return tile

func _grid_to_screen(grid_pos: Vector2i) -> Vector2:
	return GRID_OFFSET + Vector2(grid_pos.x * TILE_SIZE, grid_pos.y * TILE_SIZE)

func _shuffle_puzzle() -> void:
	# Perform random valid moves to shuffle
	for i in range(50):
		var valid_moves = _get_valid_moves()
		if valid_moves.size() > 0:
			var random_tile_index = valid_moves[randi() % valid_moves.size()]
			_swap_tile(random_tile_index, false)

func _get_valid_moves() -> Array:
	var valid = []
	for i in range(tiles.size() - 1):  # Exclude empty tile
		var tile_pos = tiles[i]["current_pos"]
		var diff = tile_pos - empty_pos
		if (abs(diff.x) == 1 and diff.y == 0) or (diff.x == 0 and abs(diff.y) == 1):
			valid.append(i)
	return valid

func _on_tile_pressed(tile_index: int) -> void:
	if not game_active:
		return
	
	var tile_pos = tiles[tile_index]["current_pos"]
	var diff = tile_pos - empty_pos
	
	# Check if adjacent to empty space
	if (abs(diff.x) == 1 and diff.y == 0) or (diff.x == 0 and abs(diff.y) == 1):
		_swap_tile(tile_index, true)

func _swap_tile(tile_index: int, count_move: bool) -> void:
	var tile = tiles[tile_index]
	var old_pos = tile["current_pos"]
	
	# Update positions
	tile["current_pos"] = empty_pos
	
	# Update empty tile
	tiles[8]["current_pos"] = old_pos
	empty_pos = old_pos
	
	# Move visual
	if tile["node"]:
		var tween = create_tween()
		tween.tween_property(tile["node"], "position", _grid_to_screen(tile["current_pos"]), 0.15)
	
	if count_move:
		SoundManager.play_click()
		move_count += 1
		hud.set_label_text("Moves: " + str(move_count))
		move_label.text = "Moves: " + str(move_count)
		
		# Check win condition
		if _check_win():
			_win_game()

func _check_win() -> bool:
	for i in range(tiles.size()):
		if tiles[i]["current_pos"] != tiles[i]["correct_pos"]:
			return false
	return true

func _win_game() -> void:
	game_active = false
	
	var stars = 3
	if move_count > 30: stars = 2
	if move_count > 50: stars = 1
	
	var fact = "Your brain contains about 86 billion neurons - that's amazing problem-solving power!"
	level_complete.set_stars(stars)
	level_complete.show_complete("bio_3", "", "res://scenes/ui/selectors/biologyselector.tscn", fact)

func _on_pause_pressed() -> void:
	pause_menu.show_pause()
