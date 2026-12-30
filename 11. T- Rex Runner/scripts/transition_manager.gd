# transition_manager.gd - Handles smooth scene transitions
# Autoloaded as "TransitionManager"
extends CanvasLayer

signal transition_finished

var is_transitioning: bool = false

@onready var color_rect: ColorRect = ColorRect.new()
@onready var animation_player: AnimationPlayer = AnimationPlayer.new()

func _ready() -> void:
	# Setup color rect for fade effect
	color_rect.color = Color.BLACK
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	color_rect.modulate.a = 0.0
	add_child(color_rect)
	
	# Setup animation player
	add_child(animation_player)
	_create_animations()
	
	# Ensure this layer is on top
	layer = 1000

func _create_animations() -> void:
	"""Create fade in/out animations."""
	var anim_lib = AnimationLibrary.new()
	
	# Fade out animation
	var fade_out_anim = Animation.new()
	fade_out_anim.length = 0.3
	var track_idx = fade_out_anim.add_track(Animation.TYPE_VALUE)
	fade_out_anim.track_set_path(track_idx, ".:color_rect:modulate:a")
	fade_out_anim.track_insert_key(track_idx, 0.0, 0.0)
	fade_out_anim.track_insert_key(track_idx, 0.3, 1.0)
	anim_lib.add_animation("fade_out", fade_out_anim)
	
	# Fade in animation
	var fade_in_anim = Animation.new()
	fade_in_anim.length = 0.3
	track_idx = fade_in_anim.add_track(Animation.TYPE_VALUE)
	fade_in_anim.track_set_path(track_idx, ".:color_rect:modulate:a")
	fade_in_anim.track_insert_key(track_idx, 0.0, 1.0)
	fade_in_anim.track_insert_key(track_idx, 0.3, 0.0)
	anim_lib.add_animation("fade_in", fade_in_anim)
	
	animation_player.add_animation_library("", anim_lib)

func fade_to_scene(scene_path: String, duration: float = 0.3) -> void:
	"""Fade out, change scene, then fade in."""
	if is_transitioning:
		return
	
	is_transitioning = true
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	await fade_out(duration)
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await fade_in(duration)
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
	transition_finished.emit()

func fade_out(duration: float = 0.3) -> void:
	"""Fade to black."""
	if is_transitioning and not color_rect.mouse_filter == Control.MOUSE_FILTER_STOP:
		return
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	animation_player.speed_scale = 0.3 / duration
	animation_player.play("fade_out")
	await animation_player.animation_finished

func fade_in(duration: float = 0.3) -> void:
	"""Fade from black."""
	animation_player.speed_scale = 0.3 / duration
	animation_player.play("fade_in")
	await animation_player.animation_finished
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func quick_fade() -> void:
	"""Quick fade out and in for transitions within same scene."""
	await fade_out(0.15)
	await fade_in(0.15)
