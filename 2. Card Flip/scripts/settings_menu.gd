extends Control

@onready var music_slider: HSlider = $Panel/VBox/MusicSlider
@onready var sfx_slider: HSlider = $Panel/VBox/SFXSlider
@onready var easy_btn: Button = $Panel/VBox/DifficultyButtons/EasyButton
@onready var normal_btn: Button = $Panel/VBox/DifficultyButtons/NormalButton
@onready var hard_btn: Button = $Panel/VBox/DifficultyButtons/HardButton
@onready var close_btn: Button = $Panel/VBox/CloseButton

const SAVE_PATH = "user://settings.save"

var music_volume := 0.5
var sfx_volume := 0.7

func _ready() -> void:
	load_settings()
	_update_ui()
	_connect_signals()


func _connect_signals() -> void:
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	easy_btn.pressed.connect(func(): _set_difficulty(DifficultyManager.Difficulty.EASY))
	normal_btn.pressed.connect(func(): _set_difficulty(DifficultyManager.Difficulty.NORMAL))
	hard_btn.pressed.connect(func(): _set_difficulty(DifficultyManager.Difficulty.HARD))
	close_btn.pressed.connect(_close)


func show_menu() -> void:
	visible = true
	_update_ui()


func _close() -> void:
	visible = false


func _on_music_changed(value: float) -> void:
	music_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
	save_settings()


func _on_sfx_changed(value: float) -> void:
	sfx_volume = value
	# Apply to SFX bus if you have one, otherwise master
	save_settings()


func _set_difficulty(diff: DifficultyManager.Difficulty) -> void:
	DifficultyManager.set_difficulty(diff)
	_update_difficulty_buttons()


func _update_ui() -> void:
	music_slider.value = music_volume
	sfx_slider.value = sfx_volume
	_update_difficulty_buttons()


func _update_difficulty_buttons() -> void:
	var current_diff = DifficultyManager.get_difficulty()
	easy_btn.disabled = (current_diff == DifficultyManager.Difficulty.EASY)
	normal_btn.disabled = (current_diff == DifficultyManager.Difficulty.NORMAL)
	hard_btn.disabled = (current_diff == DifficultyManager.Difficulty.HARD)


func save_settings() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data := {
			"music_volume": music_volume,
			"sfx_volume": sfx_volume
		}
		file.store_var(data)
		file.close()


func load_settings() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var data = file.get_var()
			if data:
				music_volume = data.get("music_volume", 0.5)
				sfx_volume = data.get("sfx_volume", 0.7)
			file.close()
	# Apply loaded volumes
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(music_volume))
