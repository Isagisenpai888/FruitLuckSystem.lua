-- ===== CONFIG - edit this part only =====
local CFG = {
    AutoRoll   = false,
    AutoStore  = true,
    ScanFruits = true,
    Teleport   = true,
    RareStop   = true,
    Webhook    = "",
    Keep = {
        "Dragon","Kitsune","Leopard","Dough","Mammoth","T-Rex","Gas","Shadow",
        "Control","Spirit","Venom","Buddha","Yeti","Gravity","Blizzard","Portal",
    },
}
-- ===== stop editing =====

if getgenv().FSD_Loaded then pcall(function() getgenv().FSD_Unload() end) task.wait(0.2) end
getgenv().FSD_Loaded = true

local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local HttpSvc = game:GetService("HttpService")
local SGui    = game:GetService("StarterGui")
local LP      = Players.LocalPlayer
local Comm    = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local running, highlights, ui = true, {}, {}
local oldNamecall

-- argument sets tried in order, most likely first
local CANDIDATES = {
    { "Blox Fruit Gacha", "Buy" },
    { "Zioles", "Buy" },
    { "Cousin", "Buy" },
    { "Gacha", "Buy" },
    { "BuyGacha" },
    { "Blox Fruit Gacha" },
}

local TIERS = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
local COLOUR = { Mythical = 16724736, Legendary = 16753920, Rare = 3447003, Uncommon = 3066993, Common = 9807270 }
local MAP = {
    Dragon="Mythical", Kitsune="Mythical", Leopard="Mythical", Dough="Mythical",
    Mammoth="Mythical", ["T-Rex"]="Mythical", Gas="Mythical", Yeti="Mythical",
    Spirit="Mythical", Control="Mythical", Venom="Mythical", Shadow="Mythical",
    Buddha="Legendary", Blizzard="Legendary", Gravity="Legendary", Portal="Legendary",
    Rumble="Legendary", Phoenix="Legendary", Sound="Legendary", Quake="Legendary",
    Magma="Legendary", Love="Legendary",
    Light="Rare", Barrier="Rare", Ghost="Rare", Diamond="Rare", Door="Rare",
    Human="Rare", Bird="Rare", Spider="Rare", Dark="Rare", Ice="Rare", Sand="Rare",
    Flame="Uncommon", Falcon="Uncommon", Spring="Uncommon", Bomb="Uncommon",
    Smoke="Uncommon", Spike="Uncommon", Blade="Uncommon", Spin="Uncommon", Rubber="Uncommon",
    Rocket="Common",
}

local function tierOf(f) return MAP[f] or "Common" end
local function tierIndex(t)
    for i, v in ipairs(TIERS) do if v == t then return i end end
    return 1
end

local function isGachaCall(args)
    local a = args[1]
    if type(a) ~= "string" then return false end
    local low = a:lower()
    return low:find("gacha") ~= nil or low == "cousin" or low == "zioles"
end

local function notify(txt)
    pcall(function()
        SGui:SetCore("SendNotification", { Title = "Fruit Detector", Text = tostring(txt), Duration = 5 })
    end)
    print("[FSD] " .. tostring(txt))
end

local function webhook(fruit)
    if CFG.Webhook == "" then return end
    local tier = tierOf(fruit)
    task.spawn(function()
        pcall(function()
            HttpSvc:PostAsync(CFG.Webhook, HttpSvc:JSONEncode({
                username = "Fruit Spin Detector",
                embeds = {{
                    title = "Fruit rolled",
                    description = ("**%s**\nTier: `%s`\nPlayer: `%s`"):format(fruit, tier, LP.Name),
                    color = COLOUR[tier],
                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                }},
            }), Enum.HttpContentType.ApplicationJson)
        end)
    end)
end

local function keep(n)
    for _, v in ipairs(CFG.Keep) do
        if v:lower() == n:lower() then return true end
    end
    return false
end

local function setAutoRoll(v, reason)
    CFG.AutoRoll = v
    if ui.auto then
        ui.auto.Text = "Auto Roll: " .. tostring(v)
        ui.auto.BackgroundColor3 = v and Color3.fromRGB(0, 120, 80) or Color3.fromRGB(35, 35, 42)
    end
    if ui.status then ui.status.Text = reason or (v and "Rolling..." or "Idle") end
end

local lastFruit, lastAt = nil, 0

