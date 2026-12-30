extends Control

class_name Main

var current_level: int = 0
var levels: Array[Dictionary] = []
var slots: Array[Control] = []
var letter_blocks: Array[Control] = []

# Scoring system
var current_score: int = 0
var level_start_time: float = 0.0
var mistakes_made: int = 0
var correct_placements: int = 0

@onready var picture_container: Control = $VBoxContainer/PictureContainer
@onready var picture_label: Label = $VBoxContainer/PictureContainer/PictureLabel
@onready var slots_container: HBoxContainer = $VBoxContainer/GameBoard/SlotsContainer
@onready var letters_container: HBoxContainer = $VBoxContainer/GameBoard/LettersContainer
@onready var level_label: Label = $VBoxContainer/LevelLabel
@onready var hint_label: Label = $VBoxContainer/HintLabel
@onready var win_panel: Panel = $WinPanel
@onready var win_label: Label = $WinPanel/VBoxContainer/WinLabel
@onready var next_button: Button = $WinPanel/VBoxContainer/NextButton
@onready var restart_button: Button = $TopButtons/RestartButton
@onready var main_menu_button: Button = $TopButtons/MainMenuButton
@onready var fail_panel: Panel = $FailPanel
@onready var fail_label: Label = $FailPanel/VBoxContainer/FailLabel
@onready var try_again_button: Button = $FailPanel/VBoxContainer/TryAgainButton
@onready var place_sfx: AudioStreamPlayer = $PlaceSfx
@onready var win_sfx: AudioStreamPlayer = $WinSfx
@onready var fail_sfx: AudioStreamPlayer = $FailSfx

# Score UI elements
@onready var score_label: Label = $VBoxContainer/ScoreContainer/ScoreLabel
@onready var high_score_label: Label = $VBoxContainer/ScoreContainer/HighScoreLabel

const LetterBlockScene = preload("res://scenes/gameplay/LetterBlock.tscn")
const SlotScene = preload("res://scenes/gameplay/Slot.tscn")

