extends TextureButton

# Tile script - Individual tile behavior with flip animations

signal tile_clicked(tile)

@export var symbol_id: int = 0
@export var flip_duration: float = 0.3

var is_face_up: bool = false
var is_matched: bool = false
var is_selected: bool = false

@onready var front_sprite: Sprite2D = $FrontSprite
@onready var back_sprite: Sprite2D = $BackSprite

func _ready():
	# Start face-down
	front_sprite.visible = false
	back_sprite.visible = true
	is_face_up = false
	
	# Connect button press
	pressed.connect(_on_pressed)

func _on_pressed():
	if not is_matched and not is_selected:
		tile_clicked.emit(self)

func setup(symbol_texture: Texture2D, id: int):
	symbol_id = id
	front_sprite.texture = symbol_texture
	
	# Scale the fruit image to fit the tile size (128x128)
	if symbol_texture:
		var tile_size = custom_minimum_size
		var texture_size = symbol_texture.get_size()
		
		# Calculate scale to fit the tile while maintaining aspect ratio
		var scale_x = tile_size.x / texture_size.x
		var scale_y = tile_size.y / texture_size.y
		var scale_factor = min(scale_x, scale_y)
		
		front_sprite.scale = Vector2(scale_factor, scale_factor)
	
	# Pop-in entrance animation
	scale = Vector2(0.0, 0.0)
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3)

func flip_to_front():
	if is_face_up or is_matched:
		return
	
	is_selected = true
	_animate_flip(true)

func flip_to_back():
	if not is_face_up or is_matched:
		return
	
	is_selected = false
	_animate_flip(false)

func _mouse_entered():
	# Hover effect - slight scale up
	if not is_matched and not disabled:
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)

func _mouse_exited():
	# Return to normal scale
	if not is_matched:
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "scale", Vector2.ONE, 0.1)

func _animate_flip(to_front: bool):
	# Play flip sound
	AudioManager.play_tile_flip()
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	# Scale down to 0 on X axis
	tween.tween_property(self, "scale:x", 0.0, flip_duration / 2.0)
	
	# Swap textures at the middle of the flip
	tween.tween_callback(func():
		if to_front:
			back_sprite.visible = false
			front_sprite.visible = true
			is_face_up = true
		else:
			front_sprite.visible = false
			back_sprite.visible = true
			is_face_up = false
	)
	
	# Scale back to 1
	tween.tween_property(self, "scale:x", 1.0, flip_duration / 2.0)

func mark_as_matched():
	is_matched = true
	is_selected = false
	
	# Glow/pulse animation first
	var glow_tween = create_tween()
	glow_tween.set_parallel(true)
	# Bright glow
	glow_tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.0), 0.2)
	# Slight scale up
	glow_tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.2)
	
	# Then fade and shrink slightly
	glow_tween.chain().set_parallel(true)
	glow_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.7), 0.3)
	glow_tween.tween_property(self, "scale", Vector2.ONE, 0.3)
	
	# Disable clicking
	disabled = true

func shake():
	# Shake animation for incorrect match
	var shake_tween = create_tween()
	shake_tween.tween_property(self, "rotation_degrees", -5, 0.05)
	shake_tween.tween_property(self, "rotation_degrees", 5, 0.05)
	shake_tween.tween_property(self, "rotation_degrees", -5, 0.05)
	shake_tween.tween_property(self, "rotation_degrees", 5, 0.05)
	shake_tween.tween_property(self, "rotation_degrees", 0, 0.05)

func reset_tile():
	is_face_up = false
	is_matched = false
	is_selected = false
	visible = true
	disabled = false
	modulate.a = 1.0
	scale = Vector2.ONE
	front_sprite.visible = false
	back_sprite.visible = true
