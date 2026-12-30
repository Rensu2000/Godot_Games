extends CanvasLayer
## Level HUD - Displays score, pause button, and back button

signal pause_pressed

@onready var score_label: Label = $TopBar/ScorePanel/ScoreLabel

var current_score: int = 0
var return_scene: String = "res://scenes/ui/menus/mainmenu_2.tscn"

func _ready() -> void:
	update_score(0)

func set_return_scene(scene_path: String) -> void:
	return_scene = scene_path

func update_score(score: int) -> void:
	current_score = score
	score_label.text = "Score: " + str(score)

func update_progress(current: int, total: int) -> void:
	score_label.text = str(current) + " / " + str(total)

func set_label_text(text: String) -> void:
	score_label.text = text

func _on_back_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	if get_tree():
		get_tree().paused = false
		get_tree().change_scene_to_file(return_scene)

func _on_pause_pressed() -> void:
	SoundManager.play_click()
	pause_pressed.emit()
