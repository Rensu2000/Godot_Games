# pause_menu.gd - Pause menu controller
extends Control

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var restart_button: Button = $CenterContainer/VBoxContainer/RestartButton
@onready var menu_button: Button = $CenterContainer/VBoxContainer/MenuButton
@onready var stats_label: Label = $CenterContainer/VBoxContainer/StatsLabel
@onready var controls_label: Label = $CenterContainer/VBoxContainer/ControlsLabel
@onready var sfx_slider: HSlider = $CenterContainer/VBoxContainer/SettingsContainer/SFXSlider
@onready var music_slider: HSlider = $CenterContainer/VBoxContainer/SettingsContainer/MusicSlider

func _ready() -> void:
	# Connect buttons
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	# Connect sliders (if audio buses exist)
	if sfx_slider:
		sfx_slider.value_changed.connect(_on_sfx_volume_changed)
		sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
	
	if music_slider:
		music_slider.value_changed.connect(_on_music_volume_changed)
		music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
	
	# Process while paused
	process_mode = Node.PROCESS_MODE_ALWAYS

func update_stats(current_score: int, distance: float, obstacles_dodged: int) -> void:
	"""Update the displayed statistics."""
	if stats_label:
		stats_label.text = "Score: %d | Distance: %.0fm | Dodged: %d" % [current_score, distance, obstacles_dodged]

func _on_sfx_volume_changed(value: float) -> void:
	"""Update SFX volume."""
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_music_volume_changed(value: float) -> void:
	"""Update music volume."""
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_resume_pressed() -> void:
	"""Resume the game."""
	get_tree().paused = false
	hide()

func _on_restart_pressed() -> void:
	"""Restart the game."""
	get_tree().paused = false
	TransitionManager.fade_to_scene("res://scenes/game.tscn")

func _on_menu_pressed() -> void:
	"""Return to main menu."""
	get_tree().paused = false
	TransitionManager.fade_to_scene("res://scenes/main_menu.tscn")

func _input(event: InputEvent) -> void:
	if not visible:
		return
	
	# Resume with pause button
	if event.is_action_pressed("ui_pause"):
		_on_resume_pressed()
