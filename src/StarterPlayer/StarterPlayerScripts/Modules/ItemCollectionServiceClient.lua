local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local AudioService = require(Utility:WaitForChild("AudioService"))

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Sounds = Assets:WaitForChild("Sounds")

local ItemCollectionServiceClient = {}
ItemCollectionServiceClient.Remote = nil

function ItemCollectionServiceClient.FrameworkInit()
    ItemCollectionServiceClient.Remote = Warp.Client("ItemCollectionService")

    ItemCollectionServiceClient.Remote:Connect(function(action: string, data: any)
        if action == "CollectedItem" then
            task.spawn(AudioService.Play, Sounds.Collect, SoundService.Sfx, nil, {
                variance = 0.25
            })
        end
    end)
end

return ItemCollectionServiceClient