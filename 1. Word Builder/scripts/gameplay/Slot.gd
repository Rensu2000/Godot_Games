extends Control

var letter_block: Control = null
var expected_letter: String = ""
var slot_index: int = 0

@onready var panel: Panel = $Panel
@onready var label: Label = $Label

func _ready():
	# Setup panel style
	panel.add_theme_stylebox_override("panel", StyleBoxFlat.new())
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = Color(0.9, 0.9, 0.9)
		style.corner_radius_top_left = 10
		style.corner_radius_top_right = 10
		style.corner_radius_bottom_left = 10
		style.corner_radius_bottom_right = 10
		style.border_width_left = 3
		style.border_width_right = 3
		style.border_width_top = 3
		style.border_width_bottom = 3
		style.border_color = Color(0.5, 0.5, 0.5)
	
	label.text = ""
	
	# Add subtle pulse animation to empty slots
	start_pulse_animation()

func setup(expected: String, index: int):
	expected_letter = expected.to_upper()
	slot_index = index

func can_accept_letter() -> bool:
	return letter_block == null

func has_letter() -> bool:
	return letter_block != null

func set_letter(block: Control):
	# If there's already a block, remove it first
	if letter_block and letter_block != block:
		letter_block.return_to_original()
	
	letter_block = block
	label.text = block.get_letter()
	
	# Update border color with animation based on correctness
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		var target_color: Color
		if block.get_letter() == expected_letter:
			target_color = Color(0, 0.8, 0)  # Green for correct
			# Add success animation
			var tween = create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(panel, "scale", Vector2(1.1, 1.1), 0.1)
			tween.tween_property(panel, "scale", Vector2(1.0, 1.0), 0.2)
		else:
			target_color = Color(0.8, 0, 0)  # Red for incorrect
			# Add error shake animation
			var tween = create_tween()
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.set_trans(Tween.TRANS_SINE)
			tween.tween_property(panel, "position", panel.position + Vector2(5, 0), 0.05)
			tween.tween_property(panel, "position", panel.position - Vector2(5, 0), 0.05)
			tween.tween_property(panel, "position", panel.position + Vector2(3, 0), 0.05)
			tween.tween_property(panel, "position", panel.position, 0.05)
		
		# Animate border color change
		animate_border_color(style.border_color, target_color)

func clear_letter():
	letter_block = null
	label.text = ""
	
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		# Animate back to neutral color
		animate_border_color(style.border_color, Color(0.5, 0.5, 0.5))
	
	# Restart pulse animation
	start_pulse_animation()

func get_letter() -> String:
	if letter_block:
		return letter_block.get_letter()
	return ""

func is_correct() -> bool:
	if letter_block:
		return letter_block.get_letter() == expected_letter
	return false

func animate_border_color(from_color: Color, to_color: Color):
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		# Using a custom method to animate the color
		var steps = 20
		var duration = 0.3
		for i in range(steps + 1):
			var t = float(i) / float(steps)
			var interpolated_color = from_color.lerp(to_color, t)
			tween.tween_callback(func(): style.border_color = interpolated_color).set_delay(duration * t)

func start_pulse_animation():
	if has_letter():
		return  # Don't pulse if there's a letter
	
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		var tween = create_tween()
		tween.set_loops()
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.set_trans(Tween.TRANS_SINE)
		# Subtle background color pulse
		tween.tween_property(style, "bg_color", Color(0.95, 0.95, 0.95), 1.0)
		tween.tween_property(style, "bg_color", Color(0.9, 0.9, 0.9), 1.0)
