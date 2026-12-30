extends Node
class_name GridGenerator

# GridGenerator - Handles dynamic tile grid creation and symbol distribution

const TILE_SCENE = preload("res://scenes/Tile.tscn")

var tile_textures: Array[Texture2D] = []
var grid_container: GridContainer

# Level configurations - tiles double each level
var level_configs = {
	1: {"rows": 2, "cols": 3, "total": 6, "symbol_count": 2},    # Level 1: 2×3 = 6 tiles (2 symbols × 3)
	2: {"rows": 3, "cols": 4, "total": 12, "symbol_count": 4},   # Level 2: 3×4 = 12 tiles (4 symbols × 3)
	3: {"rows": 4, "cols": 6, "total": 24, "symbol_count": 8},   # Level 3: 4×6 = 24 tiles (8 symbols × 3)
	4: {"rows": 6, "cols": 8, "total": 48, "symbol_count": 12},  # Level 4: 6×8 = 48 tiles (12 symbols × 3)
	5: {"rows": 8, "cols": 12, "total": 96, "symbol_count": 12}  # Level 5: 8×12 = 96 tiles (12 symbols × 3 - reuses symbols)
}

func _ready():
	# Load tile textures from assets/icons folder
	_load_tile_textures()

func _load_tile_textures():
	# Load fruit textures (PNG format)
	var fruit_names = [
		"Apple",
		"Banana",
		"Cherry",
		"Grape",
		"Kiwi",
		"Lemon",
		"Orange",
		"Peach",
		"Pear",
		"Pineapple",
		"Strawberry",
		"Watermelon"
	]
	
	for fruit_name in fruit_names:
		var texture_path = "res://assets/%s.png" % fruit_name
		if ResourceLoader.exists(texture_path):
			tile_textures.append(load(texture_path))
		else:
			push_warning("Fruit texture not found: %s" % texture_path)
	
	if tile_textures.is_empty():
		push_error("No tile textures loaded!")


func generate_grid(container: GridContainer, level: int) -> Array:
	grid_container = container
	
	# Clear existing tiles
	for child in grid_container.get_children():
		child.queue_free()
	
	# Get level configuration
	var config = level_configs.get(level, level_configs[1])
	grid_container.columns = config["cols"]
	
	# Calculate optimal tile size (responsive)
	var max_tile_size = 150  # Maximum tile size in pixels
	var grid_width = 1600  # Available grid area width
	var grid_height = 900  # Available grid area height
	
	var tile_width = grid_width / config["cols"]
	var tile_height = grid_height / config["rows"]
	var tile_size = min(tile_width, tile_height, max_tile_size)
	
	# Generate symbol distribution for match-3
	var symbol_ids = _generate_symbol_distribution(config["total"], config["symbol_count"])
	
	# Shuffle the symbol IDs for randomization
	symbol_ids.shuffle()
	
	# Create tiles
	var tiles = []
	for i in range(config["total"]):
		var tile = TILE_SCENE.instantiate()
		tile.custom_minimum_size = Vector2(tile_size, tile_size)
		grid_container.add_child(tile)
		
		var symbol_id = symbol_ids[i]
		var texture = tile_textures[symbol_id % tile_textures.size()]
		tile.setup(texture, symbol_id)
		
		tiles.append(tile)
	
	return tiles

func _generate_symbol_distribution(total_tiles: int, symbol_count: int) -> Array:
	var distribution = []
	
	# IMPORTANT: All tiles MUST be divisible by 3 for match-3 to work!
	if total_tiles % 3 != 0:
		push_error("Invalid grid size! Total tiles (%d) must be divisible by 3 for match-3 gameplay!" % total_tiles)
		# Round down to nearest multiple of 3
		total_tiles = (total_tiles / 3) * 3
	
	# Calculate how many complete sets of 3 we can make
	var sets_of_three = total_tiles / 3
	
	# Use minimum of requested symbols or available sets
	var symbols_to_use = min(symbol_count, sets_of_three)
	
	# Distribute symbols evenly in complete sets of 3
	for i in range(symbols_to_use):
		for j in range(3):
			distribution.append(i)
	
	return distribution
