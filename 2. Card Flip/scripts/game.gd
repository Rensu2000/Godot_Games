extends Control

const MAX_LEVEL := 10
const LOW_TIME_WARNING := 6.0

@export var card_scene: PackedScene = preload("res://scenes/card.tscn")
@export var card_back: Texture2D = preload("res://assets/Sprites/Card_Back.png")
@export var heart_full: Texture2D = preload("res://assets/heart_full.png")
@export var heart_empty: Texture2D = preload("res://assets/heart_empty.png")
@export var sprite_folder := "res://assets/Sprites"
@export var floating_score_scene: PackedScene = preload("res://scenes/floating_score.tscn")

@onready var grid: GridContainer = $HUD/VBox/CardPanel/Grid
@onready var mode_label: Label = $HUD/VBox/TopBar/ModeLabel
@onready var level_label: Label = $HUD/VBox/TopBar/LevelLabel
@onready var timer_label: Label = $HUD/VBox/TopBar/TimerLabel
@onready var timer_bar: TextureProgressBar = $HUD/VBox/Bar
@onready var pause_button: Button = $HUD/VBox/BottomBar/PauseButton
@onready var menu_button: Button = $HUD/VBox/BottomBar/MenuButton
@onready var pause_overlay: ColorRect = $PauseOverlay
@onready var low_time_sfx: AudioStreamPlayer = $Audio/LowTimePlayer
@onready var success_sfx: AudioStreamPlayer = $Audio/SuccessPlayer
@onready var error_sfx: AudioStreamPlayer = $Audio/ErrorPlayer
@onready var music_player: AudioStreamPlayer = $Audio/MusicPlayer
@onready var combo_label: Label = $HUD/ComboLabel
@onready var power_up_panel: HBoxContainer = $HUD/VBox/PowerUpPanel
@onready var time_bonus_label: Label = $HUD/VBox/PowerUpPanel/TimeBonus
@onready var reveal_hint_btn: Button = $HUD/VBox/PowerUpPanel/RevealHint
@onready var freeze_time_label: Label = $HUD/VBox/PowerUpPanel/FreezeTime
@onready var effects_container: Control = $EffectsContainer
@onready var combo_flash: ColorRect = $ComboFlash
@onready var target_preview: Panel = $HUD/TargetPreview
@onready var target_card_preview: TextureRect = $HUD/TargetPreview/VBox/CardPreview
@onready var level_transition: Control = $LevelTransition
@onready var lives_container: HBoxContainer = $HUD/VBox/TopBar/LivesContainer

var particle_manager: Node

var available_cards: Array[Dictionary] = []
var texture_cache: Dictionary = {}  # Performance optimization
var level := 1
var levels_cleared := 0
var time_left := 0.0
var level_time := 0.0
var global_score := 0
var current_target := ""
var selected_cards: Array = []
var matches_found := 0
var total_pairs := 0
var low_time_triggered := false
var input_locked := false
var paused := false
var mode_cfg: Dictionary

# Combo system
var combo_count := 0
var best_combo := 0
var perfect_run := true
var mistakes_this_level := 0

# Power-up system
var freeze_time_active := false
var freeze_time_remaining := 0.0
var last_powerup_threshold := 0

# Overall performance tracking for star rating
var total_time_spent := 0.0
var total_time_budget := 0.0
var overall_mistakes := 0

# Input protection
var last_click_time := 0.0
const CLICK_COOLDOWN := 0.1


func _ready() -> void:
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_button.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_button.process_mode = Node.PROCESS_MODE_ALWAYS
	_load_card_textures()
	prepare_audio()
	mode_cfg = ModeManager.get_mode_config()
	pause_button.pressed.connect(_toggle_pause)
	menu_button.pressed.connect(_go_main_menu)
	_setup_power_ups()
	
	# Initialize particle manager
	particle_manager = Node.new()
	particle_manager.set_script(preload("res://scripts/particle_manager.gd"))
	add_child(particle_manager)
	
	# Connect level transition
	if level_transition:
		level_transition.continue_pressed.connect(_on_level_continue)
	
	start_level(1)


