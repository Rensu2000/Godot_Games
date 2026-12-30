extends Label

enum MessageType { SCORE, COMBO, ACHIEVEMENT, BONUS }

var velocity := Vector2(0, -50)
var lifetime := 1.5
var message_type := MessageType.SCORE

func _ready() -> void:
	var tween := create_tween()
	tween.set_parallel(true)
	# Smooth fade out with easing
	tween.tween_property(self, "modulate:a", 0.0, lifetime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	# Floating up animation with bounce
	tween.tween_property(self, "position:y", position.y - 100, lifetime).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	# Slight horizontal drift for variety
	var drift := randf_range(-20, 20)
	tween.tween_property(self, "position:x", position.x + drift, lifetime).set_ease(Tween.EASE_OUT)
	# Scale animation for pop effect
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_delay(0.15)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)

func setup(score_value: int, pos: Vector2, combo: int = 1, msg_type: MessageType = MessageType.SCORE) -> void:
	global_position = pos
	message_type = msg_type
	
	match message_type:
		MessageType.COMBO:
			text = "%dx COMBO!" % combo
			add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))  # Gold
			add_theme_font_size_override("font_size", 28)
			lifetime = 1.8
		MessageType.ACHIEVEMENT:
			text = "PERFECT!"
			add_theme_color_override("font_color", Color(0.5, 1.0, 1.0))  # Cyan
			add_theme_font_size_override("font_size", 32)
			lifetime = 2.0
		MessageType.BONUS:
			text = "+%d BONUS" % score_value
			add_theme_color_override("font_color", Color(1.0, 0.5, 1.0))  # Magenta
			add_theme_font_size_override("font_size", 22)
		_:  # SCORE
			if combo > 1:
				text = "+%d x%d" % [score_value, combo]
				add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))  # Yellow
				add_theme_font_size_override("font_size", 26)
			else:
				text = "+%d" % score_value
				add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))  # Light green
				add_theme_font_size_override("font_size", 20)

