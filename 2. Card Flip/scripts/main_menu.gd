extends Control

@onready var description: RichTextLabel = $Panel/VBox/ModeDescription
@onready var button_sfx: AudioStreamPlayer = $Audio/ButtonPlayer
@onready var settings_menu: Control = $SettingsMenu
@onready var tutorial_overlay: Control = $TutorialOverlay

func _ready() -> void:
	_setup_audio()
	_wire_buttons()
	description.text = "[center]Tap a mode to see details.[/center]"
	
	# Check if tutorial should be shown
	if not tutorial_overlay.is_tutorial_completed():
		tutorial_overlay.show_tutorial()


func _setup_audio() -> void:
	var stream := _create_tone_stream(440.0, 0.08, 0.35)
	button_sfx.stream = stream


func _wire_buttons() -> void:
	var classic_button: Button = $Panel/VBox/Buttons/ClassicButton
	var survival_button: Button = $Panel/VBox/Buttons/SurvivalButton
	var speedrun_button: Button = $Panel/VBox/Buttons/SpeedrunButton
	var settings_button: Button = $Panel/VBox/Buttons/SettingsButton
	var exit_button: Button = $Panel/VBox/Buttons/ExitButton

	classic_button.pressed.connect(func(): _start_game(ModeManager.MODE_CLASSIC))
	survival_button.pressed.connect(func(): _start_game(ModeManager.MODE_SURVIVAL))
	speedrun_button.pressed.connect(func(): _start_game(ModeManager.MODE_SPEEDRUN))
	settings_button.pressed.connect(_show_settings)
	exit_button.pressed.connect(func(): get_tree().quit())

	classic_button.mouse_entered.connect(func(): _show_description(ModeManager.MODE_CLASSIC))
	survival_button.mouse_entered.connect(func(): _show_description(ModeManager.MODE_SURVIVAL))
	speedrun_button.mouse_entered.connect(func(): _show_description(ModeManager.MODE_SPEEDRUN))


func _start_game(mode_key: String) -> void:
	button_sfx.play()
	ModeManager.select_mode(mode_key)
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _show_description(mode_key: String) -> void:
	var cfg := ModeManager.get_mode_config(mode_key)
	description.text = "[center][b]%s[/b]\n%s[/center]" % [cfg.get("display_name", ""), cfg.get("description", "")]


func _show_settings() -> void:
	button_sfx.play()
	settings_menu.show_menu()


func _create_tone_stream(freq: float, duration: float, gain: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 44100
	stream.stereo = false
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	var total := int(duration * stream.mix_rate)
	for i in total:
		var value := sin(TAU * freq * i / stream.mix_rate) * gain
		var sample := int(clamp(value, -1.0, 1.0) * 32767)
		samples.append(sample & 0xFF)
		samples.append((sample >> 8) & 0xFF)
	stream.data = samples
	return stream
