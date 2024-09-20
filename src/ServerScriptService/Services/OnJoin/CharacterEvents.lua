local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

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
    local growthNumber = GlobalConstants.StartValue + (GlobalConstants.GrowthRate * value) / (1 + GlobalConstants.GrowthTaper * value)
    character.Ball.Size = Vector3.new(growthNumber, growthNumber, growthNumber)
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

    character.Ball.NameplateAttachment.Nameplate.Frame.PlayerData.PlayerName.Text = player.DisplayName

    player.Character = character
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