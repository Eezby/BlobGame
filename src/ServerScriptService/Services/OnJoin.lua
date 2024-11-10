local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Data = ReplicatedStorage:WaitForChild("Data")
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local CharacterEvents = require(Services.CharacterEvents)

local OnJoin = {}

local function _warn(...)
    warn("[OnJoin]", ..., debug.traceback())
end


local function setupReplicatedValues(player: Player)
    local gotDiamondsSuccess, diamonds = DataService.GetData(player, "Currencies", "Diamonds")
    if not gotDiamondsSuccess then
        _warn("Failed to get diamonds for player: ", diamonds, player)
    end

    ValueCache.SetPlayerValue(player, "Diamonds", diamonds, player)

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

    local gotVIPStatusSuccess, vipStatus = DataService.GetData(player, "VIPStatus")
    if not gotVIPStatusSuccess then
        _warn("Failed to get vip status for player: ", vipStatus, player)
    end

    ValueCache.SetPlayerValue(player, "VIPStatus", vipStatus, player)

    local gotSkinSuccess, skin = DataService.GetData(player, "Skin")
    if not gotSkinSuccess then
        _warn("Failed to get skin for player: ", skin, player)
    end

    ValueCache.SetPlayerValue(player, "Skin", skin, player)

    ValueCache.SetPlayerValue(player, "Value", GlobalConstants.StartValue, Players:GetPlayers())
    
    ValueCache.SyncPlayerValues(player)
    ValueCache.SyncValue(player, "LeaderboardEntities")
end

function OnJoin.FrameworkInit()
    Players.PlayerAdded:Connect(OnJoin._PlayerAdded)
    Players.PlayerRemoving:Connect(OnJoin._PlayerRemoving)

    for _,player in Players:GetPlayers() do
        task.spawn(OnJoin._PlayerAdded, player)
    end
end

function OnJoin._PlayerAdded(player: Player)
    local wasSuccessful, profile, isFirstTimeUser = DataService._LoadPlayer(player)
    if not wasSuccessful then return end

    setupReplicatedValues(player)
    
    CharacterEvents.CreateCharacter(player)
    CharacterEvents._Added(player.Character)
end

function OnJoin._PlayerRemoving(player: Player)
    DataService._UnloadPlayer(player)

    if player.Character then
        player.Character:Destroy()
        player.Character = nil
    end
end

return OnJoin