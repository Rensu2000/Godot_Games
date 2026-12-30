extends Node

signal power_up_changed(power_up_type: String, count: int)

const SAVE_PATH := "user://powerups.save"

var time_bonus_count := 0
var reveal_hint_count := 0
var freeze_time_count := 0

func _ready() -> void:
	load_power_ups()

func add_power_up(type: String, amount: int = 1) -> void:
	match type:
		"time_bonus":
			time_bonus_count += amount
			power_up_changed.emit("time_bonus", time_bonus_count)
		"reveal_hint":
			reveal_hint_count += amount
			power_up_changed.emit("reveal_hint", reveal_hint_count)
		"freeze_time":
			freeze_time_count += amount
			power_up_changed.emit("freeze_time", freeze_time_count)
	save_power_ups()

func use_power_up(type: String) -> bool:
	match type:
		"time_bonus":
			if time_bonus_count > 0:
				time_bonus_count -= 1
				power_up_changed.emit("time_bonus", time_bonus_count)
				save_power_ups()
				return true
		"reveal_hint":
			if reveal_hint_count > 0:
				reveal_hint_count -= 1
				power_up_changed.emit("reveal_hint", reveal_hint_count)
				save_power_ups()
				return true
		"freeze_time":
			if freeze_time_count > 0:
				freeze_time_count -= 1
				power_up_changed.emit("freeze_time", freeze_time_count)
				save_power_ups()
				return true
	return false

func get_count(type: String) -> int:
	match type:
		"time_bonus":
			return time_bonus_count
		"reveal_hint":
			return reveal_hint_count
		"freeze_time":
			return freeze_time_count
	return 0

func save_power_ups() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data := {
			"time_bonus": time_bonus_count,
			"reveal_hint": reveal_hint_count,
			"freeze_time": freeze_time_count
		}
		file.store_var(data)
		file.close()

func load_power_ups() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		if data is Dictionary:
			time_bonus_count = int(data.get("time_bonus", 0))
			reveal_hint_count = int(data.get("reveal_hint", 0))
			freeze_time_count = int(data.get("freeze_time", 0))
		file.close()
		power_up_changed.emit("time_bonus", time_bonus_count)
		power_up_changed.emit("reveal_hint", reveal_hint_count)
		power_up_changed.emit("freeze_time", freeze_time_count)

func reset_all() -> void:
	time_bonus_count = 0
	reveal_hint_count = 0
	freeze_time_count = 0
	save_power_ups()
