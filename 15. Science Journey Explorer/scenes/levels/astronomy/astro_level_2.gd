extends Node2D
## Astronomy Level 2 - Star Catcher - Collect stars and planets, avoid asteroids!

const SPAWN_INTERVAL = 0.9
const GAME_DURATION = 60.0
const SCORE_TARGET = 20

var score: int = 0
var time_remaining: float = GAME_DURATION
var game_active: bool = true

# Item types: [name, is_good, points, color]
var item_types = [
	{"name": "★", "good": true, "points": 2, "color": Color(1, 0.95, 0.3)},
	{"name": "☆", "good": true, "points": 1, "color": Color(0.9, 0.9, 0.7)},
	{"name": "●", "good": true, "points": 3, "color": Color(0.3, 0.5, 0.9)},  # Planet
	{"name": "◆", "good": true, "points": 5, "color": Color(0.9, 0.7, 0.3)},  # Golden star
	{"name": "▲", "good": false, "points": -3, "color": Color(0.5, 0.4, 0.3)},  # Asteroid
	{"name": "◢", "good": false, "points": -5, "color": Color(0.4, 0.3, 0.2)}   # Space debris
]

@onready var player: Area2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer
@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var time_label: Label = $TimeLabel
@onready var items_container: Node2D = $ItemsContainer

var player_speed: float = 450.0

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/astronomyselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	hud.update_score(score)
	spawn_timer.wait_time = SPAWN_INTERVAL
	spawn_timer.start()

func _process(delta: float) -> void:
	if not game_active:
		return
	
	# Player movement
	var direction = 0
	if Input.is_action_pressed("ui_left"):
		direction = -1
	elif Input.is_action_pressed("ui_right"):
		direction = 1
	
	player.position.x += direction * player_speed * delta
	player.position.x = clamp(player.position.x, 50, 1102)
	
	# Update timer
	time_remaining -= delta
	time_label.text = "Time: " + str(int(time_remaining))
	
	if time_remaining <= 0:
		_end_game()

func _spawn_item() -> void:
	if not game_active:
		return
	
	var item_data = item_types[randi() % item_types.size()]
	var item = _create_item(item_data)
	item.position = Vector2(randf_range(100, 1052), -50)
	items_container.add_child(item)

func _create_item(data: Dictionary) -> Area2D:
	var item = Area2D.new()
	item.set_meta("item_data", data)
	
	# Visual - use label for symbols
	var label = Label.new()
	label.text = data["name"]
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", data["color"])
	label.position = Vector2(-20, -30)
	item.add_child(label)
	
	# Collision
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 25
	collision.shape = shape
	item.add_child(collision)
	
	item.collision_layer = 2
	item.collision_mask = 1
	
	# Movement script
	var script = GDScript.new()
	script.source_code = """
extends Area2D

var speed = 180.0

func _process(delta):
	position.y += speed * delta
	if position.y > 700:
		queue_free()
"""
	script.reload()
	item.set_script(script)
	
	item.area_entered.connect(_on_item_collected.bind(item))
	
	return item

func _on_item_collected(collector: Area2D, item: Area2D) -> void:
	if collector != player:
		return
	
	var data = item.get_meta("item_data")
	score += data["points"]
	score = max(0, score)  # Don't go negative
	hud.update_score(score)
	
	if data["good"]:
		SoundManager.play_correct()
	else:
		SoundManager.play_wrong()
	
	item.queue_free()

func _end_game() -> void:
	game_active = false
	spawn_timer.stop()
	
	# Clear remaining items
	for item in items_container.get_children():
		item.queue_free()
	
	if score >= SCORE_TARGET:
		var stars = 1 if score >= SCORE_TARGET else 0
		if score >= 30: stars = 2
		if score >= 40: stars = 3
		
		var fact = "There are more stars in the universe than grains of sand on Earth!"
		var next_scene = "res://scenes/levels/astronomy/astro_level_3.tscn"
		level_complete.set_stars(stars)
		level_complete.show_complete("astro_2", next_scene, "res://scenes/ui/selectors/astronomyselector.tscn", fact)
	else:
		time_label.text = "Score: " + str(score) + "/" + str(SCORE_TARGET) + " - Try again!"
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()

func _on_pause_pressed() -> void:
	pause_menu.show_pause()

func _on_spawn_timer_timeout() -> void:
	_spawn_item()
