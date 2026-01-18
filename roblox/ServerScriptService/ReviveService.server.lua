local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local function getOrCreateFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local function getOrCreateRemote(folder, name)
	local remote = folder:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	return remote
end

local remotesFolder = getOrCreateFolder(ReplicatedStorage, "Remotes")
local revivePrompt = getOrCreateRemote(remotesFolder, "RevivePrompt")
local reviveRequest = getOrCreateRemote(remotesFolder, "ReviveRequest")

local function setReviveEligible(player, isEligible)
	player:SetAttribute("ReviveEligible", isEligible == true)
end

local function hookCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid", 5)
	if not humanoid then
		return
	end

	setReviveEligible(player, false)
	revivePrompt:FireClient(player, false)

	humanoid.Died:Connect(function()
		player:SetAttribute("ReviveRequested", false)
		setReviveEligible(player, true)
		revivePrompt:FireClient(player, true)
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		hookCharacter(player, character)
	end)

	if player.Character then
		hookCharacter(player, player.Character)
	end
end)

reviveRequest.OnServerEvent:Connect(function(player)
	if Config.REVIVE_PRODUCT_ID <= 0 then
		warn("REVIVE_PRODUCT_ID is not set.")
		return
	end
	if player:GetAttribute("ReviveEligible") ~= true then
		return
	end
	player:SetAttribute("ReviveRequested", true)
	MarketplaceService:PromptProductPurchase(player, Config.REVIVE_PRODUCT_ID)
end)

MarketplaceService.ProcessReceipt = function(receiptInfo)
	if receiptInfo.ProductId ~= Config.REVIVE_PRODUCT_ID then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if player:GetAttribute("ReviveRequested") ~= true then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	player:SetAttribute("ReviveRequested", false)
	setReviveEligible(player, false)
	revivePrompt:FireClient(player, false)
	player:LoadCharacter()

	return Enum.ProductPurchaseDecision.PurchaseGranted
end
