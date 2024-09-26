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

local SPAWN_AREAS = {
    Base = {
        MAX_ITEMS = 1000,
        MIN_VALUE = 1,
        MAX_VALUE = 10,
    }
}

local Item = require(script.Item)

local ItemCollectionService = {}
ItemCollectionService.Remote = nil
ItemCollectionService.ActiveItems = {}
ItemCollectionService.Random = Random.new()
ItemCollectionService.CurrentId = 0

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
    for spawnArea, _ in SPAWN_AREAS do
        ItemCollectionService.ActiveItems[spawnArea] = {
            Items = {},
            Count = 0
        }
    end

    ItemCollectionService._PopulateServer()
end

function ItemCollectionService.CollectItem(player: Player, id: string)
    local item, spawnArea = ItemCollectionService.GetItemFromId(id)
    if item then
        local wasCollected, failureReason = item:Collect(player)
        if not wasCollected then
            return false, failureReason
        end

        ItemCollectionService.ActiveItems[spawnArea].Items[id] = nil
        ItemCollectionService.ActiveItems[spawnArea].Count -= 1

        task.spawn(ItemCollectionService._PopulateServer)

        local currentValue = ValueCache.GetPlayerValue(player, "Value")
        ValueCache.SetPlayerValue(player, "Value", currentValue + item.value, Players:GetPlayers())

        DataService.UpdateCurrency(player, "Diamonds", GlobalConstants.CurrencyPerItem)

        for _,otherPlayer in Players:GetPlayers() do
            if otherPlayer == player then continue end

            ItemCollectionService.Remote:Fire(true, otherPlayer, "DestroyItem", {
                Id = item.id,
                SpawnArea = spawnArea
            })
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

function ItemCollectionService.ShowItems(player: Player)
    ItemCollectionService.Remote:Fire(true, player, "LoadItems", {
        Items = ItemCollectionService.ActiveItems
    })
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
                    Item = item,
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
