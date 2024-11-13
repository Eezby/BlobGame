local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CurrencyProducts = {}
CurrencyProducts.Ui = nil

function CurrencyProducts.FrameworkStart()
    CurrencyProducts.Ui = PlayerGui:WaitForChild("CurrencyProducts")

    local frame = CurrencyProducts.Ui:WaitForChild("Frame")
    local container = frame:WaitForChild("Container")
        local content = container:WaitForChild("Content")
            local smallCurrency = content:WaitForChild("SmallCurrency")
            local mediumCurrency = content:WaitForChild("MediumCurrency")
            local largeCurrency = content:WaitForChild("LargeCurrency")
    local close = container:WaitForChild("Close")

    close.Activated:Connect(CurrencyProducts.Close)

    smallCurrency.Purchase.Activated:Connect(function()
        if CurrencyProducts.PurchaseLock then return end

        CurrencyProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "SmallCurrency")
        CurrencyProducts.PurchaseLock = false
    end)

    mediumCurrency.Purchase.Activated:Connect(function()
        if CurrencyProducts.PurchaseLock then return end

        CurrencyProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "MediumCurrency")
        CurrencyProducts.PurchaseLock = false
    end)

    largeCurrency.Purchase.Activated:Connect(function()
        if CurrencyProducts.PurchaseLock then return end

        CurrencyProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "LargeCurrency")
        CurrencyProducts.PurchaseLock = false
    end)
end

function CurrencyProducts.Toggle()
    if CurrencyProducts.Ui.Enabled then
        CurrencyProducts.Close()
    else
        CurrencyProducts.Open()
    end
end

function CurrencyProducts.Open()
    CurrencyProducts.Ui.Enabled = true
end

function CurrencyProducts.Close()
    CurrencyProducts.Ui.Enabled = false
end

return CurrencyProducts
