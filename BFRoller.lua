--[[
    Mythical Fruit Luck GUI v1.0
    Works with typical fruit systems that use RemoteEvent: "RollFruit" or similar.
    Adjust the RemoteEvent name and rarity table to match your game.
]]

local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
local frame = Instance.new("Frame")
local title = Instance.new("TextLabel")
local luckLabel = Instance.new("TextLabel")
local toggleButton = Instance.new("TextButton")
local statusLabel = Instance.new("TextLabel")

-- GUI Setup
gui.Name = "MythicalLuckGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

frame.Size = UDim2.new(0, 250, 0, 180)
frame.Position = UDim2.new(0, 10, 0.5, -90)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
