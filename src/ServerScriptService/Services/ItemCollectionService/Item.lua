local HttpService = game:GetService("HttpService")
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

function Item.new(data: Item)
    local self = setmetatable({
        id = data.id,
        position = data.position,
        value = data.value,
        collectedEvent = Signal.new(),
        _collected = false
    }, Item)

    return self
end

function Item:Collect(entity: Player | BotServiceTypes.Bot)
    if self._collected then return false, "Already collected" end

    local character = entity.Character
    if not character then return false, "No character" end

    local characterPosition = character:GetPivot().Position
    local distanceFromItem = (characterPosition - self.position).Magnitude

    local size = character.Ball.Size.X / 2
    local buffer = if entity.Character == workspace.Bots then 0 else 5

    if distanceFromItem > size + buffer then return false, "Too far away" end

    self._collected = true
    self.collectedEvent:Fire()

    return true
end

function Item:Package()
    return {
        id = self.id,
        position = self.position,
        value = self.value
    }
end

return Item
