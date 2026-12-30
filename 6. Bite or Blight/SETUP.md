# 🎮 Bite or Blight: Basket Edition - Setup Guide

## ✅ Complete Project Overview

This is a **fully functional** Godot 4.3 game ready to run!

### What's Included

All scripts, scenes, and configuration files have been created and are ready to use.

## 📋 Quick Start Checklist

### 1. Open Project in Godot
- Launch **Godot 4.3** (must be version 4.3+)
- Click **"Import"** on the project manager
- Browse to: `c:\Users\Rensu\Documents\GODOT projects\Bite or Blight`
- Select `project.godot`
- Click **"Import & Edit"**

### 2. First Time Setup
The project will open automatically. You'll see:
- **FileSystem dock** (left): All your scenes and scripts
- **Scene tree** (right): The game scene structure
- **Viewport** (center): Game preview

### 3. Run the Game
- Press **F5** (or click Play ▶️ button)
- The game starts immediately!
- **Controls**: A/D or Arrow Keys to move basket

## 🎨 Adding Visual Assets (Optional)

Currently, items appear as colored rectangles:
- 🟢 Green = Healthy
- 🔴 Red = Junk  
- 🟡 Yellow = Shield
- 🟠 Gold = Speed
- 🟧 Orange = Slowdown

### To Add Custom Sprites:

1. **Prepare your images**
   - PNG format recommended (with transparency)
   - Size: 48x48 to 128x128 pixels works well

2. **Import into Godot**
   - Drag images into the appropriate `assets/` folder
   - Godot will auto-import them

3. **Assign to Items**
   - Open `scenes/item.tscn`
   - Select the **Sprite2D** node
   - In Inspector → **Texture** → drag your image

4. **Assign to Basket**
   - Open `scenes/basket.tscn`
   - Select **Sprite2D** node
   - Assign your basket image

5. **Programmatic Assignment** (Advanced)
   - Edit `scripts/item.gd`
   - In `_setup_sprite()` function
   - Use `sprite.texture = load("res://path/to/image.png")`

## 🔧 Script Attachment Reference

| Scene File | Node Path | Script Attached |
|-----------|-----------|-----------------|
| `game.tscn` | Game (root) | `scripts/game.gd` |
| `game.tscn` | PowerupManager | `scripts/powerups.gd` |
| `basket.tscn` | Basket (root) | `scripts/basket.gd` |
| `item.tscn` | Item (root) | `scripts/item.gd` |
| `ui.tscn` | UI (root) | `scripts/ui.gd` |

## 🎯 Testing the Game

### Test Checklist

- [ ] **Movement**: Basket moves left/right with A/D keys
- [ ] **Catching Green Items**: Life increases
- [ ] **Catching Red Items**: Life decreases
- [ ] **Emoji Changes**: Face changes at 33% and 67%
- [ ] **Power-ups Work**: Shield, speed, and slowdown activate
- [ ] **Win Condition**: Reaching 100% shows "YOU WIN"
- [ ] **Lose Condition**: Reaching 0% shows "GAME OVER"
- [ ] **Restart Button**: Restarts the game

### Expected Behavior

1. **Start**: Life bar at 50%, neutral emoji 😐
2. **Collect Green**: +10% life, emoji may get happier  
3. **Collect Red**: -10% life (or shield blocks it)
4. **Yellow Item**: Shield icon appears on basket
5. **Gold Item**: Basket moves faster
6. **Orange Item**: Items fall slower
7. **100% Life**: Win screen appears, game pauses
8. **0% Life**: Game over screen, game pauses

## 📦 File Structure Summary

```
Bite or Blight/
├── project.godot          ✅ Godot configuration
├── icon.svg               ✅ Project icon  
├── README.md              ✅ Full documentation
├── SETUP.md               ✅ This file
│
├── scenes/                ✅ All scene files
│   ├── basket.tscn        - Player basket
│   ├── item.tscn          - Falling item template
│   ├── ui.tscn            - User interface
│   └── game.tscn          - Main scene (entry point)
│
├── scripts/               ✅ All GDScript files
│   ├── basket.gd          - Player controller
│   ├── item.gd            - Item behavior
│   ├── game.gd            - Game manager
│   ├── powerups.gd        - Power-up system
│   └── ui.gd              - UI controller
│
└── assets/                ⚠️ Empty (add your own)
    ├── healthy/           - Healthy food sprites
    ├── junk/              - Junk food sprites
    ├── powerups/          - Power-up sprites
    └── ui/                - UI graphics
```

## 🐛 Common Issues & Solutions

### Issue: "Failed to load scene"
**Solution**: Make sure you opened the project by importing `project.godot`, not just opening a single scene file.

### Issue: Items not visible
**Cause**: Sprites are black rectangles by default.  
**Solution**: This is normal! Items are color-coded. See "Adding Visual Assets" above.

### Issue: Basket doesn't move
**Check**:
1. Game is running (press F5)
2. Using correct keys (A/D or Arrow Keys)
3. Input actions are defined in Project → Project Settings → Input Map

### Issue: Game runs but nothing falls
**Check**:
1. `item_scene` is assigned in `game.tscn`
2. Select Game node → Inspector → check "Item Scene" field
3. Should show: `res://scenes/item.tscn`

### Issue: Console errors about missing nodes
**Solution**: Open each scene in editor and verify node names match the script references (case-sensitive).

## 🎓 Learning Resources

### Understanding the Code

1. **Start with** `scripts/game.gd`
   - Main game loop
   - Item spawning logic
   - Life management

2. **Then read** `scripts/basket.gd`
   - Player input handling
   - Collision detection

3. **Then explore** `scripts/powerups.gd`
   - Timer management
   - Active effect tracking

### Godot 4.3 Specific Features Used

- **Signals**: For event communication
- **@export**: For inspector variables
- **@onready**: For node references
- **Typed GDScript**: `var life: float = 50.0`
- **Timer nodes**: For power-up durations
- **Area2D/CharacterBody2D**: For physics

## 🚀 Next Steps

### Immediate Enhancements
1. Add sprite images (see "Adding Visual Assets")
2. Adjust difficulty in `game.gd`
3. Modify item drop rates

### Advanced Features to Add
- Background music & sound effects
- Particle effects on collection
- Score system with high scores
- Multiple levels
- Main menu screen
- Pause functionality
- Mobile touch controls

## 📞 Support

If you encounter issues:

1. **Check README.md**: Full game documentation
2. **Verify Godot Version**: Must be 4.3 or higher
3. **Console Output**: Check errors in Godot's Output panel
4. **Scene Integrity**: Re-save scenes if nodes are missing

---

## ✨ You're All Set!

**Press F5 and start playing!** 🎮

The game is complete and functional. All you need to do is run it in Godot 4.3.

Good luck and have fun! 🍎🥦🍊
