local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Item = require(script:WaitForChild("Item"))

local ItemCollectionServiceClient = {}
ItemCollectionServiceClient.Remote = nil
ItemCollectionServiceClient.ActiveItems = {}
ItemCollectionServiceClient.ItemCache = nil
ItemCollectionServiceClient.Loaded = false

function ItemCollectionServiceClient.FrameworkInit()
    ItemCollectionServiceClient.Remote = Warp.Client("ItemCollectionService")

    Item.Initialize(ItemCollectionServiceClient)

    ItemCollectionServiceClient.Remote:Connect(function(action: string, data: any)
        if action == "LoadItems" then
            for spawnArea, itemData in data.Items do
                ItemCollectionServiceClient.ActiveItems[spawnArea] = {}

                for _, item in itemData.Items do
                    local item = Item.new(item, spawnArea)
                    ItemCollectionServiceClient.ActiveItems[spawnArea][item.id] = item
                end
            end

            ItemCollectionServiceClient.Loaded = true
        elseif action == "CreateItem" then
            if not ItemCollectionServiceClient.Loaded then return end

            local item = Item.new(data.Item, data.SpawnArea)
            ItemCollectionServiceClient.ActiveItems[data.SpawnArea][item.id] = item
        elseif action == "DestroyItem" then
            if not ItemCollectionServiceClient.Loaded then return end

            local item = ItemCollectionServiceClient.ActiveItems[data.SpawnArea][data.Id]
            if not item then return end

            item:Destroy()
            ItemCollectionServiceClient.ActiveItems[data.SpawnArea][data.Id] = nil
        end
    end)
end

function ItemCollectionServiceClient.FrameworkStart()
    ItemCollectionServiceClient.Remote:Fire(true, "RequestItemLoad")
end

function ItemCollectionServiceClient.CollectItem(item: item.Item)
    local wasCollected, failureReason = ItemCollectionServiceClient.Remote:Invoke(30, "CollectItem", {
        id = item.id
    })

    if wasCollected then
        ItemCollectionServiceClient.ActiveItems[item.spawnArea][item.id] = nil
    end

    return wasCollected, failureReason
end

return ItemCollectionServiceClient