# 🎮 Bite or Blight: Basket Edition

A 2D educational catching game built with Godot 4.3 where players catch healthy foods and avoid junk foods to maintain their health.

## 🎯 Game Objective

- **Start**: Life begins at 50%
- **Win**: Reach 100% health
- **Lose**: Health drops to 0%

## 🕹️ Controls

- **A** or **Left Arrow**: Move basket left
- **D** or **Right Arrow**: Move basket right

## 📦 Item Types

### Healthy Foods (+10% Life)
- Green colored items
- Examples: Apple, Broccoli, Orange

### Junk Foods (-10% Life)
- Red colored items
- Examples: Burger, Fries, Soda
- Can be blocked by shield power-up

### Power-Ups (5-10 second duration)

1. **🍎 Apple Shield** (Yellow)
   - Blocks the next junk food hit
   - Shows shield indicator on basket

2. **🍌 Banana Speed Boost** (Gold)
   - Doubles basket movement speed temporarily

3. **🥕 Carrot Slowdown** (Orange)
   - Slows down all falling items

## 📊 Life System

The game displays your current health with emoji feedback:

- **😊 Happy** (67%-100%): Great job!
- **😐 Neutral** (34%-66%): Keep going!
- **😢 Sad** (0%-33%): Critical! Watch out!

## 📁 Project Structure

```
Bite or Blight/
├── project.godot          # Main project configuration
├── icon.svg               # Project icon
├── scenes/
│   ├── basket.tscn        # Player basket scene
│   ├── item.tscn          # Falling item template
│   ├── ui.tscn            # UI overlay
│   └── game.tscn          # Main game scene (ENTRY POINT)
├── scripts/
│   ├── basket.gd          # Player movement & collection
│   ├── item.gd            # Item behavior & types
│   ├── game.gd            # Game controller & spawning
│   ├── powerups.gd        # Power-up system manager
│   └── ui.gd              # UI controller
└── assets/
    ├── healthy/           # Healthy food sprites (add your own)
    ├── junk/              # Junk food sprites (add your own)
    ├── powerups/          # Power-up sprites (add your own)
    └── ui/                # UI graphics (add your own)
```

## 🚀 How to Run

1. **Open in Godot 4.3**
   - Launch Godot 4.3
   - Click "Import"
   - Navigate to the project folder
   - Select `project.godot`

2. **Play the Game**
   - Press F5 or click the Play button
   - The game will start immediately in `game.tscn`

## 🎨 Customization Guide

### Adding Custom Sprites

The game currently uses colored rectangles as placeholders. To add custom sprites:

1. **Add your sprite images** to the appropriate asset folders:
   - `assets/healthy/` - for healthy foods
   - `assets/junk/` - for junk foods
   - `assets/powerups/` - for power-up items
   - `assets/ui/` - for UI elements

2. **Assign sprites in Godot Editor**:
   - Open `scenes/item.tscn`
   - Select the "Sprite2D" node
   - In the Inspector, set the "Texture" property to your desired image
   - For basket: Open `scenes/basket.tscn` and do the same

3. **Modify `item.gd`** (optional):
   - Remove or comment out the `_setup_sprite()` function's `modulate` lines
   - Load textures programmatically if desired

### Adjusting Difficulty

Edit values in `scripts/game.gd`:

```gdscript
@export var initial_spawn_interval: float = 1.5  # Seconds between spawns
@export var min_spawn_interval: float = 0.5      # Fastest spawn rate
@export var spawn_interval_decrease: float = 0.01 # Acceleration rate
```

### Modifying Item Drop Rates

In `game.gd`, adjust the `item_weights` dictionary:

```gdscript
var item_weights = {
    Item.ItemType.HEALTHY: 50,          # 50% chance
    Item.ItemType.JUNK: 30,             # 30% chance
    Item.ItemType.POWERUP_APPLE: 7,     # 7% chance
    Item.ItemType.POWERUP_BANANA: 7,    # 7% chance
    Item.ItemType.POWERUP_CARROT: 6     # 6% chance
}
```

