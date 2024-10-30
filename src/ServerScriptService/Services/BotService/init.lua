local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)

local Services = ServerScriptService.Services
local ItemCollectionService = require(Services.ItemCollectionService)

local MAX_BOTS = 5

local Bot = require(script.Bot)

local BotService = {}
BotService.ActiveBots = {}
BotService.BotAdded = Signal.new()
BotService.BotRemoved = Signal.new()

function BotService.FrameworkInit()
end

function BotService.FrameworkStart()
    while true do
        task.wait(0.25)

        for _,bot in BotService.ActiveBots do
            for _,itemData in ItemCollectionService.ActiveItems do
                for _,item in itemData.Items do
                    ItemCollectionService.CollectItem(bot, item.id)
                end
            end
        end

        local missingPlayers = math.min(Players.MaxPlayers, MAX_BOTS) - (#Players:GetPlayers() + #BotService.ActiveBots)
        if missingPlayers > 0 then
            for i = 1,missingPlayers do
                BotService.CreateBot()
            end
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