func _load_card_textures() -> void:
	available_cards.clear()
	texture_cache.clear()
	var dir := DirAccess.open(sprite_folder)
	if dir:
		dir.list_dir_begin()
		var file := dir.get_next()
		while file != "":
			if not dir.current_is_dir():
				var ext := file.get_extension().to_lower()
				if ext == "png" or ext == "webp":
					# Filter out card backs and blank cards
					var filename_lower := file.to_lower()
					if filename_lower.find("back") == -1 and filename_lower.find("blank") == -1:
						var path := "%s/%s" % [sprite_folder, file]
						# Use cached texture if available
						var tex: Texture2D
						if texture_cache.has(path):
							tex = texture_cache[path]
						else:
							tex = load(path)
							if tex:
								texture_cache[path] = tex
						if tex:
							available_cards.append({"id": file.get_basename(), "texture": tex})
			file = dir.get_next()
		dir.list_dir_end()
	if available_cards.is_empty():
		push_warning("No card textures found in %s" % sprite_folder)


func prepare_audio() -> void:
	low_time_sfx.stream = _create_tone(880.0, 0.15, 0.45)
	success_sfx.stream = _create_tone(640.0, 0.25, 0.35)
	error_sfx.stream = _create_tone(260.0, 0.25, 0.45)
	music_player.stream = _create_pad_stream()
	music_player.play()


func start_level(level_index: int) -> void:
	if level_index > MAX_LEVEL:
		_finish_run(true, "Cleared every challenge!")
		return
	level = level_index
	low_time_triggered = false
	selected_cards.clear()
	matches_found = 0
	input_locked = true  # Lock input during preview
	combo_count = 0
	mistakes_this_level = 0
	freeze_time_active = false
	freeze_time_remaining = 0.0
	_setup_time_budget()
	_spawn_board()
	_update_labels()
	_update_lives_display()
	_update_combo_display()
	# Start preview phase - show all cards for 3 seconds
	_start_preview_phase()


func _start_preview_phase() -> void:
	# Reveal all cards
	for card in grid.get_children():
		if card.has_method("_show_front_texture"):
			card.sprite.texture = card.front_texture
	
	# Show countdown overlay - centered on screen
	var countdown_label := Label.new()
	countdown_label.name = "PreviewCountdown"
	countdown_label.text = "Memorize! 3"
	countdown_label.add_theme_font_size_override("font_size", 72)
	countdown_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.3))
	countdown_label.add_theme_color_override("font_outline_color", Color.BLACK)
	countdown_label.add_theme_constant_override("outline_size", 10)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Center on screen
	var viewport_size := get_viewport_rect().size
	countdown_label.position = Vector2(0, 0)
	countdown_label.size = viewport_size
	add_child(countdown_label)
	
	# Countdown: 3, 2, 1
	await get_tree().create_timer(1.0).timeout
	countdown_label.text = "Memorize! 2"
	await get_tree().create_timer(1.0).timeout
	countdown_label.text = "Memorize! 1"
	await get_tree().create_timer(1.0).timeout
	countdown_label.text = "GO!"
	countdown_label.modulate = Color(0.3, 1.0, 0.3)
	
	# Hide all cards
	for card in grid.get_children():
		if card.has_method("_show_back_texture"):
			card.sprite.texture = card.back_texture
			card.is_front = false
			card.is_locked = false
	
	await get_tree().create_timer(0.5).timeout
	countdown_label.queue_free()
	
	# Unlock input and start the game
	input_locked = false


func _setup_time_budget() -> void:
	var base: float = float(mode_cfg.get("base_time", 25.0))
	var step: float = float(mode_cfg.get("time_step", -1.0))
	level_time = max(8.0, base + step * float(level - 1))
	# Apply difficulty modifier
	level_time *= DifficultyManager.get_time_multiplier()
	if mode_cfg.get("target_type") == "pairs":
		level_time += 4.0 # give extra time for matches
	time_left = level_time
	timer_bar.max_value = level_time
	timer_bar.value = time_left
	# Reset timer color
	timer_bar.modulate = Color.WHITE


