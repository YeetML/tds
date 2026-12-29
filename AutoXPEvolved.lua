local TDS = shared.TDSTable or error("TDS not found")
local g = getgenv()
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local TOWERS = {"EvolvedMechaBase", "EvolvedOperator", "EvolvedEnforcer", "EvolvedKingpin", "Pyromancer"}
local TOWERS_2 = {"EvolvedMechaBase", "Gatling Gun", "EvolvedEnforcer", "EvolvedKingpin", "EvolvedJuggernaut"}

-- running this again (or changing the token) stops the old loop
local token = (g.YeetML_XPToken or 0) + 1
g.YeetML_XPToken = token
local function running() return g.YeetML_XPToken == token end

if g.GameState == "LOBBY" then
    TDS:Mode("Hardcore")
    return
end

local state = RS:WaitForChild("StateReplicators"):WaitForChild("GameStateReplicator")
local function isOver() return state:GetAttribute("GameOver") == true end
local function isStarted() return state:GetAttribute("GameStarted") == true end
local function inIntermission()
    return state:GetAttribute("Intermission") == true or state:GetAttribute("VotingForMap") == true
end

local function getEquippedTowers()
    local sr = RS:FindFirstChild("StateReplicators")
    if not sr then return {} end
    for _, folder in ipairs(sr:GetChildren()) do
        if folder.Name == "PlayerReplicator" and folder:GetAttribute("UserId") == LocalPlayer.UserId then
            local raw = folder:GetAttribute("EquippedTowers")
            if type(raw) == "string" then
                local clean = raw:match("%[.*%]")
                if clean then
                    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, clean)
                    if ok and type(decoded) == "table" then
                        return decoded
                    end
                end
            end
        end
    end
    return {}
end

local function ensureLoadout(target)
    local remote = RS:WaitForChild("RemoteEvent")
    local wanted = {}
    for _, name in ipairs(target) do wanted[name] = true end

    while running() and not isOver() and not isStarted() do
        local current = getEquippedTowers()
        local have = {}
        local toUnequip = {}

        for _, name in ipairs(current) do
            if name ~= "None" then
                have[name] = true
                if not wanted[name] then
                    table.insert(toUnequip, name)
                end
            end
        end

        local toEquip = {}
        for _, name in ipairs(target) do
            if not have[name] then
                table.insert(toEquip, name)
            end
        end

        if #toUnequip == 0 and #toEquip == 0 then
            return true
        end

        for _, name in ipairs(toUnequip) do
            pcall(function() remote:FireServer("Inventory", "Unequip", "Tower", name) end)
            task.wait(0.25)
        end
        for _, name in ipairs(toEquip) do
            pcall(function() remote:FireServer("Inventory", "Equip", "Tower", name) end)
            task.wait(0.25)
        end
        task.wait(0.35)
    end
    return false
end

print("[AutoXPEvolved] Started")

local function prepareRound()
    if inIntermission() and not isOver() then
        task.spawn(function() TDS:GameInfo("Wretched Front", {}) end)
        while running() and not isOver() and inIntermission() do
            task.wait(0.25)
        end
    end
end

local function playRound()
    TDS:ResetAllStates()
    TDS:RemoveIndex()

    local player = LocalPlayer
    player.PlayerGui:WaitForChild("ReactUniversalHotbar")

    -- Equip starting loadout and verify before placing
    ensureLoadout(TOWERS)

    if g.AutoXPEvolvedTimescale then -- costs 1 ticket per match
        task.wait(2)
        TDS:UnlockTimeScale()
        task.wait(1)
        TDS:TimeScale(2)
    end

    -- Early placements
    TDS:Place("Pyromancer", -6.397292137145996, 0.9560042023658752, -31.795866012573242)
    TDS:Place("EvolvedOperator", -3.621048927307129, 0.9720020294189453, -31.85306739807129)

    -- Swap to second loadout and verify BEFORE readying up
    ensureLoadout(TOWERS_2)
    TDS:Ready()

    -- [ Wave 1 ]
    TDS:Upg(1)

    -- [ Wave 3 ]
    TDS:Upg(1)
    TDS:Upg(2)

    -- [ Wave 4 ]
    TDS:Upg(2)

    -- [ Wave 10 ]
    TDS:Place("Gatling Gun", -10.297649383544922, 2.629821300506592, -3.681396961212158)

    -- [ Wave 13 ]
    TDS:Place("EvolvedKingpin", -1.166651725769043, 0.857194721698761, -24.911510467529297)

    -- [ Wave 15 ]
    TDS:Upg(1)

    -- [ Wave 17 ]
    TDS:Upg(3)

    -- [ Wave 19 ]
    TDS:Place("EvolvedEnforcer", -5.5049848556518555, 0.9950031638145447, -35.57476043701172)
    TDS:Upg(5)
    TDS:Upg(5)

    -- [ Wave 23 ]
    TDS:Upg(3)

    -- [ Wave 24 ]
    TDS:Place("EvolvedJuggernaut", -0.8018169403076172, 0.31056302785873413, -15.444969177246094)

    -- [ Wave 27 ]
    TDS:Place("EvolvedMechaBase", 3.6725006103515625, 1.2620224952697754, 19.977705001831055)
end

local function restart()
    local started = os.clock()
    while running() and isOver() do
        pcall(function() RS.RemoteFunction:InvokeServer("Voting", "Skip") end) -- after a loss
        if os.clock() - started > 3 and isOver() then -- after a win
            pcall(function() RS.Network.GameManager["RE:Rematch"]:FireServer() end)
        end
        task.wait(0.2)
    end
end

TDS:VoteSkip(1, 39)

local round = 0
while running() do
    if isOver() then
        restart()
        task.wait(0.5)
    end
    if not running() then break end

    prepareRound()
    if not running() then break end

    if not isOver() then
        round += 1
        print("[AutoXPEvolved] Round " .. round .. " started")
        local thread = task.spawn(playRound)
        while running() and not isOver() do task.wait(1) end
        pcall(task.cancel, thread) -- stops a Place that is still waiting for cash
    end
end
