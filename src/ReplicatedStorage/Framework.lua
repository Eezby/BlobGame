-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Signal = require(Packages:WaitForChild("Signal"))
local Promise = require(Packages:WaitForChild("Promise"))

-- References
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local FrameworkRemote = nil

if RunService:IsServer() then
    FrameworkRemote = Instance.new("RemoteEvent")
    FrameworkRemote.Name = "FrameworkRemote"
    FrameworkRemote.Parent = Remotes
else
    FrameworkRemote = Remotes:WaitForChild("FrameworkRemote")
end

-- Constants
local MAX_YIELD_DURATION = 5
local LOG_PREFIX = string.format("[%s Framework]", RunService:IsServer() and "🟢Server" or "🔵Client")
local DEBUG = false

local Framework = {}
Framework.State = "idle"
Framework.StartedRequiring = Signal.new()
Framework.FinishedRequiring = Signal.new()
Framework.StartedInit = Signal.new()
Framework.FinishedInit = Signal.new()
Framework.LoadedModules = {}
Framework.LoadedClients = {}

-- Prints a message to the console if debugging is enabled
local function debugPrint(...)
    if DEBUG then
        print(LOG_PREFIX .. table.concat({...}, " "))
    end
end

-- Runs a function and warns if it takes too long to run
local function timedFunction(func: () -> any, errorMessage: string)
    local loadStartTime = tick()
    local loaded = false

    task.defer(function()
        while not loaded and loadStartTime + MAX_YIELD_DURATION > tick() do
            task.wait()
        end

        if not loaded then
            warn(errorMessage, "/ ", tick() - loadStartTime)
        end
    end)

    local result = {func()}
    loaded = true

    return table.unpack(result)
end

local function timedUiFunction(func: () -> any, errorMessage: string)
    local loadStartTime = tick()
    local loaded = false

    local localPlayer = Players.LocalPlayer
    if not localPlayer.Character then
        loadStartTime = 99e99

        localPlayer.CharacterAdded:Once(function()
            loadStartTime = tick()
        end)
    end

    task.defer(function()
        while not loaded and loadStartTime + MAX_YIELD_DURATION > tick() do
            task.wait()
        end

        if not loaded then
            warn(errorMessage, "/ ", tick() - loadStartTime)
        end
    end)

    local result = {func()}
    loaded = true

    return table.unpack(result)
end

-- Returns the current state of the framework
function Framework.GetState()
    return Framework.State
end

-- Loads a list of modules
function Framework.Load(modules: {ModuleScript})
    local requireModulePromises = {}
    local initModulePromises = {}

    Framework.State = "requiring"
    Framework.StartedRequiring:Fire()

    -- Require all given modules
    for _,module in modules do
        table.insert(requireModulePromises, Promise.new(function(resolve)
            resolve(timedFunction(function()
                return pcall(require, module)
            end, string.format("%s %s", LOG_PREFIX, module.Name .. " is yielding for too long!")))
        end):andThen(function(success, response)
            if success then
                Framework.LoadedModules[module.Name] = response
                debugPrint("Loaded module " .. module.Name)
            else
                error(string.format("%s %s", LOG_PREFIX, "Failed to load module " .. module.Name .. ": " .. response))
                return
            end
        end))
    end

    -- Wait for all modules to be required
    Promise.all(requireModulePromises):expect()

    Framework.State = "initializing"
    Framework.FinishedRequiring:Fire()

    Framework.StartedInit:Fire()

    -- If applicable, init modules and start them
    for name,module in Framework.LoadedModules do
        if typeof(module) == "function" then continue end

        table.insert(initModulePromises, Promise.new(function(resolve)
            if module.FrameworkInit then
                timedFunction(module.FrameworkInit, `{LOG_PREFIX} {name} INIT is yielding for too long!`)
            end
            resolve()
        end):andThen(function()
            if module.FrameworkStart then
                task.spawn(module.FrameworkStart)
            end
        end))
    end

    -- Wait for all modules to be initialized
    Promise.all(initModulePromises):expect()

    Framework.State = "running"
    Framework.FinishedInit:Fire()
end

function Framework.LoadUi(modules: ModuleScript)
    local modulePromises = {}

     -- Require all given modules
     for i,module in modules do
        table.insert(modulePromises, Promise.new(function(resolve)
            local wasSuccessful, requiredModule = timedUiFunction(function()
                return pcall(require, module)
            end, string.format("%s %s", LOG_PREFIX, module.Name .. " is yielding for too long!"))

            if not wasSuccessful then
                resolve(false)
            end

            Framework.LoadedModules[module.Name] = requiredModule
            debugPrint("Loaded module " .. module.Name)

            if requiredModule.FrameworkInit then
                timedUiFunction(requiredModule.FrameworkInit, `{LOG_PREFIX} {module.Name} INIT is yielding for too long!`)
            end

            resolve(true, requiredModule)
        end):andThen(function(success, response)
            if success then
                if response.FrameworkStart then
                    task.spawn(response.FrameworkStart)
                end
            else
                error(string.format("%s %s", LOG_PREFIX, "Failed to load module " .. module.Name .. ": " .. response))
                return
            end
        end):catch(function(...)
            warn(...)
        end))
    end

    Promise.all(modulePromises):andThen(function()
        Framework.SetClientLoaded("UiLoaded")
    end)
end

function Framework.SetClientLoaded(loadType: string)
    if RunService:IsServer() then
        warn("Framework.SetClientLoaded should only be called on the client")
        return
    end

    FrameworkRemote:FireServer(loadType)
end


function Framework.IsClientLoadedAsync(player: Player)
    return Promise.new(function(resolve)
        while player and player:IsDescendantOf(Players) and not Framework.IsClientLoaded(player) do
            task.wait()
        end

        resolve(true)
    end)
end

function Framework.IsClientUiLoadedAsync(player: Player)
    return Promise.new(function(resolve)
        while player and player:IsDescendantOf(Players) and not Framework.IsClientUiLoaded(player) do
            task.wait()
        end

        if not player or not player:IsDescendantOf(Players) then
            resolve(false)
        end
        
        resolve(true)
    end)
end

function Framework.IsClientLoaded(player: Player)
    if Framework.LoadedClients[player] and Framework.LoadedClients[player].Loaded == true then
        return true
    end

    return false
end

function Framework.IsClientUiLoaded(player: Player)
    if Framework.LoadedClients[player] and Framework.LoadedClients[player].UiLoaded == true then
        return true
    end

    return false
end

if RunService:IsServer() then
    FrameworkRemote.OnServerEvent:Connect(function(player: Player, loadType: string)
        if loadType ~= "Loaded" and loadType ~= "UiLoaded" then return end

        if not Framework.LoadedClients[player] then
            Framework.LoadedClients[player] = {
                Loaded = false,
                UiLoaded = false
            }
        end

        if Framework.LoadedClients[player][loadType] == true then return end

        Framework.LoadedClients[player][loadType] = true

        Players.PlayerRemoving:Connect(function()
            Framework.LoadedClients[player] = nil
        end)
    end)
end

return Framework