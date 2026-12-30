extends Node2D

# Screen shake parameters
var shake_amount: float = 0.0
var shake_decay: float = 5.0
var original_position: Vector2

func _ready() -> void:
	original_position = position

func _process(delta: float) -> void:
	if shake_amount > 0:
		position = original_position + Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		shake_amount = max(0, shake_amount - shake_decay * delta)
	else:
		position = original_position

func shake(amount: float = 5.0, decay: float = 10.0) -> void:
	shake_amount = amount
	shake_decay = decay
