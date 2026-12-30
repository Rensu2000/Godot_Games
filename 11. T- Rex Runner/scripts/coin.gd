# coin.gd - Collectible coin
extends Area2D

signal collected

var is_active: bool = false
var speed: float = 0.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	deactivate()

func _physics_process(delta: float) -> void:
	if not is_active:
		return
	
	# Move left
	global_position.x -= speed * delta
	
	# Check if off screen
	if global_position.x < -Settings.DESPAWN_DISTANCE:
		deactivate()

func activate(pos: Vector2, run_speed: float) -> void:
	"""Activate coin at given position."""
	global_position = pos
	speed = run_speed
	is_active = true
	visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	
	# Play spin animation
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("spin")

func deactivate() -> void:
	"""Return coin to pool."""
	is_active = false
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	global_position = Vector2(-1000, -1000)

func _on_area_entered(area: Area2D) -> void:
	_check_collection(area)

func _on_body_entered(body: Node2D) -> void:
	_check_collection(body)

func _check_collection(node: Node) -> void:
	if not is_active:
		return
	
	if node.is_in_group("player") or node.get_parent().is_in_group("player"):
		# Play collect effect
		if has_node("CollectParticles"):
			$CollectParticles.emitting = true
		
		collected.emit()
		deactivate()
