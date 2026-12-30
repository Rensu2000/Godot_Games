extends Node2D
## Sound Manager - Handles all game audio

@onready var click: AudioStreamPlayer2D = $click
@onready var soundtrack: AudioStreamPlayer2D = $soundtrack
@onready var correct: AudioStreamPlayer2D = $correct
@onready var wrong: AudioStreamPlayer2D = $wrong
@onready var level_complete: AudioStreamPlayer2D = $level_complete

func play_click() -> void:
	click.play()

func play_soundtrack() -> void:
	if not soundtrack.playing:
		soundtrack.play()

func stop_soundtrack() -> void:
	soundtrack.stop()

func play_correct() -> void:
	correct.play()

func play_wrong() -> void:
	wrong.play()

func play_level_complete() -> void:
	level_complete.play()
