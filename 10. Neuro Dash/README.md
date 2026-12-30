# 🎮 Neuro Dash

A Geometry Dash-inspired 2D endless runner built with Godot 4.3. Test your reflexes as you auto-run through an endless world of obstacles while collecting coins!

## 📋 Features

- **Auto-run mechanics**: Player automatically runs forward with increasing speed
- **Responsive jumping**: Coyote time and jump buffering for forgiving controls
- **Procedural obstacles**: Randomly spawned spikes and blocks in various patterns
- **Collectible coins**: Earn points by collecting golden coins
- **Difficulty scaling**: Game gets harder over time (faster spawns, higher speed)
- **Score system**: Points from distance traveled + coins collected
- **High score persistence**: Best scores saved locally
- **Full UI**: Main menu, pause menu, and game over screens

## 🎯 How to Play

### Controls

| Action      | Keys                                    |
| ----------- | --------------------------------------- |
| **Jump**    | Space, W, Up Arrow, or Left Mouse Click |
| **Pause**   | Escape or P                             |
| **Restart** | R (when game over)                      |

### Objective

- Avoid red triangular spikes (instant death)
- Avoid orange square blocks (instant death)
- Collect golden coins for bonus points
- Survive as long as possible!

## 🚀 Running the Game

1. Open Godot 4.3
2. Import this project folder
3. Press F5 or click the Play button

## 📁 Project Structure

```
/scenes
  ├── main_menu.tscn     # Title screen
  ├── game.tscn          # Main gameplay scene
  ├── player.tscn        # Player character
  ├── spike.tscn         # Spike obstacle
  ├── block.tscn         # Block obstacle
  ├── coin.tscn          # Collectible coin
  ├── obstacle_spawner.tscn
  ├── obstacle_pool.tscn
  ├── hud.tscn           # In-game UI
  ├── pause_menu.tscn
  └── game_over.tscn

/scripts
  ├── settings.gd        # ⚙️ TUNING CONSTANTS HERE
  ├── save_manager.gd    # High score persistence
  ├── game.gd            # Game state management
  ├── player.gd          # Player movement & collision
  ├── obstacle.gd        # Obstacle behavior
  ├── coin.gd            # Coin collection
  ├── pool.gd            # Object pooling
  ├── obstacle_spawner.gd
  ├── hud.gd
  ├── main_menu.gd
  ├── pause_menu.gd
  └── game_over.gd

/assets
  └── sprites/           # Game graphics
```

## ⚙️ Tuning Constants

All game balance values are in `scripts/settings.gd`. Key values to adjust:

### Player Physics

```gdscript
GRAVITY = 2200.0          # Gravity strength (px/s²)
JUMP_VELOCITY = -700.0    # Jump power (negative = up)
RUN_SPEED_START = 300.0   # Initial run speed (px/s)
RUN_SPEED_MAX = 900.0     # Maximum run speed cap
COYOTE_TIME = 0.12        # Grace period after leaving ground
JUMP_BUFFER_TIME = 0.12   # Input buffer before landing
```

### Difficulty

```gdscript
BASE_SPAWN_INTERVAL = 1.2   # Starting spawn rate (seconds)
MIN_SPAWN_INTERVAL = 0.45   # Fastest spawn rate
SPEED_INCREASE_PER_SECOND = 1.0  # Speed ramp
```

### Scoring

```gdscript
COIN_VALUE = 10           # Points per coin
DISTANCE_MULTIPLIER = 0.1 # Points per pixel traveled
```

## 🎨 Customization

### Adding New Obstacle Patterns

Edit `scripts/obstacle_spawner.gd` and add new patterns in the `Pattern` enum and corresponding spawn methods.

### Changing Visuals

Replace images in `assets/sprites/` with your own graphics:

- `player.png` - 32x32 player sprite
- `spike.png` - 32x32 spike obstacle
- `block.png` - 48x48 block obstacle
- `coin.png` - 24x24 coin collectible
- `ground.png` - Ground texture

### Adding Sound Effects

Add audio files to `assets/sfx/` and assign them to:

- `Player/JumpSound` - Jump sound effect
- `Player/HitSound` - Death sound effect
- `Game/BGMusic` - Background music loop

## 📜 License

This project is provided as-is for educational purposes.

---

Made with ❤️ and Godot 4.3
