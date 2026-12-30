# Patintero Dash

A 2D grid-based avoidance game inspired by the classic Filipino street game "Patintero."

## Game Description

Navigate your player across a dangerous court while avoiding moving taggers. Time your movements carefully to reach the top of the grid without getting caught!

## Features

- **Grid-Based Movement**: Smooth cell-by-cell movement with tween animations
- **Progressive Difficulty**: 5+ levels with increasing tagger count and speed
- **Lives System**: 3 lives to complete each level
- **Multiple Tagger Types**: Horizontal and vertical patrol patterns
- **Visual Feedback**: Red screen flash when tagged
- **Complete Game Loop**: Main menu, gameplay, level complete, and game over screens

## How to Play

### Controls

- **Arrow Keys** or **WASD** to move
- Move one grid cell at a time (up, down, left, right)

### Objective

- Start at the bottom of the court
- Navigate to the top row without touching any taggers
- Complete progressively harder levels

### Game Over

- You have 3 lives
- Getting tagged by a tagger costs 1 life
- Lose all lives = Game Over
- Reach the top = Level Complete!

## Level Progression

1. **Level 1**: 3 horizontal taggers, slow speed (60)
2. **Level 2**: 4 horizontal taggers, medium speed (80)
3. **Level 3**: Mixed horizontal + vertical taggers, fast speed (100)
4. **Level 4**: 5 taggers, faster speed (120)
5. **Level 5+**: 6 taggers, very fast speed (140)

## Project Structure

```
14. Patintero Dash (Sierra) - 1k/
├── project.godot           # Main project configuration
├── icon.svg               # Game icon
├── scenes/
│   ├── main_menu.tscn     # Main menu scene
│   ├── game_scene.tscn    # Main gameplay scene
│   ├── tagger.tscn        # Tagger character template
│   ├── level_complete.tscn # Level complete overlay
│   └── game_over.tscn     # Game over overlay
├── scripts/
│   ├── player.gd          # Player movement and collision
│   ├── tagger.gd          # Tagger patrol behavior
│   ├── level_manager.gd   # Level configuration and spawning
│   ├── game_manager.gd    # Game state and HUD management
│   ├── main_menu.gd       # Main menu logic
│   ├── level_complete.gd  # Level complete screen
│   └── game_over.gd       # Game over screen
└── assets/
    ├── sprites/
    │   ├── player.png
    │   ├── tagger.png
    │   ├── court_background.png
    │   └── title_logo.png
    └── sfx/
        └── README_AUDIO.txt  # Audio placeholder instructions
```

## Technical Details

- **Engine**: Godot 4.3
- **Language**: GDScript
- **Resolution**: 1152x648 (2:1 aspect ratio)
- **Grid**: 9 columns × 7 rows
- **Cell Size**: 64×64 pixels
- **Movement**: Tween-based smooth transitions (0.2s duration)

## Getting Started

1. Open the project in **Godot 4.3** or later
2. Press **F5** to run the project
3. Click "START GAME" on the main menu
4. Use arrow keys or WASD to navigate
5. Avoid taggers and reach the top!

## Adding Audio (Optional)

Audio placeholder text files are provided in `assets/sfx/`. To add sound effects:

1. Download free sound effects from:

   - [freesound.org](https://freesound.org)
   - [OpenGameArt.org](https://opengameart.org)
   - [Kenney.nl](https://kenney.nl)

2. Recommended sounds:

   - **Tag Sound**: Short impact/hit sound
   - **Step Sound**: Soft footstep
   - **Success Sound**: Victory chime
   - **Background Music**: Upbeat Filipino-inspired loop

3. Import sounds (.ogg or .wav) into Godot
4. Add AudioStreamPlayer nodes in GameManager
5. Connect to appropriate game events

## Customization Tips

### Adjust Difficulty

Edit `scripts/level_manager.gd` to modify:

- Tagger positions
- Movement speeds
- Number of taggers per level
- Grid boundaries

### Change Grid Size

Edit in `scripts/player.gd` and `scripts/tagger.gd`:

```gdscript
const GRID_SIZE = 64        # Cell size in pixels
const GRID_WIDTH = 9        # Number of columns
const GRID_HEIGHT = 7       # Number of rows
```

### Modify Lives

Edit in `scripts/game_manager.gd`:

```gdscript
var max_lives = 3  # Change to desired number
```

## Credits

- **Game Concept**: Inspired by the traditional Filipino game Patintero
- **Development**: Created with Godot 4.3
- **Assets**: AI-generated sprites included

## License

This is a sample project created for educational purposes. Feel free to modify and expand!

---

**Enjoy playing Patintero Dash!** 🎮
