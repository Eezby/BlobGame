local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local Services = ServerScriptService.Services
local GamePassService = require(Services.GamePassService)

local ValuePurchases = {}

ValuePurchases.ProductType = "GamePasses"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "Magnet")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    GamePassService.SetOwnedGamePass(recipient, ValuePurchases.ProductData.Id, true)
    GamePassService.Activate(recipient, "Magnet")
    return true
end



return ValuePurchases