local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Trove = require(Packages:WaitForChild("Trove"))

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Objects = Assets:WaitForChild("Objects")
local Sounds = Assets:WaitForChild("Sounds")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ObjectCache = require(Utility:WaitForChild("ObjectCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))
local AudioService = require(Utility:WaitForChild("AudioService"))

export type Item = {
    id: number,
    position: Vector3,
    visual: Instance,
    trove: any,
    color: Color3,
    value: number,
    _isVisible: boolean,
    _collecting: boolean
}

local Item = {}
Item.ItemCollectionServiceClient = nil
Item.__index = Item

function Item.Initialize(itemCollectionServiceClient: ModuleScript)
    Item.ItemCollectionServiceClient = itemCollectionServiceClient

    local ItemCacheCluster = ObjectCache.new()
    itemCollectionServiceClient.ItemCache = ItemCacheCluster:CreateCache("Item", Objects:WaitForChild("Item"), 100, workspace:WaitForChild("Items"))
end

function Item.new(data: Item, spawnArea: string)
    local self = setmetatable({
        id = data.id,
        position = data.position,
        visual = nil,
        value = data.value,
        spawnArea = spawnArea,
        trove = Trove.new(),
        color = Color3.fromRGB(
            math.random(0, 255),
            math.random(0, 255),
            math.random(0, 255)
        ),
        _isVisible = false,
        _collecting = false
    }, Item)

    self:Show()

    return self
end

function Item:Show()
    if self._isVisible then return end

    self.visual = Item.ItemCollectionServiceClient.ItemCache:GetObject()
    self.visual.Color = self.color
    self.visual.Size = Vector3.new(
        math.clamp(self.value * 0.15, 0.75, 3),
        math.clamp(self.value * 0.15, 0.75, 3),
        math.clamp(self.value * 0.15, 0.75, 3)
    )

    -- Renders item
    self.visual:PivotTo(CFrame.new(self.position))
    
    self.trove:Connect(self.visual.Touched, function(object: BasePart)
        local character = object.Parent
        local player = Players:GetPlayerFromCharacter(character)

        if not player then return end
        if player ~= LocalPlayer then return end

        self:Collect()
    end)

    self._isVisible = true
end

function Item:Collect(externalPlayerCollected: boolean?)
    if externalPlayerCollected then
        self:Destroy()
        return
    end

    if self._collecting then return end

    task.spawn(AudioService.Play, Sounds.Collect, SoundService.Sfx, nil, {
        variance = 0.25
    })

    self._collecting = true
    self:Hide()

    local wasCollected, failureReason = Item.ItemCollectionServiceClient.CollectItem(self)
    if wasCollected then
        self:Destroy()
    else
        warn(failureReason)
        self:Show()
    end

    self._collecting = false
end

function Item:Hide()
    if not self._isVisible then return end

    Item.ItemCollectionServiceClient.ItemCache:ReturnObject(self.visual)
    self.visual = nil

    self.trove:Clean()

    self._isVisible = false
end

function Item:Destroy()
    if self._isVisible then
        Item.ItemCollectionServiceClient.ItemCache:ReturnObject(self.visual)
    end

    self.visual = nil
    self.trove:Clean()
    self.trove = nil
end

return Item