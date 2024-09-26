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

local CharacterEvents = {}

local function _warn(...)
    print("[CharacterEvents]", ..., debug.traceback())
end

local function getGrowthFactor(player: Player)
    local value = ValueCache.GetPlayerValue(player, "Value") or 0
    local taperValue = 1 + GlobalConstants.GrowthTaper * value
    local growthNumber = GlobalConstants.StartValue + (GlobalConstants.GrowthRate * value) / taperValue

    return growthNumber
end

local function adjustSpeed(player: Player)
    local character = player.Character
    if not character then return end

    local growthNumber = getGrowthFactor(player)
    local speedNumber = GlobalConstants.StartSpeed - (GlobalConstants.StartSpeed - GlobalConstants.MinSpeed) * (growthNumber - GlobalConstants.StartValue) / (25 - GlobalConstants.StartValue)
    speedNumber = math.clamp(speedNumber, GlobalConstants.MinSpeed, GlobalConstants.StartSpeed)
    
    local currentSpeedMultiplier = 1 + (ValueCache.GetPlayerValue(player, "SpeedMultiplier") or 0)
    character.Humanoid.WalkSpeed = speedNumber * currentSpeedMultiplier

    print(speedNumber)
end

local function resizePlayer(player: Player)
    local character = player.Character
    if not character then return end

    local growthNumber = getGrowthFactor(player)

    character.Ball.Size = Vector3.new(growthNumber, growthNumber, growthNumber)
    character.Ball.NameplateAttachment.Position = Vector3.new(0, growthNumber / 2, 0)
    character.Ball.PlayerBillboard.Size = UDim2.fromScale(growthNumber / 1.5, growthNumber / 1.5)

    local addedZoom = if growthNumber <= 100 then 0 else growthNumber - 100
    player.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance + addedZoom
end

function CharacterEvents.CreateCharacter(player: Player)
    local character = Objects.Character:Clone()
    character:PivotTo(CFrame.new(0,5,0))
    character.Ball.Color = Color3.fromRGB(
        math.random(0, 255),
        math.random(0, 255),
        math.random(0, 255)
    )
    character.Parent = workspace
    character.Name = player.Name

    character.Humanoid.WalkSpeed = GlobalConstants.StartSpeed
    character.Ball.NameplateAttachment.Nameplate.Frame.PlayerData.PlayerName.Text = player.DisplayName
    player.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance

    local playerIcon = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)
    character.Ball.PlayerBillboard.PlayerIcon.Image = playerIcon

    player.Character = character
end

function CharacterEvents.KillPlayer(player: Player)
    local character = player.Character
    if not character then return end

    character:Destroy()
    player.Character = nil

    ValueCache.SetPlayerValue(player, "Value", 0, Players:GetPlayers())
    ValueCache.SetPlayerValue(player, "SpeedMultiplier", 0, Players:GetPlayers())

    task.wait(Players.RespawnTime)

    CharacterEvents.CreateCharacter(player)
    CharacterEvents._Added(player.Character)
end


function CharacterEvents._Added(character: Model)
    local player = Players:GetPlayerFromCharacter(character)

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local valueConnection = ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= player then return end
        resizePlayer(player)
        adjustSpeed(player)
        character.Ball.NameplateAttachment.Nameplate.Frame.ValueLabel.Text = SharedFunctions.Abbreviate(callbackData.value)
    end)

    local speedMultiplierConnection = ValueCache.SetCallback("SpeedMultiplier", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= player then return end
        adjustSpeed(player)
    end)

    resizePlayer(player)
   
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