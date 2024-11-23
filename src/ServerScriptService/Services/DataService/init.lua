local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Promise = require(Packages.Promise)

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local Services = ServerScriptService:WaitForChild("Services")
local GamePassService = require(Services.GamePassService)

local Data = ReplicatedStorage:WaitForChild("Data")
local ProductData = require(Data:WaitForChild("ProductData"))

local ProfileService = require(script.ProfileService)
local ProfileTemplate = require(script.ProfileTemplate)

local STORE_NAME = "Test1"

export type CurrencyType = "Diamonds"
export type PurchaseData = {
    productId: number,
    purchaseId: string,
    robuxSpent: number,
    isRobloxAutomaticRetry: boolean,
    isGift: boolean
}

local DataService = {}
DataService.PlayerDataStore = nil
DataService.ActiveProfiles = {}
DataService.LoadedData = {}

local function _silent(...)
    if not RunService:IsStudio() then return end
    print("[DataService]", ...)
end

local function _warn(...)
    print("[DataService]", ..., debug.traceback())
end

function DataService.FrameworkInit()
    DataService.PlayerDataStore = ProfileService.GetProfileStore(STORE_NAME, ProfileTemplate.Get())
end

function DataService.GetProfile(player: Player): (boolean, table?)
    local profile = DataService.ActiveProfiles[player]
    if not profile then
        return false
    end

    return true, profile
end

function DataService.GetData(player: Player, ...): (boolean, any?)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    local args = {...}
    if #args == 0 then
        return true, profile.Data
    end

    local dataPointer = profile.Data
    for i, key in args do
        if not dataPointer[key] then
            return false, `Data index not found: {table.concat(args, ".")}`
        end

        dataPointer = dataPointer[key]
    end

    return true, dataPointer
end

function DataService.WhenDataLoadsAsync(player: Player)
    return Promise.new(function(resolve, reject)
        while player ~= nil and player:IsDescendantOf(Players) and not DataService.LoadedData[player] do
            task.wait()
        end

        if player == nil or not player:IsDescendantOf(Players) then
            reject("Player left the game")
            return
        end

        resolve()
    end)
end

function DataService.UpdateCurrency(player: Player, currencyType: CurrencyType, amount: number): (boolean, number?)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    local currency = profile.Data.Currencies[currencyType]
    if not currency then
        return false, "Currency not found"
    end

    if currencyType == "Diamonds" and amount > 0 and GamePassService.DoesUserOwnGamePass(player, ProductData.Categories.GamePasses.DoubleCurrency.Id) then
        amount *= 2
    end

    currency = currency + amount
    profile.Data.Currencies[currencyType] = currency

    ValueCache.SetPlayerValue(player, currencyType, currency, player)

    return true, currency, amount
end

function DataService.AddKill(player: Player)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    profile.Data.Stats.Kills += 1
    profile.Data.Stats.Streak += 1

    ValueCache.SetPlayerValue(player, "Kills", profile.Data.Stats.Kills)
    ValueCache.SetPlayerValue(player, "Streak", profile.Data.Stats.Streak)

    return true
end

function DataService.AddDeath(player: Player)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    profile.Data.Stats.Deaths += 1
    profile.Data.Stats.Streak = 0
    
    ValueCache.SetPlayerValue(player, "Deaths", profile.Data.Stats.Deaths)
    ValueCache.SetPlayerValue(player, "Streak", 0)

    return true
end

function DataService.AddVIPStatus(player: Player, expiration: number)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    profile.Data.VIPStatus.Active = true
    profile.Data.VIPStatus.Expiration = expiration

    ValueCache.SetPlayerValue(player, "VIPStatus", profile.Data.VIPStatus, player)

    return true
end

function DataService.SetSkin(player: Player, skinName: string)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    profile.Data.Skin = skinName
    ValueCache.SetPlayerValue(player, "Skin", skinName, player)

    return true
end

function DataService.AddPurchaseHistory(player: Player, productType: string, purchaseData: PurchaseData)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    table.insert(profile.Data.PurchaseHistory, {
        productType = productType,
        productId = purchaseData.productId,
        purchaseId = purchaseData.purchaseId,
        robuxSpent = purchaseData.robuxSpent,
        isRobloxAutomaticRetry = purchaseData.isRobloxAutomaticRetry,
        isGift = purchaseData.isGift,
        timestamp = SharedFunctions.GetUTCTime()
    })

    return true
end

------------------------------------------------------------------------------

function DataService._LoadPlayer(player: Player): (boolean, table, boolean?)
    while not DataService.PlayerDataStore and player:IsDescendantOf(Players) do
        task.wait()
    end

    if not player:IsDescendantOf(Players) then
        return
    end

    local profile = DataService.PlayerDataStore:LoadProfileAsync("Player_" .. player.UserId)
    if profile == nil then
        player:Kick("Error loading data, please try joining the game again.")
        return false
    end

    profile:AddUserId(player.UserId)
    profile:Reconcile()

    profile:ListenToRelease(function()
        if RunService:IsStudio() then return end
        if player:GetAttribute("LeftGame") then return end

        player:Kick("Your data was loaded on another device. Please try joining the game again.")
    end)

    -- Player left the game after doing data checks
    if not player:IsDescendantOf(Players) then
        profile:Release()
        return false
    end

    DataService.ActiveProfiles[player] = profile

    local isFirstTimeUser = profile.Data.IsFirstTimeUser
    if isFirstTimeUser then
        _silent("✨First time user detected for", player.Name)
        profile.Data.IsFirstTimeUser = false
    end

    local currentTime = SharedFunctions.GetUTCTime()
    if profile.Data.VIPStatus.Expiration < currentTime then
        profile.Data.VIPStatus.Active = false
    end

    DataService.LoadedData[player] = true
    _silent("🔼Loaded player data for", player.Name)
    return true, profile, isFirstTimeUser
end

function DataService._UnloadPlayer(player: Player)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    player:SetAttribute("LeftGame", true)

    profile:Release()
    DataService.ActiveProfiles[player] = nil
    DataService.LoadedData[player] = nil

    _silent("🔽Unloaded player data for", player.Name)
    return true
end

function DataService._WipeData(player: Player)
    local success, profile = DataService.GetProfile(player)
    if not success or not profile then return false, "No profile" end

    profile.Data.DELETED = true

    DataService.ActiveProfiles[player] = nil
    DataService.PlayerDataStore:WipeProfileAsync("Player_"..player.UserId)
    ProfileService._ReleaseProfileInternally(profile)
    
    player:Kick("Your data has been wiped, you can rejoin.")

    return true
end

return DataService