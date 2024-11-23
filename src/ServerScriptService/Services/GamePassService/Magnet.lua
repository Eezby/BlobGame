local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Data = ReplicatedStorage:WaitForChild("Data")
local ProductData = require(Data:WaitForChild("ProductData"))

local Services = ServerScriptService:WaitForChild("Services")

local Magnet = {}
Magnet.Id = ProductData.Get("GamePasses", "Magnet").Id

function Magnet.Activate(player: Player)
    local itemCollectionService = require(Services:WaitForChild("ItemCollectionService"))
    local lastItems = {}

    while player:IsDescendantOf(Players) do
        task.wait(0.25)

        if not player.Character or not player.Character:IsDescendantOf(workspace) then
            continue
        end

        local playerSize = player.Character.CollectionPart.Size.X / 2 * 1.25
        playerSize = math.max(playerSize, 5)

        local nearbyItems = itemCollectionService.GetNearbyItems(player.Character.HumanoidRootPart.Position, 20, playerSize, 1)
        for _, item in nearbyItems do
            item.instance.Anchored = false
            item.instance.AlignPosition.Attachment1 = player.Character.HumanoidRootPart.Attachment
        end

        for _, item in lastItems do
            if item._collected then continue end
            if not table.find(nearbyItems, item) then
                item.instance.Anchored = true
                item.instance.AlignPosition.Attachment1 = nil
            end
        end
        
        lastItems = nearbyItems
    end
end

return Magnet