extends CharacterBody2D
## Player controller with auto-run, gravity, jump, coyote time, and jump buffering

signal died
signal coin_collected

# Current run speed (increases over time)
var run_speed: float = Settings.RUN_SPEED_START

# Coyote time tracking
var _coyote_timer: float = 0.0
var _was_on_floor: bool = false

# Jump buffer tracking
var _jump_buffer_timer: float = 0.0
var _jump_buffered: bool = false

# Game state
var _is_dead: bool = false


func _ready() -> void:
	run_speed = Settings.RUN_SPEED_START


func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	
	# Handle coyote time
	if is_on_floor():
		_coyote_timer = Settings.COYOTE_TIME
		_was_on_floor = true
	else:
		if _was_on_floor:
			_coyote_timer -= delta
			if _coyote_timer <= 0:
				_was_on_floor = false
	
	# Handle jump buffer
	if _jump_buffered:
		_jump_buffer_timer -= delta
		if _jump_buffer_timer <= 0:
			_jump_buffered = false
	
	# Check for jump input
	if Input.is_action_just_pressed("ui_jump"):
		_jump_buffered = true
		_jump_buffer_timer = Settings.JUMP_BUFFER_TIME
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += Settings.GRAVITY * delta
	
	# Execute jump if conditions are met
	if _jump_buffered and _can_jump():
		velocity.y = Settings.JUMP_VELOCITY
		_jump_buffered = false
		_coyote_timer = 0.0
		_was_on_floor = false
		_play_jump_sound()
	
	# Auto-run forward
	velocity.x = run_speed
	
	move_and_slide()


func _can_jump() -> bool:
	return is_on_floor() or _coyote_timer > 0


func _play_jump_sound() -> void:
	if has_node("JumpSound"):
		$JumpSound.play()


## Called when player collides with an obstacle
func die() -> void:
	if _is_dead:
		return
	_is_dead = true
	velocity = Vector2.ZERO
	
	# Play hit sound if available
	if has_node("HitSound"):
		$HitSound.play()
	
	died.emit()


## Called when player collects a coin
func collect_coin() -> void:
	coin_collected.emit()


## Increase run speed (called by game manager)
func increase_speed(amount: float) -> void:
	run_speed = min(run_speed + amount, Settings.RUN_SPEED_MAX)


## Reset player state for new game
func reset_player() -> void:
	_is_dead = false
	run_speed = Settings.RUN_SPEED_START
	velocity = Vector2.ZERO
	position = Vector2(Settings.PLAYER_START_X, Settings.GROUND_Y - 32)
	_coyote_timer = 0.0
	_was_on_floor = false
	_jump_buffered = false
	_jump_buffer_timer = 0.0
