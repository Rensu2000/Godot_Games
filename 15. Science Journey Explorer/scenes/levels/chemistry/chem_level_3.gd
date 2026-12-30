extends Node2D
## Chemistry Level 3 - Molecule Builder - Drag atoms to build molecules

const SLOT_SIZE = Vector2(80, 80)

# Molecules to build
var molecules = [
	{
		"name": "Water",
		"formula": "H₂O",
		"slots": [
			{"element": "H", "pos": Vector2(0, 0)},
			{"element": "O", "pos": Vector2(1, 0)},
			{"element": "H", "pos": Vector2(2, 0)}
		],
		"fact": "Water covers about 71% of Earth's surface!"
	},
	{
		"name": "Carbon Dioxide",
		"formula": "CO₂",
		"slots": [
			{"element": "O", "pos": Vector2(0, 0)},
			{"element": "C", "pos": Vector2(1, 0)},
			{"element": "O", "pos": Vector2(2, 0)}
		],
		"fact": "Plants use CO₂ and sunlight to make their food!"
	},
	{
		"name": "Table Salt",
		"formula": "NaCl",
		"slots": [
			{"element": "Na", "pos": Vector2(0, 0)},
			{"element": "Cl", "pos": Vector2(1, 0)}
		],
		"fact": "Salt is essential for life - your nerves need it to work!"
	}
]

var current_molecule: int = 0
var slot_states: Array = []  # Tracks which slots are filled
var dragging_atom: Control = null
var drag_offset: Vector2 = Vector2.ZERO

@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete
@onready var molecule_label: Label = $CanvasLayer/MoleculeLabel
@onready var formula_label: Label = $CanvasLayer/FormulaLabel
@onready var slots_container: Control = $CanvasLayer/SlotsContainer
@onready var atoms_container: Control = $CanvasLayer/AtomsContainer
@onready var progress_label: Label = $CanvasLayer/ProgressLabel

# Element colors
var element_colors = {
	"H": Color(0.9, 0.9, 0.9),   # White/gray
	"O": Color(0.9, 0.2, 0.2),   # Red
	"C": Color(0.2, 0.2, 0.2),   # Black/dark gray
	"N": Color(0.2, 0.2, 0.9),   # Blue
	"Na": Color(0.6, 0.3, 0.8),  # Purple
	"Cl": Color(0.2, 0.8, 0.2)   # Green
}

func _ready() -> void:
	hud.set_return_scene("res://scenes/ui/selectors/chemistryselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	_setup_molecule()

func _setup_molecule() -> void:
	if current_molecule >= molecules.size():
		_win_game()
		return
	
	var mol = molecules[current_molecule]
	molecule_label.text = "Build: " + mol["name"]
	formula_label.text = mol["formula"]
	progress_label.text = "Molecule " + str(current_molecule + 1) + " of " + str(molecules.size())
	hud.update_progress(current_molecule + 1, molecules.size())
	
	# Clear previous
	for child in slots_container.get_children():
		child.queue_free()
	for child in atoms_container.get_children():
		child.queue_free()
	slot_states.clear()
	
	# Create slots
	var start_x = 576 - (mol["slots"].size() * 100) / 2
	for i in range(mol["slots"].size()):
		var slot = mol["slots"][i]
		var slot_node = _create_slot(slot["element"], i)
		slot_node.position = Vector2(start_x + i * 100, 280)
		slots_container.add_child(slot_node)
		slot_states.append({"filled": false, "element": slot["element"]})
	
	# Create atom buttons (shuffled)
	var atoms_needed = []
	for slot in mol["slots"]:
		atoms_needed.append(slot["element"])
	atoms_needed.shuffle()
	
	var atom_start_x = 576 - (atoms_needed.size() * 100) / 2
	for i in range(atoms_needed.size()):
		var atom = _create_atom(atoms_needed[i])
		atom.position = Vector2(atom_start_x + i * 100, 480)
		atoms_container.add_child(atom)

func _create_slot(element: String, index: int) -> Control:
	var slot = Panel.new()
	slot.custom_minimum_size = SLOT_SIZE
	slot.size = SLOT_SIZE
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.3, 0.8)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.5, 0.5, 0.6)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	slot.add_theme_stylebox_override("panel", style)
	
	var label = Label.new()
	label.text = "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	slot.add_child(label)
	
	slot.set_meta("slot_index", index)
	slot.set_meta("expected_element", element)
	slot.set_meta("label", label)
	
	return slot

func _create_atom(element: String) -> Button:
	var atom = Button.new()
	atom.custom_minimum_size = Vector2(70, 70)
	atom.size = Vector2(70, 70)
	
	var color = element_colors.get(element, Color(0.5, 0.5, 0.5))
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 35
	style.corner_radius_top_right = 35
	style.corner_radius_bottom_left = 35
	style.corner_radius_bottom_right = 35
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = color.lightened(0.3)
	
	atom.add_theme_stylebox_override("normal", style)
	atom.add_theme_stylebox_override("hover", style)
	atom.add_theme_stylebox_override("pressed", style)
	
	atom.text = element
	atom.add_theme_font_size_override("font_size", 28)
	var text_color = Color.WHITE if color.v < 0.5 else Color.BLACK
	atom.add_theme_color_override("font_color", text_color)
	
	atom.set_meta("element", element)
	atom.pressed.connect(_on_atom_pressed.bind(atom))
	
	return atom

func _on_atom_pressed(atom: Button) -> void:
	var element = atom.get_meta("element")
	
	# Find first empty slot that needs this element
	for i in range(slot_states.size()):
		if not slot_states[i]["filled"] and slot_states[i]["element"] == element:
			# Place atom in slot
			slot_states[i]["filled"] = true
			var slot = slots_container.get_child(i)
			var label = slot.get_meta("label") as Label
			label.text = element
			label.add_theme_color_override("font_color", element_colors.get(element, Color.WHITE))
			
			SoundManager.play_correct()
			atom.queue_free()
			
			# Check if molecule is complete
			_check_molecule_complete()
			return
	
	# Wrong placement
	SoundManager.play_wrong()

func _check_molecule_complete() -> bool:
	for state in slot_states:
		if not state["filled"]:
			return false
	
	# Molecule complete!
	current_molecule += 1
	
	if current_molecule >= molecules.size():
		_win_game()
	else:
		await get_tree().create_timer(1.0).timeout
		_setup_molecule()
	
	return true

func _win_game() -> void:
	var fact = "Molecules are groups of atoms bonded together - everything is made of them!"
	level_complete.set_stars(3)
	level_complete.show_complete("chem_3", "", "res://scenes/ui/selectors/chemistryselector.tscn", fact)

func _on_pause_pressed() -> void:
	pause_menu.show_pause()
