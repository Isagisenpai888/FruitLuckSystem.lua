-- FSD diagnostic v3 - no GetDescendants on the whole map
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Comm = RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("CommF_")

local gui = Instance.new("ScreenGui")
gui.Name = "FSD_Diag"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(340, 340)
box.Position = UDim2.fromOffset(20, 20)
box.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
box.BorderSizePixel = 0
box.Parent = gui

local head = Instance.new("TextLabel")
head.Size = UDim2.new(1, 0, 0, 26)
head.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
head.Text = "  FSD DIAGNOSTIC v3"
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

local function step(name, fn)
    log("> " .. name)
    local ok, err = pcall(fn)
    if not ok then log("!! " .. tostring(err)) end
end

local old = hookmetamethod(game, "__namecall", function(self, ...)
    local m = getnamecallmethod()
    if self == Comm and (m == "InvokeServer" or m == "FireServer") then
        local args = { ... }
        local out = ""
        for i = 1, #args do out = out .. "[" .. i .. "]=" .. tostring(args[i]) .. " " end
        log("[CALL] " .. m .. " " .. out)
    end
    return old(self, ...)
end)

step("remote check", function()
    log("CommF_ = " .. tostring(Comm and Comm.ClassName or "MISSING"))
end)

step("try candidates", function()
    for _, t in ipairs({
        { "Blox Fruit Gacha", "Buy" },
        { "Zioles", "Buy" },
        { "Cousin", "Buy" },
        { "Gacha", "Buy" },
        { "BuyGacha" },
    }) do
        local ok, r = pcall(function() return Comm:InvokeServer(unpack(t)) end)
        log("[TRY] " .. table.concat(t, " / ") .. " ok=" .. tostring(ok) .. " ret=" .. tostring(r))
        task.wait(0.5)
    end
end)

step("gacha objects", function()
    local n = 0
    for _, o in ipairs(workspace:GetChildren()) do
        if o.Name:lower():find("gacha") then
            log("[OBJ] " .. o.ClassName .. " " .. o:GetFullName())
            n += 1
        end
    end
    log("found " .. n)
end)

step("prompt dump", function()
    for _, o in ipairs(workspace:GetChildren()) do
        if o.Name:lower():find("gacha") then
            for _, d in ipairs(o:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    log("[PROMPT] " .. d:GetFullName() .. " | " .. d.ActionText .. " | " .. d.ObjectText)
                end
            end
        end
    end
end)

log("-- done, screenshot this --")
