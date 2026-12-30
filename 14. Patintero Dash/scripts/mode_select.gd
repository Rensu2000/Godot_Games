extends Control

func _on_classic_button_pressed():
	AudioManager.play_sfx("click")
	GameData.current_mode = "classic"
	GameData.reset_score()
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_time_attack_button_pressed():
	AudioManager.play_sfx("click")
	GameData.current_mode = "time_attack"
	GameData.reset_score()
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_endless_button_pressed():
	AudioManager.play_sfx("click")
	GameData.current_mode = "endless"
	GameData.reset_score()
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_challenge_button_pressed():
	AudioManager.play_sfx("click")
	GameData.current_mode = "challenge"
	GameData.reset_score()
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_back_button_pressed():
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _ready():
	# Update high score labels
	$Panel/VBoxContainer/ClassicContainer/HighScore.text = "High: " + str(GameData.get_high_score("classic"))
	$Panel/VBoxContainer/TimeAttackContainer/HighScore.text = "High: " + str(GameData.get_high_score("time_attack"))
	$Panel/VBoxContainer/EndlessContainer/HighScore.text = "Best: Lvl " + str(GameData.get_high_score("endless"))
	$Panel/VBoxContainer/ChallengeContainer/HighScore.text = "Best: " + str(GameData.get_high_score("challenge"))
