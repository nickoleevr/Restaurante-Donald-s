local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local function setupMovingPlatform(part)
	if not part:IsA("BasePart") or part:GetAttribute("MovingHooked") then
		return
	end
	part:SetAttribute("MovingHooked", true)
	part.Anchored = true

	local offset = part:GetAttribute("MoveOffset")
	if typeof(offset) ~= "Vector3" then
		offset = Config.MOVING_DEFAULT_OFFSET
	end
	local moveTime = part:GetAttribute("MoveTime")
	if type(moveTime) ~= "number" then
		moveTime = Config.MOVING_DEFAULT_TIME
	end
	local waitTime = part:GetAttribute("WaitTime")
	if type(waitTime) ~= "number" then
		waitTime = Config.MOVING_DEFAULT_WAIT
	end

	local startCFrame = part.CFrame
	local endCFrame = startCFrame * CFrame.new(offset)

	task.spawn(function()
		while part.Parent do
			local toEnd = TweenService:Create(
				part,
				TweenInfo.new(moveTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = endCFrame }
			)
			toEnd:Play()
			toEnd.Completed:Wait()
			task.wait(waitTime)

			local toStart = TweenService:Create(
				part,
				TweenInfo.new(moveTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = startCFrame }
			)
			toStart:Play()
			toStart.Completed:Wait()
			task.wait(waitTime)
		end
	end)
end

local function setupDisappearPlatform(part)
	if not part:IsA("BasePart") or part:GetAttribute("DisappearHooked") then
		return
	end
	part:SetAttribute("DisappearHooked", true)

	local disappearDelay = part:GetAttribute("DisappearDelay")
	if type(disappearDelay) ~= "number" then
		disappearDelay = Config.DISAPPEAR_DELAY
	end
	local respawnDelay = part:GetAttribute("RespawnDelay")
	if type(respawnDelay) ~= "number" then
		respawnDelay = Config.RESPAWN_DELAY
	end
	local originalTransparency = part.Transparency
	local isBusy = false

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		if isBusy then
			return
		end
		isBusy = true
		task.delay(disappearDelay, function()
			if not part.Parent then
				return
			end
			part.CanCollide = false
			part.Transparency = 1
			task.delay(respawnDelay, function()
				if not part.Parent then
					return
				end
				part.CanCollide = true
				part.Transparency = originalTransparency
				isBusy = false
			end)
		end)
	end)
end

local activeConveyors = {}

local function ensureConveyorForce(rootPart)
	local data = activeConveyors[rootPart]
	if data then
		return data
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "ConveyorAttachment"
	attachment.Parent = rootPart

	local force = Instance.new("VectorForce")
	force.Name = "ConveyorForce"
	force.Attachment0 = attachment
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.ApplyAtCenterOfMass = true
	force.Parent = rootPart

	data = {
		attachment = attachment,
		force = force,
		parts = {},
	}
	activeConveyors[rootPart] = data

	rootPart.AncestryChanged:Connect(function(_, parent)
		if parent then
			return
		end
		local active = activeConveyors[rootPart]
		if not active then
			return
		end
		if active.force then
			active.force:Destroy()
		end
		if active.attachment then
			active.attachment:Destroy()
		end
		activeConveyors[rootPart] = nil
	end)

	return data
end

local function setupConveyor(part)
	if not part:IsA("BasePart") or part:GetAttribute("ConveyorHooked") then
		return
	end
	part:SetAttribute("ConveyorHooked", true)

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not rootPart then
			return
		end

		local direction = part.CFrame.LookVector
		local directionAttr = part:GetAttribute("ConveyorDirection")
		if typeof(directionAttr) == "Vector3" and directionAttr.Magnitude > 0.01 then
			direction = directionAttr.Unit
		end
		local speed = part:GetAttribute("ConveyorSpeed")
		if type(speed) ~= "number" then
			speed = Config.CONVEYOR_SPEED
		end

		local data = ensureConveyorForce(rootPart)
		data.parts[part] = true
		data.force.Force = direction.Unit * speed * rootPart.AssemblyMass
	end)

	part.TouchEnded:Connect(function(hit)
		local character = hit.Parent
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not rootPart then
			return
		end
		local data = activeConveyors[rootPart]
		if not data then
			return
		end
		data.parts[part] = nil
		if next(data.parts) == nil then
			if data.force then
				data.force:Destroy()
			end
			if data.attachment then
				data.attachment:Destroy()
			end
			activeConveyors[rootPart] = nil
		end
	end)
end

local function setupSlippery(part)
	if not part:IsA("BasePart") or part:GetAttribute("SlipperyHooked") then
		return
	end
	part:SetAttribute("SlipperyHooked", true)
	part.CustomPhysicalProperties = PhysicalProperties.new(0.7, Config.SLIPPERY_FRICTION, 0.2, 1, 1)
end

local function watchTagged(tagName, handler)
	for _, inst in ipairs(CollectionService:GetTagged(tagName)) do
		handler(inst)
	end
	CollectionService:GetInstanceAddedSignal(tagName):Connect(handler)
end

local function watchFolder(folderName, handler)
	local function bind(folder)
		for _, inst in ipairs(folder:GetDescendants()) do
			if inst:IsA("BasePart") then
				handler(inst)
			end
		end
		folder.DescendantAdded:Connect(function(inst)
			if inst:IsA("BasePart") then
				handler(inst)
			end
		end)
	end

	local folder = workspace:FindFirstChild(folderName)
	if folder then
		bind(folder)
	end

	workspace.ChildAdded:Connect(function(child)
		if child.Name == folderName then
			bind(child)
		end
	end)
end

watchTagged("MovingPlatform", setupMovingPlatform)
watchTagged("DisappearPlatform", setupDisappearPlatform)
watchTagged("Conveyor", setupConveyor)
watchTagged("Slippery", setupSlippery)

watchFolder("MovingPlatforms", setupMovingPlatform)
watchFolder("DisappearingPlatforms", setupDisappearPlatform)
watchFolder("Conveyors", setupConveyor)
watchFolder("SlipperyParts", setupSlippery)
