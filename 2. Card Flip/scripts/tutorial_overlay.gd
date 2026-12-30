extends Control

@onready var content: RichTextLabel = $Panel/VBox/Content
@onready var progress: Label = $Panel/VBox/Progress
@onready var prev_btn: Button = $Panel/VBox/Buttons/PrevButton
@onready var next_btn: Button = $Panel/VBox/Buttons/NextButton
@onready var skip_btn: Button = $Panel/VBox/Buttons/SkipButton

signal tutorial_completed

const SAVE_PATH = "user://tutorial_completed.save"

var current_step := 0
var tutorial_steps := [
	{
		"title": "🎯 OBJECTIVE",
		"content": "[center]Match cards by flipping them over!\n\n[b]Classic:[/b] Find specific target cards\n[b]Survival:[/b] Match all pairs before time runs out\n[b]Speed Run:[/b] Complete all levels as fast as possible![/center]"
	},
	{
		"title": "⏱️ TIME & SCORING",
		"content": "[center]Work quickly to earn bonus points!\n\n✨ Build [b]combos[/b] for multipliers\n⚡ Speed bonuses for fast matches\n⭐ Perfect runs = maximum stars![/center]"
	},
	{
		"title": "💪 POWER-UPS",
		"content": "[center][b]+Time:[/b] Gain extra seconds\n[b]Reveal Hint:[/b] Peek at a card\n[b]Freeze Time:[/b] Pause the clock temporarily\n\nEarn power-ups by performing well![/center]"
	},
	{
		"title": "🎮 CONTROLS",
		"content": "[center][b]Click/Tap[/b] cards to flip them\n\nComplete levels to progress\nEarn 1-3 ⭐ stars based on performance\n\nGood luck and have fun![/center]"
	}
]

func _ready() -> void:
	_connect_signals()
	_show_step(0)


func _connect_signals() -> void:
	prev_btn.pressed.connect(_prev_step)
	next_btn.pressed.connect(_next_step)
	skip_btn.pressed.connect(_skip_tutorial)


func show_tutorial() -> void:
	visible = true
	current_step = 0
	_show_step(0)


func _show_step(step: int) -> void:
	current_step = step
	var data = tutorial_steps[step]
	content.text = "[center][b]%s[/b]\n\n%s[/center]" % [data.title, data.content]
	progress.text = "%d / %d" % [step + 1, tutorial_steps.size()]
	
	prev_btn.disabled = (step == 0)
	next_btn.text = "Finish" if step == tutorial_steps.size() - 1 else "Next"


func _prev_step() -> void:
	if current_step > 0:
		_show_step(current_step - 1)


func _next_step() -> void:
	if current_step < tutorial_steps.size() - 1:
		_show_step(current_step + 1)
	else:
		_finish_tutorial()


func _skip_tutorial() -> void:
	_finish_tutorial()


func _finish_tutorial() -> void:
	_mark_completed()
	visible = false
	tutorial_completed.emit()


func _mark_completed() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var({"completed": true})
		file.close()


func is_tutorial_completed() -> bool:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var data = file.get_var()
			file.close()
			return data.get("completed", false)
	return false
