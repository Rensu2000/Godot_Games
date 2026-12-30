extends Node
## GameManager - Autoload singleton for managing game state

# Current selected category
var selected_category: String = "logic"

# Score tracking
var current_score: int = 0
var total_questions: int = 0
var correct_answers: int = 0

# Audio players
var click_player: AudioStreamPlayer
var correct_player: AudioStreamPlayer
var wrong_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

func _ready() -> void:
	# Create audio players
	click_player = AudioStreamPlayer.new()
	correct_player = AudioStreamPlayer.new()
	wrong_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	
	add_child(click_player)
	add_child(correct_player)
	add_child(wrong_player)
	add_child(music_player)
	
	# Set music to loop and reduce volume
	music_player.bus = "Master"
	music_player.volume_db = -12  # Background music at comfortable level
	
	# Try to load audio files if they exist
	_load_audio()

func _load_audio() -> void:
	# Load sound effects if they exist
	if ResourceLoader.exists("res://assets/sounds/Click.wav"):
		click_player.stream = load("res://assets/sounds/Click.wav")
	if ResourceLoader.exists("res://assets/sounds/correct.mp3"):
		correct_player.stream = load("res://assets/sounds/correct.mp3")
	if ResourceLoader.exists("res://assets/sounds/wrong.mp3"):
		wrong_player.stream = load("res://assets/sounds/wrong.mp3")
	if ResourceLoader.exists("res://assets/music/Background.mp3"):
		var music_stream = load("res://assets/music/Background.mp3")
		music_player.stream = music_stream
		# Enable looping for background music
		if music_stream is AudioStreamMP3:
			music_stream.loop = true

func play_click() -> void:
	if click_player.stream:
		click_player.play()

func play_correct() -> void:
	if correct_player.stream:
		correct_player.play()

func play_wrong() -> void:
	if wrong_player.stream:
		wrong_player.play()

func start_music() -> void:
	if music_player.stream and not music_player.playing:
		music_player.play()

func stop_music() -> void:
	music_player.stop()

# Reset game state for new quiz
func reset_game() -> void:
	current_score = 0
	total_questions = 0
	correct_answers = 0

# Change scene with fade transition
func change_scene(scene_path: String) -> void:
	var tree = get_tree()
	
	# Create a fade overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 100
	tree.root.add_child(overlay)
	
	# Fade out
	var tween = create_tween()
	tween.tween_property(overlay, "color:a", 1.0, 0.3)
	await tween.finished
	
	# Change scene
	tree.change_scene_to_file(scene_path)
	
	# Wait a frame
	await tree.process_frame
	
	# Fade in
	tween = create_tween()
	tween.tween_property(overlay, "color:a", 0.0, 0.3)
	await tween.finished
	
	overlay.queue_free()

# Button hover animation helper
func setup_button_hover(button: Button) -> void:
	button.mouse_entered.connect(func(): _on_button_hover(button, true))
	button.mouse_exited.connect(func(): _on_button_hover(button, false))
	button.pressed.connect(play_click)

func _on_button_hover(button: Button, hovering: bool) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	if hovering:
		tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.15)
	else:
		tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.15)