local function onResult(raw, source)
    if type(raw) == "table" then raw = raw[1] or raw.Fruit end
    if type(raw) ~= "string" or raw == "" then return end
    if raw == lastFruit and (tick() - lastAt) < 3 then return end
    lastFruit, lastAt = raw, tick()

    local tier = tierOf(raw)
    notify(("[%s] %s (%s)"):format(source, raw, tier))
    webhook(raw)

    if CFG.AutoStore and not keep(raw) then
        task.delay(1.5, function() pcall(function() Comm:InvokeServer("StoreFruit", raw) end) end)
    end

    if CFG.RareStop and tierIndex(tier) >= tierIndex("Mythical") then
        setAutoRoll(false, ("Halted on %s"):format(raw))
    end
end

oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = { ... }
    local isRoll = method == "InvokeServer" and self == Comm
        and isGachaCall(args)
        and (args[2] == "Buy" or args[2] == nil)
    if not isRoll then return oldNamecall(self, ...) end
    local ret = oldNamecall(self, ...)
    onResult(ret, "manual")
    return ret
end)

local function tryRoll()
    for _, t in ipairs(CANDIDATES) do
        local ok, ret = pcall(function() return Comm:InvokeServer(unpack(t)) end)
        if ok and ret then
            if type(ret) == "string" then
                local low = ret:lower()
                if low:find("wait") or low:find("cooldown") then return "wait" end
                if low:find("money") or low:find("beli") then return "poor" end
                if low:find("level") then return "level" end
            end
            print("[FSD] candidate worked: " .. table.concat(t, " / "))
            onResult(ret, "auto")
            return "ok"
        end
    end
    return "fail"
end

task.spawn(function()
    while running do
        if CFG.AutoRoll then
            local res = tryRoll()
            if res == "ok" then task.wait(3)
            elseif res == "wait" then
                if ui.status then ui.status.Text = "On cooldown" end
                task.wait(600)
            else
                if ui.status then ui.status.Text = "Retry: " .. res end
                task.wait(30)
            end
        else
            task.wait(1)
        end
    end
end)

local function mark(model)
    if highlights[model] then return end
    local h = Instance.new("Highlight")
    h.FillColor = Color3.fromRGB(0, 255, 140)
    h.FillTransparency = 0.5
    h.OutlineColor = Color3.new(1, 1, 1)
    h.Parent = model
    highlights[model] = h
end

task.spawn(function()
    while running do
        if CFG.ScanFruits then
            for _, obj in ipairs(workspace:GetChildren()) do
                local list = obj:IsA("Folder") and obj:GetChildren() or { obj }
                for _, m in ipairs(list) do
                    if m:IsA("Model") and MAP[m.Name] and m:FindFirstChild("Handle") then mark(m) end
                end
            end
            for m, h in pairs(highlights) do
                if not m.Parent then h:Destroy() highlights[m] = nil end
            end
        end
        task.wait(2)
    end
end)

task.spawn(function()
    while running do
        if CFG.Teleport and next(highlights) then
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local best, dist
                for m in pairs(highlights) do
                    local hd = m.Parent and m:FindFirstChild("Handle")
                    if hd then
                        local d = (hd.Position - hrp.Position).Magnitude
                        if not dist or d < dist then best, dist = hd, d end
                    end
                end
                if best and dist and dist < 1500 then
                    hrp.CFrame = CFrame.new(best.Position + Vector3.new(0, 4, 0))
                end
            end
        end
        task.wait(0.4)
    end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "FSD"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(240, 232)
main.Position = UDim2.fromOffset(20, 20)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
title.Text = "  FRUIT SPIN DETECTOR"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.fromOffset(10, 34)
status.BackgroundTransparency = 1
status.Text = "Idle"
status.TextColor3 = Color3.fromRGB(150, 150, 160)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main
ui.status = status

local function toggle(label, key, y, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 28)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.Text = ("%s: %s"):format(label, tostring(CFG[key]))
    b.Parent = main
    b.MouseButton1Click:Connect(function()
        if onClick then onClick() else
            CFG[key] = not CFG[key]
            b.Text = ("%s: %s"):format(label, tostring(CFG[key]))
        end
    end)
    return b
end

ui.auto = toggle("Auto Roll", "AutoRoll", 62, function() setAutoRoll(not CFG.AutoRoll) end)
toggle("Auto Store", "AutoStore", 94)
toggle("Fruit ESP", "ScanFruits", 126)
toggle("Teleport", "Teleport", 158)
toggle("Stop On Rare", "RareStop", 190)

getgenv().FSD_Unload = function()
    running = false
    if oldNamecall then pcall(function() hookmetamethod(game, "__namecall", oldNamecall) end) end
    for m, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    pcall(function() gui:Destroy() end)
    getgenv().FSD_Loaded = false
end

notify("Loaded")
