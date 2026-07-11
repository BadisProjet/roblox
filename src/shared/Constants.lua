--!strict
--[[
	Splash & Dash — Constantes globales
]]

local Constants = {}

-- Stages
Constants.STAGES = {
	"Ascension",
	"Queue",
	"AerialMaze",
	"Summit",
	"Slide",
}

Constants.STAGE_ORDER = {
	Ascension = 1,
	Queue = 2,
	AerialMaze = 3,
	Summit = 4,
	Slide = 5,
}

-- Gameplay
Constants.QUEUE_WAIT_SECONDS = 180
Constants.VIP_QUEUE_WAIT_SECONDS = 30
Constants.STUDIO_QUEUE_WAIT_SECONDS = 15
Constants.FALL_SEVERITY_THRESHOLD = 0.35
Constants.RESPAWN_DELAY = 2.5
Constants.MIN_TIME_FOR_SKIP_POPUP = 30
Constants.SKIP_OFFER_DURATION = 10
Constants.SKIP_BASE_PRICE_DISPLAY = 49
Constants.SKIP_PRICE_INCREMENT = 10
Constants.SKIP_PRICE_MAX_BONUS = 30

-- Social stress
Constants.WALL_OF_SHAME_SIZE = 10
Constants.RAGE_STREAK_THRESHOLD = 5
Constants.RAGE_PACK_DISCOUNT = 20
Constants.RAGE_PACK_DURATION = 15
Constants.LUCK_BOOST_DURATION = 60
Constants.FOG_DURATION = 15
Constants.EGO_SHIELD_DURATION = 30
Constants.WOBBLE_AMPLITUDE = 0.08

-- Physics
Constants.ASCENSION_FRICTION = 0.15
Constants.NORMAL_FRICTION = 0.3
Constants.OIL_FRICTION = 0.05
Constants.OIL_DURATION = 10
Constants.ANTI_GRAVITY_JUMP_MULTIPLIER = 1.5
Constants.BASE_JUMP_POWER = 50

-- Troll
Constants.TASER_DURATION = 3
Constants.PUSH_FORCE = 80
Constants.PUSH_FORCE_GLOVE = 160
Constants.PUSH_COOLDOWN_FREE = 300
Constants.MAX_PRODUCTS_PER_MINUTE = 3

-- Rewards
Constants.SLIDE_COIN_REWARD = 250
Constants.SLIDE_COIN_REWARD_VIP = 500

-- Ragdoll
Constants.RAGDOLL_MIN_FALL_HEIGHT = 20

-- Tags (CollectionService)
Constants.TAG_CHECKPOINT = "Checkpoint"
Constants.TAG_KILL_ZONE = "KillZone"
Constants.TAG_STAGE_BOUNDARY = "StageBoundary"
Constants.TAG_OIL_SURFACE = "OilSurface"
Constants.TAG_MOVING_PLATFORM = "MovingPlatform"
Constants.TAG_VIP_GATE = "VIPGate"
Constants.TAG_SLIDE_TRIGGER = "SlideTrigger"
Constants.TAG_WOBBLE_PLATFORM = "WobblePlatform"

-- DataStore
Constants.DATASTORE_NAME = "SplashAndDash_PlayerData_v1"
Constants.DATASTORE_SCOPE = "Live"

-- Remote folder name
Constants.REMOTES_FOLDER = "Remotes"

return Constants
