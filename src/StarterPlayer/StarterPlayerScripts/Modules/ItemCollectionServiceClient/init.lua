local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Item = require(script:WaitForChild("Item"))

local ItemCollectionServiceClient = {}
ItemCollectionServiceClient.Remote = nil
ItemCollectionServiceClient.ActiveItems = {}
ItemCollectionServiceClient.ItemCache = nil

function ItemCollectionServiceClient.FrameworkInit()
    ItemCollectionServiceClient.Remote = Warp.Client("ItemCollectionService")

    Item.Initialize(ItemCollectionServiceClient)

    ItemCollectionServiceClient.Remote:Connect(function(action: string, data: any)
        if action == "LoadItems" then
            for spawnArea, data in data.Items do
                for _, item in data.Items do
                    local item = Item.new(item)
                    ItemCollectionServiceClient.ActiveItems[spawnArea] = item
                end
            end
        end
    end)
end

function ItemCollectionServiceClient.FrameworkStart()
    ItemCollectionServiceClient.Remote:Fire(true, "RequestItemLoad")
end

function ItemCollectionServiceClient.CollectItem(item: item.Item)
    return ItemCollectionServiceClient.Remote:Invoke(30, "CollectItem", {
        id = item.id
    })
end

return ItemCollectionServiceClient