local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

return function(context, players: {Player}, value: number)
    for _,player in players do
        local currentValue = ValueCache.GetPlayerValue(player, "Value")
        if not currentValue then continue end

        ValueCache.SetPlayerValue(player, "Value", currentValue + value, Players:GetPlayers())
    end

    return "Successfully gave " .. #players .. " players " .. value .. " value."
end