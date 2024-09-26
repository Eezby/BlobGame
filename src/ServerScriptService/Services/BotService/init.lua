local ServerScriptService = game:GetService("ServerScriptService")

local Services = ServerScriptService.Services
local ItemCollectionService = require(Services.ItemCollectionService)

local Bot = require(script.Bot)

local BotService = {}
BotService.ActiveBots = {}

function BotService.FrameworkInit()
end

function BotService.FrameworkStart()
    local bot = BotService.CreateBot()
    task.wait(1)
    bot:Start()
    table.insert(BotService.ActiveBots, bot)

    while true do
        task.wait(0.25)

        for _,bot in BotService.ActiveBots do
            for _,itemData in ItemCollectionService.ActiveItems do
                for _,item in itemData.Items do
                    local wasCollected = ItemCollectionService.CollectItem(bot, item.id)
                    if wasCollected then
                        print'test'
                    end
                end
            end
        end
    end
end

function BotService.CreateBot()
    return Bot.new()
end

function BotService.GetBotFromCharacter(character: Model)
    for _,bot in BotService.ActiveBots do
        if bot.Character == character then
            return bot
        end
    end
end

return BotService