func _spawn_board() -> void:
	for child in grid.get_children():
		child.queue_free()
	grid.modulate = Color.WHITE
	grid.scale = Vector2.ONE
	var base_cards: int = int(mode_cfg.get("base_cards", 4))
	var step_cards: int = int(mode_cfg.get("cards_step", 2))
	var card_count: int = base_cards + step_cards * (level - 1)
	# Apply difficulty modifier
	card_count += DifficultyManager.get_card_count_modifier()
	card_count = clamp(card_count, 4, 24)
	if mode_cfg.get("target_type") == "pairs" and card_count % 2 != 0:
		card_count += 1
	grid.columns = clamp(int(ceil(sqrt(card_count))), 2, 6)
	var cards_data: Array
	if mode_cfg.get("target_type") == "pairs":
		total_pairs = int(card_count / 2.0)
		cards_data = _build_pairs_deck(total_pairs)
		mode_label.text = "%s — Pair Hunt (%d pairs)" % [mode_cfg.get("display_name"), total_pairs]
		_hide_target_preview()
	else:
		cards_data = _build_single_deck(card_count)
		mode_label.text = "%s — Find %s" % [mode_cfg.get("display_name"), _prettify_name(current_target)]
		_show_target_preview()
	for info in cards_data:
		var card: Control = card_scene.instantiate()
		# Add to scene tree first so nodes are initialized
		grid.add_child(card)
		# Now set up with proper data
		card.set_up(info.get("texture"), card_back, info.get("id", "card"))
		card.card_selected.connect(_on_card_selected)
		card.revealed.connect(_on_card_revealed)


func _build_single_deck(amount: int) -> Array:
	var uniques := _take_unique(amount)
	uniques.shuffle()
	var target_entry: Dictionary = uniques.pick_random()
	current_target = target_entry.get("id", "target")
	# Store target texture for preview
	if target_card_preview and target_entry.has("texture"):
		target_card_preview.texture = target_entry.get("texture")
	return uniques


func _build_pairs_deck(pair_count: int) -> Array:
	var uniques := _take_unique(pair_count)
	uniques.shuffle()
	var doubled: Array = []
	for entry in uniques:
		doubled.append(entry)
		doubled.append(entry)
	doubled.shuffle()
	current_target = "all pairs"
	return doubled


func _take_unique(amount: int) -> Array:
	if available_cards.is_empty():
		_load_card_textures()
	# Bug fix: ensure we have enough unique cards
	var needed: int = int(min(amount, available_cards.size()))
	var pool := available_cards.duplicate()
	pool.shuffle()
	var result: Array = []
	# Only take what's actually available, no duplicates
	for i in needed:
		result.append(pool[i])
	# If we need more cards than available, warn but still provide
	if amount > available_cards.size():
		push_warning("Requested %d unique cards but only %d available" % [amount, available_cards.size()])
		# Fill remaining with duplicates if absolutely necessary
		while result.size() < amount:
			result.append(pool[result.size() % pool.size()])
	return result


func _process(delta: float) -> void:
	if paused:
		return
	if not ModeManager.has_speedrun_time():
		_finish_run(false, "Speed run clock expired.")
		return
	
	# Handle freeze time power-up
	if freeze_time_active:
		freeze_time_remaining -= delta
		if freeze_time_remaining <= 0.0:
			freeze_time_active = false
			freeze_time_remaining = 0.0
		_update_labels()
		return  # Don't decrease timer when frozen
	
	time_left -= delta
	timer_bar.value = time_left
	timer_label.text = "%05.1fs" % max(time_left, 0.0)
	
	# Color-coded timer
	var time_ratio := time_left / level_time
	if time_ratio > 0.5:
		timer_label.modulate = Color(0.7, 1.0, 0.7)  # Green
	elif time_ratio > 0.25:
		timer_label.modulate = Color(1.0, 1.0, 0.5)  # Yellow
	else:
		timer_label.modulate = Color(1.0, 0.5, 0.5)  # Red
	if mode_cfg.get("global_time", 0.0) > 0.0:
		ModeManager.record_speedrun_time(delta)
		_update_labels()
	if not low_time_triggered and time_left <= LOW_TIME_WARNING:
		low_time_triggered = true
		low_time_sfx.play()
		# Flash timer bar red
		var tween := create_tween()
		tween.tween_property(timer_bar, "modulate", Color(1.0, 0.3, 0.3), 0.3)
	if time_left <= 0.0:
		_finish_run(false, "Ran out of time.")


