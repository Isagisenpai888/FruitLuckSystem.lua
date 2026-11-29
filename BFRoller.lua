-- BFRoller - standalone Blox Fruits gacha roller. No key system.
-- Stand at Zioles (Sea 2, Cafe) before executing.

local Players, RS = game:GetService("Players"), game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")

local MYTH = {
	Dragon = true, Kitsune = true, Leopard = true, Dough = true, Gas = true,
	Venom = true, Shadow = true, Control = true, Spirit = true, Mammoth = true,
	["T-Rex"] = true, Blizzard = true, Gravity = true, Portal = true,
	Rumble = true, Phoenix = true,
}

local DELAY, RUNNING, ROLLS = 1.2, true, 0

local sg = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
sg.Name, sg.ResetOnSpawn = "BFRoller", false

local f = Instance.new("Frame", sg)
f.Size, f.Position = UDim2.fromOffset(230, 140), UDim2.new(0, 10, 0.3, 0)
f.BackgroundColor3, f.BorderSizePixel = Color3.fromRGB(24, 24, 28), 0
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel", f)
title.Size, title.Position = UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 0)
title.BackgroundTransparency, title.TextColor3 = 1, Color3.fromRGB(120, 255, 160)
title.Font, title.Text = Enum.Font.GothamBold, "ROLLER"

local log = Instance.new("TextLabel", f)
log.Size, log.Position = UDim2.new(1, -16, 0, 70), UDim2.fromOffset(8, 30)
log.BackgroundTransparency, log.TextXAlignment = 1, Enum.TextXAlignment.Left
log.TextColor3, log.Font, log.TextWrapped, log.TextSize = Color3.new(1, 1, 1), Enum.Font.Code, true, 12

local btn = Instance.new("TextButton", f)
btn.Size, btn.Position = UDim2.new(1, -16, 0, 26), UDim2.fromOffset(8, 108)
btn.BackgroundColor3, btn.TextColor3 = Color3.fromRGB(45, 45, 55), Color3.new(1, 1, 1)
btn.Font, btn.Text = Enum.Font.GothamBold, "STOP"
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

local function fruits()
	local out = {}
	local bp = LP:FindFirstChild("Backpack")
	for _, c in ipairs(bp and bp:GetChildren() or {}) do
		if c:IsA("Tool") and c.Name:match("%a+%-%a+") then
			out[c.Name] = c
		end
	end
	return out
end

local function store(name)
	pcall(function()
		CommF:InvokeServer("StoreFruit", name)
	end)
end

btn.MouseButton1Click:Connect(function()
	RUNNING = not RUNNING
	btn.Text = RUNNING and "STOP" or "START"
end)

task.spawn(function()
	while RUNNING do
		local ok = pcall(function()
			CommF:InvokeServer("Cousin", "Buy")
		end)
		ROLLS += 1

		local data = LP:FindFirstChild("Data")
		local beli = data and data:FindFirstChild("Beli")
		log.Text = ("rolls: %d\nbeli: %s\n%s"):format(
			ROLLS,
			beli and tostring(beli.Value) or "?",
			ok and "status: ok" or "status: failed"
		)

		for name in pairs(fruits()) do
			local base = name:split("-")[1]
			if MYTH[base] then
				store(name)
				print("stored " .. name)
			end
		end

		task.wait(DELAY)
	end
end)