func _ready():
	add_to_group("main")
	load_levels_from_json()
	
	# Load from saved progress or start fresh
	var start_level = SaveGame.current_level
	if start_level >= levels.size():
		start_level = 0
	
	load_level(start_level)
	update_score_display()
	
	next_button.pressed.connect(_on_next_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	win_panel.visible = false
	fail_panel.visible = false
	try_again_button.pressed.connect(_on_try_again_button_pressed)

func load_levels_from_json():
	var file_path = "res://data/words.json"
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var data = json.data
			if data.has("levels"):
				# Properly cast the array to Array[Dictionary]
				var temp_levels: Array = data["levels"]
				levels.clear()
				for level_data in temp_levels:
					if level_data is Dictionary:
						levels.append(level_data)
				print("Loaded ", levels.size(), " levels from JSON")
		else:
			print("Error parsing JSON file!")
			setup_fallback_levels()
	else:
		print("Could not load words.json, using fallback")
		setup_fallback_levels()

func setup_fallback_levels():
	# Fallback in case JSON doesn't load
	levels = [
		{"word": "CAT", "hint": "🐱 A furry pet that meows", "picture": "🐱"},
		{"word": "DOG", "hint": "🐶 A loyal friend that barks", "picture": "🐶"},
		{"word": "SUN", "hint": "☀️ Shines bright in the sky", "picture": "☀️"},
	]

func load_level(level_index: int):
	if level_index >= levels.size():
		# All levels complete
		win_label.text = "🎉 Congratulations! You completed all levels! 🎉"
		next_button.text = "Play Again"
		show_win_panel()
		return
	
	current_level = level_index
	var level_data = levels[level_index]
	
	# Reset level stats
	level_start_time = Time.get_ticks_msec() / 1000.0
	mistakes_made = 0
	correct_placements = 0
	
	# Clear level
	clear_level()
	
	# Update UI
	level_label.text = "Level " + str(level_index + 1) + " / " + str(levels.size())
	hint_label.text = level_data["hint"]
	picture_label.text = level_data["picture"]
	
	# Create gameplay elements
	var word = level_data["word"]
	create_slots(word)
	create_letter_blocks(word)
	
	win_panel.visible = false
	fail_panel.visible = false

func create_slots(word: String):
	for i in range(word.length()):
		var slot = SlotScene.instantiate()
		slot.setup(word[i], i)
		slots_container.add_child(slot)
		slots.append(slot)

func create_letter_blocks(word: String):
	# Letters to use
	var letters_to_use = word.to_upper()
	
	# Add extra distractor letters
	var extra_letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	for i in range(min(3, word.length())):  
		var random_letter = extra_letters[randi() % extra_letters.length()]
		if random_letter not in letters_to_use:
			letters_to_use += random_letter
	
	# Shuffle letters
	var letters_array = []
	for letter in letters_to_use:
		letters_array.append(letter)
	letters_array.shuffle()
	
	# Create blocks
	for letter in letters_array:
		var block = LetterBlockScene.instantiate()
		block.setup(letter)
		block.letter_dropped.connect(_on_letter_dropped)
		letters_container.add_child(block)
		letter_blocks.append(block)

func clear_level():
	# Clear slots
	for slot in slots:
		slot.queue_free()
	slots.clear()
	
	# Clear letter blocks
	for block in letter_blocks:
		block.queue_free()
	letter_blocks.clear()

func get_slot_at_position(pos: Vector2) -> Control:
	for slot in slots:
		var slot_rect = Rect2(slot.global_position, slot.size)
		if slot_rect.has_point(pos):
			return slot
	return null

func _on_letter_dropped(_letter: String, _position: Vector2):
	if place_sfx:
		place_sfx.play()
	check_win_condition()

func check_win_condition():
	var level_data = levels[current_level]
	var target_word = level_data["word"]
	var current_word = ""
	
	var any_empty := false
	var any_incorrect := false
	for slot in slots:
		var letter = slot.get_letter()
		if letter == "":
			any_empty = true
			break
		current_word += letter
		if not slot.is_correct():
			any_incorrect = true
	
	if not any_empty and not any_incorrect and current_word == target_word:
		# Level complete!
		calculate_and_award_score()
		show_win_panel()
	elif not any_empty:
		# All filled but incorrect
		mistakes_made += 1
		show_fail_panel()

func calculate_and_award_score():
	var base_score = 100
	
	# Time bonus (faster = more points)
	var time_taken = (Time.get_ticks_msec() / 1000.0) - level_start_time
	var time_bonus = max(0, int(100 - time_taken * 5))  # Lose 5 points per second
	
	# Accuracy bonus (fewer mistakes = more points)
	var accuracy_bonus = max(0, 50 - (mistakes_made * 20))
	
	# Calculate total
	var level_score = base_score + time_bonus + accuracy_bonus
	current_score = level_score
	
	# Update save game
	SaveGame.update_level_progress(current_level, current_score)
	update_score_display()
	
	print("Level complete! Score: ", current_score, " (Base: ", base_score, " + Time: ", time_bonus, " + Accuracy: ", accuracy_bonus, ")")

func update_score_display():
	score_label.text = "Score: " + str(SaveGame.total_score)
	high_score_label.text = "Best: " + str(SaveGame.high_score)

func show_win_panel():
	win_label.text = "🎉 Level " + str(current_level + 1) + " Complete! 🎉\nScore: " + str(current_score)
	if current_level + 1 < levels.size():
		next_button.text = "Next Level"
	else:
		next_button.text = "Play Again"
	win_panel.visible = true
	if win_sfx:
		win_sfx.play()


func show_fail_panel():
	fail_label.text = "Try Again!\nCheck the hint: " + levels[current_level]["hint"]
	fail_panel.visible = true
	if fail_sfx:
		fail_sfx.play()

func _on_next_button_pressed():
	if current_level + 1 < levels.size():
		load_level(current_level + 1)
	else:
		# Completed all levels, restart from beginning
		load_level(0)

func _on_restart_button_pressed():
	load_level(current_level)


func _on_try_again_button_pressed():
	load_level(current_level)


func _on_main_menu_button_pressed():
	get_tree().change_scene_to_file("res://scenes/ui/StartScreen.tscn")