func _update_labels() -> void:
	var label := "Level %d" % level
	if ModeManager.selected_mode == ModeManager.MODE_SURVIVAL:
		label += " | Lives %d" % ModeManager.mistakes_left
	if mode_cfg.get("global_time", 0.0) > 0.0:
		label += " | Global %.0fs" % ceil(max(ModeManager.speed_run_time_left, 0.0))
	if freeze_time_active:
		label += " | FROZEN %.1fs" % freeze_time_remaining
	level_label.text = label
	var time_text := "%05.1fs" % time_left
	if freeze_time_active:
		time_text += " ❄"
	timer_label.text = time_text


func _on_card_selected(card: Control) -> void:
	if paused or input_locked:
		# Visual feedback when locked
		card.scale = Vector2(0.95, 0.95)
		var tween := create_tween()
		tween.tween_property(card, "scale", Vector2.ONE, 0.2)
		return
	
	# Double-click protection
	var current_time := Time.get_ticks_msec() / 1000.0
	if current_time - last_click_time < CLICK_COOLDOWN:
		return
	last_click_time = current_time
	
	card.flip_to_front()


func _on_card_revealed(card: Control) -> void:
	if mode_cfg.get("target_type") == "pairs":
		_handle_pair_logic(card)
	else:
		_handle_single_logic(card)


func _handle_single_logic(card: Control) -> void:
	if card.identifier == current_target:
		card.lock_card()
		success_sfx.play()
		_update_combo()
		_trigger_combo_flash()
		var base_score := 100 + int(time_left * 5)
		var combo_multiplier := 1.0 + (float(combo_count) / 5.0)  # +1 multip lier every 5 combos
		var earned := int(base_score * combo_multiplier)
		global_score += earned
		_spawn_floating_score(earned, card.global_position, int(combo_multiplier))
		if particle_manager:
			particle_manager.create_match_particles(effects_container, card.global_position, Color(0.2, 1.0, 0.4))
		levels_cleared = max(levels_cleared, level)
		# Calculate and award power-ups - fixed threshold logic
		@warning_ignore("integer_division")
		var new_threshold := int(global_score / 500)
		if new_threshold > last_powerup_threshold:
			last_powerup_threshold = new_threshold
			_award_random_power_up()
		# Track overall performance
		total_time_spent += level_time - time_left
		total_time_budget += level_time
		_show_level_transition()
	else:
		error_sfx.play()
		card.flash_feedback(false)
		_reset_combo()
		perfect_run = false
		mistakes_this_level += 1
		overall_mistakes += 1
		await get_tree().create_timer(0.6).timeout
		card.flip_to_back()


