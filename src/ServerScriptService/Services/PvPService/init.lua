local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility.ValueCache)

local Services = ServerScriptService:WaitForChild("Services")
local CharacterEvents = require(Services.CharacterEvents)
local DataService = require(Services.DataService)
local BotServiceTypes = require(Services.BotService.Types)

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local ChatService = require(RepModules.ChatService)

local PvPService = {}

function PvPService.FrameworkStart()
    while true do
        task.wait(0.1)

        PvPService._CheckPlayers()
    end
end

function PvPService.KillPlayer(entity: Player | BotServiceTypes.Bot, killer: Player | BotServiceTypes.Bot)
    local playerValue = ValueCache.GetPlayerValue(entity, "Value")
    local killerValue = ValueCache.GetPlayerValue(killer, "Value")

    DataService.AddKill(killer)
    DataService.AddDeath(entity)

    ValueCache.SetPlayerValue(killer, "Value", killerValue + playerValue, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "Killer", killer)

    CharacterEvents.KillEntity(entity, killer)

    for _,messagePlayer in Players:GetPlayers() do
        ChatService.SendMessage(messagePlayer, `{killer.DisplayName} ({killerValue}) ate {entity.DisplayName} ({playerValue})`)
    end
end


function PvPService._CheckPlayers()
    for _,player in Players:GetPlayers() do
        PvPService._CheckPlayer(player)
    end
end

function PvPService._CheckPlayer(player: Player)
    local character = player.Character
    if not character then
        return
    end

    local playerPosition = character.HumanoidRootPart.Position * Vector3.new(1,0,1)
    local playerSize = character.Ball.Size.X / 2

    for _,otherPlayer in Players:GetPlayers() do
        if otherPlayer == player then continue end

        local otherCharacter = otherPlayer.Character
        if not otherCharacter then continue end

        local otherPlayerSize = otherCharacter.Ball.Size.X / 2
        local otherPlayerPosition = otherCharacter.HumanoidRootPart.Position * Vector3.new(1,0,1)

        -- If overlapping by 50% or more, kill smaller player
        if (playerPosition - otherPlayerPosition).Magnitude <= (playerSize + otherPlayerSize) then
            if playerSize > otherPlayerSize then
                PvPService.KillPlayer(otherPlayer, player)
            else
                PvPService.KillPlayer(player, otherPlayer)
            end
        end
    end
end



return PvPService