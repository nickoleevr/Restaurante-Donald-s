local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local revivePrompt = remotes:WaitForChild("RevivePrompt")
local reviveRequest = remotes:WaitForChild("ReviveRequest")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "ReviveGui"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Container"
frame.Size = UDim2.new(0, 360, 0, 200)
frame.Position = UDim2.new(0.5, -180, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 220, 80)
stroke.Thickness = 2
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -20, 0, 40)
title.Position = UDim2.new(0, 10, 0, 12)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "Deseja reviver?"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 24
title.Parent = frame

local description = Instance.new("TextLabel")
description.Name = "Description"
description.Size = UDim2.new(1, -20, 0, 50)
description.Position = UDim2.new(0, 10, 0, 60)
description.BackgroundTransparency = 1
description.Font = Enum.Font.Gotham
description.Text = string.format("Reviva por %d Robux e continue do checkpoint.", Config.REVIVE_PRICE_ROBUX)
description.TextColor3 = Color3.fromRGB(255, 255, 255)
description.TextSize = 18
description.TextWrapped = true
description.Parent = frame

local reviveButton = Instance.new("TextButton")
reviveButton.Name = "ReviveButton"
reviveButton.Size = UDim2.new(0, 150, 0, 40)
reviveButton.Position = UDim2.new(0.1, 0, 0.72, 0)
reviveButton.BackgroundColor3 = Color3.fromRGB(255, 212, 70)
reviveButton.Font = Enum.Font.GothamBold
reviveButton.Text = "Reviver"
reviveButton.TextColor3 = Color3.fromRGB(40, 20, 20)
reviveButton.TextSize = 18
reviveButton.Parent = frame

local reviveCorner = Instance.new("UICorner")
reviveCorner.CornerRadius = UDim.new(0, 8)
reviveCorner.Parent = reviveButton

local cancelButton = Instance.new("TextButton")
cancelButton.Name = "CancelButton"
cancelButton.Size = UDim2.new(0, 150, 0, 40)
cancelButton.Position = UDim2.new(0.55, 0, 0.72, 0)
cancelButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
cancelButton.Font = Enum.Font.GothamBold
cancelButton.Text = "Agora nao"
cancelButton.TextColor3 = Color3.fromRGB(120, 20, 20)
cancelButton.TextSize = 18
cancelButton.Parent = frame

local cancelCorner = Instance.new("UICorner")
cancelCorner.CornerRadius = UDim.new(0, 8)
cancelCorner.Parent = cancelButton

local function setVisible(visible)
	gui.Enabled = visible == true
end

revivePrompt.OnClientEvent:Connect(function(shouldShow)
	if shouldShow == nil then
		setVisible(true)
		return
	end
	setVisible(shouldShow)
end)

reviveButton.MouseButton1Click:Connect(function()
	setVisible(false)
	reviveRequest:FireServer()
end)

cancelButton.MouseButton1Click:Connect(function()
	setVisible(false)
end)
