local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Boosts = {}
Boosts.ProductType = "InGame"
Boosts.ProductData = ProductData.Get(Boosts.ProductType, "Boosts")

function Boosts.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    return true
end

return Boosts