### Changing Life Values

In `game.gd` and related scripts:

```gdscript
var current_life: float = 50.0          # Starting life (0-100)
# In _on_item_collected():
current_life += 10.0  # Healthy food bonus
current_life -= 10.0  # Junk food penalty
```

## 🎮 Node Structure Reference

### game.tscn
```
Game (Node2D) [game.gd]
├── Camera2D
├── Basket (CharacterBody2D) [basket.gd]
├── UI (CanvasLayer) [ui.gd]
├── PowerupManager (Node) [powerups.gd]
└── SpawnTimer (Timer)
```

### basket.tscn
```
Basket (CharacterBody2D) [basket.gd]
├── Sprite2D
├── CollisionShape2D
└── ShieldIndicator (Sprite2D)
```

### item.tscn
```
Item (Area2D) [item.gd]
├── Sprite2D
└── CollisionShape2D
```

### ui.tscn
```
UI (CanvasLayer) [ui.gd]
├── MarginContainer
│   └── VBoxContainer
│       ├── HBoxContainer
│       │   ├── EmojiLabel (😊/😐/😢)
│       │   └── LifePercentLabel
│       ├── LifeBar (ProgressBar)
│       └── PowerUpTimers
│           ├── ShieldTimer
│           ├── SpeedTimer
│           └── SlowdownTimer
└── GameOverPanel
    └── VBoxContainer
        ├── Label
        └── RestartButton
```

## 🔧 Technical Details

- **Engine**: Godot 4.3
- **Language**: GDScript
- **Resolution**: 1920x1080 (windowed fullscreen)
- **Physics**: Frame-independent using `delta`
- **Signals**: Used for communication between nodes
- **Collision**: Area2D for items, CharacterBody2D for basket

## 🐛 Troubleshooting

### Items not spawning?
- Ensure `item_scene` is assigned in `game.tscn` Inspector
- Check that the Item scene path is correct

### Basket not moving?
- Verify input mappings in Project Settings > Input Map
- Check that `move_left` and `move_right` actions exist

### UI not updating?
- Ensure UI references are properly set in `ui.tscn`
- Check that signals are connected in `game.gd`

## 📝 Features Implemented

- [✓] Player basket with keyboard controls (A/D, Arrow Keys)
- [✓] Falling items with 5 types (Healthy, Junk, 3 Power-ups)
- [✓] Life system (0-100%, starts at 50%)
- [✓] Emoji-based feedback (Happy, Neutral, Sad)
- [✓] Three power-ups with random 5-10s duration:
  - Apple Shield (blocks junk food)
  - Banana Speed Boost (2x movement speed)
  - Carrot Slowdown (0.5x fall speed)
- [✓] Win condition (100% life)
- [✓] Lose condition (0% life)
- [✓] Difficulty scaling (spawn rate increases over time)
- [✓] Power-up timer display
- [✓] Game over screen with restart
- [✓] Modular, well-commented code
- [✓] Godot 4.3 compatible syntax

## 🎓 Educational Value

This game teaches:
- **Healthy eating habits**: Distinguishing nutritious foods from junk food
- **Consequences**: Visual feedback on health choices
- **Reaction time**: Quick decision-making
- **Resource management**: Strategic use of power-ups

## 📄 License

This project is provided as-is for educational purposes. Feel free to modify and expand!

## 🚧 Future Enhancement Ideas

- Add sound effects and background music
- Create multiple levels with different item sets
- Implement a scoring system
- Add more power-up types (healing, magnet, etc.)
- Create a main menu
- Add particle effects for collections
- Implement difficulty modes (Easy, Medium, Hard)
- Add touch controls for mobile
- Create an endless mode

---

**Created with ❤️ using Godot 4.3**

Enjoy the game and stay healthy! 🍎🥦🍊
