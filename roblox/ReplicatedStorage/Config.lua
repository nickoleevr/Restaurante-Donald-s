local Config = {
	GAME_NAME = "Donald's Obby Parkour",
	REVIVE_PRODUCT_ID = 0, -- set your Developer Product id
	REVIVE_PRICE_ROBUX = 25,
	STAGE_DATASTORE = "DonaldsObbyStage_v1",
	DEFAULT_STAGE = 1,
	RESPAWN_OFFSET = Vector3.new(0, 5, 0),
	RESPAWN_TIME = 5,
	CHECKPOINT_FOLDER = "Checkpoints",
	KILLPARTS_FOLDER = "KillParts",
	MOVING_DEFAULT_OFFSET = Vector3.new(0, 8, 0),
	MOVING_DEFAULT_TIME = 3,
	MOVING_DEFAULT_WAIT = 0.5,
	DISAPPEAR_DELAY = 0.4,
	RESPAWN_DELAY = 2.0,
	CONVEYOR_SPEED = 16,
	SLIPPERY_FRICTION = 0.05,
}

return Config
