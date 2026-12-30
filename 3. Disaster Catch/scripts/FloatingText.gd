extends Label

## Floating text that animates upward and fades out

func _ready():
	# Start animation
	animate()

func animate():
	# Set initial properties
	modulate.a = 1.0
	
	# Create tween for animation
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Move upward
	tween.tween_property(self, "position:y", position.y - 80, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	# Fade out (start fading after 0.3s)
	tween.tween_property(self, "modulate:a", 0.0, 0.7).set_delay(0.3)
	
	# Cleanup after animation
	await tween.finished
	queue_free()

## Set the text and color
func setup(display_text: String, color: Color = Color.WHITE):
	self.text = display_text
	add_theme_color_override("font_color", color)
