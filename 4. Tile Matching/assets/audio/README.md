# Audio Assets

This directory contains sound effects and music for the Fruit Matching game.

## Sound Effects Needed (assets/audio/sfx/)

Create or download the following sound effects as `.wav` or `.ogg` files:

### Core Gameplay
- `tile_flip.wav` - Light whoosh sound when tile flips
- `match_success.wav` - Pleasant chime/ding when 3 tiles match
- `match_fail.wav` - Subtle thud when tiles don't match
- `combo.wav` - Escalating tone for combo achievements

### UI Sounds  
- `button_click.wav` - Satisfying click for buttons
- `timer_warning.wav` - Ticking or alert sound when timer < 10s

### Game Events
- `level_complete.wav` - Victory fanfare when level is cleared
- `game_over.wav` - Disappointing (but not harsh) sound for game over

### Power-Ups (Future)
- `powerup_collect.wav` - Sparkly sound when collecting power-up
- `powerup_use.wav` - Unique sound when using power-up

## Temporary Solution

The AudioManager currently uses a fallback beep sound if audio files are not found. This allows the game to run without actual audio files while development continues.

## Where to Get Sounds

Free sound effect resources:
- https://freesound.org/
- https://mixkit.co/free-sound-effects/
- https://www.zapsplat.com/
- https://sonniss.com/gameaudiogdc

## Music (assets/audio/music/)

Background music tracks (optional):
- `menu_theme.ogg` - Calming theme for main menu
- `gameplay_theme.ogg` - Upbeat but not distracting
- `victory_theme.ogg` - Short celebratory track
