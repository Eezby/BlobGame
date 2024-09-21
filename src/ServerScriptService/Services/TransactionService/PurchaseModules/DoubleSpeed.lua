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
    local currentSpeed = recipient.Character.Humanoid.WalkSpeed
    recipient.Character.Humanoid.WalkSpeed = currentSpeed * ValuePurchases.ProductData.Value

    return true
end



return ValuePurchases