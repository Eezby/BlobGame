local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local Packages = ReplicatedStorage.Packages
local Warp = require(Packages.Warp)

local Services = ServerScriptService.Services
local BotService = require(Services.BotService)
local BotServiceTypes = require(Services.BotService.Types)

local LeaderboardService = {}
LeaderboardService.Entities = {}
LeaderboardService.Remote = nil

function LeaderboardService.FrameworkInit()
    LeaderboardService.Remote = Warp.Server("LeaderboardService")
    LeaderboardService.Remote:Connect(function()
        return LeaderboardService.Entities
    end)

    Players.ChildRemoved:Connect(function(player: Player)
        LeaderboardService._RemoveEntity(player)
    end)

    Players.ChildAdded:Connect(function(player: Player)
        LeaderboardService._AddEntity(player)
    end)

    BotService.BotAdded:Connect(function(bot: BotServiceTypes.Bot)
        LeaderboardService._AddEntity(bot)
    end)

    BotService.BotRemoved:Connect(function(bot: BotServiceTypes.Bot)
        LeaderboardService._RemoveEntity(bot)
    end)

    ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        local entityData = LeaderboardService.GetEntity(callbackData.player)
        if not entityData then return end

        entityData.value = callbackData.value
    end)

    for _,player in Players:GetPlayers() do
        LeaderboardService._AddEntity(player)
    end

    for _,bot in BotService.ActiveBots do
        LeaderboardService._AddEntity(bot)
    end
end

function LeaderboardService.GetEntity(entity: Player | BotServiceTypes.Bot)
    for _,data in LeaderboardService.Entities do
        if data.entity == entity then
            return data
        end
    end
end

function LeaderboardService._AddEntity(entity: Player | BotServiceTypes.Bot)
    table.insert(LeaderboardService.Entities, {
        entity = entity,
        value = ValueCache.GetPlayerValue(entity, "Value") or 0
    })
end

function LeaderboardService._RemoveEntity(entity: Player | BotServiceTypes.Bot)
    local index = nil
    for i,data in LeaderboardService.Entities do
        if data.entity == entity then
            index = i
            break
        end
    end

    if index then
        table.remove(LeaderboardService.Entities, index)
    end
end


return LeaderboardService