-- DRAGON SNIPER — Sea 3 Cafe Dealer
local TS      = game:GetService("TeleportService")
local HS      = game:GetService("HttpService")
local lp      = game:GetService("Players").LocalPlayer
local CommF_  = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_")

local TARGET  = "Dragon"
local PRICE   = 3500000
local BUFFER  = 150000          -- keep a cushion above price
local MAXFAIL = 2               -- failed buys before hopping

local function beli()
    local ok, v = pcall(function() return lp.Data.Beli.Value end)
    return ok and v or 0
end

local function owns()
    local bags = {lp.Backpack}
    if lp.Character then table.insert(bags, lp.Character) end
    for _, bag in ipairs(bags) do
        for _, t in ipairs(bag:GetChildren()) do
            if t.Name:find(TARGET) then return true end
        end
    end
    return false
end

local function hop()
    local ok, body = pcall(function()
        return game:HttpGet(("https://games.roblox.com/v1/games/%d/servers/Public?limit=100"):format(game.PlaceId))
    end)
    if ok then
        local okj, data = pcall(HS.JSONDecode, HS, body)
        if okj and data and data.data then
            local cands = {}
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 12) - 2 then
                    table.insert(cands, s.id)
                end
            end
            if #cands > 0 then
                local id = cands[math.random(#cands)]
                pcall(TS.TeleportToPlaceInstance, TS, game.PlaceId, id, lp)
                return
            end
        end
    end
    pcall(TS.Teleport, TS, game.PlaceId, lp)   -- fallback
end

-- ── run ──
print(("Beli %d / need %d"):format(beli(), PRICE))
if beli() < PRICE + BUFFER then
    warn("Get to ~3.65M first, then run this again."); return
end

local fails = 0
while true do
    if owns() then print(("DRAGON BOUGHT after %d server(s)"):format(fails)); break end
    if beli() < PRICE then warn("Money too low, stopping."); break end

    local ok, ret = pcall(CommF_.InvokeServer, CommF_, "BuyFruit", TARGET)
    task.wait(0.8)
    if owns() then print("DRAGON BOUGHT"); break end

    local r = tostring(ret):lower()
    print(("try: ok=%s ret=%s"):format(tostring(ok), r))

    if r:find("money") then warn("Server says not enough money."); break end

    fails += 1
    if fails >= MAXFAIL then
        print("Not in stock here — hopping.")
        hop()
        break     -- script ends; re-executes on next server
    end
    task.wait(0.7)
end
