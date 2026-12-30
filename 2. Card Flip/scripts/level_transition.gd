extends Control

@onready var level_label: Label = $Panel/VBox/LevelLabel
@onready var star1: Label = $Panel/VBox/Stars/Star1
@onready var star2: Label = $Panel/VBox/Stars/Star2
@onready var star3: Label = $Panel/VBox/Stars/Star3
@onready var stats: RichTextLabel = $Panel/VBox/Stats
@onready var continue_btn: Button = $Panel/VBox/ContinueButton

signal continue_pressed

func _ready() -> void:
	continue_btn.pressed.connect(_on_continue)


func show_transition(level: int, level_stats: Dictionary) -> void:
	visible = true
	level_label.text = "LEVEL %d COMPLETE!" % level
	
	# Calculate star rating
	var stars := _calculate_stars(level_stats)
	_display_stars(stars)
	
	# Display stats
	var time_taken: float = level_stats.get("time_taken", 0.0)
	var mistakes: int = level_stats.get("mistakes", 0)
	var combos: int = level_stats.get("max_combo", 0)
	var score: int = level_stats.get("score", 0)
	
	var stats_text := "[center]"
	stats_text += "[b]Time:[/b] %.1fs\n" % time_taken
	stats_text += "[b]Mistakes:[/b] %d\n" % mistakes
	stats_text += "[b]Max Combo:[/b] %dx\n" % combos
	stats_text += "[b]Score:[/b] +%d\n" % score
	stats_text += "[/center]"
	
	stats.text = stats_text
	
	# Animate entrance
	$Panel.modulate.a = 0
	$Panel.scale = Vector2(0.8, 0.8)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property($Panel, "modulate:a", 1.0, 0.3)
	tween.tween_property($Panel, "scale", Vector2.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _calculate_stars(level_stats: Dictionary) -> int:
	var mistakes: int = level_stats.get("mistakes", 0)
	var time_efficiency: float = level_stats.get("time_efficiency", 0.5)  # 0-1 scale
	
	# Perfect run = 3 stars
	if mistakes == 0 and time_efficiency > 0.7:
		return 3
	# Good run = 2 stars
	elif mistakes <= 1 and time_efficiency > 0.5:
		return 2
	# Completed = 1 star
	else:
		return 1


func _display_stars(count: int) -> void:
	star1.modulate.a = 0.3
	star2.modulate.a = 0.3
	star3.modulate.a = 0.3
	
	if count >= 1:
		star1.modulate.a = 1.0
	if count >= 2:
		star2.modulate.a = 1.0
	if count >= 3:
		star3.modulate.a = 1.0
	
	# Animate stars appearing
	var delay := 0.2
	for i in range(count):
		var star = [star1, star2, star3][i]
		var tween := create_tween()
		tween.tween_property(star, "scale", Vector2(1.3, 1.3), 0.15).set_delay(delay * i)
		tween.tween_property(star, "scale", Vector2.ONE, 0.15)


func _on_continue() -> void:
	visible = false
	continue_pressed.emit()
