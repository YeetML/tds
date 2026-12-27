local TDS = shared.TDSTable or error("TDS not found")
local g = getgenv()
local RS = game:GetService("ReplicatedStorage")

local TOWERS = {"Shotgunner", "Scout", "Crook Boss", "Minigunner", "Military Base"}

-- running this again (or changing the token) stops the old loop
local token = (g.YeetML_XPToken or 0) + 1
g.YeetML_XPToken = token
local function running() return g.YeetML_XPToken == token end

-- in the lobby: equip and queue. Run it again once the match loads.
if g.GameState == "LOBBY" then
    TDS:Loadout(unpack(TOWERS))
    TDS:Mode("Hardcore")
    return
end

local state = RS:WaitForChild("StateReplicators"):WaitForChild("GameStateReplicator")
local function isOver() return state:GetAttribute("GameOver") == true end

if not isOver() then
    task.spawn(function() TDS:GameInfo("Outskirts Commune", {}) end) -- map vote screen
end
print("[AutoXP] Started")

local function playRound()
    TDS:ResetAllStates()
    local player = game:GetService("Players").LocalPlayer
    player.PlayerGui:WaitForChild("ReactUniversalHotbar")
    if g.AutoXPTimescale then -- costs 1 ticket per match
        task.wait(2)
        TDS:UnlockTimeScale()
        task.wait(1)
        TDS:TimeScale(2)
    end

    TDS:Place("Shotgunner", 19.990856170654297, 501.3046569824219, 0.43967628479003906)
    TDS:Upg(1)
    TDS:Upg(1)
    TDS:Place("Shotgunner", 17.95702362060547, 501.26873779296875, 0.639641523361206)
    TDS:Upg(2)
    TDS:Upg(2)
    TDS:Place("Shotgunner", 15.906759262084961, 501.4549560546875, 0.5726115703582764)
    TDS:Upg(3)
    TDS:Upg(3)
    TDS:Place("Scout", 19.494977951049805, 501.51751708984375, 4.297341346740723)
    TDS:Place("Crook Boss", 16.46742820739746, 501.6209411621094, 4.4239397048950195)
    TDS:Place("Military Base", 15.418354034423828, 501.58111572265625, -3.25581693649292)
    TDS:Place("Minigunner", 19.091083526611328, 501.30499267578125, -2.537411689758301)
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

    round += 1
    print("[AutoXP] Round " .. round .. " started")
    local thread = task.spawn(playRound)
    while running() and not isOver() do task.wait(1) end
    pcall(task.cancel, thread) -- stops a Place that is still waiting for cash
end
