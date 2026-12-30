extends Control
## Main Menu - Entry point of the game

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var categories_button: Button = $VBoxContainer/CategoriesButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready() -> void:
	# Setup button hover effects
	_setup_buttons()
	
	# Animate entrance
	_animate_entrance()
	
	# Start background music
	GameManager.start_music()

func _setup_buttons() -> void:
	# Set pivot for scale animations
	play_button.pivot_offset = play_button.size / 2
	categories_button.pivot_offset = categories_button.size / 2
	exit_button.pivot_offset = exit_button.size / 2
	
	# Connect signals
	play_button.pressed.connect(_on_play_pressed)
	categories_button.pressed.connect(_on_categories_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	
	# Setup hover effects
	GameManager.setup_button_hover(play_button)
	GameManager.setup_button_hover(categories_button)
	GameManager.setup_button_hover(exit_button)

func _animate_entrance() -> void:
	# Initial state
	title_label.modulate.a = 0
	title_label.position.y -= 30
	
	play_button.modulate.a = 0
	categories_button.modulate.a = 0
	exit_button.modulate.a = 0
	
	# Animate title
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	tween.tween_property(title_label, "modulate:a", 1.0, 0.5)
	tween.parallel().tween_property(title_label, "position:y", title_label.position.y + 30, 0.5)
	
	# Animate buttons with delay
	tween.tween_property(play_button, "modulate:a", 1.0, 0.3).set_delay(0.1)
	tween.tween_property(categories_button, "modulate:a", 1.0, 0.3).set_delay(0.1)
	tween.tween_property(exit_button, "modulate:a", 1.0, 0.3).set_delay(0.1)

func _on_play_pressed() -> void:
	GameManager.change_scene("res://scenes/category_select.tscn")

func _on_categories_pressed() -> void:
	GameManager.change_scene("res://scenes/category_select.tscn")

func _on_exit_pressed() -> void:
	# Small delay before exit for click sound
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()