func _handle_pair_logic(card: Control) -> void:
	if card in selected_cards:
		return
	selected_cards.append(card)
	if selected_cards.size() < 2:
		return
	input_locked = true
	var first: Control = selected_cards[0]
	var second: Control = selected_cards[1]
	if first.identifier == second.identifier:
		first.lock_card()
		second.lock_card()
		success_sfx.play()
		_update_combo()
		_trigger_combo_flash()
		var base_score := 50
		var combo_multiplier := 1.0 + (float(combo_count) / 5.0)
		var earned := int(base_score * combo_multiplier)
		global_score += earned
		_spawn_floating_score(earned, first.global_position, int(combo_multiplier))
		if particle_manager:
			particle_manager.create_match_particles(effects_container, first.global_position, Color(1.0, 0.85, 0.2))
		matches_found += 1
		selected_cards.clear()
		input_locked = false
		if matches_found >= total_pairs:
			# Level complete! Calculate bonuses
			var speed_bonus := int(time_left * 10)
			var perfect_bonus := 200 if perfect_run else 0
			var bonus_total := speed_bonus + perfect_bonus
			global_score += bonus_total
			_spawn_floating_score(bonus_total, grid.global_position + grid.size / 2, 1)
			# Award power-ups based on performance - fixed threshold logic
			@warning_ignore("integer_division")
			var new_threshold := int(global_score / 500)
			if new_threshold > last_powerup_threshold:
				last_powerup_threshold = new_threshold
				_award_random_power_up()
			# Big particle burst for level complete
			if particle_manager:
				var center_pos := grid.global_position + grid.size / 2
				particle_manager.create_level_complete_confetti(effects_container, center_pos)
			# Track overall performance
			total_time_spent += level_time - time_left
			total_time_budget += level_time
			levels_cleared = max(levels_cleared, level)
			_show_level_transition()
	else:
		error_sfx.play()
		_reset_combo()
		perfect_run = false
		mistakes_this_level += 1
		overall_mistakes += 1
		# Lock input during mismatch animation
		first.flash_feedback(false)
		second.flash_feedback(false)
		await get_tree().create_timer(0.7).timeout
		# Ensure cards are still in selected_cards before flipping
		if first in selected_cards and second in selected_cards:
			first.flip_to_back()
			second.flip_to_back()
		selected_cards.clear()
		input_locked = false
		var has_life := ModeManager.consume_mistake()
		_update_labels()
		_update_lives_display()
		if not has_life:
			_finish_run(false, "Too many mistakes.")


func _update_lives_display() -> void:
	if not lives_container:
		return
	
	# Clear existing hearts
	for child in lives_container.get_children():
		child.queue_free()
	
	# Get max lives from mode config
	var max_lives: int = mode_cfg.get("mistakes", 3)
	var current_lives: int = ModeManager.mistakes_left
	
	# Create heart icons
	for i in max_lives:
		var heart := TextureRect.new()
		heart.custom_minimum_size = Vector2(24, 24)
		heart.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		# Show full heart if life is still available, empty heart if lost
		if i < current_lives:
			heart.texture = heart_full
		else:
			heart.texture = heart_empty
		
		lives_container.add_child(heart)


func _toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	pause_overlay.visible = paused
	pause_button.text = "Resume" if paused else "Pause"


func _go_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _finish_run(won: bool, reason: String) -> void:
	get_tree().paused = false
	var stars := _calculate_star_rating()
	var result := {
		"won": won,
		"mode": ModeManager.selected_mode,
		"levels": levels_cleared,
		"reason": reason,
		"score": global_score,
		"best_combo": best_combo,
		"stars": stars,
		"perfect_run": perfect_run
	}
	ModeManager.store_result(result)
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")


func _prettify_name(value: String) -> String:
	return value.replace("_", " ").capitalize()


