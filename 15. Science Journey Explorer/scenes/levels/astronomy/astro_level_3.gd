extends Node2D
## Astronomy Level 3 - Constellation Connect - Connect stars to form constellations

# Constellations to complete
var constellations = [
	{
		"name": "Big Dipper",
		"stars": [
			Vector2(200, 200), Vector2(280, 180), Vector2(360, 200), Vector2(440, 220),
			Vector2(500, 280), Vector2(560, 350), Vector2(500, 400)
		],
		"connections": [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [4, 6]],
		"fact": "The Big Dipper is part of Ursa Major, the Great Bear constellation!"
	},
	{
		"name": "Orion",
		"stars": [
			Vector2(300, 150), Vector2(450, 150),  # Shoulders
			Vector2(375, 250),  # Middle
			Vector2(320, 350), Vector2(430, 350),  # Belt-ish
			Vector2(280, 450), Vector2(470, 450)   # Feet
		],
		"connections": [[0, 2], [1, 2], [2, 3], [2, 4], [3, 5], [4, 6]],
		"fact": "Orion is named after a hunter in Greek mythology and is visible worldwide!"
	}
]

var current_constellation: int = 0
var star_nodes: Array = []
var connections_made: Array = []
var selected_star: int = -1
var game_active: bool = true

@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var constellation_label: Label = $ConstellationLabel
@onready var instruction_label: Label = $InstructionLabel
@onready var stars_container: Node2D = $StarsContainer
@onready var lines_container: Node2D = $LinesContainer
@onready var progress_label: Label = $ProgressLabel

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/astronomyselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	_setup_constellation()

func _setup_constellation() -> void:
	if current_constellation >= constellations.size():
		_win_game()
		return
	
	var const_data = constellations[current_constellation]
	constellation_label.text = "Connect: " + const_data["name"]
	progress_label.text = "Constellation " + str(current_constellation + 1) + " of " + str(constellations.size())
	hud.update_progress(current_constellation + 1, constellations.size())
	
	# Clear previous
	for child in stars_container.get_children():
		child.queue_free()
	for child in lines_container.get_children():
		child.queue_free()
	star_nodes.clear()
	connections_made.clear()
	selected_star = -1
	
	# Create stars
	for i in range(const_data["stars"].size()):
		var star = _create_star(const_data["stars"][i], i)
		stars_container.add_child(star)
		star_nodes.append(star)
	
	# Draw guide lines (faint)
	for conn in const_data["connections"]:
		var line = _create_guide_line(const_data["stars"][conn[0]], const_data["stars"][conn[1]])
		lines_container.add_child(line)

func _create_star(pos: Vector2, index: int) -> Button:
	var star = Button.new()
	star.custom_minimum_size = Vector2(50, 50)
	star.size = Vector2(50, 50)
	star.position = pos - Vector2(25, 25)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(1, 0.95, 0.5)
	style.corner_radius_top_left = 25
	style.corner_radius_top_right = 25
	style.corner_radius_bottom_left = 25
	style.corner_radius_bottom_right = 25
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 0.8)
	
	star.add_theme_stylebox_override("normal", style)
	star.add_theme_stylebox_override("hover", style)
	star.add_theme_stylebox_override("pressed", style)
	
	star.text = "★"
	star.add_theme_font_size_override("font_size", 24)
	star.add_theme_color_override("font_color", Color(0.8, 0.6, 0.1))
	
	star.set_meta("star_index", index)
	star.pressed.connect(_on_star_pressed.bind(index))
	
	return star

func _create_guide_line(from: Vector2, to: Vector2) -> Line2D:
	var line = Line2D.new()
	line.add_point(from)
	line.add_point(to)
	line.width = 2
	line.default_color = Color(0.3, 0.3, 0.5, 0.3)  # Faint guide
	return line

func _create_connection_line(from: Vector2, to: Vector2) -> Line2D:
	var line = Line2D.new()
	line.add_point(from)
	line.add_point(to)
	line.width = 4
	line.default_color = Color(1, 0.9, 0.3)  # Bright connection
	return line

func _on_star_pressed(index: int) -> void:
	if not game_active:
		return
	
	if selected_star == -1:
		# First star selected
		selected_star = index
		_highlight_star(index, true)
		instruction_label.text = "Now click another star to connect"
	elif selected_star == index:
		# Deselect
		_highlight_star(index, false)
		selected_star = -1
		instruction_label.text = "Click a star to start connecting"
	else:
		# Try to make connection
		_try_connect(selected_star, index)

func _highlight_star(index: int, highlight: bool) -> void:
	var star = star_nodes[index] as Button
	var style = star.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	if highlight:
		style.bg_color = Color(0.3, 0.9, 0.5)
		style.border_color = Color(0.5, 1, 0.7)
	else:
		style.bg_color = Color(1, 0.95, 0.5)
		style.border_color = Color(1, 1, 0.8)
	star.add_theme_stylebox_override("normal", style)
	star.add_theme_stylebox_override("hover", style)
	star.add_theme_stylebox_override("pressed", style)

func _try_connect(from_index: int, to_index: int) -> void:
	var const_data = constellations[current_constellation]
	
	# Check if this is a valid connection
	var is_valid = false
	for conn in const_data["connections"]:
		if (conn[0] == from_index and conn[1] == to_index) or (conn[0] == to_index and conn[1] == from_index):
			# Check if not already made
			var already_made = false
			for made in connections_made:
				if (made[0] == from_index and made[1] == to_index) or (made[0] == to_index and made[1] == from_index):
					already_made = true
					break
			if not already_made:
				is_valid = true
			break
	
	if is_valid:
		# Make the connection
		SoundManager.play_correct()
		connections_made.append([from_index, to_index])
		
		var from_pos = const_data["stars"][from_index]
		var to_pos = const_data["stars"][to_index]
		var line = _create_connection_line(from_pos, to_pos)
		lines_container.add_child(line)
		
		# Reset selection
		_highlight_star(selected_star, false)
		selected_star = -1
		instruction_label.text = "Click a star to start connecting"
		
		# Check if constellation is complete
		if connections_made.size() >= const_data["connections"].size():
			_constellation_complete()
	else:
		SoundManager.play_wrong()
		instruction_label.text = "Invalid connection! Try a different star."
		_highlight_star(selected_star, false)
		selected_star = -1

func _constellation_complete() -> void:
	instruction_label.text = "Constellation complete!"
	current_constellation += 1
	
	await get_tree().create_timer(1.5).timeout
	_setup_constellation()

func _win_game() -> void:
	game_active = false
	var fact = "Ancient sailors used constellations to navigate the seas!"
	level_complete.set_stars(3)
	level_complete.show_complete("astro_3", "", "res://scenes/ui/selectors/astronomyselector.tscn", fact)

func _on_pause_pressed() -> void:
	pause_menu.show_pause()
