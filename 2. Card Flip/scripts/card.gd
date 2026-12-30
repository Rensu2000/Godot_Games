extends Control

signal card_selected(card)
signal revealed(card)

var sprite: TextureRect
var animator: AnimationPlayer

var front_texture: Texture2D
var back_texture: Texture2D
var identifier: String = ""
var is_front := false
var is_locked := false


func _ready() -> void:
	_ensure_nodes()
	mouse_filter = Control.MOUSE_FILTER_STOP
	animator.animation_finished.connect(_on_animation_finished)
	resized.connect(_update_pivot)


func _ensure_nodes() -> void:
	if sprite == null:
		sprite = get_node("TextureRect") as TextureRect
	if animator == null:
		animator = get_node("AnimationPlayer") as AnimationPlayer


func _update_pivot() -> void:
	pivot_offset = size / 2.0


func set_up(front: Texture2D, back: Texture2D, card_id: String) -> void:
	_ensure_nodes()
	front_texture = front
	back_texture = back
	identifier = card_id
	is_front = false
	is_locked = false
	sprite.texture = back_texture
	sprite.modulate = Color.WHITE
	# Safely stop animator if it exists and has animations
	if animator and animator.has_animation("flip_to_front"):
		animator.stop()
	scale = Vector2.ONE
	# Update pivot after card is in scene tree
	call_deferred("_update_pivot")


func lock_card() -> void:
	is_locked = true
	# Simple pulse effect without animation
	sprite.modulate = Color(0.7, 1.0, 0.7)


func unlock_card() -> void:
	is_locked = false
	animator.stop()
	sprite.modulate = Color.WHITE


func flip_to_front() -> void:
	if is_front or is_locked:
		return
	is_locked = true
	if animator and animator.has_animation("flip_to_front"):
		animator.play("flip_to_front")
	else:
		_show_front_texture()
		_on_animation_finished("flip_to_front")


func flip_to_back() -> void:
	if not is_front:
		return
	# Allow flipping back even if locked (for mismatch scenarios)
	is_locked = true
	if animator and animator.has_animation("flip_to_back"):
		animator.play("flip_to_back")
	else:
		_show_back_texture()
		_on_animation_finished("flip_to_back")


func _show_front_texture() -> void:
	sprite.texture = front_texture


func _show_back_texture() -> void:
	sprite.texture = back_texture


func _on_animation_finished(anim_name: StringName) -> void:
	is_front = anim_name == "flip_to_front"
	is_locked = false
	if is_front:
		revealed.emit(self)


func flash_feedback(correct: bool) -> void:
	sprite.modulate = Color(0.6, 1.0, 0.6) if correct else Color(1.0, 0.5, 0.5)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.35)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_locked:
			return
		card_selected.emit(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		_on_mouse_enter()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_on_mouse_exit()


func _on_mouse_enter() -> void:
	if is_locked or is_front:
		return
	# Don't apply hover effect if card is currently animating
	if animator and animator.is_playing():
		return
	# Hover effect: slight scale up and glow
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate", Color(1.2, 1.2, 1.2), 0.15)


func _on_mouse_exit() -> void:
	if is_locked or is_front:
		return
	# Don't reset if card is currently animating
	if animator and animator.is_playing():
		return
	# Return to normal
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)
