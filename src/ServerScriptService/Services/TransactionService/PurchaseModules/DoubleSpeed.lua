local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local ValuePurchases = {}

ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "DoubleSpeed")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    local currentSpeedMultiplier = ValueCache.GetPlayerValue(recipient, "SpeedMultiplier") or 0
    ValueCache.SetPlayerValue(recipient, "SpeedMultiplier", currentSpeedMultiplier + ValuePurchases.ProductData.Value)

    return true
end



return ValuePurchases