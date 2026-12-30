extends Node2D
## Biology Level 2 - Collect healthy items, avoid germs!

const SPAWN_INTERVAL = 1.2
const GAME_DURATION = 60.0  # 60 seconds
const SCORE_TARGET = 15

var score: int = 0
var time_remaining: float = GAME_DURATION
var game_active: bool = true

# Item types: [name, is_good, points, color]
var item_types = [
	{"name": "Apple", "good": true, "points": 2, "color": Color(0.9, 0.2, 0.2)},
	{"name": "Carrot", "good": true, "points": 2, "color": Color(1, 0.6, 0.1)},
	{"name": "Broccoli", "good": true, "points": 3, "color": Color(0.2, 0.7, 0.3)},
	{"name": "Cell", "good": true, "points": 5, "color": Color(0.5, 0.8, 0.9)},
	{"name": "Germ", "good": false, "points": -3, "color": Color(0.5, 0.1, 0.5)},
	{"name": "Virus", "good": false, "points": -5, "color": Color(0.3, 0.3, 0.3)}
]

@onready var player: Area2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer
@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var time_label: Label = $TimeLabel
@onready var items_container: Node2D = $ItemsContainer

var player_speed: float = 400.0

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/biologyselector.tscn")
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
	
	# Visual
	var sprite = ColorRect.new()
	sprite.size = Vector2(50, 50)
	sprite.position = Vector2(-25, -25)
	sprite.color = data["color"]
	item.add_child(sprite)
	
	# Label
	var label = Label.new()
	label.text = data["name"]
	label.position = Vector2(-30, -45)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.WHITE)
	item.add_child(label)
	
	# Collision
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(50, 50)
	collision.shape = shape
	item.add_child(collision)
	
	item.collision_layer = 2
	item.collision_mask = 1
	
	# Movement script
	var script = GDScript.new()
	script.source_code = """
extends Area2D

var speed = 150.0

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
		if score >= 20: stars = 2
		if score >= 25: stars = 3
		
		var fact = "Eating fruits and vegetables helps your cells stay healthy!"
		var next_scene = "res://scenes/levels/biology/bio_level_3.tscn"
		level_complete.set_stars(stars)
		level_complete.show_complete("bio_2", next_scene, "res://scenes/ui/selectors/biologyselector.tscn", fact)
	else:
		time_label.text = "Score: " + str(score) + "/" + str(SCORE_TARGET) + " - Try again!"
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()

func _on_pause_pressed() -> void:
	pause_menu.show_pause()

func _on_spawn_timer_timeout() -> void:
	_spawn_item()
