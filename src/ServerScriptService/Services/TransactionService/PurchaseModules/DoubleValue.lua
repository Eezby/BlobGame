local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local ValuePurchases = {}

ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "DoubleValue")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    local currentValue = ValueCache.GetPlayerValue(recipient, "Value")
    ValueCache.SetPlayerValue(recipient, "Value", currentValue * ValuePurchases.ProductData.Value, Players:GetPlayers())

    return true
end



return ValuePurchases