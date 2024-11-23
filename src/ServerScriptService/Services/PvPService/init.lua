local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Sounds = Assets:WaitForChild("Sounds")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility.ValueCache)
local AudioService = require(Utility.AudioService)

local Services = ServerScriptService:WaitForChild("Services")
local CharacterEvents = require(Services.CharacterEvents)
local DataService = require(Services.DataService)
local BotService = require(Services.BotService)
local BotServiceTypes = require(Services.BotService.Types)

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local ChatService = require(RepModules.ChatService)

local ChatMessages = require(script.ChatMessages)

local PvPService = {}

function PvPService.FrameworkStart()
    while true do
        task.wait(0.1)

        PvPService._CheckPlayers()
        PvPService._CheckBots()
    end
end

function PvPService.KillPlayer(entity: Player | BotServiceTypes.Bot, killer: Player | BotServiceTypes.Bot)
    local playerValue = ValueCache.GetPlayerValue(entity, "Value") or 0
    local killerValue = ValueCache.GetPlayerValue(killer, "Value") or 0

    local isEntityPlayer = entity:IsA("Player")
    local isKillerPlayer = killer:IsA("Player")

    AudioService.Play(Sounds.Eat, SoundService.Sfx)

    DataService.AddKill(killer)
    DataService.AddDeath(entity)

    ValueCache.SetPlayerValue(killer, "Value", killerValue + playerValue, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "Killer", killer)

    DataService.UpdateCurrency(killer, "Diamonds", math.floor(playerValue/4))

    CharacterEvents.KillEntity(entity, killer)

    for _,messagePlayer in Players:GetPlayers() do
        ChatService.SendMessage(messagePlayer, `{killer.DisplayName} ({killerValue}) ate {entity.DisplayName} ({playerValue})`)
    end

    -- Bot rage messages
    if isKillerPlayer and not isEntityPlayer then
        local rageChance = math.random(1,4)
        if rageChance <= 2 then
            task.delay(rageChance, function()
                local entityRandom = Random.new(entity.UserId)
                local r = entityRandom:NextInteger(50,255)
                local g = entityRandom:NextInteger(50,255)
                local b = entityRandom:NextInteger(50,255)

                local chatMessage = ChatMessages[math.random(1,#ChatMessages)]:lower()
                for _,messagePlayer in Players:GetPlayers() do
                    ChatService.SendMessage(messagePlayer, `<font color="rgb({r},{g},{b})">{entity.DisplayName}:</font> {chatMessage}`)
                end
            end)
        end
    end
end


function PvPService._CheckPlayers()
    for _,player in Players:GetPlayers() do
        task.spawn(PvPService._CheckEntity, player)
    end
end

function PvPService._CheckBots()
    for _,bot in BotService.ActiveBots do
        task.spawn(PvPService._CheckEntity, bot)
    end
end

function PvPService._CheckEntity(entity: Player | BotServiceTypes.Bot)
    local character = entity.Character
    if not character then
        return
    end

    local playerPosition = character.HumanoidRootPart.Position * Vector3.new(1,0,1)
    local _,size = character:GetBoundingBox()
    local playerSize = size.X / 2

    for _,otherPlayer in Players:GetPlayers() do
        if otherPlayer == entity then continue end

        local otherCharacter = otherPlayer.Character
        if not otherCharacter then continue end

        local _,size = otherCharacter:GetBoundingBox()
        local otherPlayerSize = size.X / 2
        local otherPlayerPosition = otherCharacter.HumanoidRootPart.Position * Vector3.new(1,0,1)

        if ValueCache.GetPlayerValue(otherPlayer, "SpawnProtection") then
            continue
        end

        -- If overlapping by 50% or more, kill smaller player
        if (playerPosition - otherPlayerPosition).Magnitude <= (playerSize + otherPlayerSize) then
            local playerValue = ValueCache.GetPlayerValue(entity, "Value") or 0
            local otherPlayerValue = ValueCache.GetPlayerValue(otherPlayer, "Value") or 0

            if playerValue > otherPlayerValue then
                PvPService.KillPlayer(otherPlayer, entity)
            else
                PvPService.KillPlayer(entity, otherPlayer)
            end
        end
    end

    for _,bot in BotService.ActiveBots do
        if bot == entity then continue end

        local otherCharacter = bot.Character
        if not otherCharacter then continue end

        if ValueCache.GetPlayerValue(bot, "SpawnProtection") then
            continue
        end

        local _,size = otherCharacter:GetBoundingBox()
        local otherPlayerSize = size.X / 2
        local otherPlayerPosition = otherCharacter.HumanoidRootPart.Position * Vector3.new(1,0,1)

        -- If overlapping by 50% or more, kill smaller player
        if (playerPosition - otherPlayerPosition).Magnitude <= (playerSize + otherPlayerSize) then
            local playerValue = ValueCache.GetPlayerValue(entity, "Value") or 0
            local otherPlayerValue = ValueCache.GetPlayerValue(bot, "Value") or 0

            if playerValue > otherPlayerValue then
                PvPService.KillPlayer(bot, entity)
            else
                PvPService.KillPlayer(entity, bot)
            end
        end
    end
end

return PvPService