func _create_tone(freq: float, duration: float, strength: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 44100
	stream.stereo = false
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var total := int(duration * stream.mix_rate)
	var data := PackedByteArray()
	for i in total:
		var value := sin(TAU * float(i) * freq / stream.mix_rate) * strength
		var sample := int(clamp(value, -1.0, 1.0) * 32767)
		data.append(int(sample & 0xFF))
		data.append(int((sample >> 8) & 0xFF))
	stream.data = data
	return stream


func _create_pad_stream() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 44100
	stream.stereo = false
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var duration := 2.5
	var total := int(duration * stream.mix_rate)
	var data := PackedByteArray()
	var freqs := [220.0, 330.0]
	for i in total:
		var t := float(i) / stream.mix_rate
		var sample_val := 0.0
		for f in freqs:
			sample_val += sin(TAU * f * t)
		sample_val = (sample_val / float(freqs.size())) * 0.18
		var sample := int(sample_val * 32767)
		data.append(int(sample & 0xFF))
		data.append(int((sample >> 8) & 0xFF))
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _setup_power_ups() -> void:
	# Connect power-up button (only Hint needs clicking)
	if reveal_hint_btn:
		reveal_hint_btn.pressed.connect(_use_reveal_hint)
	# Update display
	PowerUps.power_up_changed.connect(_on_power_up_changed)
	_update_power_up_buttons()


func _update_power_up_buttons() -> void:
	if time_bonus_label:
		var count = PowerUps.get_count("time_bonus")
		time_bonus_label.text = "+Time - %s" % ("N/A" if count <= 0 else str(count))
	if reveal_hint_btn:
		var count = PowerUps.get_count("reveal_hint")
		reveal_hint_btn.text = "Hint - %s" % ("N/A" if count <= 0 else str(count))
		reveal_hint_btn.disabled = count <= 0
	if freeze_time_label:
		var count = PowerUps.get_count("freeze_time")
		freeze_time_label.text = "Freeze - %s" % ("N/A" if count <= 0 else str(count))


func _on_power_up_changed(_type: String, _count: int) -> void:
	_update_power_up_buttons()


func _use_time_bonus() -> void:
	if PowerUps.use_power_up("time_bonus"):
		time_left += 10.0
		timer_bar.value = time_left
		success_sfx.play()
		# Large notification
		_show_power_up_notification("+10 SECONDS!", Color(0.3, 0.8, 1.0))


func _use_reveal_hint() -> void:
	if PowerUps.use_power_up("reveal_hint"):
		success_sfx.play()
		input_locked = true  # Prevent interaction during hint
		# Store cards that were face-down
		var cards_to_restore: Array = []
		# Briefly reveal all face-down cards
		for card in grid.get_children():
			if card.has_method("flip_to_front") and not card.is_front and not card.is_locked:
				cards_to_restore.append(card)
				card.sprite.texture = card.front_texture
		await get_tree().create_timer(1.5).timeout
		# Restore only the cards we revealed
		for card in cards_to_restore:
			if not card.is_locked:  # Don't restore if card was matched during hint
				card.sprite.texture = card.back_texture
		input_locked = false


func _use_freeze_time() -> void:
	if PowerUps.use_power_up("freeze_time"):
		freeze_time_active = true
		freeze_time_remaining = 5.0
		success_sfx.play()
		_update_labels()
		# Large notification
		_show_power_up_notification("TIME FROZEN!", Color(0.5, 0.9, 1.0))


func _award_random_power_up() -> void:
	var power_types := ["time_bonus", "reveal_hint", "freeze_time"]
	var chosen: String = power_types[randi() % power_types.size()]
	PowerUps.add_power_up(chosen, 1)
	
	# Auto-activate Time and Freeze power-ups
	if chosen == "time_bonus":
		_use_time_bonus()
	elif chosen == "freeze_time":
		_use_freeze_time()
	
	# Show centered notification
	if effects_container:
		var label := Label.new()
		label.text = "Power-up Earned!"
		label.add_theme_font_size_override("font_size", 48)
		label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 8)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		# Center on screen
		var viewport_size := get_viewport_rect().size
		label.position = Vector2(0, 0)
		label.size = viewport_size
		effects_container.add_child(label)
		var tween := create_tween()
		tween.tween_property(label, "modulate:a", 0.0, 2.0)
		tween.tween_callback(label.queue_free)


func _spawn_floating_score(score: int, pos: Vector2, combo: int = 1) -> void:
	if not floating_score_scene or not effects_container:
		return
	var popup := floating_score_scene.instantiate()
	effects_container.add_child(popup)
	var msg_type = popup.MessageType.SCORE
	if combo >= 5:
		msg_type = popup.MessageType.COMBO
	popup.setup(score, pos, combo, msg_type)


