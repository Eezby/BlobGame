local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local CharacterEvents = require(Services.CharacterEvents)

local Data = ReplicatedStorage:WaitForChild("Data")
local SkinData = require(Data:WaitForChild("SkinData"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local SkinService = {}
SkinService.Remote = nil

function SkinService.FrameworkInit()
    SkinService.Remote = Warp.Server("SkinService")

    SkinService.Remote:Connect(function(player: Player, action: string, data: any)
        if action == "Purchase" then
            return SkinService.Purchase(player, data.skinName)
        elseif action == "Equip" then
            SkinService.Equip(player, data.skinName)
        elseif action == "GetSkins" then
            return SkinService.GetSkins(player)
        end
    end)
end

function SkinService.Purchase(player: Player, skinName: string)
    local skin = SkinData.Skins[skinName]
    if not skin then return false, "No skin found" end

    local getDiamondsSuccess, playerDiamonds = DataService.GetData(player, "Currencies", "Diamonds")
    if not getDiamondsSuccess then return false, "Not enough diamonds" end

    if playerDiamonds < skin.Price then
        return false, "Not enough diamonds"
    end

    local getInventorySkinSuccess, inventorySkins = DataService.GetData(player, "Inventory", "Skins")
    if not getInventorySkinSuccess then return false, "Failed to get inventory" end
    if table.find(inventorySkins, skinName) then
        return false, "Already owned"
    end

    local tookCurrencySuccess = DataService.UpdateCurrency(player, "Diamonds", -skin.Price)
    if not tookCurrencySuccess then return false, "Failed process purchase" end

    table.insert(inventorySkins, skinName)

    return true
end

function SkinService.Equip(player: Player, skinName: string)
    local skin = SkinData.Skins[skinName]
    if not skin then return false, "No skin found" end

    local getInventorySkinSuccess, inventorySkins = DataService.GetData(player, "Inventory", "Skins")
    if not getInventorySkinSuccess then return false, "Failed to get inventory" end

    if not table.find(inventorySkins, skinName) then return false, "Not owned" end

    local setSkinSuccess = DataService.SetSkin(player, skinName)
    if not setSkinSuccess then return false, "Failed to set skin" end

    CharacterEvents.ChangeSkin(player, skinName)

    return true
end

function SkinService.GetSkins(player: Player)
    local getInventorySkinSuccess, inventorySkins = DataService.GetData(player, "Inventory", "Skins")
    if not getInventorySkinSuccess then return false, {} end
    
    return true, inventorySkins
end

return SkinService