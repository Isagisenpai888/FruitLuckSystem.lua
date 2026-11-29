-- Server-side gacha system
local FruitConfig = {
    Mythical = { weight = 1, color = Color3.fromRGB(255, 0, 255) },
    Legendary = { weight = 4, color = Color3.fromRGB(255, 128, 0) },
    Epic = { weight = 15, color = Color3.fromRGB(128, 0, 255) },
    Rare = { weight = 30, color = Color3.fromRGB(0, 128, 255) },
    Common = { weight = 50, color = Color3.fromRGB(128, 128, 128) }
}

-- Weighted random picker
local function pickFruit()
    local totalWeight = 0
    for _, data in pairs(FruitConfig) do
        totalWeight += data.weight
    end

    local roll = math.random() * totalWeight
    local cumulative = 0

    for name, data in pairs(FruitConfig) do
        cumulative += data.weight
        if roll <= cumulative then
            return name, data.color
        end
    end
    return "Common", Color3.fromRGB(128, 128, 128) -- fallback
end

-- Remote event to let clients request a roll
local rollEvent = Instance.new("RemoteEvent")
rollEvent.Name = "RollFruit"
rollEvent.Parent = script

rollEvent.OnServerEvent:Connect(function(player)
    local fruitName, fruitColor = pickFruit()

    -- Example: give the player the fruit (store in their folder, etc.)
    local statsFolder = player:WaitForChild("leaderstats")
    local fruitLabel = Instance.new("StringValue")
    fruitLabel.Name = "LastFruit"
    fruitLabel.Value = fruitName
    fruitLabel.Parent = statsFolder

    -- Visual feedback (could be fired back to client)
    local resultEvent = Instance.new("RemoteEvent")
    resultEvent.Name = "RollResult"
    resultEvent.Parent = script
    resultEvent:FireClient(player, fruitName, fruitColor)
end)
