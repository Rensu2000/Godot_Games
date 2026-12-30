extends Node

# AudioManager - Centralized audio system for all sound effects and music
# This will be an autoload singleton

# Volume settings
var sfx_volume: float = 0.7
var music_volume: float = 0.5
var sfx_enabled: bool = true
var music_enabled: bool = true

# Audio players pool
var sfx_players: Array[AudioStreamPlayer] = []
const MAX_SFX_PLAYERS = 10

func _ready():
	# Create a pool of audio players for sound effects
	for i in range(MAX_SFX_PLAYERS):
		var player = AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		sfx_players.append(player)

# Play a sound effect
# sound_name: name of the audio file (without extension)
# pitch_scale: optional pitch variation for variety (default 1.0)
func play_sfx(sound_name: String, pitch_scale: float = 1.0):
	if not sfx_enabled:
		return
	
	# Try to load the sound file - check multiple formats
	var sound_path = "res://assets/audio/sfx/%s.wav" % sound_name
	
	# Check if file exists, try different extensions
	if not ResourceLoader.exists(sound_path):
		sound_path = "res://assets/audio/sfx/%s.ogg" % sound_name
		if not ResourceLoader.exists(sound_path):
			sound_path = "res://assets/audio/sfx/%s.mp3" % sound_name
			if not ResourceLoader.exists(sound_path):
				push_warning("Sound effect not found: %s (using beep)" % sound_name)
				# Play a simple beep as fallback (will be generated)
				_play_beep(pitch_scale)
				return
	
	# Find an available player
	var player = _get_available_player()
	if player:
		player.stream = load(sound_path)
		player.volume_db = linear_to_db(sfx_volume)
		player.pitch_scale = pitch_scale
		player.play()

# Get an available audio player from the pool
func _get_available_player() -> AudioStreamPlayer:
	for player in sfx_players:
		if not player.playing:
			return player
	
	# If all players are busy, use the first one anyway
	return sfx_players[0]

# Play a simple beep as placeholder
func _play_beep(pitch: float = 1.0):
	var player = _get_available_player()
	if player:
		# Create a simple sine wave beep
		var generator = AudioStreamGenerator.new()
		generator.mix_rate = 44100
		generator.buffer_length = 0.1
		
		player.stream = generator
		player.volume_db = linear_to_db(sfx_volume * 0.3)  # Quieter beep
		player.pitch_scale = pitch
		player.play()

# Convenience functions for specific sound effects

func play_tile_flip():
	play_sfx("tile_flip", randf_range(0.95, 1.05))

func play_match_success():
	play_sfx("match_success", 1.0)

func play_match_fail():
	play_sfx("match_fail", 1.0)

func play_combo(combo_level: int):
	# Increase pitch for higher combos
	var pitch = 1.0 + (combo_level * 0.1)
	play_sfx("combo", pitch)

func play_timer_warning():
	play_sfx("timer_warning", 1.0)

func play_level_complete():
	play_sfx("level_complete", 1.0)

func play_game_over():
	play_sfx("game_over", 1.0)

func play_button_click():
	play_sfx("button_click", randf_range(0.98, 1.02))

func play_powerup_collect():
	play_sfx("powerup_collect", 1.0)

func play_powerup_use():
	play_sfx("powerup_use", 1.0)

# Set volume levels (0.0 to 1.0)
func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)

func set_music_volume(volume: float):
	music_volume = clamp(volume, 0.0, 1.0)

# Toggle audio
func toggle_sfx():
	sfx_enabled = not sfx_enabled

func toggle_music():
	music_enabled = not music_enabled
