extends CanvasLayer
## Level Complete Screen - Shows victory and fun fact

@onready var title_label: Label = $Panel/VBox/Title
@onready var stars_label: Label = $Panel/VBox/Stars
@onready var fact_label: Label = $Panel/VBox/FactPanel/FactLabel
@onready var next_button: Button = $Panel/VBox/ButtonsContainer/NextButton

var level_id: String = ""
var next_scene: String = ""
var selector_scene: String = "res://scenes/ui/menus/mainmenu_2.tscn"

func _ready() -> void:
	visible = false

func show_complete(p_level_id: String, p_next_scene: String = "", p_selector_scene: String = "", fact: String = "") -> void:
	level_id = p_level_id
	next_scene = p_next_scene
	selector_scene = p_selector_scene if p_selector_scene != "" else "res://scenes/ui/menus/mainmenu_2.tscn"
	
	# Update fact text
	if fact != "":
		fact_label.text = fact
	
	# Show/hide next button based on availability
	if next_scene == "":
		next_button.visible = false
	else:
		next_button.visible = true
	
	# Mark level as complete in GameData
	GameData.complete_level(level_id)
	
	# Play celebration sound
	SoundManager.play_level_complete()
	
	visible = true
	if get_tree():
		get_tree().paused = true

func set_stars(count: int) -> void:
	var star_text = ""
	for i in range(count):
		star_text += "★"
	for i in range(3 - count):
		star_text += "☆"
	stars_label.text = star_text

func _on_menu_pressed() -> void:
	if get_tree():
		get_tree().paused = false
		get_tree().change_scene_to_file(selector_scene)

func _on_next_pressed() -> void:
	if next_scene != "":
		if get_tree():
			get_tree().paused = false
			get_tree().change_scene_to_file(next_scene)
