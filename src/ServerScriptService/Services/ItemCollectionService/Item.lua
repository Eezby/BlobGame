local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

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
        _collected = false
    }, Item)

    return self
end

function Item:Collect(player: Player)
    local character = player.Character
    if not character then return false, "No character" end

    local playerValue = ValueCache.GetPlayerValue(player, "Value") or 5

    local characterPosition = character.HumanoidRootPart.Position
    local distanceFromItem = (characterPosition - self.position).Magnitude

    if distanceFromItem > playerValue / 2 + 5 then return false, "Too far away" end

    self._collected = true
    return true
end

return Item
