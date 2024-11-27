local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Data = ReplicatedStorage:WaitForChild("Data")
local SkinData = require(Data:WaitForChild("SkinData"))
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Components = require(ReplicatedStorage:WaitForChild("Components"))

local Skins = {}
Skins.Ui = nil
Skins.Remote = nil
Skins.Locked = false
Skins.PlayerSkins = {}

local function updateSkins()
    local success, ownedSkins = Skins.GetOwnedSkins()
    if not success then return end

    local equippedSkin = ValueCache.GetPlayerValue(LocalPlayer, "Skin")
    for name,skin in Skins.PlayerSkins do
        if name == equippedSkin then
            skin.Equip.Label.Text = "Equipped"
        else
            skin.Equip.Label.Text = "Equip"
        end

        if table.find(ownedSkins, name) then
            skin.Purchase.Visible = false
            skin.Equip.Visible = true
        else
            skin.Purchase.Visible = true
            skin.Equip.Visible = false
        end
    end
end

function Skins.FrameworkInit()
    Skins.Remote = Warp.Client("SkinService")
end

function Skins.FrameworkStart()
    Skins.Ui = PlayerGui:WaitForChild("Skins")

    local templates = Skins.Ui:WaitForChild("Templates")
    local frame = Skins.Ui:WaitForChild("Frame")
        local container = frame:WaitForChild("Container")
            local close = container:WaitForChild("Close")
            local content = container:WaitForChild("Content")

    close.Activated:Connect(Skins.Close)

    ValueCache.SetCallback("Skin", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= LocalPlayer then return end
        updateSkins()
    end)

    for _,skin in SkinData.Skins do
        local skinItem = templates.SkinItem:Clone()
        skinItem.Visible = true
        skinItem.Item.BackgroundColor3 = GlobalConstants.RarityColors[skin.Rarity]
        skinItem.Name = skin.Name
        skinItem.LayoutOrder = skin.Price or 0
        skinItem.Item.Label.Text = skin.Name:upper()

        if skin.NotPurchasable then
            skinItem.Purchase.Visible = false
            skinItem.Equip.Visible = true
            skinItem.Item.Price.Visible = false
        else
            skinItem.Item.Price.Label.Text = SharedFunctions.CommaValue(skin.Price)
        end

        skinItem.Parent = content

        Skins.PlayerSkins[skin.Name] = skinItem
    
        Components.ApplyComponent("HoverBounce", skinItem.Purchase)
        Components.ApplyComponent("HoverBounce", skinItem.Equip)

        skinItem.Purchase.Activated:Connect(function()
            Skins.Purchase(skin.Name)
        end)

        skinItem.Equip.Activated:Connect(function()
            if skin.Name == ValueCache.GetPlayerValue(LocalPlayer, "Skin") then return end
            Skins.Equip(skin.Name)
        end)
    end

    local buffer = Instance.new("Frame")
    buffer.Transparency = 1
    buffer.Size = UDim2.fromScale(1, 0.1)
    buffer.LayoutOrder = 100000000000
    buffer.Parent = content

    updateSkins()
end

function Skins.Toggle()
    if Skins.Ui.Enabled then
        Skins.Close()
    else
        Skins.Open()
    end
end

function Skins.Open()
    Skins.Ui.Enabled = true
end

function Skins.Close()
    Skins.Ui.Enabled = false
end

function Skins.Purchase(skinName: string)
    local purchaseSuccess = Skins.Remote:Invoke(30, "Purchase", {
        skinName = skinName
    })

    if purchaseSuccess then
        Skins.PlayerSkins[skinName].Purchase.Visible = false
        Skins.PlayerSkins[skinName].Equip.Visible = true
    end
end

function Skins.Equip(skinName: string)
    Skins.Remote:Fire(true, "Equip", {
        skinName = skinName
    })
end

function Skins.GetOwnedSkins()
    return Skins.Remote:Invoke(30, "GetSkins")
end

return Skins