local RS = game:GetService("ReplicatedStorage")
local Comm = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local SGui = game:GetService("StarterGui")
local LP = game:GetService("Players").LocalPlayer

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(360, 300)
box.Position = UDim2.fromOffset(20, 60)
box.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
box.BorderSizePixel = 0
box.Parent = gui

local head = Instance.new("TextLabel")
head.Size = UDim2.new(1, 0, 0, 26)
head.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
head.Text = "  DIAG3 - remote test only"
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

Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 3)

local function log(s)
    print(s)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 0)
    l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1
    l.Text = s
    l.TextColor3 = Color3.fromRGB(230, 230, 235)
    l.Font = Enum.Font.Code
    l.TextSize = 11
    l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = scroll
end

log("diag3 running")
log("CommF_ = " .. tostring(Comm.ClassName))

for _, t in ipairs({
    { "Blox Fruit Gacha", "Buy" },
    { "Zioles", "Buy" },
    { "Cousin", "Buy" },
    { "Gacha", "Buy" },
    { "BuyGacha" },
}) do
    local ok, r = pcall(function() return Comm:InvokeServer(unpack(t)) end)
    log("[TRY] " .. table.concat(t, " / ") .. " | ok=" .. tostring(ok) .. " | ret=" .. tostring(r))
    task.wait(0.7)
end

log("DONE")
