extends Node2D
class_name Game

## Item scene to instantiate
@export var item_scene: PackedScene

## Reference to nodes
@onready var basket: Basket = $Basket
@onready var ui: UI = $UI
@onready var powerup_manager: PowerupManager = $PowerupManager
@onready var spawn_timer: Timer = $SpawnTimer
@onready var pause_menu = $PauseMenu
@onready var tutorial_label: Label = $TutorialLabel
@onready var camera: Camera2D = $Camera2D

## Current game state
var current_life: float = 50.0
var base_fall_speed: float = 200.0
var current_fall_speed: float = 200.0
var game_time: float = 0.0
var game_started: bool = false
var show_tutorial: bool = true

## Screen shake variables
var shake_amount: float = 0.0
var shake_decay: float = 5.0

## Item spawn weights (affects probability)
var item_weights = {
	# Healthy foods (total ~45%)
	Item.ItemType.HEALTHY_APPLE: 15,
	Item.ItemType.HEALTHY_BROCCOLI: 10,
	Item.ItemType.HEALTHY_ORANGE: 10,
	Item.ItemType.HEALTHY_CARROT: 10,
	# Junk foods (total ~30%)
	Item.ItemType.JUNK_BURGER: 10,
	Item.ItemType.JUNK_FRIES: 8,
	Item.ItemType.JUNK_SODA: 7,
	Item.ItemType.JUNK_PIZZA: 5,
	# Power-ups (total ~18%)
	Item.ItemType.POWERUP_APPLE: 6,
	Item.ItemType.POWERUP_BANANA: 6,
	Item.ItemType.POWERUP_CARROT: 6,
	# Special rare (2%)
	Item.ItemType.SPECIAL_GOLDEN: 2
}

## Difficulty settings from GameManager
var initial_spawn_interval: float
var min_spawn_interval: float
var life_gain: int
var life_loss: int

func _ready() -> void:
	# Load difficulty settings
	_apply_difficulty_settings()
	
	# Setup references
	basket.set_powerup_manager(powerup_manager)
	ui.set_powerup_manager(powerup_manager)
	
	# Connect signals
	basket.item_collected.connect(_on_item_collected)
	powerup_manager.powerup_activated.connect(_on_powerup_activated)
	powerup_manager.powerup_expired.connect(_on_powerup_expired)
	
	# Setup spawn timer
	spawn_timer.wait_time = initial_spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()
	
	# Initialize UI
	ui.update_life_display(current_life)
	ui.update_score_display(GameManager.current_score, GameManager.combo_count)
	
	# Show tutorial
	if show_tutorial and tutorial_label:
		tutorial_label.visible = true
		var tween = create_tween()
		tween.tween_interval(4.0)
		tween.tween_property(tutorial_label, "modulate:a", 0.0, 1.0)
		tween.tween_callback(func(): tutorial_label.visible = false)

func _apply_difficulty_settings() -> void:
	initial_spawn_interval = GameManager.get_difficulty_setting("spawn_interval")
	min_spawn_interval = GameManager.get_difficulty_setting("min_spawn_interval")
	base_fall_speed = GameManager.get_difficulty_setting("fall_speed")
	life_gain = GameManager.get_difficulty_setting("life_gain")
	life_loss = GameManager.get_difficulty_setting("life_loss")

func _process(delta: float) -> void:
	game_time += delta
	GameManager.time_survived = game_time
	
	# Gradually decrease spawn interval (increase difficulty)
	if spawn_timer.wait_time > min_spawn_interval:
		spawn_timer.wait_time = max(
			min_spawn_interval,
			initial_spawn_interval - (game_time * 0.01)
		)
	
	# Adjust fall speed based on slowdown power-up
	if powerup_manager.is_slowdown_active():
		current_fall_speed = base_fall_speed * 0.5
	else:
		current_fall_speed = base_fall_speed
	
	# Screen shake decay
	if shake_amount > 0:
		shake_amount = max(0, shake_amount - shake_decay * delta)
		camera.offset = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		camera.offset = Vector2.ZERO

func _on_spawn_timer_timeout() -> void:
	"""Spawn a new item at random position"""
	spawn_item()

func spawn_item() -> void:
	"""Create and spawn a new falling item"""
	if not item_scene:
		push_error("Item scene not assigned!")
		return
	
	# Instantiate item
	var item = item_scene.instantiate() as Item
	if not item:
		return
	
	# Set random item type based on weights
	item.item_type = _get_weighted_random_type()
	
	# Set fall speed
	item.fall_speed = current_fall_speed
	
	# Set random x position
	var viewport_width = get_viewport_rect().size.x
	var random_x = randf_range(50, viewport_width - 50)
	item.position = Vector2(random_x, -50)
	
	# Add to scene
	add_child(item)

func _get_weighted_random_type() -> Item.ItemType:
	"""Get a random item type based on weights"""
	var total_weight = 0
	for weight in item_weights.values():
		total_weight += weight
	
	var random_value = randf() * total_weight
	var cumulative_weight = 0
	
	for type in item_weights.keys():
		cumulative_weight += item_weights[type]
		if random_value <= cumulative_weight:
			return type
	
	return Item.ItemType.HEALTHY_APPLE  # Fallback

