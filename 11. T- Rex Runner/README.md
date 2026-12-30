# T-Rex Runner: Desert Dash

A 2D endless runner game built with Godot 4.3 where you control a T-Rex navigating through a desert filled with obstacles.

## 🎮 How to Play

1. Open the project in **Godot 4.3**
2. Run the game (F5)
3. Press **Space/Up/W** to jump over bombs
4. Press **Down/S** to duck under birds
5. Collect coins for bonus points
6. Survive as long as possible!

## 🕹️ Controls

| Action              | Keys               |
| ------------------- | ------------------ |
| Jump                | Space, Up Arrow, W |
| Duck                | Down Arrow, S      |
| Pause               | Escape, P          |
| Restart (Game Over) | R, Space           |

## 📁 Project Structure

```
/scenes
  main_menu.tscn    - Main menu with start/quit buttons
  game.tscn         - Main game scene with all components
  player_trex.tscn  - Player character
  bomb.tscn         - Ground bomb obstacle
  bird.tscn         - Flying bird obstacle
  coin.tscn         - Collectible coin
  obstacle_spawner.tscn - Spawns obstacles dynamically
  pool.tscn         - Object pooling system
  hud.tscn          - In-game HUD
  pause_menu.tscn   - Pause menu
  game_over.tscn    - Game over screen

/scripts
  settings.gd       - Global tuning constants (autoload)
  save_manager.gd   - High score persistence (autoload)
  player_trex.gd    - Player movement and collision
  bomb.gd           - Bomb behavior
  bird.gd           - Bird with sine wave movement
  coin.gd           - Coin collection
  obstacle_spawner.gd - Spawn patterns and difficulty
  pool.gd           - Object pooling
  game.gd           - Main game logic
  hud.gd            - HUD display
  main_menu.gd      - Menu navigation
  pause_menu.gd     - Pause handling
  game_over.gd      - Game over handling

/assets
  sprites/          - SVG placeholder sprites
  sfx/              - Sound effects (add your own)
  fonts/            - Custom fonts (add your own)
```

## ⚙️ Tuning Constants

Edit `scripts/settings.gd` to adjust gameplay:

```gdscript
# Player Physics
const GRAVITY = 2200.0        # Falling speed
const JUMP_FORCE = -850.0     # Jump power

# Run Speed
const RUN_SPEED_START = 320.0 # Starting speed
const RUN_SPEED_MAX = 1000.0  # Maximum speed

# Spawning
const BASE_SPAWN_INTERVAL = 1.5  # seconds
const MIN_SPAWN_INTERVAL = 0.5   # at max difficulty

# Scoring
const COIN_VALUE = 5          # Points per coin
const DISTANCE_SCORE_RATE = 10.0  # Points per second
```

## 🎨 Adding Custom Assets

### Sprites

Replace the SVG files in `assets/sprites/` with your own PNG/SVG files:

- `trex.svg` - T-Rex character (~100x120 px)
- `bomb.svg` - Bomb obstacle (~64x64 px)
- `bird.svg` - Flying bird (~80x50 px)
- `coin.svg` - Collectible coin (~40x40 px)

### Sound Effects

Add audio files to `assets/sfx/`:

- `jump.wav` - Jump sound
- `coin.wav` - Coin collect sound
- `hit.wav` - Collision sound
- `death.wav` - Game over sound

### Music

Add background music as `assets/music/bg_loop.ogg`

## 📊 Features

- ✅ Endless auto-running gameplay
- ✅ Two obstacle types (bombs and birds)
- ✅ Coin collection system
- ✅ Progressive difficulty scaling
- ✅ High score persistence
- ✅ Object pooling for performance
- ✅ Screen shake on death
- ✅ Parallax scrolling background
- ✅ Pause/Resume functionality
- ✅ Game Over with retry option

## 🔧 Known Issues / TODO

- [ ] Add animated sprites for T-Rex run/jump cycles
- [ ] Add particle effects for coin collection
- [ ] Add actual sound effects
- [ ] Add background music
- [ ] Improve visual polish with proper art assets

## 📝 License

This project is provided as-is for educational purposes. Feel free to modify and use it for your own projects!
