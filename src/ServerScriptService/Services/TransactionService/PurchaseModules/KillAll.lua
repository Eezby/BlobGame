local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Services = ServerScriptService.Services
local CharacterEvents = require(Services.CharacterEvents)
local BotService = require(Services.BotService)

local ValuePurchases = {}

ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "KillAll")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    for _,otherPlayer in Players:GetPlayers() do
        if otherPlayer == recipient then continue end
        CharacterEvents.KillEntity(otherPlayer, recipient)
    end

    for _,bot in BotService.ActiveBots do
        CharacterEvents.KillEntity(bot, recipient)
    end

    return true
end




return ValuePurchases