func _on_item_collected(item_type: Item.ItemType) -> void:
	"""Handle item collection from basket"""
	GameManager.items_caught += 1
	
	# Determine item category and apply effects
	match item_type:
		# Healthy foods
		Item.ItemType.HEALTHY_APPLE, Item.ItemType.HEALTHY_BROCCOLI, \
		Item.ItemType.HEALTHY_ORANGE, Item.ItemType.HEALTHY_CARROT:
			_collect_healthy(item_type)
		
		# Junk foods
		Item.ItemType.JUNK_BURGER, Item.ItemType.JUNK_FRIES, \
		Item.ItemType.JUNK_SODA, Item.ItemType.JUNK_PIZZA:
			_collect_junk(item_type)
		
		# Power-ups
		Item.ItemType.POWERUP_APPLE, Item.ItemType.POWERUP_BANANA, \
		Item.ItemType.POWERUP_CARROT:
			_collect_powerup(item_type)
		
		# Special golden item
		Item.ItemType.SPECIAL_GOLDEN:
			_collect_special()

func _collect_healthy(item_type: Item.ItemType) -> void:
	"""Handle healthy food collection"""
	GameManager.healthy_caught += 1
	GameManager.increment_combo()
	
	# Calculate points with combo bonus
	var base_points = Item.POINT_VALUES.get(item_type, 10)
	var combo_multiplier = 1 + GameManager.combo_count / 5.0
	var points = int(base_points * combo_multiplier)
	GameManager.add_score(points)
	
	# Increase life
	current_life += life_gain
	current_life = min(current_life, 100.0)
	
	# Show floating text
	_show_floating_text("+%d%% ❤️" % life_gain, Color.GREEN)
	if GameManager.combo_count >= 3:
		_show_floating_text("%dx COMBO!" % GameManager.combo_count, Color.GOLD, Vector2(0, -40))
	
	# Flash screen green briefly
	ui.flash_screen(Color(0.2, 1.0, 0.2, 0.2))
	
	# Update UI
	ui.update_life_display(current_life)
	ui.update_score_display(GameManager.current_score, GameManager.combo_count)

func _collect_junk(_item_type: Item.ItemType) -> void:
	"""Handle junk food collection"""
	GameManager.junk_caught += 1
	
	# Check if shield is active
	if powerup_manager.consume_shield():
		_show_floating_text("🛡️ BLOCKED!", Color.CYAN)
		ui.flash_screen(Color(0, 1, 1, 0.3))
		return
	
	# Reset combo
	GameManager.reset_combo()
	
	# Decrease life
	current_life -= life_loss
	current_life = max(current_life, 0.0)
	
	# Show floating text
	_show_floating_text("-%d%% 💔" % life_loss, Color.RED)
	
	# Screen shake and red flash
	shake_amount = 10.0
	ui.flash_screen(Color(1.0, 0.2, 0.2, 0.3))
	
	# Update UI
	ui.update_life_display(current_life)
	ui.update_score_display(GameManager.current_score, GameManager.combo_count)

func _collect_powerup(item_type: Item.ItemType) -> void:
	"""Handle power-up collection"""
	GameManager.powerups_collected += 1
	GameManager.add_score(25)
	
	# Activate power-up
	powerup_manager.activate_powerup(item_type)
	
	# Show floating text
	var powerup_name = ""
	match item_type:
		Item.ItemType.POWERUP_APPLE:
			powerup_name = "🛡️ SHIELD!"
		Item.ItemType.POWERUP_BANANA:
			powerup_name = "⚡ SPEED!"
		Item.ItemType.POWERUP_CARROT:
			powerup_name = "🐢 SLOWDOWN!"
	
	_show_floating_text(powerup_name, Color.YELLOW)
	ui.flash_screen(Color(1, 1, 0, 0.2))
	
	ui.update_score_display(GameManager.current_score, GameManager.combo_count)

func _collect_special() -> void:
	"""Handle special golden item collection"""
	GameManager.healthy_caught += 1
	GameManager.increment_combo()
	GameManager.add_score(100)
	
	# Massive life boost
	current_life += 50
	current_life = min(current_life, 100.0)
	
	# Big celebration
	_show_floating_text("⭐ +50% LIFE! ⭐", Color.GOLD)
	_show_floating_text("+100 POINTS!", Color.YELLOW, Vector2(0, -40))
	shake_amount = 5.0
	ui.flash_screen(Color(1, 0.85, 0, 0.4))
	
	ui.update_life_display(current_life)
	ui.update_score_display(GameManager.current_score, GameManager.combo_count)

func _show_floating_text(text: String, color: Color, offset: Vector2 = Vector2.ZERO) -> void:
	"""Create floating text at basket position"""
	var FloatingText = load("res://scripts/floating_text.gd")
	FloatingText.create(self, basket.global_position + Vector2(0, -50) + offset, text, color)

func _on_powerup_activated(type: Item.ItemType, duration: float) -> void:
	"""Called when a power-up is activated"""
	print("Power-up activated: %s for %.1f seconds" % [Item.ItemType.keys()[type], duration])

func _on_powerup_expired(_type: Item.ItemType) -> void:
	"""Called when a power-up expires"""
	_show_floating_text("Power-up expired!", Color.GRAY)
