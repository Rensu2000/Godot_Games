extends Node2D

@onready var label = $Label

var velocity: Vector2 = Vector2(0, -100)
var lifetime: float = 1.0

func _ready() -> void:
	# Start fade animation
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, lifetime)
	tween.tween_callback(queue_free)
	
	# Scale pop animation
	scale = Vector2(0.5, 0.5)
	var scale_tween = create_tween()
	scale_tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	scale_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

func _process(delta: float) -> void:
	position += velocity * delta
	velocity.y += 50 * delta  # Slow down as it rises

func setup(text: String, color: Color = Color.WHITE) -> void:
	$Label.text = text
	$Label.modulate = color
