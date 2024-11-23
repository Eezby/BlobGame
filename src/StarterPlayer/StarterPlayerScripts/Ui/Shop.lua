local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Shop = {}
Shop.Ui = nil
Shop.Remote = nil

function Shop.FrameworkInit()
    Shop.Remote = Warp.Client("ShopService")
end

function Shop.FrameworkStart()
    Shop.Ui = PlayerGui:WaitForChild("Shop")

    local frame = Shop.Ui:WaitForChild("Frame")
        local container = frame:WaitForChild("Container")
            local close = container:WaitForChild("Close")
            local content = container:WaitForChild("Content")
                local starterPack = content:WaitForChild("StarterPack")
                    local starterPackPurchase = starterPack:WaitForChild("Purchase")
                local valuePacks = content:WaitForChild("ValuePacks")
                    local smallValue = valuePacks:WaitForChild("SmallValue")
                    local mediumValue = valuePacks:WaitForChild("MediumValue")
                    local largeValue = valuePacks:WaitForChild("LargeValue")
                local passPair1 = content:WaitForChild("PassPair1")
                    local magnetPass = passPair1:WaitForChild("MagnetPass")
                local passPair2 = content:WaitForChild("PassPair2")
                    local currencyPass = passPair2:WaitForChild("CurrencyPass")
                    local valuePass = passPair2:WaitForChild("ValuePass")

    close.Activated:Connect(Shop.Close)

    -- Setup products
    starterPackPurchase.Activated:Connect(function()
        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "StarterPack")
        if wasPurchased then
            starterPack.PurchaseShade.Visible = true
            starterPackPurchase.Visible = false
        end
    end)

    magnetPass.Activated:Connect(function()
        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "Magnet")
        if wasPurchased then
            magnetPass.Visible = false
        end
    end)

    currencyPass.Activated:Connect(function()
        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "DoubleCurrency")
        if wasPurchased then
            currencyPass.Visible = false
        end
    end)

    valuePass.Activated:Connect(function()
        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "DoubleGrowth")
        if wasPurchased then
            valuePass.Visible = false
        end
    end)

    for _, ui in valuePacks:GetChildren() do
        if not ui:IsA("ImageButton") then continue end

        ui.Activated:Connect(function()
            TransactionHandler.Purchase(LocalPlayer, LocalPlayer, ui.Name)
        end)
    end
end

function Shop.Toggle()
    if Shop.Ui.Enabled then
        Shop.Close()
    else
        Shop.Open()
    end
end

function Shop.Open()
    Shop.Ui.Enabled = true
end

function Shop.Close()
    Shop.Ui.Enabled = false
end

return Shop