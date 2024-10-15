local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local StarterPack = {}

StarterPack.ProductType = "DevProducts"
StarterPack.ProductData = ProductData.Get(StarterPack.ProductType, "StarterPack")

function StarterPack.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    local currentCurrency = ValueCache.GetPlayerValue(player, "Diamonds")
    ValueCache.SetPlayerValue(player, "Diamonds", currentCurrency + StarterPack.ProductData.Values.Currency, player)

    local currentValue = ValueCache.GetPlayerValue(player, "Value")
    ValueCache.SetPlayerValue(player, "Value", currentValue + StarterPack.ProductData.Values.Value, Players:GetPlayers())
    
    local currentSpeedMultiplier = ValueCache.GetPlayerValue(recipient, "SpeedMultiplier") or 0
    ValueCache.SetPlayerValue(recipient, "SpeedMultiplier", currentSpeedMultiplier + StarterPack.ProductData.Values.Speed)

    return true
end



return StarterPack