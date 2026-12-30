extends Node

# Audio players
var sfx_paddle: AudioStreamPlayer
var sfx_brick: AudioStreamPlayer
var sfx_wall: AudioStreamPlayer
var sfx_combo: AudioStreamPlayer

func _ready() -> void:
	# Create audio players
	sfx_paddle = AudioStreamPlayer.new()
	sfx_brick = AudioStreamPlayer.new()
	sfx_wall = AudioStreamPlayer.new()
	sfx_combo = AudioStreamPlayer.new()
	
	add_child(sfx_paddle)
	add_child(sfx_brick)
	add_child(sfx_wall)
	add_child(sfx_combo)
	
	# Generate sounds programmatically
	sfx_paddle.stream = _generate_paddle_sound()
	sfx_brick.stream = _generate_brick_sound()
	sfx_wall.stream = _generate_wall_sound()
	sfx_combo.stream = _generate_combo_sound()

func play_paddle_hit() -> void:
	sfx_paddle.pitch_scale = randf_range(0.9, 1.1)
	sfx_paddle.play()

func play_brick_break() -> void:
	sfx_brick.pitch_scale = randf_range(0.8, 1.2)
	sfx_brick.play()

func play_wall_bounce() -> void:
	sfx_wall.pitch_scale = randf_range(0.9, 1.1)
	sfx_wall.volume_db = -10
	sfx_wall.play()

func play_combo(combo_level: int) -> void:
	sfx_combo.pitch_scale = 1.0 + (combo_level * 0.1)
	sfx_combo.play()

# Generate simple synth sounds
func _generate_paddle_sound() -> AudioStream:
	var sample = AudioStreamWAV.new()
	sample.mix_rate = 22050
	sample.format = AudioStreamWAV.FORMAT_8_BITS
	sample.stereo = false
	
	var data = PackedByteArray()
	for i in range(4000):
		var t = float(i) / 22050.0
		var freq = 440.0 * pow(2, -t * 8)  # Descending pitch
		var value = sin(t * freq * TAU) * (1.0 - t * 5) * 127
		data.append(int(clamp(value + 128, 0, 255)))
	
	sample.data = data
	return sample

func _generate_brick_sound() -> AudioStream:
	var sample = AudioStreamWAV.new()
	sample.mix_rate = 22050
	sample.format = AudioStreamWAV.FORMAT_8_BITS
	sample.stereo = false
	
	var data = PackedByteArray()
	for i in range(3000):
		var t = float(i) / 22050.0
		var freq = 800.0
		var value = sin(t * freq * TAU) * (1.0 - t * 7) * 127
		value += randf_range(-20, 20) * (1.0 - t * 7)  # Add crunch
		data.append(int(clamp(value + 128, 0, 255)))
	
	sample.data = data
	return sample

func _generate_wall_sound() -> AudioStream:
	var sample = AudioStreamWAV.new()
	sample.mix_rate = 22050
	sample.format = AudioStreamWAV.FORMAT_8_BITS
	sample.stereo = false
	
	var data = PackedByteArray()
	for i in range(2000):
		var t = float(i) / 22050.0
		var freq = 300.0
		var value = sin(t * freq * TAU) * (1.0 - t * 10) * 80
		data.append(int(clamp(value + 128, 0, 255)))
	
	sample.data = data
	return sample

func _generate_combo_sound() -> AudioStream:
	var sample = AudioStreamWAV.new()
	sample.mix_rate = 22050
	sample.format = AudioStreamWAV.FORMAT_8_BITS
	sample.stereo = false
	
	var data = PackedByteArray()
	for i in range(5000):
		var t = float(i) / 22050.0
		var freq = 600.0 * pow(2, t * 2)  # Rising pitch
		var value = sin(t * freq * TAU) * (1.0 - t * 4) * 100
		data.append(int(clamp(value + 128, 0, 255)))
	
	sample.data = data
	return sample
