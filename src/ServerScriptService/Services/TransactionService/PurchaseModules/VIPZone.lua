local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = ServerScriptService.Services
local DataService = require(Services.DataService)

local Utility = ReplicatedStorage.Utility
local SharedFunctions = require(Utility.SharedFunctions)

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local VIPZone = {}
VIPZone.ProductType = "DevProducts"
VIPZone.ProductData = ProductData.Get(VIPZone.ProductType, "VIPZone")

function VIPZone.Purchased(player: Player, recipient: Player, productId: string, purchaseData: any?)
    local productData = ProductData.GetByProductId(productId)

    local expiration = SharedFunctions.GetUTCTime() + productData.Value
    return DataService.AddVIPStatus(player, expiration)
end

return VIPZone