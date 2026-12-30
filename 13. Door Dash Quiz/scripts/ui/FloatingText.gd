extends Node2D

# Floating text for score popups
var velocity = Vector2(0, -80)
var fade_speed = 1.5
var lifetime = 1.0

@onready var label = $Label

func _ready():
	# Start fade out
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, lifetime)
	tween.tween_callback(queue_free)

func _process(delta):
	position += velocity * delta
	velocity.y += 20 * delta  # Slow down as it rises

func setup(text: String, color: Color = Color.WHITE):
	$Label.text = text
	$Label.add_theme_color_override("font_color", color)
