local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Services = ServerScriptService.Services
local CharacterEvents = require(Services.OnJoin.CharacterEvents)

local ValuePurchases = {}

ValuePurchases.ProductType = "DevProducts"
ValuePurchases.ProductData = ProductData.Get(ValuePurchases.ProductType, "KillAll")

function ValuePurchases.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    for _,player in Players:GetPlayers() do
        if player == recipient then continue end
        CharacterEvents.KillPlayer(player)
    end

    return true
end




return ValuePurchases