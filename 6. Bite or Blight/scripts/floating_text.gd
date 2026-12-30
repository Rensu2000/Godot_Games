extends Label

## Floating text that appears and fades out

var velocity: Vector2 = Vector2(0, -100)
var lifetime: float = 1.0

func _ready() -> void:
	# Animate the floating text
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", position + Vector2(0, -80), lifetime)
	tween.tween_property(self, "modulate:a", 0.0, lifetime)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), lifetime * 0.3)
	tween.chain().tween_callback(queue_free)

static func create(parent: Node, pos: Vector2, text_content: String, color: Color = Color.WHITE) -> void:
	var floating_text = Label.new()
	floating_text.set_script(load("res://scripts/floating_text.gd"))
	floating_text.text = text_content
	floating_text.position = pos
	floating_text.modulate = color
	floating_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floating_text.add_theme_font_size_override("font_size", 28)
	floating_text.z_index = 100
	parent.add_child(floating_text)
