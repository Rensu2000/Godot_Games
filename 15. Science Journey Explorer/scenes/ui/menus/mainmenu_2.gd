extends Node2D
## Category Selection Screen - Shows Biology, Chemistry, Astronomy categories

@onready var biology_btn: Button = $biology
@onready var chemistry_btn: Button = $chemistry
@onready var astronomy_btn: Button = $astronomy
@onready var chem_lock: Sprite2D = $ChemLock
@onready var astro_lock: Sprite2D = $AstroLock

func _ready() -> void:
	SoundManager.play_soundtrack()
	_update_category_states()

func _update_category_states() -> void:
	# Biology is always unlocked
	biology_btn.disabled = false
	
	# Check Chemistry unlock status
	if GameData.is_category_unlocked("chemistry"):
		chemistry_btn.disabled = false
		chem_lock.visible = false
	else:
		chemistry_btn.disabled = true
		chem_lock.visible = true
	
	# Check Astronomy unlock status
	if GameData.is_category_unlocked("astronomy"):
		astronomy_btn.disabled = false
		astro_lock.visible = false
	else:
		astronomy_btn.disabled = true
		astro_lock.visible = true

func _on_biology_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	get_tree().change_scene_to_file("res://scenes/ui/selectors/biologyselector.tscn")

func _on_chemistry_pressed() -> void:
	if GameData.is_category_unlocked("chemistry"):
		SoundManager.play_click()
		await SoundManager.click.finished
		get_tree().change_scene_to_file("res://scenes/ui/selectors/chemistryselector.tscn")
	else:
		SoundManager.play_wrong()
		# Could show tooltip: "Complete all Biology levels to unlock!"

func _on_astronomy_pressed() -> void:
	if GameData.is_category_unlocked("astronomy"):
		SoundManager.play_click()
		await SoundManager.click.finished
		get_tree().change_scene_to_file("res://scenes/ui/selectors/astronomyselector.tscn")
	else:
		SoundManager.play_wrong()
		# Could show tooltip: "Complete all Chemistry levels to unlock!"

func _on_backarrow_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	get_tree().change_scene_to_file("res://scenes/ui/menus/mainmenu.tscn")
