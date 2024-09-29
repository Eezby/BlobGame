local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local Services = ServerScriptService.Services
local CharacterEvents = require(Services.CharacterEvents)
local BotService = require(Services.BotService)

local ValuePurchases = {}

ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "Revenge")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    local killer = ValueCache.GetPlayerValue(player, "Killer")
    if not killer then return false, "No killer" end

    CharacterEvents.KillEntity(killer, player)

    return true
end




return ValuePurchases