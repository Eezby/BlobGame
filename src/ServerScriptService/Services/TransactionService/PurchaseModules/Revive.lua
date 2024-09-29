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
ValuePurchases.ProductData = {
    ProductData.Get(ValuePurchases.ProductType, "Revive1"),
    ProductData.Get(ValuePurchases.ProductType, "Revive2"),
    ProductData.Get(ValuePurchases.ProductType, "Revive3"),
}

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    local value = ValueCache.GetPlayerValue(player, "Value")
    local speedMultiplier = ValueCache.GetPlayerValue(player, "SpeedMultiplier")

    local revives = ValueCache.GetPlayerValue(player, "Revives") or 0

    CharacterEvents.CreateCharacter(player)
    CharacterEvents._Added(player.Character, value, speedMultiplier, revives + 1)
    
    return true
end




return ValuePurchases