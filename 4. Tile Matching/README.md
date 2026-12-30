# 🎮 Fruit Matching - Brain Training Game

A memory and pattern recognition game built with **Godot 4.3** using **GDScript**. Players must find and match three tiles with the same symbol before time runs out!

---

## 📋 Game Overview

**Fruit Matching** is a brain-training puzzle game where you:
- Flip tiles to reveal hidden symbols
- Find **3 matching tiles** to clear them from the board
- Progress through increasing difficulty levels
- Race against the clock to clear all tiles
- Beat your high score!

---

## ✨ Features

- ✅ **Match-3 Mechanics** - Find 3 matching tiles (not just 2!)
- ✅ **3 Difficulty Levels** - Easy → Medium → Hard
- ✅ **Dynamic Timer** - Time decreases with each level
- ✅ **Score Multipliers** - Higher levels = more points
- ✅ **Random Board Shuffle** - Every game is unique
- ✅ **Persistent High Scores** - Your best score is saved
- ✅ **Pause Functionality** - Take a break anytime
- ✅ **Smooth Animations** - Tile flips and fade-out effects

---

## 🎯 How to Play

### Basic Rules
1. Click on a tile to flip it and reveal the symbol
2. Select **3 tiles** to check for a match
3. If all 3 tiles match → they disappear!
4. If they don't match → they flip back
5. Clear all tiles before time runs out to advance to the next level

### Difficulty Progression

| Level | Grid Size | Timer | Multiplier | Symbols |
|-------|-----------|-------|------------|---------|
| **Easy** | 3×3 (9 tiles) | 60s | x1.0 | 3 |
| **Medium** | 4×5 (20 tiles) | 45s | x1.5 | 6-7 |
| **Hard** | 5×6 (30 tiles) | 30s | x2.0 | 10 |

---

## 🚀 Getting Started

### Prerequisites
- **Godot 4.3** or later
- That's it!

### Installation

1. **Clone or download** this project
2. **Open Godot 4.3**
3. Click **Import** and select the `project.godot` file
4. Click **Import & Edit**
5. Press **F5** or click the **Play** button to run the game!

---

## 📁 Project Structure

```
TileMatching/
├── assets/
│   └── icons/
│       ├── icon_0.svg through icon_9.svg  # Tile symbols
│       └── tile_back.svg                  # Card back design
├── scenes/
│   ├── MainMenu.tscn      # Main menu with high score
│   ├── GameScene.tscn     # Main gameplay scene
│   ├── Tile.tscn          # Reusable tile component
│   ├── GameOver.tscn      # Game over screen
│   └── NextLevel.tscn     # Level transition screen
├── scripts/
│   ├── SaveSystem.gd      # Autoload: Persistent data
│   ├── GameState.gd       # Autoload: Cross-scene state
│   ├── GameManager.gd     # Main game logic
│   ├── GridGenerator.gd   # Grid creation system
│   ├── Tile.gd            # Tile behavior
│   ├── MainMenu.gd        # Main menu logic
│   ├── GameOver.gd        # Game over logic
│   └── NextLevel.gd       # Level transition logic
├── project.godot          # Godot project configuration
└── README.md              # This file!
```

---

## 🎨 Asset Information

This project uses **SVG placeholder assets** for tile symbols:
- **10 colorful geometric shapes** (circle, square, triangle, star, heart, diamond, hexagon, pentagon, octagon, cross)
- **Checkered card back** design

Feel free to replace these with your own artwork! The game loads icons from `assets/icons/icon_0.svg` through `icon_9.svg`.

---

## 💾 Save System

The game automatically saves:
- **High Score** - Your best score across all attempts
- **Highest Level** - Maximum level reached

Save data is stored in `user://savegame.json` (platform-specific location).

### Save File Locations
- **Windows:** `%APPDATA%\Godot\app_userdata\Fruit Matching\`
- **Linux:** `~/.local/share/godot/app_userdata/Fruit Matching/`
- **macOS:** `~/Library/Application Support/Godot/app_userdata/Fruit Matching/`

---

## 🎮 Controls

- **Left Click** - Select/flip tile
- **Pause Button** - Pause the game
- **ESC** - Quit (default Godot behavior)

---

## 🔧 Customization

### Adding New Symbols
1. Create a new SVG file (256×256 recommended)
2. Save it as `assets/icons/icon_X.svg` (where X is the next number)
3. Update `GridGenerator.gd` if you want more than 10 symbols

### Adjusting Difficulty
Edit the `level_settings` dictionary in `GameManager.gd`:
```gdscript
var level_settings = {
    1: {"name": "Easy", "time": 60.0, "multiplier": 1.0, "base_points": 100},
    2: {"name": "Medium", "time": 45.0, "multiplier": 1.5, "base_points": 100},
    3: {"name": "Hard", "time": 30.0, "multiplier": 2.0, "base_points": 100}
}
```

### Changing Grid Sizes
Modify `level_configs` in `GridGenerator.gd`:
```gdscript
var level_configs = {
    1: {"rows": 3, "cols": 3, "total": 9, "symbol_count": 3},
    2: {"rows": 4, "cols": 5, "total": 20, "symbol_count": 6},
    3: {"rows": 5, "cols": 6, "total": 30, "symbol_count": 10}
}
```

---

## 🧠 Game Logic

### Match-3 Algorithm
The game ensures all tiles can be matched by distributing symbols in sets of 3:
- **Level 1:** 9 tiles = 3 symbols × 3 copies
- **Level 2:** 20 tiles = Mixed distribution
- **Level 3:** 30 tiles = 10 symbols × 3 copies

Each game shuffles the symbol positions randomly for replayability.

### Scoring Formula
```
Points = base_points × level_multiplier
```

Example:
- Level 1: 100 × 1.0 = 100 points per match
- Level 2: 100 × 1.5 = 150 points per match
- Level 3: 100 × 2.0 = 200 points per match

---

## 🐛 Known Issues / Future Enhancements

- [ ] Add sound effects and background music
- [ ] Add visual effects for matches
- [ ] Add combo system for consecutive matches
- [ ] Add endless mode
- [ ] Add leaderboard support
- [ ] Mobile touch controls optimization

---

## 📝 License

This project is provided as-is for educational and personal use. Feel free to modify and expand upon it!

---

## 🙏 Credits

- **Game Engine:** Godot 4.3
- **Programming Language:** GDScript
- **Art Assets:** Simple SVG placeholders (replace with your own!)

---

## 📧 Support

If you encounter any issues or have questions about the code:
1. Check the scripts for inline comments
2. Review the Godot 4.3 documentation
3. Open the project in Godot and check the Output console for errors

---

**Have fun matching fruits!** 🎉
