local HttpService = game:GetService("HttpService")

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

    local distanceFromItem = (character:GetPivot().Position * Vector3.new(1, 0, 1) - self.position * Vector3.new(1, 0, 1)).Magnitude
    if distanceFromItem > 5 then return false, "Too far away" end

    self._collected = true
    return true
end

return Item
