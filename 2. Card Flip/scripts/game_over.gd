extends Control

@onready var result_label: Label = $Panel/VBox/ResultLabel
@onready var details_label: RichTextLabel = $Panel/VBox/Details
@onready var retry_button: Button = $Panel/VBox/Buttons/RetryButton
@onready var menu_button: Button = $Panel/VBox/Buttons/MenuButton

func _ready() -> void:
	_update_text()
	retry_button.pressed.connect(_retry)
	menu_button.pressed.connect(_main_menu)


func _update_text() -> void:
	var result := ModeManager.last_result
	var won: bool = bool(result.get("won", false))
	result_label.text = "VICTORY" if won else "TRY AGAIN"
	var mode_name: String = str(ModeManager.get_mode_config(result.get("mode", ModeManager.selected_mode)).get("display_name"))
	
	# Build detailed summary with new stats
	var stars: int = result.get("stars", 1)
	var star_display := ""
	for i in 3:
		star_display += "★" if i < stars else "☆"
	
	var best_combo: int = result.get("best_combo", 0)
	var perfect: bool = result.get("perfect_run", false)
	
	var summary := "[center][b]%s[/b]\n" % mode_name
	summary += "Stars: %s\n" % star_display
	summary += "Levels cleared: %d\n" % result.get("levels", 1)
	summary += "Score: %d\n" % result.get("score", 0)
	if best_combo > 0:
		summary += "Best Combo: %dx\n" % best_combo
	if perfect:
		summary += "[color=gold]Perfect Run![/color]\n"
	summary += "Reason: %s[/center]" % result.get("reason", "Finished!")
	
	details_label.text = summary


func _retry() -> void:
	var result := ModeManager.last_result
	ModeManager.select_mode(result.get("mode", ModeManager.selected_mode))
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
