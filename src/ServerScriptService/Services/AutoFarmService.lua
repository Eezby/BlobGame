local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Warp = require(Packages.Warp)

local Services = ServerScriptService.Services
local ItemCollectionService = require(Services.ItemCollectionService)
local BotServiceTypes = require(Services.BotService.Types)

local AutoFarmService = {}
AutoFarmService.Remote = nil
AutoFarmService.ActiveAutoFarms = {}

function AutoFarmService.FrameworkInit()
    AutoFarmService.Remote = Warp.Server("AutoFarmService")

    AutoFarmService.Remote:Connect(function(player: Player, action: string, data: any)
        if action == "Toggle" then
            if data.State then
                return AutoFarmService.Start(player)
            else
                return AutoFarmService.Stop(player)
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        AutoFarmService.Stop(player)
    end)
end

function AutoFarmService.Start(entity: Player | BotServiceTypes.Bot)
    if AutoFarmService.ActiveAutoFarms[entity] then
        return false, true, "Already started"
    end

    local humanoid = entity.Character:FindFirstChildWhichIsA("Humanoid")
    if not humanoid then return false, "No humanoid" end

    AutoFarmService.ActiveAutoFarms[entity] = {
        LoopTask = nil,
        CollectionConnection = nil
    }

    AutoFarmService.ActiveAutoFarms[entity].LoopTask = task.spawn(function()
        while entity.Character and AutoFarmService.ActiveAutoFarms[entity] ~= nil do
            local item = ItemCollectionService.GetClosestItem(entity, entity.Character:GetPivot().Position, 3)
            if not item then
                task.wait(1)
                continue
            end

            humanoid:MoveTo(item.position)
            item.collectedEvent:Wait()
        end
    end)

    return true, true
end

function AutoFarmService.Stop(entity: Player | BotServiceTypes.Bot)
    if AutoFarmService.ActiveAutoFarms[entity] then
        task.cancel(AutoFarmService.ActiveAutoFarms[entity].LoopTask)
        AutoFarmService.ActiveAutoFarms[entity].LoopTask = nil
        AutoFarmService.ActiveAutoFarms[entity] = nil

        if entity.Character then
            local humanoid = entity.Character:FindFirstChildWhichIsA("Humanoid")
            if humanoid then
                humanoid:MoveTo(entity.Character:GetPivot().Position)
            end
        end

        return true, false
    end

    return false, false
end

return AutoFarmService