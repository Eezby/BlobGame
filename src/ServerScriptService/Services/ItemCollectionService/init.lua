local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Data = ReplicatedStorage:WaitForChild("Data")
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))
local ProductData = require(Data:WaitForChild("ProductData"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local BotServiceTypes = require(Services:WaitForChild("BotService").Types)
local GamePassService = require(Services:WaitForChild("GamePassService"))

local SPAWN_AREAS = {
    Base = {
        MAX_ITEMS = 2000,
        MIN_VALUE = 1,
        MAX_VALUE = 10,
    },

    Vip = {
        MAX_ITEMS = 300,
        MIN_VALUE = 10,
        MAX_VALUE = 25,
        CanCollectCallback = function(player: Player)
            local vipStatus = ValueCache.GetPlayerValue(player, "VIPStatus")
            return vipStatus and vipStatus.Active == true
        end
    }
}

local Item = require(script.Item)

local ItemCollectionService = {}
ItemCollectionService.Remote = nil
ItemCollectionService.ActiveItems = {}
ItemCollectionService.Random = Random.new()
ItemCollectionService.CurrentId = 0
ItemCollectionService.BotService = nil

export type ItemCollectionService = typeof(ItemCollectionService)

function ItemCollectionService.FrameworkInit()
    ItemCollectionService.Remote = Warp.Server("ItemCollectionService")
    Item.Init(ItemCollectionService)
end

function ItemCollectionService.FrameworkStart()
    ItemCollectionService.BotService = require(Services:WaitForChild("BotService"))

    for spawnArea, _ in SPAWN_AREAS do
        ItemCollectionService.ActiveItems[spawnArea] = {
            Items = {},
            Count = 0
        }
    end

    ItemCollectionService._PopulateServer()
end

function ItemCollectionService.CollectItem(entity: Player | BotServiceTypes.Bot, id: string)
    local item, spawnArea = ItemCollectionService.GetItemFromId(id)
    if item then
        if SPAWN_AREAS[spawnArea].CanCollectCallback and not SPAWN_AREAS[spawnArea].CanCollectCallback(entity) then
            return false, "Cannot collect item"
        end

        local wasCollected, failureReason = item:Collect(entity)
        if not wasCollected then
            return false, failureReason
        end

        local isPlayer = Players:GetPlayerFromCharacter(entity.Character) ~= nil

        ItemCollectionService.ActiveItems[spawnArea].Items[id] = nil
        ItemCollectionService.ActiveItems[spawnArea].Count -= 1

        task.spawn(ItemCollectionService._PopulateServer)

        local valueToAdd = if isPlayer then item.value else math.ceil(item.value / 1.5)

        if isPlayer and GamePassService.DoesUserOwnGamePass(entity, ProductData.Categories.GamePasses.DoubleGrowth.Id) then
            valueToAdd *= 2
        end

        local currentValue = ValueCache.GetPlayerValue(entity, "Value") or 0
        ValueCache.SetPlayerValue(entity, "Value", currentValue + valueToAdd, Players:GetPlayers())
        DataService.UpdateCurrency(entity, "Diamonds", GlobalConstants.CurrencyPerItem)

        for _,otherPlayer in Players:GetPlayers() do
            if otherPlayer == entity then continue end
        end

        item.collectedEvent:DisconnectAll()

        if isPlayer then
            ItemCollectionService.Remote:Fire(true, entity, "CollectedItem")
        end

        return true
    end

    return false, "Item not found"
end

function ItemCollectionService.GetItemFromId(id: string)
    for spawnArea, data in ItemCollectionService.ActiveItems do
        for _, item in data.Items do
            if item.id == id then
                return item, spawnArea
            end
        end
    end
end

function ItemCollectionService.GetClosestItem(entity: Player | BotServiceTypes.Bot, position: Vector3, accuracy: number?)
    local closestItem = nil
    local closestDistance = math.huge
    accuracy = accuracy or 1

    for spawnArea, data in ItemCollectionService.ActiveItems do
        if SPAWN_AREAS[spawnArea].CanCollectCallback and not SPAWN_AREAS[spawnArea].CanCollectCallback(entity) then continue end

        for i, item in data.Items do
            if item._collected then continue end
            if i % accuracy ~= 0 then continue end

            local distance = (item.instance.Position - position).Magnitude
            if distance < closestDistance then
                closestItem = item
                closestDistance = distance
            end
        end
    end

    return closestItem
end

function ItemCollectionService.GetNearbyItems(position: Vector3, maxDistance: number, maxCount: number?, accuracy: number?)
    local nearbyItems = {}
    accuracy = accuracy or 1

    for spawnArea, data in ItemCollectionService.ActiveItems do
        for i, item in data.Items do
            if item._collected then continue end
            if i % accuracy ~= 0 then continue end

            local distance = (item.instance.Position - position).Magnitude
            if distance > maxDistance then continue end

            table.insert(nearbyItems, item)

            if maxCount and #nearbyItems >= maxCount then
                return nearbyItems
            end
        end
    end

    return nearbyItems
end

function ItemCollectionService._PopulateServer()
    for spawnArea, data in SPAWN_AREAS do
        local missingItems = data.MAX_ITEMS - ItemCollectionService.ActiveItems[spawnArea].Count

        for i = 1, missingItems do
            local item = Item.new({
                id = ItemCollectionService._GetNextId(),
                position = ItemCollectionService._GetValidPosition(spawnArea),
                value = ItemCollectionService._GetValue(spawnArea)
            })
            ItemCollectionService.ActiveItems[spawnArea].Items[item.id] = item
            ItemCollectionService.ActiveItems[spawnArea].Count += 1
        end
    end
end

function ItemCollectionService._GetValidPosition(spawnArea: string)
    local spawnAreaInstance = workspace.ItemSpawnAreas[spawnArea]
    local size = spawnAreaInstance.Size

    local randomX = ItemCollectionService.Random:NextNumber(-size.X / 2 * 0.95, size.X / 2 * 0.95)
    local randomY = size.Y/2
    local randomZ = ItemCollectionService.Random:NextNumber(-size.Z / 2 * 0.95, size.Z / 2 * 0.95)

    local randomPosition = spawnAreaInstance.Position + Vector3.new(randomX, randomY, randomZ)

    return Vector3.new(
        math.round(randomPosition.X),
        math.round(randomPosition.Y),
        math.round(randomPosition.Z)
    )
end

function ItemCollectionService._GetValue(spawnArea: string)
    return ItemCollectionService.Random:NextInteger(SPAWN_AREAS[spawnArea].MIN_VALUE, SPAWN_AREAS[spawnArea].MAX_VALUE)
end

function ItemCollectionService._GetNextId()
    ItemCollectionService.CurrentId += 1
    return ItemCollectionService.CurrentId
end

return ItemCollectionService
