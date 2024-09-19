local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))

local Leaderstats = {}

local function _warn(...)
    warn("[OnJoin / Leaderstats]", ..., debug.traceback())
end

local function getLeaderstatValueObject(player: Player, valueName: string)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return nil end

    local netWorth = leaderstats:FindFirstChild(valueName)
    return netWorth
end

function Leaderstats.Init()
    ValueCache.SetCallback("NetWorth", function(data: ValueCache.Callback)
        local valueObject = getLeaderstatValueObject(data.player, "Net Worth")
        print'got'
        if not valueObject then
            return
        end

        valueObject.Value = SharedFunctions.Abbreviate(data.value)
    end)

    ValueCache.SetCallback("Kills", function(data: ValueCache.Callback)
        local valueObject = getLeaderstatValueObject(data.player, "Kills")
        if not valueObject then
            return
        end

        valueObject.Value = SharedFunctions.Abbreviate(data.value)
    end)
end

function Leaderstats.Create(player: Player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local gotNetWorth, netWorth = DataService.UpdateNetWorth(player)
    if not gotNetWorth then
        _warn("Failed to get net worth for player: ", netWorth, player)
    end

    local gotKillsSuccess, kills = DataService.GetData(player, "Stats", "Kills")
    if not gotKillsSuccess then
        _warn("Failed to get kills for player: ", kills, player)
    end

    local netWorthObject = Instance.new("StringValue")
    netWorthObject.Name = "Net Worth"
    netWorthObject.Value = if gotNetWorth then SharedFunctions.Abbreviate(netWorth) else 0
    netWorthObject.Parent = leaderstats

    local killsObject = Instance.new("StringValue")
    killsObject.Name = "Kills"
    killsObject.Value = if gotKillsSuccess then SharedFunctions.Abbreviate(kills) else 0
    killsObject.Parent = leaderstats
end

return Leaderstats