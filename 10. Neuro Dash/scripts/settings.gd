extends Node
## Global settings and tuning constants for Neuro Dash
## Access via Settings.CONSTANT_NAME from any script

# ============================================
# PLAYER PHYSICS
# ============================================

## Gravity applied to the player (px/s²)
const GRAVITY: float = 2200.0

## Initial jump velocity (negative = up)
const JUMP_VELOCITY: float = -700.0

## Starting run speed (px/s)
const RUN_SPEED_START: float = 300.0

## Maximum run speed cap (px/s)
const RUN_SPEED_MAX: float = 900.0

## Speed increase per second (px/s²)
const SPEED_INCREASE_PER_SECOND: float = 1.0

## Grace period after leaving ground where jump is still allowed (seconds)
const COYOTE_TIME: float = 0.12

## Buffer window for jump input before landing (seconds)
const JUMP_BUFFER_TIME: float = 0.12

# ============================================
# OBSTACLE SPAWNING
# ============================================

## Base interval between obstacle spawns (seconds)
const BASE_SPAWN_INTERVAL: float = 1.2

## Minimum spawn interval (fastest spawning) (seconds)
const MIN_SPAWN_INTERVAL: float = 0.45

## Distance ahead of player to spawn obstacles (px)
const SPAWN_OFFSET: float = 800.0

## Distance behind player to despawn obstacles (px)
const DESPAWN_OFFSET: float = 200.0

## Initial pool size for each obstacle type
const POOL_SIZE_SPIKES: int = 15
const POOL_SIZE_BLOCKS: int = 10
const POOL_SIZE_COINS: int = 20

# ============================================
# SCORING
# ============================================

## Points per coin collected
const COIN_VALUE: int = 10

## Distance score multiplier (points per pixel traveled)
const DISTANCE_MULTIPLIER: float = 0.1

# ============================================
# DIFFICULTY SCALING
# ============================================

## How often to increase difficulty (seconds)
const DIFFICULTY_INTERVAL: float = 10.0

## Spawn interval reduction per difficulty increase (seconds)
const SPAWN_INTERVAL_REDUCTION: float = 0.05

# ============================================
# VISUAL & AUDIO
# ============================================

## Ground Y position (player stands here)
const GROUND_Y: float = 600.0

## Player starting X position
const PLAYER_START_X: float = 200.0

## Parallax scroll speed multiplier
const PARALLAX_SPEED: float = 0.5
