extends Node2D
## Astronomy Level Selector - Choose from 3 astronomy levels

@onready var level1_btn: Button = $"1"
@onready var level2_btn: Button = $"2"
@onready var level3_btn: Button = $"3"
@onready var padlock1: Sprite2D = $Podlock  # Level 2 lock
@onready var padlock2: Sprite2D = $Podlock2 # Level 3 lock

func _ready() -> void:
	_update_level_states()

func _update_level_states() -> void:
	# Level 1 is unlocked if Astronomy category is unlocked
	level1_btn.disabled = false
	
	# Level 2 requires Level 1 completion
	if GameData.is_level_completed("astro_1"):
		level2_btn.disabled = false
		padlock1.visible = false
	else:
		level2_btn.disabled = true
		padlock1.visible = true
	
	# Level 3 requires Level 2 completion
	if GameData.is_level_completed("astro_2"):
		level3_btn.disabled = false
		padlock2.visible = false
	else:
		level3_btn.disabled = true
		padlock2.visible = true

func _on_1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/astronomy/astro_level_1.tscn")

func _on_2_pressed() -> void:
	if GameData.is_level_completed("astro_1"):
		get_tree().change_scene_to_file("res://scenes/levels/astronomy/astro_level_2.tscn")
	else:
		SoundManager.play_wrong()

func _on_3_pressed() -> void:
	if GameData.is_level_completed("astro_2"):
		get_tree().change_scene_to_file("res://scenes/levels/astronomy/astro_level_3.tscn")
	else:
		SoundManager.play_wrong()

func _on_backarrow_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/menus/mainmenu_2.tscn")
