local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local Packages = ReplicatedStorage.Packages
local Warp = require(Packages.Warp)

local TransactionHandler = {}
TransactionHandler.Remote = nil
TransactionHandler.ClientLock = false

function TransactionHandler.FrameworkInit()
    if RunService:IsClient() then
        TransactionHandler.Remote = Warp.Client("ShopService")
    end
end

function TransactionHandler.Purchase(player: Player, recipient: Player, productName: string, purchaseData: table?)
    if RunService:IsClient() then
        if TransactionHandler.ClientLock then return end
        TransactionHandler.ClientLock = true
    end

    local productData = ProductData.GetByProductName(productName)
    local wasPurchased = TransactionHandler.Remote:Invoke(20 * 60, "Purchase", {
        recipient = recipient,
        productId = productData.Id,
        purchaseData = purchaseData
    })

    TransactionHandler.ClientLock = false
    return wasPurchased
end

return TransactionHandler