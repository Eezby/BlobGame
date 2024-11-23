local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Data = ReplicatedStorage.Data
local ProductData = require(Data.ProductData)

local Services = ServerScriptService.Services
local TransactionService = require(Services.TransactionService)

local Packages = ReplicatedStorage.Packages
local Warp = require(Packages.Warp)

local ShopService = {}
ShopService.Remote = nil

function ShopService.FrameworkInit()
    ShopService.Remote = Warp.Server("ShopService")

    ShopService.Remote:Connect(function(player: Player, action: string, data: any)
        if action == "Purchase" then
            return ShopService.Purchase(player, data.recipient, data.productId, data.purchaseData)
        end
    end)
end

function ShopService.Purchase(player: Player, recipient: Player, productId: number, purchaseData: table?)
    local productData, categoryName = ProductData.GetByProductId(productId)
    if categoryName == "DevProducts" or categoryName == "GamePasses" then
        local successfullyPrompted, promise = ShopService._ExternalPurchase(player, recipient, productData, purchaseData)
        if not successfullyPrompted then
            return false
        end

        return promise:expect()
    end

    return false
end

function ShopService._ExternalPurchase(player: Player, recipient: Player, productData: any, purchaseData: table?)
    return TransactionService.PromptPurchase(player, recipient, productData.Id, purchaseData)
end

return ShopService