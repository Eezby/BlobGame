local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))

return function(context, players: {Player})
    for _,player in players do
        DataService._WipeData(player)
    end

    return "Successfully wiped data for " .. #players .. " players."
end