func _spawn_particles(pos: Vector2, color: Color) -> void:
	if not effects_container:
		return
	# Create simple particle effect with CPUParticles2D
	var particles := CPUParticles2D.new()
	particles.global_position = pos
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 12
	particles.lifetime = 0.8
	particles.explosiveness = 0.8
	particles.color = color
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 8.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180
	particles.gravity = Vector2(0, 200)
	particles.initial_velocity_min = 80
	particles.initial_velocity_max = 150
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	effects_container.add_child(particles)
	# Auto-cleanup
	await get_tree().create_timer(particles.lifetime + 0.1).timeout
	particles.queue_free()


func _update_combo() -> void:
	combo_count += 1
	best_combo = max(best_combo, combo_count)
	_update_combo_display()
	# Combo burst particles at milestones
	if combo_count >= 5 and combo_count % 5 == 0 and particle_manager:
		var center := Vector2(get_viewport_rect().size.x / 2, get_viewport_rect().size.y *  0.3)
		particle_manager.create_combo_burst(effects_container, center, combo_count)


func _reset_combo() -> void:
	combo_count = 0
	_update_combo_display()


func _update_combo_display() -> void:
	if not combo_label:
		return
	if combo_count > 1:
		combo_label.text = "Combo: %dx" % combo_count
		combo_label.visible = true
		# Pulse animation
		var tween := create_tween()
		tween.tween_property(combo_label, "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(combo_label, "scale", Vector2.ONE, 0.1)
	else:
		combo_label.text = ""
		combo_label.visible = false


func _calculate_star_rating() -> int:
	# Calculate based on overall performance, not just final level
	if overall_mistakes > 0:
		return 1  # Made mistakes, max 1 star
	# Use overall time efficiency
	var overall_time_ratio := 1.0
	if total_time_budget > 0:
		overall_time_ratio = 1.0 - (total_time_spent / total_time_budget)
	if overall_time_ratio >= 0.5:  # Used less than 50% of time
		return 3  # Very fast + perfect = 3 stars
	elif overall_time_ratio >= 0.3:  # Used less than 70% of time
		return 2  # Fast + perfect = 2 stars
	else:
		return 1  # Completed with perfect but slow = 1 star


func _show_power_up_notification(message: String, color: Color) -> void:
	if not effects_container:
		return
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size", 72)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	# Center on screen
	var viewport_size := get_viewport_rect().size
	label.global_position = Vector2(viewport_size.x / 2, viewport_size.y / 2)
	label.pivot_offset = Vector2(label.size.x / 2, label.size.y / 2)
	effects_container.add_child(label)
	# Animate: scale up, hold, then fade out
	label.scale = Vector2.ZERO
	var tween := create_tween()
	tween.set_parallel(false)
	tween.tween_property(label, "scale", Vector2(1.2, 1.2), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "scale", Vector2.ONE, 0.1)
	tween.tween_interval(0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)


func _trigger_combo_flash() -> void:
	if not combo_flash or combo_count < 2:
		return
	combo_flash.visible = true
	combo_flash.modulate.a = 0.4
	var tween := create_tween()
	tween.tween_property(combo_flash, "modulate:a", 0.0, 0.3)
	tween.tween_callback(func(): combo_flash.visible = false)


func _show_target_preview() -> void:
	if target_preview:
		target_preview.visible = true


func _hide_target_preview() -> void:
	if target_preview:
		target_preview.visible = false


func _show_level_transition() -> void:
	if not level_transition:
		start_level(level + 1)
		return
	
	# Calculate level stats
	var time_taken := level_time - time_left
	var time_efficiency := 1.0 - (time_taken / level_time) if level_time > 0 else 0.0
	var level_stats := {
		"time_taken": time_taken,
		"time_efficiency": time_efficiency,
		"mistakes": mistakes_this_level,
		"max_combo": best_combo,
		"score": global_score
	}
	
	level_transition.show_transition(level, level_stats)


func _on_level_continue() -> void:
	start_level(level + 1)
