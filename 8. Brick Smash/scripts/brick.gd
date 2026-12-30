extends StaticBody2D

var brick_texture: Texture2D = null

func _ready() -> void:
	add_to_group("bricks")
	
	# Set texture if provided
	if brick_texture != null:
		var sprite = get_node_or_null("Sprite2D")
		if sprite:
			sprite.texture = brick_texture

func hit() -> void:
	# Notify game manager with position for effects
	GameManager.on_brick_destroyed(global_position)
	queue_free()
