extends Control

@onready var score_label = $TopBar/ScoreLabel
@onready var high_score_label = $TopBar/HighScoreLabel
@onready var lives_container = $TopBar/LivesContainer
@onready var combo_label = $ComboLabel
@onready var hint_label = $HintLabel
@onready var animation_player = $AnimationPlayer

var heart_icon = "❤️"
var empty_heart = "🖤"

func _ready() -> void:
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.combo_changed.connect(_on_combo_changed)
	GameManager.load_high_score()
	
	update_score(0)
	update_lives(GameManager.lives)
	update_high_score()
	show_hint(true)

func _on_score_changed(new_score: int) -> void:
	update_score(new_score)
	update_high_score()

func _on_lives_changed(new_lives: int) -> void:
	update_lives(new_lives)

func _on_combo_changed(combo: int, multiplier: float) -> void:
	update_combo(combo, multiplier)

func update_score(value: int) -> void:
	score_label.text = "SCORE: " + str(value)
	if animation_player and value > 0:
		animation_player.stop()
		animation_player.play("score_pop")

func update_high_score() -> void:
	high_score_label.text = "HIGH: " + str(GameManager.high_score)

func update_lives(lives: int) -> void:
	var hearts = ""
	for i in range(GameManager.MAX_LIVES):
		if i < lives:
			hearts += heart_icon + " "
		else:
			hearts += empty_heart + " "
	lives_container.text = hearts

func update_combo(combo: int, multiplier: float) -> void:
	if combo > 1:
		combo_label.text = "COMBO x" + str(combo) + " (" + str(multiplier) + "x)"
		combo_label.visible = true
		
		# Animate combo label
		var tween = create_tween()
		combo_label.scale = Vector2(1.3, 1.3)
		tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.2)
	else:
		combo_label.visible = false

func show_hint(should_show: bool) -> void:
	hint_label.visible = should_show

func hide_hint() -> void:
	hint_label.visible = false
