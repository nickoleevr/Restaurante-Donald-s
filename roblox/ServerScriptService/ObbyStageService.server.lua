local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

Players.RespawnTime = Config.RESPAWN_TIME

local stageStore = DataStoreService:GetDataStore(Config.STAGE_DATASTORE)
local checkpointsByStage = {}

local function getStageFromPart(part)
	local stageAttribute = part:GetAttribute("Stage")
	if typeof(stageAttribute) == "number" then
		return stageAttribute
	end
	local stageFromName = tonumber(string.match(part.Name, "%d+"))
	if stageFromName then
		return stageFromName
	end
	return nil
end

local function saveStage(player, stage)
	task.spawn(function()
		local success, err = pcall(function()
			stageStore:SetAsync(player.UserId, stage)
		end)
		if not success then
			warn("Failed to save stage for player", player.UserId, err)
		end
	end)
end

local function setStage(player, stage)
	local currentStage = player:GetAttribute("Stage") or 0
	if stage <= currentStage then
		return
	end

	player:SetAttribute("Stage", stage)
	local leaderstats = player:FindFirstChild("leaderstats")
	local stageValue = leaderstats and leaderstats:FindFirstChild("Stage")
	if stageValue then
		stageValue.Value = stage
	end
	saveStage(player, stage)
end

local function registerCheckpoint(part)
	if not part:IsA("BasePart") then
		return
	end
	if part:GetAttribute("CheckpointHooked") then
		return
	end

	local stage = getStageFromPart(part)
	if not stage then
		warn("Checkpoint missing Stage attribute:", part:GetFullName())
		return
	end

	part:SetAttribute("CheckpointHooked", true)
	checkpointsByStage[stage] = part

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		setStage(player, stage)
	end)
end

local function connectCheckpointFolder(folder)
	for _, inst in ipairs(folder:GetDescendants()) do
		if inst:IsA("BasePart") then
			registerCheckpoint(inst)
		end
	end
	folder.DescendantAdded:Connect(function(inst)
		if inst:IsA("BasePart") then
			registerCheckpoint(inst)
		end
	end)
end

local function watchCheckpointFolder()
	local folder = workspace:FindFirstChild(Config.CHECKPOINT_FOLDER)
	if folder then
		connectCheckpointFolder(folder)
	end
	workspace.ChildAdded:Connect(function(child)
		if child.Name == Config.CHECKPOINT_FOLDER then
			connectCheckpointFolder(child)
		end
	end)
end

local function connectKillPart(part)
	if not part:IsA("BasePart") then
		return
	end
	if part:GetAttribute("KillHooked") then
		return
	end
	part:SetAttribute("KillHooked", true)
	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid.Health = 0
		end
	end)
end

local function connectKillFolder(folder)
	for _, inst in ipairs(folder:GetDescendants()) do
		if inst:IsA("BasePart") then
			connectKillPart(inst)
		end
	end
	folder.DescendantAdded:Connect(function(inst)
		if inst:IsA("BasePart") then
			connectKillPart(inst)
		end
	end)
end

local function watchKillFolder()
	local folder = workspace:FindFirstChild(Config.KILLPARTS_FOLDER)
	if folder then
		connectKillFolder(folder)
	end
	workspace.ChildAdded:Connect(function(child)
		if child.Name == Config.KILLPARTS_FOLDER then
			connectKillFolder(child)
		end
	end)
end

local function getCheckpointForStage(stage)
	local checkpoint = checkpointsByStage[stage]
	if checkpoint and checkpoint:IsDescendantOf(workspace) then
		return checkpoint
	end
	return nil
end

local function moveCharacterToStage(player, character)
	local stage = player:GetAttribute("Stage") or Config.DEFAULT_STAGE
	local checkpoint = getCheckpointForStage(stage)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not root then
		return
	end

	local offset = Config.RESPAWN_OFFSET
	if checkpoint then
		character:PivotTo(checkpoint.CFrame * CFrame.new(offset))
		return
	end

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		character:PivotTo(spawn.CFrame * CFrame.new(offset))
	end
end

local function setupPlayer(player)
	local stage = Config.DEFAULT_STAGE
	local success, result = pcall(function()
		return stageStore:GetAsync(player.UserId)
	end)
	if success and type(result) == "number" then
		stage = result
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local stageValue = Instance.new("IntValue")
	stageValue.Name = "Stage"
	stageValue.Value = stage
	stageValue.Parent = leaderstats

	player:SetAttribute("Stage", stage)

	player.CharacterAdded:Connect(function(character)
		task.defer(function()
			moveCharacterToStage(player, character)
		end)
	end)

	if player.Character then
		task.defer(function()
			moveCharacterToStage(player, player.Character)
		end)
	end
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(player)
	local stage = player:GetAttribute("Stage")
	if type(stage) == "number" then
		saveStage(player, stage)
	end
end)

for _, checkpoint in ipairs(CollectionService:GetTagged("Checkpoint")) do
	registerCheckpoint(checkpoint)
end
CollectionService:GetInstanceAddedSignal("Checkpoint"):Connect(registerCheckpoint)

for _, part in ipairs(CollectionService:GetTagged("KillPart")) do
	connectKillPart(part)
end
CollectionService:GetInstanceAddedSignal("KillPart"):Connect(connectKillPart)

watchCheckpointFolder()
watchKillFolder()
