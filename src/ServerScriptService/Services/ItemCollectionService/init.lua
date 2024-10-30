local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Data = ReplicatedStorage:WaitForChild("Data")
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local BotServiceTypes = require(Services:WaitForChild("BotService").Types)

local SPAWN_AREAS = {
    Base = {
        MAX_ITEMS = 1000,
        MIN_VALUE = 1,
        MAX_VALUE = 10,
    },

    Vip = {
        MAX_ITEMS = 200,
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

local function packageActiveItems()
    local items = {}

    for spawnArea, data in ItemCollectionService.ActiveItems do
        items[spawnArea] = {
            Items = {}
        }

        for _, item in data.Items do
            items[spawnArea].Items[item.id] = item:Package()
        end
    end

    return items
end

function ItemCollectionService.FrameworkInit()
    ItemCollectionService.Remote = Warp.Server("ItemCollectionService")

    ItemCollectionService.Remote:Connect(function(player: Player, action: string, data: any)
        if action == "CollectItem" then
            return ItemCollectionService.CollectItem(player, data.id)
        elseif action == "RequestItemLoad" then
            ItemCollectionService.ShowItems(player)
        end
    end)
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

        ItemCollectionService.ActiveItems[spawnArea].Items[id] = nil
        ItemCollectionService.ActiveItems[spawnArea].Count -= 1

        task.spawn(ItemCollectionService._PopulateServer)

        local currentValue = ValueCache.GetPlayerValue(entity, "Value") or 0

        ValueCache.SetPlayerValue(entity, "Value", currentValue + item.value, Players:GetPlayers())

        DataService.UpdateCurrency(entity, "Diamonds", GlobalConstants.CurrencyPerItem)

        for _,otherPlayer in Players:GetPlayers() do
            if otherPlayer == entity then continue end

            ItemCollectionService.Remote:Fire(true, otherPlayer, "DestroyItem", {
                Id = item.id,
                SpawnArea = spawnArea
            })
        end

        item.collectedEvent:DisconnectAll()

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

function ItemCollectionService.ShowItems(player: Player)
    ItemCollectionService.Remote:Fire(true, player, "LoadItems", {
        Items = packageActiveItems()
    })
end

function ItemCollectionService.GetClosestItem(entity: Player | BotServiceTypes.Bot, position: Vector3)
    local closestItem = nil
    local closestDistance = math.huge

    for spawnArea, data in ItemCollectionService.ActiveItems do
        if SPAWN_AREAS[spawnArea].CanCollectCallback and not SPAWN_AREAS[spawnArea].CanCollectCallback(entity) then continue end

        for _, item in data.Items do
            if item._collected then continue end

            local distance = (item.position - position).Magnitude
            if distance < closestDistance then
                closestItem = item
                closestDistance = distance
            end
        end
    end

    return closestItem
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

            for _,player in Players:GetPlayers() do
                ItemCollectionService.Remote:Fire(true, player, "CreateItem", {
                    Item = item:Package(),
                    SpawnArea = spawnArea
                })
            end
        end
    end
end

function ItemCollectionService._GetValidPosition(spawnArea: string)
    local spawnAreanInstance = workspace.ItemSpawnAreas[spawnArea]

    local randomUnitVector = ItemCollectionService.Random:NextUnitVector() * Vector3.new(1,0,1)
    local randomCFrame = spawnAreanInstance:GetPivot() + randomUnitVector * spawnAreanInstance.Size * Vector3.new(0.5, 0, 0.5)

    return Vector3.new(
        math.round(randomCFrame.X),
        math.round(randomCFrame.Y),
        math.round(randomCFrame.Z)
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
