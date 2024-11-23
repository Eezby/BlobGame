local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)
local Promise = require(Packages.Promise)

local Utility = ReplicatedStorage.Utility
local SharedFunctions = require(Utility.SharedFunctions)

local Receipt = require(script.Receipt)

local TransactionService = {}
TransactionService.PurchaseModules = {}
TransactionService.ActivePurchases = {}

function TransactionService.FrameworkInit()
    for _,module in script.PurchaseModules:GetChildren() do
        if module:IsA("ModuleScript") then
            TransactionService.PurchaseModules[module.Name] = require(module)
        end
    end

    --MarketplaceService.PromptGamePassPurchaseFinished:Connect(Receipt.GamepassPurchased)
    MarketplaceService.ProcessReceipt = TransactionService._ProcessDevProductReceipt

    MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, wasPurchased)
        if not wasPurchased then
            local player = Players:GetPlayerByUserId(userId)
            TransactionService._RemoveActivePurchase(player, productId, false)
        end
    end)

    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, productId, wasPurchased)
        if not wasPurchased then
            TransactionService._RemoveActivePurchase(player, productId, false)
        end
    end)
end

function TransactionService.PromptPurchase(player: Player, recipient: Player, productId: number, purchaseData: any?)
    if not recipient then
        recipient = player
    end

    if not player:IsDescendantOf(Players) then
        return false, "Player is not in the game"
    end

    if not recipient:IsDescendantOf(Players) then
        return false, "Recipient is not in the game"
    end

    local purchaseModule = TransactionService.GetPurchaseModuleById(productId)
    if not purchaseModule then
        return false, "Invalid product ID: " .. productId
    end

    local productType = purchaseModule.ProductType

    if productType == "DevProducts" then
        MarketplaceService:PromptProductPurchase(player, productId, purchaseData)
    elseif productType == "GamePasses" then
        MarketplaceService:PromptGamePassPurchase(player, productId)
    else
        return false, "Invalid product type: " .. productType
    end

    local transactionProcessEvent = Signal.new()
    local transactionProcessPromise = Promise.new(function(resolve)
        local wasPurchased, errorMessage = transactionProcessEvent:Wait()
        resolve(wasPurchased, errorMessage)
    end)

    local activePurchaseId = `{player.UserId}_{productId}`
    TransactionService.ActivePurchases[activePurchaseId] = {
        player = player,
        recipient = recipient,
        productId = productId,
        purchaseData = purchaseData,
        transactionProcessEvent = transactionProcessEvent
    }

    return true, transactionProcessPromise
end

function TransactionService.GetPurchaseModuleById(productId: number)
    for _,module in TransactionService.PurchaseModules do
        local wasFound = SharedFunctions.SearchTable(module.ProductData, "Id", productId)
        if wasFound then
            return module
        end
    end
end

function TransactionService.GetPurchaseModuleByName(productName: string)
    for _,module in TransactionService.PurchaseModules do
        if module.ProductData[productName] then
            return module
        end
    end
end

function TransactionService.GetPurchaseModuleByProductName(productName: string)
    for _,module in TransactionService.PurchaseModules do
        print(module.ProductData)
        local wasFound = SharedFunctions.SearchTable(module.ProductData, "Name", productName)
        if wasFound then
            return module
        end
    end
end

---------------------------------------------------------------

function TransactionService._ProcessDevProductReceipt(receiptInfo: table)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    local activePurchaseId = `{player.UserId}_{receiptInfo.ProductId}`

    local activePurchase = TransactionService.ActivePurchases[activePurchaseId]
    local isRobloxAutomaticRetry = not activePurchase

    if not activePurchase then
        activePurchase = {
            player = player,
            recipient = player,
            productId = receiptInfo.ProductId,
            purchaseData = nil
        }
    end

    local purchaseModule = TransactionService.GetPurchaseModuleById(receiptInfo.ProductId)
    local purchaseReturnResult, failureReason = Receipt.ProcessDevProductReceipt(
        receiptInfo,
        activePurchase,
        purchaseModule,
        isRobloxAutomaticRetry
    )

    local wasPurchaseSuccessful = purchaseReturnResult == Enum.ProductPurchaseDecision.PurchaseGranted
    TransactionService._RemoveActivePurchase(player, receiptInfo.ProductId, wasPurchaseSuccessful, failureReason)

    return purchaseReturnResult
end

function TransactionService._RemoveActivePurchase(player: Player, productId: number, wasPurchased: boolean, failureReason: string?)
    local activePurchaseId = `{player.UserId}_{productId}`
    if not TransactionService.ActivePurchases[activePurchaseId] then
        return
    end

    if TransactionService.ActivePurchases[activePurchaseId].transactionProcessEvent then
        TransactionService.ActivePurchases[activePurchaseId].transactionProcessEvent:Fire(wasPurchased, if wasPurchased then nil else failureReason or "Purchase was cancelled")
    end

    TransactionService.ActivePurchases[activePurchaseId] = nil
end

return TransactionService