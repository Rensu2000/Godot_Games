# player_trex.gd - T-Rex player controller
extends CharacterBody2D

signal player_died
signal coin_collected(value: int)

# State
var is_dead: bool = false
var is_ducking: bool = false
var can_jump: bool = true
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

# References
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var duck_collision_shape: CollisionShape2D = $DuckCollisionShape2D
@onready var dust_particles: GPUParticles2D = $DustParticles
@onready var jump_sound: AudioStreamPlayer = $JumpSound

# Collision shape sizes (stored for switching)
var normal_shape_disabled: bool = false

func _ready() -> void:
	# Start with duck collision disabled
	if duck_collision_shape:
		duck_collision_shape.disabled = true
	
	# Play run animation
	if sprite:
		sprite.play("run")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	# Handle timers
	_update_timers(delta)
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += Settings.GRAVITY * delta
		coyote_timer -= delta
	else:
		coyote_timer = Settings.COYOTE_TIME
		# Trigger dust when landing
		if velocity.y > 100 and dust_particles:
			dust_particles.restart()
	
	# Handle jump input
	if Input.is_action_just_pressed("ui_jump"):
		jump_buffer_timer = Settings.JUMP_BUFFER_TIME
	
	# Execute jump if conditions met
	if jump_buffer_timer > 0 and (is_on_floor() or coyote_timer > 0):
		_jump()
	
	# Handle duck input
	if Input.is_action_pressed("ui_duck") and is_on_floor():
		_start_duck()
	elif is_ducking and not Input.is_action_pressed("ui_duck"):
		_stop_duck()
	
	# Update animation
	_update_animation()
	
	# Move
	move_and_slide()

func _update_timers(delta: float) -> void:
	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta

func _jump() -> void:
	if is_ducking:
		_stop_duck()
	
	velocity.y = Settings.JUMP_FORCE
	jump_buffer_timer = 0.0
	coyote_timer = 0.0
	
	# Play jump sound
	if jump_sound:
		jump_sound.play()
	
	# Update animation
	if sprite:
		sprite.play("jump")

func _start_duck() -> void:
	if is_ducking:
		return
	
	is_ducking = true
	
	# Switch collision shapes
	if collision_shape and duck_collision_shape:
		collision_shape.disabled = true
		duck_collision_shape.disabled = false
	
	if sprite:
		sprite.play("duck")

func _stop_duck() -> void:
	if not is_ducking:
		return
	
	is_ducking = false
	
	# Switch collision shapes back
	if collision_shape and duck_collision_shape:
		collision_shape.disabled = false
		duck_collision_shape.disabled = true
	
	if sprite:
		sprite.play("run")

func _update_animation() -> void:
	if is_dead:
		return
	
	if not is_on_floor():
		if sprite and sprite.animation != "jump":
			sprite.play("jump")
	elif is_ducking:
		if sprite and sprite.animation != "duck":
			sprite.play("duck")
	else:
		if sprite and sprite.animation != "run":
			sprite.play("run")

func die() -> void:
	if is_dead:
		return
	
	is_dead = true
	velocity = Vector2.ZERO
	
	if sprite:
		sprite.play("death")
	
	player_died.emit()

func collect_coin() -> void:
	coin_collected.emit(Settings.COIN_VALUE)

func reset_player() -> void:
	"""Reset player state for new game."""
	is_dead = false
	is_ducking = false
	velocity = Vector2.ZERO
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	
	if collision_shape:
		collision_shape.disabled = false
	if duck_collision_shape:
		duck_collision_shape.disabled = true
	if sprite:
		sprite.play("run")
