local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Ui = Assets:WaitForChild("Ui")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Objects = Assets:WaitForChild("Objects")

local Data = ReplicatedStorage:WaitForChild("Data")
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local BotServiceTypes = require(Services:WaitForChild("BotService").Types)

local CharacterEvents = {}

local function _warn(...)
    print("[CharacterEvents]", ..., debug.traceback())
end

local function getGrowthFactor(entity: Player | BotServiceTypes.Bot)
    local value = ValueCache.GetPlayerValue(entity, "Value") or 0
    local taperValue = 1 + GlobalConstants.GrowthTaper * value
    local growthNumber = GlobalConstants.StartValue + (GlobalConstants.GrowthRate * value) / taperValue

    return growthNumber
end

local function adjustSpeed(entity: Player | BotServiceTypes.Bot)
    local character = entity.Character
    if not character then return end

    local growthNumber = getGrowthFactor(entity)
    local speedNumber = GlobalConstants.StartSpeed - (GlobalConstants.StartSpeed - GlobalConstants.MinSpeed) * (growthNumber - GlobalConstants.StartValue) / (25 - GlobalConstants.StartValue)
    speedNumber = math.clamp(speedNumber, GlobalConstants.MinSpeed, GlobalConstants.StartSpeed)
    
    local currentSpeedMultiplier = 1 + (ValueCache.GetPlayerValue(entity, "SpeedMultiplier") or 0)
    character.Humanoid.WalkSpeed = speedNumber * currentSpeedMultiplier
end

local function resizePlayer(entity: Player | BotServiceTypes.Bot)
    local character = entity.Character
    if not character then return end

    local growthNumber = getGrowthFactor(entity)

    character.Ball.Size = Vector3.new(growthNumber, growthNumber, growthNumber)
    character.Ball.NameplateAttachment.Position = Vector3.new(0, growthNumber / 2, 0)
    character.Ball.PlayerBillboard.Size = UDim2.fromScale(growthNumber / 1.5, growthNumber / 1.5)

    local addedZoom = if growthNumber <= 100 then 0 else growthNumber - 100
    entity.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance + addedZoom
end

function CharacterEvents.CreateCharacter(entity: Player | BotServiceTypes.Bot)
    local character = Objects.Character:Clone()
    character:PivotTo(CFrame.new(0,5,0))
    character.Ball.Color = Color3.fromRGB(
        math.random(0, 255),
        math.random(0, 255),
        math.random(0, 255)
    )
    character.Parent = workspace
    character.Name = entity.Name

    character.Humanoid.WalkSpeed = GlobalConstants.StartSpeed
    character.Ball.NameplateAttachment.Nameplate.Frame.PlayerData.PlayerName.Text = entity.DisplayName
    entity.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance

    local playerIcon = Players:GetUserThumbnailAsync(entity.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)
    character.Ball.PlayerBillboard.PlayerIcon.Image = playerIcon

    entity.Character = character
end

function CharacterEvents.KillEntity(entity: Player | BotServiceTypes.Bot)
    local character = entity.Character
    if not character then return end

    character:Destroy()
    entity.Character = nil

    ValueCache.SetPlayerValue(entity, "Value", 0, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "SpeedMultiplier", 0, Players:GetPlayers())

    task.wait(Players.RespawnTime)

    CharacterEvents.CreateCharacter(entity)
    CharacterEvents._Added(entity.Character)
end

function CharacterEvents._Added(character: Model)
    local entity = Players:GetPlayerFromCharacter(character) or BotService.GetBotFromCharacter(character)

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local valueConnection = ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= entity then return end
        resizePlayer(entity)
        adjustSpeed(entity)
        character.Ball.NameplateAttachment.Nameplate.Frame.ValueLabel.Text = SharedFunctions.Abbreviate(callbackData.value)
    end)

    local speedMultiplierConnection = ValueCache.SetCallback("SpeedMultiplier", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= entity then return end
        adjustSpeed(entity)
    end)

    resizePlayer(entity)
   
    local parentConnection
    parentConnection = character:GetPropertyChangedSignal("Parent"):Connect(function()
        if not character.Parent then
            parentConnection:Disconnect()
            ValueCache.RemoveCallback(valueConnection)
            ValueCache.RemoveCallback(speedMultiplierConnection)
        end
    end)
end

return CharacterEvents