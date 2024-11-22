local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Signal = require(Packages:WaitForChild("Signal"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Services = ServerScriptService:WaitForChild("Services")
local BotServiceTypes = require(Services:WaitForChild("BotService").Types)

export type Item = {
    id: string,
    position: Vector3,
    value: number,
    _collected: boolean
}

local Item = {}
Item.__index = Item

function Item.Init(itemCollectService: any)
    Item.ItemCollectService = itemCollectService
    Item.BotService = require(Services:WaitForChild("BotService"))
end

function Item.new(data: Item)
    local self = setmetatable({
        id = data.id,
        position = data.position,
        value = data.value,
        collectedEvent = Signal.new(),
        instance = nil,
        _collected = false
    }, Item)

    self:CreateVisual()

    return self
end

function Item:CreateVisual()
    self.instance = ReplicatedStorage.Assets.Objects.Item:Clone()
    self.instance:PivotTo(CFrame.new(self.position))
    self.instance.Color = Color3.fromRGB(
        math.random(0, 255),
        math.random(0, 255),
        math.random(0, 255)
    )
    self.instance.Size = Vector3.new(
        math.clamp(self.value * 0.15, 0.75, 3),
        math.clamp(self.value * 0.15, 0.75, 3),
        math.clamp(self.value * 0.15, 0.75, 3)
    )

    self.instance.Parent = workspace.Items

    self.instance.Touched:Connect(function(object: BasePart)
        local character = object.Parent
        local entity = Players:GetPlayerFromCharacter(character) or Item.BotService.GetBotFromCharacter(character)

        if not entity then return end

        Item.ItemCollectService.CollectItem(entity, self.id)
    end)
end

function Item:Collect(entity: Player | BotServiceTypes.Bot)
    if self._collected then return false, "Already collected" end

    local character = entity.Character
    if not character then return false, "No character" end

    local characterPosition = character:GetPivot().Position
    local distanceFromItem = (characterPosition - self.instance.Position).Magnitude

    local _,size = character:GetBoundingBox()
    local radius = size.X / 2
    local buffer = if entity.Character == workspace.Bots then 0 else 5

    if distanceFromItem > radius + buffer then return false, "Too far away" end

    self._collected = true
    self.collectedEvent:Fire()
    self.instance:Destroy()

    return true
end

return Item
