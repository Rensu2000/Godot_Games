# settings.gd - Global tuning constants for T-Rex Runner
# Autoloaded as "Settings"
extends Node

# Player Physics
const GRAVITY: float = 2200.0  # px/s²
const JUMP_FORCE: float = -850.0  # px/s (negative = up)
const COYOTE_TIME: float = 0.1  # seconds after leaving ground where jump still works
const JUMP_BUFFER_TIME: float = 0.15  # seconds before landing where jump input is stored

# Run Speed
const RUN_SPEED_START: float = 320.0  # px/s
const RUN_SPEED_MAX: float = 1000.0  # px/s
const SPEED_INCREASE_PER_SECOND: float = 2.0  # px/s acceleration

# Spawning
const BASE_SPAWN_INTERVAL: float = 1.5  # seconds
const MIN_SPAWN_INTERVAL: float = 0.5  # seconds (at max difficulty)
const SPAWN_DISTANCE: float = 800.0  # pixels ahead of camera to spawn
const DESPAWN_DISTANCE: float = 200.0  # pixels behind camera to despawn

# Obstacles
const BOMB_GAP_MIN: float = 200.0  # minimum gap between bombs
const BIRD_HEIGHT_LOW: float = 100.0  # low flying bird height from ground
const BIRD_HEIGHT_HIGH: float = 200.0  # high flying bird height from ground
const BIRD_WAVE_AMPLITUDE: float = 30.0  # sine wave amplitude for bird movement
const BIRD_WAVE_SPEED: float = 3.0  # sine wave frequency

# Scoring
const COIN_VALUE: int = 5  # points per coin
const DISTANCE_SCORE_RATE: float = 10.0  # points per second of running

# Difficulty
const DIFFICULTY_INCREASE_INTERVAL: float = 10.0  # seconds between difficulty increases
const SPAWN_RATE_DECREASE: float = 0.1  # seconds to decrease spawn interval per difficulty level

# Ground
const GROUND_Y: float = 600.0  # Y position of ground level

# Pool sizes
const BOMB_POOL_SIZE: int = 10
const BIRD_POOL_SIZE: int = 8
const COIN_POOL_SIZE: int = 15

# Screen shake
const SHAKE_DURATION: float = 0.3
const SHAKE_INTENSITY: float = 10.0

# Tutorial
const TUTORIAL_HINT_DURATION: float = 3.0  # seconds to show each hint
const TUTORIAL_ARROW_BOUNCE: float = 10.0  # pixels for arrow bounce animation

# Combo System
const COMBO_RESET_TIME: float = 3.0  # seconds after last dodge before combo resets
const COMBO_MULTIPLIER: int = 2  # bonus points per combo level

# Near Miss Detection
const NEAR_MISS_DISTANCE: float = 80.0  # pixels from obstacle to trigger "near miss"
const NEAR_MISS_DISPLAY_TIME: float = 1.0  # seconds to show near miss text

# Milestones
const MILESTONE_CELEBRATION_DURATION: float = 2.0  # seconds to show milestone

# Visual Feedback
const COIN_PARTICLE_COUNT: int = 8
const SPEED_LINES_THRESHOLD: float = 600.0  # speed at which speed lines appear
