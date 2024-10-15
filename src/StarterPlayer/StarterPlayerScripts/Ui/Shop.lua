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
Shop.Locked = false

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

    close.Activated:Connect(Shop.Close)

    -- Setup products
    starterPackPurchase.Activated:Connect(function()
        if Shop.Locked then return end

        Shop.Locked = true
        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "StarterPack")
        if wasPurchased then
            starterPack.PurchaseShade.Visible = true
            starterPackPurchase.Visible = false
        end
        Shop.Locked = false
    end)

    for _, ui in valuePacks:GetChildren() do
        if not ui:IsA("ImageButton") then continue end

        ui.Activated:Connect(function()
            if Shop.Locked then return end

            Shop.Locked = true
            TransactionHandler.Purchase(LocalPlayer, LocalPlayer, ui.Name)
            Shop.Locked = false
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