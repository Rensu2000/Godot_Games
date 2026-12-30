extends Node

# Particle manager for creating visual effects throughout the game

func create_match_particles(parent: Control, position: Vector2, color: Color = Color.WHITE) -> void:
	var particles := CPUParticles2D.new()
	parent.add_child(particles)
	particles.global_position = position
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 15
	particles.lifetime = 0.8
	particles.explosiveness = 0.8
	
	# Visual properties
	particles.color = color
	particles.color_ramp = _create_fade_gradient()
	
	# Movement
	particles.direction = Vector2(0, 1)
	particles.spread = 180
	particles.initial_velocity_min = 50
	particles.initial_velocity_max = 150
	particles.gravity = Vector2(0, 200)
	
	# Scale
	particles.scale_amount_min = 3
	particles.scale_amount_max = 8
	particles.scale_amount_curve = _create_shrink_curve()
	
	# Cleanup after emission
	await get_tree().create_timer(particles.lifetime + 0.5).timeout
	particles.queue_free()


func create_combo_burst(parent: Control, position: Vector2, combo_count: int) -> void:
	var particles := CPUParticles2D.new()
	parent.add_child(particles)
	particles.global_position = position
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 20 + (combo_count * 3)
	particles.lifetime = 1.2
	particles.explosiveness = 1.0
	
	# Gold sparkle effect
	particles.color = Color(1.0, 0.9, 0.3)
	particles.color_ramp = _create_sparkle_gradient()
	
	# Radial burst
	particles.direction = Vector2(0, -1)
	particles.spread = 180
	particles.initial_velocity_min = 100
	particles.initial_velocity_max = 250
	particles.gravity = Vector2(0, 150)
	
	# Star-like particles
	particles.scale_amount_min = 4
	particles.scale_amount_max = 12
	particles.scale_amount_curve = _create_pulse_curve()
	
	await get_tree().create_timer(particles.lifetime + 0.5).timeout
	particles.queue_free()


func create_level_complete_confetti(parent: Control, position: Vector2) -> void:
	var particles := CPUParticles2D.new()
	parent.add_child(particles)
	particles.global_position = position
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 50
	particles.lifetime = 2.0
	particles.explosiveness = 0.6
	
	# Rainbow confetti
	particles.color = Color(randf(), randf(), randf())
	particles.color_ramp = _create_rainbow_gradient()
	
	# Upward then falling
	particles.direction = Vector2(0, -1)
	particles.spread = 60
	particles.initial_velocity_min = 200
	particles.initial_velocity_max = 350
	particles.gravity = Vector2(0, 400)
	
	particles.scale_amount_min = 2
	particles.scale_amount_max = 6
	
	await get_tree().create_timer(particles.lifetime + 0.5).timeout
	particles.queue_free()


func _create_fade_gradient() -> Gradient:
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	return grad


func _create_sparkle_gradient() -> Gradient:
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 0.8, 1))
	grad.set_color(0.5, Color(1, 0.9, 0.3, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	return grad


func _create_rainbow_gradient() -> Gradient:
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0, 0, 1))
	grad.set_color(0.33, Color(0, 1, 0, 1))
	grad.set_color(0.66, Color(0, 0, 1, 1))
	grad.set_color(1, Color(1, 1, 0, 0))
	return grad


func _create_shrink_curve() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	return curve


func _create_pulse_curve() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(0.3, 1))
	curve.add_point(Vector2(1, 0))
	return curve
