-- Client-side UI trigger (this just shows the concept)
local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 200, 0, 50)
button.Position = UDim2.new(0.5, -100, 0.8, 0)
button.Text = "Roll for Mythical!"
button.Parent = gui

-- Connect to the server event (you'd normally use a specific remote, not create new ones)
local rollRemote = game.ReplicatedStorage:FindFirstChild("RollFruit")
if not rollRemote then
    warn("Server event not found — ensure script setup.")
else
    button.MouseButton1Click:Connect(function()
        rollRemote:FireServer()
    end)
end

-- Listen for result
local resultRemote = script:WaitForChild("RollResult")
