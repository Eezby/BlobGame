local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Promise = require(Packages:WaitForChild("Promise"))

local isClient = RunService:IsClient()
local isServer = RunService:IsServer()

local DEFAULT_GET_TIMEOUT = 120

export type Callback = {
    oldValue: any,
    value: any,
    player: Player?
}

local ValueCache = {}
ValueCache.Data = {}
ValueCache.Callbacks = {}
ValueCache.Remote = nil

local function _warn(...)
    warn("[ValueCache]", ..., debug.traceback())
end

function ValueCache.FrameworkInit()
    if isServer then
        ValueCache.Remote = Instance.new("RemoteEvent")
        ValueCache.Remote.Parent = script
    elseif isClient then
        ValueCache.Remote = script:WaitForChild("RemoteEvent")
    end

    Players.PlayerRemoving:Connect(function(player)
        ValueCache.Data[player] = nil
    end)
end

function ValueCache.FrameworkStart()
    if isClient then
        ValueCache.Remote = script:WaitForChild("RemoteEvent")

        ValueCache.Remote.OnClientEvent:Connect(function(...)
            local args = {...}
            local value = args[#args]
            local variableName = args[#args - 1]

            table.remove(args, #args)
            table.remove(args, #args)

            local setLocation = ValueCache.Data

            for _,arg in args do
                local valueAtNextLocation = setLocation[arg]
                
                if not valueAtNextLocation then
                    setLocation[arg] = {}
                    setLocation = setLocation[arg]
                else
                    setLocation = valueAtNextLocation
                end
            end

            local oldValue = setLocation[variableName]
            setLocation[variableName] = value

            local player = if typeof(args[1]) == "Instance" and args[1]:IsDescendantOf(Players) then args[1] else nil
            ValueCache._CheckCallbacks(variableName, value, oldValue, player)
        end)
    end
end

function ValueCache.SetValue(key: any, value: any, replication: (Player | {Player})?)
    local oldValue = ValueCache.Data[key]
    ValueCache.Data[key] = value

    if isClient then return end
    ValueCache.ReplicateValue(replication, key, value)
    ValueCache._CheckCallbacks(key, value, oldValue)
end

function ValueCache.GetValue(key: any)
    return ValueCache.Data[key]
end

function ValueCache.GetValueAsync(key: any, timeout: number?)
    timeout = timeout or DEFAULT_GET_TIMEOUT

    return Promise.new(function(resolve)
        local value = ValueCache.GetValue(key)
        local endTime = tick() + timeout

        while not value and tick() < endTime do
            task.wait()
            value = ValueCache.GetValue(key)
        end

        resolve(value)
    end)
end

function ValueCache.SetPlayerValue(player: Player, key: any, value: any, replication: (Player | {Player})?)
    if not ValueCache.Data[player] then
        ValueCache.Data[player] = {}
    end

    local oldValue = ValueCache.Data[player][key]
    ValueCache.Data[player][key] = value

    if isClient then return end
    ValueCache.ReplicateValue(replication, player, key, value)
    ValueCache._CheckCallbacks(key, value, oldValue, player)
end

function ValueCache.GetPlayerValue(player: Player, key: any)
    if not ValueCache.Data[player] then
        return nil
    end

    return ValueCache.Data[player][key]
end

function ValueCache.GetPlayerValueAsync(player: Player, key: any, timeout: number?)
    timeout = timeout or DEFAULT_GET_TIMEOUT

    return Promise.new(function(resolve)
        local value = ValueCache.GetPlayerValue(player, key)
        local endTime = tick() + timeout

        while not value and tick() < endTime do
            task.wait()
            value = ValueCache.GetPlayerValue(player, key)
        end

        resolve(value)
    end)
end

function ValueCache.SyncPlayerValues(player: Player)
    for _,otherPlayer in ValueCache.AllPlayersExclude({player}) do
        if not ValueCache.Data[otherPlayer] then continue end
        
        for key,value in ValueCache.Data[otherPlayer] do
            ValueCache.ReplicateValue(player, otherPlayer, key, value)
        end
    end
end

function ValueCache.SyncValue(player: Player, key: any)
    if not ValueCache.GetValue(key) then return end
    ValueCache.ReplicateValue(player, key, ValueCache.GetValue(key))
end

function ValueCache.SetCallback(key: any, callback: (Callback) -> any)
    local id = HttpService:GenerateGUID(false)
    
    table.insert(ValueCache.Callbacks, {
        key = key,
        id = id,
        callback = callback
    })

    return id
end

function ValueCache.RemoveCallback(id: string)
    local index = nil

    for i, callback in ValueCache.Callbacks do
        if callback.id == id then
            index = i
            break
        end
    end

    if index then
        table.remove(ValueCache.Callbacks, index)
    end
end

function ValueCache.ReplicateValue(replication: (Player | {Player})?, ...)
    if isClient then
        _warn("ReplicateValue should only be called on the server.")
        return
    end

    if not replication then
        return
    end

    if typeof(replication) == "table" then
        for _, player in replication do
            ValueCache.Remote:FireClient(player, ...)
        end
    else
        ValueCache.Remote:FireClient(replication, ...)
    end
end

function ValueCache.AllPlayers()
    return Players:GetPlayers()
end

function ValueCache.AllPlayersExclude(excludedPlayers: {Player})
    local allPlayers = ValueCache.AllPlayers()
    local validPlayers = {}

    for _, player in allPlayers do
        if table.find(excludedPlayers, player) then
            continue
        end

        table.insert(validPlayers, player)
    end

    return validPlayers
end

------------------------------------

function ValueCache._CheckCallbacks(key: any, value: any, oldValue: any, player: Player?)
    for _, callback in ValueCache.Callbacks do
        if callback.key == key then
            task.spawn(callback.callback, {
                oldValue = oldValue,
                value = value,
                player = player
            })
        end
    end
end

return ValueCache