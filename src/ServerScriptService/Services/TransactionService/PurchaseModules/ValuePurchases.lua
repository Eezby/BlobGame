local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage.Utility
local ValueCache = require(Utility.ValueCache)

local Data = ReplicatedStorage.Data

local ProductData = require(Data.ProductData)

local ValuePurchases = {}
ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "ValuePurchases")

function ValuePurchases.Purchased(player: Player, recipient: Player, productId: string, purchaseData: any?)
    local productData = ProductData.GetByProductId(productId)
    
    local currentValue = ValueCache.GetPlayerValue(player, "Value")
    ValueCache.SetPlayerValue(player, "Value", currentValue + productData.Value, Players:GetPlayers())
    
    return true
end

return ValuePurchases