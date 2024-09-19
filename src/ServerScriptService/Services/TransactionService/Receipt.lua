local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local Services = ServerScriptService.Services
local DataService = require(Services.DataService)

local Receipt = {}

local function _silent(...)
    if RunService:IsStudio() then
        print("[TransactionService]", ...)
    end
end

function Receipt.ProcessDevProductReceipt(receiptInfo: table, purchaseInfo: any, purchaseModule: any, isRobloxAutomaticRetry: boolean)
    local player = purchaseInfo.player
    local recipient = purchaseInfo.recipient
    local productId = purchaseInfo.productId
    local purchaseData = purchaseInfo.purchaseData

    if not player or not player:IsDescendantOf(Players) then
        _silent("🔴 Purchase failed for player: ", player.Name, " with product id: ", productId, " because: ", "Player is not in the game")
        return Enum.ProductPurchaseDecision.NotProcessedYet, "Player is not in the game"
    end

    if not recipient or not recipient:IsDescendantOf(Players) then
        _silent("🔴 Purchase failed for player: ", player.Name, " with product id: ", productId, " because: ", "Recipient is not in the game")
        return Enum.ProductPurchaseDecision.NotProcessedYet, "Recipient is not in the game"
    end

    if not purchaseModule then
        _silent("🔴 Purchase failed for player: ", player.Name, " with product id: ", productId, " because: ", "Invalid product id: " .. productId)
        return Enum.ProductPurchaseDecision.NotProcessedYet, "Invalid product id: " .. productId
    end

    local wasPurchaseSuccessful, failureReason = pcall(purchaseModule.Purchased, player, recipient, productId, purchaseData)
    if not wasPurchaseSuccessful then
        _silent("🔴 Purchase failed for player: ", player.Name, " with product id: ", productId, " because: ", failureReason)
        return Enum.ProductPurchaseDecision.NotProcessedYet, failureReason
    end

    DataService.AddPurchaseHistory(player, "DevProduct", {
        productId = receiptInfo.ProductId,
        purchaseId = receiptInfo.PurchaseId,
        robuxSpent = receiptInfo.CurrencySpent,
        isRobloxAutomaticRetry = isRobloxAutomaticRetry,
        isGift = false
    })

    _silent("🟢 Purchase granted for player: ", player.Name, " with product id: ", productId)

    return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Receipt.ProcessGamePassReceipt()
end

return Receipt