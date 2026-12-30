# 🎮 Disaster Catch

A fast-paced whack-a-mole style game built with Godot 4.3 where players tap disaster preparedness items before they disappear!

## 📖 Overview

**Disaster Catch** is a reaction-based game where disaster preparedness items randomly appear on a 2×3 grid of tiles. Players must quickly tap the items to score points. Missing an item costs a life, and the game ends when all 5 lives are lost.

## 🎯 Game Features

- **6 Tappable Tiles** arranged in a 2×3 grid
- **Random Item Spawning** every 0.7-1.5 seconds
- **6 Disaster Items**: Flashlight, Batteries, Clothes, First Aid Kit, Water, Food
- **Life System**: Start with 5 lives
- **Score Tracking**: Current score and persistent high score
- **Game Over Screen**: Shows final score and high score with restart option
- **Smooth Animations**: Pop-in/pop-out effects with tweening

## 🚀 How to Run the Game

### Requirements
- **Godot 4.3** or later

### Steps
1. Open Godot 4.3
2. Click "Import" on the project manager
3. Navigate to this project folder and select `project.godot`
4. Click "Import & Edit"
5. Press **F5** or click the "Play" button to run the game

## 🎮 How to Play

1. **Objective**: Tap disaster preparedness items as they appear on the tiles
2. **Controls**: Click/tap on items with your mouse or touchscreen
3. **Scoring**: Each item tapped = +10 points
4. **Lives**: Missing an item (letting it disappear) = -1 life
5. **Game Over**: When you run out of lives, your high score is saved
6. **Restart**: Click "Play Again" on the game over screen

## 📁 Project Structure

```
DisasterCatch/
├── project.godot              # Godot project configuration
├── icon.svg                   # Project icon
│
├── scenes/                    # All game scenes
│   ├── Game.tscn             # Main game scene (entry point)
│   ├── Tile.tscn             # Individual tile component
│   └── GameOver.tscn         # Game over screen
│
├── scripts/                   # All GDScript files
│   ├── SaveSystem.gd         # Autoload singleton for save/load
│   ├── Game.gd               # Main game controller
│   ├── Tile.gd               # Tile behavior and input
│   └── GameOver.gd           # Game over screen logic
│
├── assets/                    # Game assets
│   └── items/                # Item icons and textures
│       ├── flashlight.png
│       ├── batteries.svg
│       ├── clothes.png
│       ├── firstaid.png
│       ├── water.svg
│       ├── food.png
│       ├── tile_bg.png
│       └── heart.svg
│
└── README.md                  # This file
```

## 🔧 Customization Guide

### Modify Item Spawn Rate
Edit `Game.gd`, line where `spawn_timer.start()` is called:
```gdscript
# Current: spawn every 0.7-1.5 seconds
spawn_timer.start(randf_range(0.7, 1.5))

# Make faster: 0.4-1.0 seconds
spawn_timer.start(randf_range(0.4, 1.0))

# Make slower: 1.0-2.5 seconds
spawn_timer.start(randf_range(1.0, 2.5))
```

### Change Item Visibility Duration
Edit `Tile.gd` in the `show_item()` function:
```gdscript
# Current: items stay 1.2-2.0 seconds
hide_timer.start(randf_range(1.2, 2.0))

# Make easier (longer): 2.0-3.0 seconds
hide_timer.start(randf_range(2.0, 3.0))

# Make harder (shorter): 0.8-1.2 seconds
hide_timer.start(randf_range(0.8, 1.2))
```

### Adjust Starting Lives
Edit `Game.gd`:
```gdscript
var lives: int = 5  # Change to any number (e.g., 3 or 10)
```

### Change Points Per Item
Edit `Game.gd` in `_on_item_tapped()`:
```gdscript
update_score(10)  # Change 10 to any value
```

### Add New Items
1. Add a new icon to `assets/items/` (e.g., `radio.png`)
2. Edit `Game.gd` and add to the `item_types` array:
```gdscript
var item_types = ["flashlight", "batteries", "clothes", "firstaid", "water", "food", "radio"]
```

### Replace Graphics
Simply replace any PNG/SVG file in `assets/items/` with your own artwork. Make sure to keep the same filename or update the references in `item_types` array.

## 💾 Save System

The game uses Godot's `FileAccess` API to save the high score:
- **Save Location**: `user://disaster_catch_save.dat`
- **What's Saved**: High score only
- **When**: Automatically when game ends

On Windows, the save file is located at:
```
C:\Users\[YourName]\AppData\Roaming\Godot\app_userdata\Disaster Catch\
```

## 🎨 Assets

This project includes:
- **4 AI-generated PNG icons**: flashlight, clothes, first aid kit, food
- **3 SVG placeholders**: batteries, water bottle, heart
- **1 tile background texture**: AI-generated

All assets are placeholder graphics and can be easily replaced with your own artwork.

## 🧩 Key Systems

### SaveSystem (Autoload Singleton)
- Handles persistent storage of high score
- Automatically loads on game startup
- Saves when player achieves new high score

### Tile System
- Each tile is an independent scene instance
- Emits signals when items are tapped or missed
- Handles its own animations and timers

### Signal Flow
```
Tile.item_tapped → Game._on_item_tapped() → Update score
Tile.item_missed → Game._on_item_missed() → Decrease life → Check game over
```

## 🐛 Troubleshooting

**Problem**: Items don't show up
- **Solution**: Check that PNG files exist in `assets/items/` and are properly imported

**Problem**: High score doesn't save
- **Solution**: Make sure SaveSystem is configured as autoload in Project Settings

**Problem**: Clicks don't register
- **Solution**: Ensure Tile.tscn has `mouse_filter` set to allow input

**Problem**: Scene won't load
- **Solution**: Open Godot and let it reimport all assets, then try again

## 🚀 Next Steps & Enhancements

Here are some ideas to extend the game:

1. **Sound Effects**: Add tap sounds, miss sounds, and background music
2. **Power-ups**: Add special items that give bonus points or extra lives
3. **Difficulty Levels**: Increase spawn rate as score increases
4. **Combo System**: Award bonus points for consecutive taps
5. **Visual Effects**: Add particle effects when tapping items
6. **Mobile Export**: Export for Android/iOS with touch controls
7. **Leaderboard**: Add online leaderboard with Godot multiplayer
8. **Tutorial**: Add a simple tutorial for first-time players
9. **Better Graphics**: Replace placeholder assets with professional artwork
10. **Item Categories**: Different items worth different points

## 📝 License

This project is provided as-is for educational purposes. Feel free to modify and use it for your own projects!

## ✨ Credits

**Created with**: Godot 4.3
**Language**: GDScript
**Template**: Disaster Catch - Whack-a-Mole style game

---

**Enjoy the game! Stay prepared! 🔦💧🏥**
