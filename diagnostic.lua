-- FSD diagnostic - prints everything on screen
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Comm = RS:WaitForChild("Remotes"):WaitForChild("CommF_")

local gui = Instance.new("ScreenGui")
gui.Name = "FSD_Diag"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(340, 320)
box.Position = UDim2.fromOffset(20, 20)
box.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
box.BorderSizePixel = 0
box.Parent = gui

local head = Instance.new("TextLabel")
head.Size = UDim2.new(1, 0, 0, 26)
head.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
head.Text = "  FSD DIAGNOSTIC"
head.TextColor3 = Color3.new(1, 1, 1)
head.Font = Enum.Font.GothamBold
head.TextSize = 12
head.TextXAlignment = Enum.TextXAlignment.Left
head.Parent = box

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(26, 26)
close.Position = UDim2.new(1, -26, 0, 0)
close.BackgroundTransparency = 1
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 12
close.Parent = box
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -10, 1, -36)
scroll.Position = UDim2.fromOffset(5, 30)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.ScrollBarThickness = 4
scroll.Parent = box

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 2)
layout.Parent = scroll

local function log(s)
    print(s)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 0)
    l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1
    l.Text = s
    l.TextColor3 = Color3.fromRGB(220, 220, 225)
    l.Font = Enum.Font.Code
    l.TextSize = 11
    l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = scroll
end

local old = hookmetamethod(game, "__namecall", function(self, ...)
    local m = getnamecallmethod()
    if m == "InvokeServer" or m == "FireServer" then
        local args = { ... }
        local out = ""
        for i = 1, #args do out = out .. "[" .. i .. "]=" .. tostring(args[i]) .. " " end
        if self == Comm then log("[CALL] " .. m .. " " .. out) end
    end
    return old(self, ...)
end)

log("-- gacha NPCs --")
for _, o in ipairs(workspace:GetDescendants()) do
    if o:IsA("ProximityPrompt") and o.Parent and o.Parent.Name:lower():find("gacha") then
        log("[NPC] " .. o.Parent:GetFullName())
    end
end

log("-- trying candidates --")
for _, t in ipairs({
    { "Blox Fruit Gacha", "Buy" },
    { "Zioles", "Buy" },
    { "Cousin", "Buy" },
    { "Gacha", "Buy" },
    { "BuyGacha" },
}) do
    local ok, r = pcall(function() return Comm:InvokeServer(unpack(t)) end)
    log("[TRY] " .. table.concat(t, " / ") .. " ok=" .. tostring(ok) .. " ret=" .. tostring(r))
    task.wait(0.6)
end
log("-- done, screenshot this --")
