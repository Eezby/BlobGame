local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Magnet = require(script.Magnet)

local GamePassService = {}
GamePassService.Cache = {}
GamePassService.PassModules = {}

function GamePassService.FrameworkInit()
    for _,module in script:GetChildren() do
        GamePassService.PassModules[module.Name] = require(module)
    end

    Players.PlayerAdded:Connect(GamePassService._PlayerAdded)

    Players.PlayerRemoving:Connect(function(player)
        GamePassService.Cache[player] = nil
    end)

    for _,player in Players:GetPlayers() do
        task.spawn(GamePassService._PlayerAdded, player)
    end
end

function GamePassService.DoesUserOwnGamePass(player: Player, gamePassId: number)
    if not GamePassService.Cache[player] then
        GamePassService.Cache[player] = {}
    end

    if GamePassService.Cache[player][gamePassId] then
        return GamePassService.Cache[player][gamePassId]
    end

    local doesUserOwnGamePass = MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
    GamePassService.Cache[player][gamePassId] = doesUserOwnGamePass

    return doesUserOwnGamePass
end

function GamePassService.SetOwnedGamePass(player: Player, gamePassId: number, doesUserOwnGamePass: boolean)
    if not GamePassService.Cache[player] then
        GamePassService.Cache[player] = {}
    end

    GamePassService.Cache[player][gamePassId] = doesUserOwnGamePass
end

function GamePassService.Activate(player: Player, passName: string)
    if GamePassService.PassModules[passName] then
        GamePassService.PassModules[passName].Activate(player)
    end
end

function GamePassService._PlayerAdded(player: Player)
    for name,module in GamePassService.PassModules do
        if GamePassService.DoesUserOwnGamePass(player, module.Id) then
            GamePassService.Activate(player, name)
        end
    end
end

return GamePassService