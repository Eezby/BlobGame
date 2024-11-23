local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)

local Services = ServerScriptService.Services
local ItemCollectionService = require(Services.ItemCollectionService)

local Bot = require(script.Bot)

local MAX_BOTS = 6

local BotService = {}
BotService.ActiveBots = {}
BotService.BotAdded = Signal.new()
BotService.BotRemoved = Signal.new()

function BotService.FrameworkInit()
end

function BotService.FrameworkStart()
    while true do
        task.wait(1)

        local maxPlayers = Players.MaxPlayers
        local currentPlayers = #Players:GetPlayers()

        local missingPlayers = math.min(maxPlayers, MAX_BOTS) - (currentPlayers + #BotService.ActiveBots)
        if missingPlayers > 0 then
            for i = 1,missingPlayers do
                BotService.CreateBot()
            end
        end

        if #BotService.ActiveBots + #Players:GetPlayers() > maxPlayers then
            BotService.RemoveBot(BotService.ActiveBots[1])
        end
    end
end

function BotService.CreateBot()
    local bot = Bot.new()
    table.insert(BotService.ActiveBots, bot)

    bot:CreateCharacter()
    bot:Start()

    BotService.BotAdded:Fire(bot)

    return bot
end

function BotService.RemoveBot(bot)
    local index = table.find(BotService.ActiveBots, bot)
    if index then
        table.remove(BotService.ActiveBots, index)
    end

    BotService.BotRemoved:Fire(bot)
end

function BotService.GetBotFromCharacter(character: Model)
    for _,bot in BotService.ActiveBots do
        if bot.Character == character then
            return bot
        end
    end
end

return BotService