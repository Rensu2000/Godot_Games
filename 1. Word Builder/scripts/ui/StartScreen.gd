extends Control

@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var info_label: Label = $CenterContainer/VBoxContainer/InfoLabel
@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var reset_button: Button = $CenterContainer/VBoxContainer/ResetButton
@onready var level_info: Label = $CenterContainer/VBoxContainer/ProgressContainer/LevelInfo
@onready var score_info: Label = $CenterContainer/VBoxContainer/ProgressContainer/ScoreInfo
@onready var vbox_container: VBoxContainer = $CenterContainer/VBoxContainer
@onready var start_sfx: AudioStreamPlayer = $StartSfx
@onready var hover_sfx: AudioStreamPlayer = $HoverSfx

var is_hovering_play: bool = false
var is_hovering_reset: bool = false


func _ready() -> void:
	# Set initial visibility for entrance animation
	vbox_container.modulate.a = 0.0
	vbox_container.scale = Vector2(0.85, 0.85)
	
	# Texts are also set in the scene, this is just a safe default.
	if title_label.text == "":
		title_label.text = "Word Builder Blocks"
	if info_label.text == "":
		info_label.text = "Drag the letter blocks to build the word!"
	
	# Update progress display
	update_progress_display()
	
	# Connect button signals
	play_button.pressed.connect(_on_play_button_pressed)
	reset_button.pressed.connect(_on_reset_button_pressed)
	
	# Connect hover signals
	play_button.mouse_entered.connect(_on_play_button_hover)
	play_button.mouse_exited.connect(_on_play_button_unhover)
	reset_button.mouse_entered.connect(_on_reset_button_hover)
	reset_button.mouse_exited.connect(_on_reset_button_unhover)
	
	# Start entrance animation
	play_entrance_animation()


func update_progress_display() -> void:
	# Update level and score from SaveGame
	level_info.text = "📍 Level: " + str(SaveGame.current_level + 1)
	score_info.text = "🏆 Best: " + str(SaveGame.high_score)


func play_entrance_animation() -> void:
	# Animate container fade in and scale
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(vbox_container, "modulate:a", 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(vbox_container, "scale", Vector2.ONE, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	
	# Stagger element appearances
	tween.set_parallel(false)
	await tween.finished
	
	# Subtle pulsing animation on play button
	animate_play_button_pulse()


func animate_play_button_pulse() -> void:
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(play_button, "scale", Vector2(1.03, 1.03), 1.0).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(play_button, "scale", Vector2.ONE, 1.0).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func _on_play_button_hover() -> void:
	if not is_hovering_play:
		is_hovering_play = true
		hover_sfx.play()
		animate_button_hover(play_button, true)


func _on_play_button_unhover() -> void:
	is_hovering_play = false
	animate_button_hover(play_button, false)


func _on_reset_button_hover() -> void:
	if not is_hovering_reset:
		is_hovering_reset = true
		hover_sfx.play()
		animate_button_hover(reset_button, true)


func _on_reset_button_unhover() -> void:
	is_hovering_reset = false
	animate_button_hover(reset_button, false)


func animate_button_hover(button: Button, hover_in: bool) -> void:
	var tween = create_tween()
	if hover_in:
		tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	else:
		tween.tween_property(button, "scale", Vector2.ONE, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _on_play_button_pressed() -> void:
	# Prevent double clicks while the scene is changing.
	play_button.disabled = true
	reset_button.disabled = true
	
	# Press animation
	var tween = create_tween()
	tween.tween_property(play_button, "scale", Vector2(0.95, 0.95), 0.1)
	
	if start_sfx:
		start_sfx.play()
	
	# Small delay so the sound can be heard before switching scenes.
	await get_tree().create_timer(0.9).timeout
	get_tree().change_scene_to_file("res://scenes/gameplay/Main.tscn")


func _on_reset_button_pressed() -> void:
	# Press animation
	var tween = create_tween()
	tween.tween_property(reset_button, "scale", Vector2(0.95, 0.95), 0.1)
	tween.tween_property(reset_button, "scale", Vector2.ONE, 0.1)
	
	# Create confirmation dialog
	var confirm_dialog = ConfirmationDialog.new()
	confirm_dialog.dialog_text = "Are you sure you want to reset all progress?\nThis action cannot be undone!"
	confirm_dialog.title = "Reset Progress"
	confirm_dialog.ok_button_text = "Yes, Reset"
	confirm_dialog.cancel_button_text = "Cancel"
	
	# Connect the confirmation signal
	confirm_dialog.confirmed.connect(_on_reset_confirmed)
	
	# Add dialog to the scene and display it
	add_child(confirm_dialog)
	confirm_dialog.popup_centered()


func _on_reset_confirmed() -> void:
	# Reset the save game data
	SaveGame.reset_progress()
	
	# Update progress display
	update_progress_display()
	
	# Update button text to show progress was reset
	reset_button.text = "✓ Progress Reset!"
	reset_button.disabled = true
	
	# Re-enable the button after a short delay
	await get_tree().create_timer(2.0).timeout
	reset_button.text = "⟲ Reset Progress"
	reset_button.disabled = false
