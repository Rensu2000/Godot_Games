extends Control

## Individual tile behavior

signal item_tapped(tile_id: int, item_type: String)
signal item_missed(tile_id: int)

@onready var background = $Background
@onready var item_sprite = $ItemSprite
@onready var hide_timer = $HideTimer
@onready var catch_particles = $CatchParticles

var tile_id: int = 0
var has_item: bool = false
var current_item_type: String = ""

func _ready():
	hide_timer.timeout.connect(_on_hide_timer_timeout)
	item_sprite.visible = false
	
	# Handle dynamic resizing
	resized.connect(_update_layout)
	# Initial layout update
	call_deferred("_update_layout")

func _update_layout():
	# Center the sprite
	item_sprite.position = size / 2
	
	# Adjust scale base (if we have a texture)
	if item_sprite.texture:
		var tex_size = item_sprite.texture.get_size()
		var target_size = min(size.x, size.y) * 0.7
		var scale_factor = target_size / max(tex_size.x, tex_size.y)
		# Store base scale for animations
		item_sprite.set_meta("base_scale", Vector2(scale_factor, scale_factor))

## Show an item on this tile
func show_item(item_type: String):
	if has_item:
		return  # Already has an item
	
	has_item = true
	current_item_type = item_type
	
	# Load the appropriate texture (try PNG first, then SVG)
	var png_path = "res://assets/items/" + item_type + ".png"
	var svg_path = "res://assets/items/" + item_type + ".svg"
	
	if ResourceLoader.exists(png_path):
		item_sprite.texture = load(png_path)
	elif ResourceLoader.exists(svg_path):
		item_sprite.texture = load(svg_path)
	else:
		push_warning("No texture found for item: " + item_type)
	
	# Animate pop-in
	item_sprite.visible = true
	item_sprite.scale = Vector2.ZERO
	item_sprite.modulate = Color.WHITE
	
	# Get base scale calculated in _update_layout, default to 0.5 if not set
	var target_scale = item_sprite.get_meta("base_scale", Vector2(0.5, 0.5))
	
	# Enhanced pop-in animation with bounce and glow
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(item_sprite, "scale", target_scale * 1.15, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(item_sprite, "modulate", Color(1.5, 1.5, 1.5, 1.0), 0.15)  # Glow effect
	
	# Settle to normal
	await tween.finished
	var settle_tween = create_tween()
	settle_tween.set_parallel(true)
	settle_tween.tween_property(item_sprite, "scale", target_scale, 0.1)
	settle_tween.tween_property(item_sprite, "modulate", Color.WHITE, 0.1)
	
	# Start breathing/pulse animation
	start_pulse_animation(target_scale)
	
	# Set hide timer (random duration 1.2-2.0 seconds)
	hide_timer.start(randf_range(1.2, 2.0))

## Hide the current item
func hide_item():
	if not has_item:
		return
	
	# Stop pulse animation
	item_sprite.set_meta("pulsing", false)
	
	# Animate pop-out
	var tween = create_tween()
	tween.tween_property(item_sprite, "scale", Vector2.ZERO, 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	await tween.finished
	
	item_sprite.visible = false
	has_item = false
	current_item_type = ""

func start_pulse_animation(base_scale: Vector2):
	# Mark as pulsing
	item_sprite.set_meta("pulsing", true)
	
	# Create subtle breathing animation
	_pulse_loop(base_scale)

func _pulse_loop(base_scale: Vector2):
	# Check if still pulsing
	if not item_sprite.get_meta("pulsing", false):
		return
	
	# Pulse up
	var tween_up = create_tween()
	tween_up.tween_property(item_sprite, "scale", base_scale * 1.05, 0.5).set_ease(Tween.EASE_IN_OUT)
	await tween_up.finished
	
	# Check again after animation
	if not item_sprite.get_meta("pulsing", false):
		return
	
	# Pulse down
	var tween_down = create_tween()
	tween_down.tween_property(item_sprite, "scale", base_scale, 0.5).set_ease(Tween.EASE_IN_OUT)
	await tween_down.finished
	
	# Loop
	_pulse_loop(base_scale)


func _on_hide_timer_timeout():
	if has_item:
		# Item was missed (timed out)
		item_missed.emit(tile_id)
		hide_item()

## Handle input (mouse/touch)
func _gui_input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if has_item:
				_on_item_clicked()

func _on_item_clicked():
	# Stop the hide timer
	hide_timer.stop()
	
	# Get base scale
	var base_scale = item_sprite.get_meta("base_scale", Vector2(0.5, 0.5))
	
	# Stop pulse animation
	item_sprite.set_meta("pulsing", false)
	
	# Trigger particles
	if catch_particles:
		catch_particles.restart()
	
	# Quick pulse animation with glow
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(item_sprite, "scale", base_scale * 1.3, 0.1)
	tween.tween_property(item_sprite, "modulate", Color(2, 2, 2, 1), 0.1)
	await tween.finished
	
	var settle = create_tween()
	settle.set_parallel(true)
	settle.tween_property(item_sprite, "scale", base_scale, 0.1)
	settle.tween_property(item_sprite, "modulate", Color.WHITE, 0.1)
	
	# Emit signal (emit before hiding for particle spawn)
	item_tapped.emit(tile_id, current_item_type)
	
	# Hide the item
	await settle.finished
	hide_item()
