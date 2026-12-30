extends Control

signal letter_dropped(letter: String, position: Vector2)

var letter: String = ""
var is_dragging: bool = false
var original_position: Vector2
var original_slot: Control = null
var slot: Control = null

@onready var label: Label = $Label
@onready var panel: Panel = $Panel

func _ready():
	label.text = letter
	
	panel.add_theme_stylebox_override("panel", StyleBoxFlat.new())
	var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = Color(0.2, 0.6, 0.9)
		style.corner_radius_top_left = 10
		style.corner_radius_top_right = 10
		style.corner_radius_bottom_left = 10
		style.corner_radius_bottom_right = 10
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.1, 0.4, 0.7)
	
	# Add entrance animation
	scale = Vector2(0.5, 0.5)
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)

func setup(new_letter: String):
	letter = new_letter.to_upper()
	if label:
		label.text = letter

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_drag()
				accept_event()
			else:
				end_drag()
				accept_event()

func start_drag():
	is_dragging = true
	original_position = position
	original_slot = slot  
	z_index = 10  
	
	# Scale up animation on pickup
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
	tween.parallel().tween_property(self, "modulate", Color(1.3, 1.3, 1.3), 0.1)

func end_drag():
	is_dragging = false
	z_index = 0
	
	# Get potential slot
	var mouse_pos = get_global_mouse_position()
	var slot_under = get_slot_under_mouse(mouse_pos)
	
	# Clear from original slot if moved
	if original_slot:
		original_slot.clear_letter()
	
	if slot_under and slot_under.can_accept_letter():
		# Snap to slot with animation
		var slot_global_pos = slot_under.global_position
		var slot_size = slot_under.size
		var target_pos = slot_global_pos + (slot_size - size) / 2
		
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "global_position", target_pos, 0.2)
		tween.parallel().tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
		tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.2)
		
		slot_under.set_letter(self)
		slot = slot_under
		letter_dropped.emit(letter, global_position)
	else:
		# Return to original position with animation
		if original_slot:
			# Return to original slot
			var slot_global_pos = original_slot.global_position
			var slot_size = original_slot.size
			var target_pos = slot_global_pos + (slot_size - size) / 2
			
			var tween = create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_BACK)
			tween.tween_property(self, "global_position", target_pos, 0.3)
			tween.parallel().tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)
			tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.3)
			
			original_slot.set_letter(self)
			slot = original_slot
		else:
			# Return to original position
			var tween = create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_BACK)
			tween.tween_property(self, "position", original_position, 0.3)
			tween.parallel().tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)
			tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.3)
	
	original_slot = null

func get_slot_under_mouse(mouse_pos: Vector2) -> Control:
	var main = get_tree().get_first_node_in_group("main")
	if main:
		return main.get_slot_at_position(mouse_pos)
	return null

func _process(_delta):
	if is_dragging:
		global_position = get_global_mouse_position() - size / 2

func return_to_original():
	position = original_position
	if slot:
		slot.clear_letter()
		slot = null

func get_letter() -> String:
	return letter
