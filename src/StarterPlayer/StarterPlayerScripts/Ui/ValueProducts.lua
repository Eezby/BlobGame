local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))

local ValueProducts = {}
ValueProducts.Ui = nil
ValueProducts.PurchaseLock = false

function ValueProducts.FrameworkStart()
    ValueProducts.Ui = PlayerGui:WaitForChild("ValueProducts")

    local frame = ValueProducts.Ui:WaitForChild("Frame")
        local container = frame:WaitForChild("Container")
            local content = container:WaitForChild("Content")
                local smallValue = content:WaitForChild("SmallValue")
                local mediumValue = content:WaitForChild("MediumValue")
                local largeValue = content:WaitForChild("LargeValue")
        local close = container:WaitForChild("Close")

    close.Activated:Connect(ValueProducts.Close)

    smallValue.Purchase.Activated:Connect(function()
        if ValueProducts.PurchaseLock then return end

        ValueProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "SmallValue")
        ValueProducts.PurchaseLock = false
    end)

    mediumValue.Purchase.Activated:Connect(function()
        if ValueProducts.PurchaseLock then return end

        ValueProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "MediumValue")
        ValueProducts.PurchaseLock = false
    end)

    largeValue.Purchase.Activated:Connect(function()
        if ValueProducts.PurchaseLock then return end

        ValueProducts.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "LargeValue")
        ValueProducts.PurchaseLock = false
    end)
end

function ValueProducts.Toggle()
    if ValueProducts.Ui.Enabled then
        ValueProducts.Close()
    else
        ValueProducts.Open()
    end
end

function ValueProducts.Open()
    ValueProducts.Ui.Enabled = true
end

function ValueProducts.Close()
    ValueProducts.Ui.Enabled = false
end

return ValueProducts
