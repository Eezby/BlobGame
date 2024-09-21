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

local function resizePlayer(player: Player, character: Model, value: number)
    local taperValue = math.min(1 + GlobalConstants.GrowthTaper * value, 50)
    local growthNumber = GlobalConstants.StartValue + (GlobalConstants.GrowthRate * value) / taperValue

    character.Ball.Size = Vector3.new(growthNumber, growthNumber, growthNumber)
    character.Ball.NameplateAttachment.Position = Vector3.new(0, growthNumber / 2, 0)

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

    player.Character = character
end

function CharacterEvents.KillPlayer(player: Player)
    local character = player.Character
    if not character then return end

    character:Destroy()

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
        resizePlayer(player, character, callbackData.value)
        character.Ball.NameplateAttachment.Nameplate.Frame.ValueLabel.Text = SharedFunctions.Abbreviate(callbackData.value)
    end)

    resizePlayer(player, character, 0)
   
    local parentConnection
    parentConnection = character:GetPropertyChangedSignal("Parent"):Connect(function()
        if not character.Parent then
            parentConnection:Disconnect()
            ValueCache.RemoveCallback("Value", valueConnection)
        end
    end)
end

return CharacterEvents