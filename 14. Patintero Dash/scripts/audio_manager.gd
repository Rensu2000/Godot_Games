extends Node

# AudioManager - Singleton for managing all game audio

# Audio player nodes
var sfx_players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer

# Audio streams (preloaded)
var sounds = {
	"click": preload("res://assets/sfx/Click.wav"),
	"tagged": preload("res://assets/sfx/tagged.mp3"),
	"clock_tick": preload("res://assets/sfx/clock-ticking-down.mp3"),
	"game_music": preload("res://assets/sfx/game-music.mp3"),
	"game_over_music": preload("res://assets/sfx/game_over_background.mp3")
}

# Volume settings
var sfx_volume: float = 1.0
var music_volume: float = 1.0

func _ready():
	# Create music player
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	
	# Create ambient player (for looping effects like clock)
	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = "SFX"
	add_child(ambient_player)
	
	# Create pool of SFX players
	for i in range(8):  # 8 simultaneous sounds
		var player = AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)
	
	# Load volume settings from GameData
	update_volumes()

func update_volumes():
	if GameData:
		sfx_volume = GameData.sfx_volume
		music_volume = GameData.music_volume
	
	# Update music player volume
	if music_player:
		music_player.volume_db = linear_to_db(music_volume)
	
	if ambient_player:
		ambient_player.volume_db = linear_to_db(sfx_volume)
	
	# Update SFX players
	for player in sfx_players:
		player.volume_db = linear_to_db(sfx_volume)

func play_sfx(sound_name: String):
	if not sounds.has(sound_name):
		push_warning("Sound not found: " + sound_name)
		return
	
	# Find available player
	for player in sfx_players:
		if not player.playing:
			player.stream = sounds[sound_name]
			player.play()
			return
	
	# If all players busy, use first one
	sfx_players[0].stream = sounds[sound_name]
	sfx_players[0].play()

func play_music(sound_name: String, fade_duration: float = 1.0, volume_multiplier: float = 1.0):
	if not sounds.has(sound_name):
		push_warning("Music not found: " + sound_name)
		return
	
	# Fade out current music
	if music_player.playing:
		var fade_tween = create_tween()
		fade_tween.tween_property(music_player, "volume_db", -80, fade_duration)
		await fade_tween.finished
	
	# Start new music with optional volume boost
	music_player.stream = sounds[sound_name]
	music_player.volume_db = linear_to_db(music_volume * volume_multiplier)
	music_player.play()

func stop_music(fade_duration: float = 1.0):
	if music_player.playing:
		var fade_tween = create_tween()
		fade_tween.tween_property(music_player, "volume_db", -80, fade_duration)
		await fade_tween.finished
		music_player.stop()
		music_player.volume_db = linear_to_db(music_volume)

func play_ambient(sound_name: String, loop: bool = true):
	if not sounds.has(sound_name):
		push_warning("Ambient sound not found: " + sound_name)
		return
	
	ambient_player.stream = sounds[sound_name]
	if loop and ambient_player.stream:
		# Enable looping if the stream supports it
		if ambient_player.stream is AudioStreamMP3:
			ambient_player.stream.loop = true
		elif ambient_player.stream is AudioStreamOggVorbis:
			ambient_player.stream.loop = true
	ambient_player.play()

func stop_ambient():
	ambient_player.stop()

func linear_to_db(linear_value: float) -> float:
	if linear_value <= 0:
		return -80
	return 20 * log(linear_value) / log(10)
