extends Control
## Category Selection - Player chooses quiz category

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var logic_button: Button = $VBoxContainer/LogicButton
@onready var math_button: Button = $VBoxContainer/MathButton
@onready var general_button: Button = $VBoxContainer/GeneralButton
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var back_button: Button = $VBoxContainer/BackButton
@onready var selection_label: Label = $SelectionLabel

var category_buttons: Array[Button] = []
var selected_button: Button = null

# Category display names
const CATEGORY_NAMES = {
	"logic": "🧩 Logic Puzzles",
	"math": "🔢 Math Questions",
	"general": "🌍 General Knowledge"
}

func _ready() -> void:
	category_buttons = [logic_button, math_button, general_button]
	
	# Setup buttons
	_setup_buttons()
	
	# Select default category
	_select_category(logic_button, "logic")
	
	# Animate entrance
	_animate_entrance()

func _setup_buttons() -> void:
	# Set pivot for scale animations
	for button in category_buttons:
		button.pivot_offset = button.size / 2
		GameManager.setup_button_hover(button)
	
	start_button.pivot_offset = start_button.size / 2
	back_button.pivot_offset = back_button.size / 2
	GameManager.setup_button_hover(start_button)
	GameManager.setup_button_hover(back_button)
	
	# Connect category buttons
	logic_button.pressed.connect(func(): _select_category(logic_button, "logic"))
	math_button.pressed.connect(func(): _select_category(math_button, "math"))
	general_button.pressed.connect(func(): _select_category(general_button, "general"))
	
	# Connect navigation buttons
	start_button.pressed.connect(_on_start_pressed)
	back_button.pressed.connect(_on_back_pressed)

func _select_category(button: Button, category: String) -> void:
	GameManager.selected_category = category
	
	# Update visual selection
	for btn in category_buttons:
		if btn == button:
			btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
			btn.add_theme_stylebox_override("normal", _create_selected_style())
			selected_button = btn
		else:
			btn.add_theme_color_override("font_color", Color(1, 1, 1))
			btn.remove_theme_stylebox_override("normal")
	
	# Update selection label
	selection_label.text = "Selected: " + CATEGORY_NAMES[category].substr(2)  # Remove emoji prefix
	
	# Animate selection
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(button, "scale", Vector2(1.08, 1.08), 0.15)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

func _create_selected_style() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.3, 0.5, 0.8)
	style.border_color = Color(0.4, 0.6, 1.0, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	return style

func _animate_entrance() -> void:
	# Initial state
	title_label.modulate.a = 0
	for button in category_buttons:
		button.modulate.a = 0
	start_button.modulate.a = 0
	back_button.modulate.a = 0
	selection_label.modulate.a = 0
	
	# Animate
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(title_label, "modulate:a", 1.0, 0.4)
	
	for i in range(category_buttons.size()):
		tween.tween_property(category_buttons[i], "modulate:a", 1.0, 0.25).set_delay(0.05)
	
	tween.tween_property(start_button, "modulate:a", 1.0, 0.3)
	tween.tween_property(back_button, "modulate:a", 1.0, 0.2)
	tween.tween_property(selection_label, "modulate:a", 1.0, 0.2)

func _on_start_pressed() -> void:
	GameManager.reset_game()
	GameManager.change_scene("res://scenes/quiz.tscn")

func _on_back_pressed() -> void:
	GameManager.change_scene("res://scenes/main_menu.tscn")
