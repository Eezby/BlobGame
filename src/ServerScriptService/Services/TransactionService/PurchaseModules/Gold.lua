local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RepData = ReplicatedStorage.Data
local ProductData = require(RepData.ProductData)

local Gold = {}
Gold.ProductType = "DevProduct"
Gold.ProductData = {}--ProductData.Get(Gold.ProductType, "Gold")

function Gold.Purchased(player: Player, recipient: Player, productName: string, purchaseData: any?)
    return true
end

return Gold