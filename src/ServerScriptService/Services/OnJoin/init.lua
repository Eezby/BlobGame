local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))

local CharacterEvents = require(script.CharacterEvents)
local Leaderstats = require(script.Leaderstats)

local OnJoin = {}

local function _warn(...)
    warn("[OnJoin]", ..., debug.traceback())
end

local function setupReplicatedValues(player: Player)
    local gotEquippedSwordSuccess, equippedSword = DataService.GetData(player, "Equipped", "Sword")
    if not gotEquippedSwordSuccess then
        _warn("Failed to get equipped sword for player: ", equippedSword, player)
    end

    ValueCache.SetPlayerValue(player, "EquippedSword", equippedSword, player)

    local gotGoldSuccess, gold = DataService.GetData(player, "Currencies", "Gold")
    if not gotGoldSuccess then
        _warn("Failed to get gold for player: ", gold, player)
    end

    ValueCache.SetPlayerValue(player, "Gold", gold, player)

    local gotKillsSuccess, kills = DataService.GetData(player, "Stats", "Kills")
    if not gotKillsSuccess then
        _warn("Failed to get kills for player: ", kills, player)
    end

    ValueCache.SetPlayerValue(player, "Kills", kills)

    local gotDeathsSuccess, deaths = DataService.GetData(player, "Stats", "Deaths")
    if not gotDeathsSuccess then
        _warn("Failed to get deaths for player: ", deaths, player)
    end

    ValueCache.SetPlayerValue(player, "Deaths", deaths)
end

function OnJoin.FrameworkInit()
    Players.PlayerAdded:Connect(OnJoin._PlayerAdded)
    Players.PlayerRemoving:Connect(OnJoin._PlayerRemoving)

    for _,player in Players:GetPlayers() do
        task.spawn(OnJoin._PlayerAdded, player)
    end

    Leaderstats.Init()
end

function OnJoin._PlayerAdded(player: Player)
    local wasSuccessful, profile, isFirstTimeUser = DataService._LoadPlayer(player)
    if not wasSuccessful then return end

    setupReplicatedValues(player)
    Leaderstats.Create(player)

    if player.Character ~= nil then
        task.spawn(CharacterEvents._Added, player.Character)
    end

    player.CharacterAdded:Connect(CharacterEvents._Added)
end

function OnJoin._PlayerRemoving(player: Player)
    DataService._UnloadPlayer(player)

    if player.Character then
        player.Character:Destroy()
        player.Character = nil
    end
end

return OnJoin