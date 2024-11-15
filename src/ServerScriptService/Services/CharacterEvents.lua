local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Ui = Assets:WaitForChild("Ui")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Objects = Assets:WaitForChild("Objects")

local Data = ReplicatedStorage:WaitForChild("Data")
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))
local UserImages = require(Data:WaitForChild("UserImages"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local Services = ServerScriptService:WaitForChild("Services")
local DataService = require(Services:WaitForChild("DataService"))
local BotServiceTypes = require(Services:WaitForChild("BotService").Types)

local CharacterEvents = {}
CharacterEvents.BotService = nil
CharacterEvents.DeathScreenRemote = nil
CharacterEvents.Remote = nil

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

    local value = ValueCache.GetPlayerValue(entity, "Value") or 0
    local growthNumber = getGrowthFactor(entity)

    character.CollectionPart.Size = Vector3.new(growthNumber, growthNumber, growthNumber)
    character.Visual:ScaleTo(growthNumber / 5)
    character.Visual.PrimaryPart.NameplateAttachment.Position = Vector3.new(0, growthNumber / 2, 0)
    character.Visual.PrimaryPart.PlayerBillboard.Size = UDim2.fromScale(growthNumber / 1.5, growthNumber / 1.5)
    character.Visual.PrimaryPart.NameplateAttachment.Nameplate.Frame.ValueLabel.Text = SharedFunctions.Abbreviate(value)

    local addedZoom = if growthNumber <= 100 then 0 else growthNumber - 100
    entity.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance + addedZoom
end

function CharacterEvents.FrameworkInit()
    CharacterEvents.Remote = Warp.Server("CharacterEventsRemote")
    CharacterEvents.DeathScreenRemote = Warp.Server("DeathScreenRemote")

    CharacterEvents.Remote:Connect(function(player: Player, action: string, data: any)
        if action == "Respawn" then
            CharacterEvents.CreateCharacter(player)
            CharacterEvents._Added(player.Character)
        end
    end)
end

function CharacterEvents.FrameworkStart()
    CharacterEvents.BotService = require(Services:WaitForChild("BotService"))
end

function CharacterEvents.CreateCharacter(entity: Player | BotServiceTypes.Bot)
    local isPlayer = entity:IsA("Player")
    local skin = nil
    
    if isPlayer then
        skin = ValueCache.GetPlayerValue(entity, "Skin")
    else
        -- Set to same random skin every time
        local random = Random.new(entity.UserId)
        local skins = Assets.Skins:GetChildren()
        local randomSkin = random:NextInteger(1,#skins)
        skin = skins[randomSkin].Name
    end

    local character = Objects.Character:Clone()
    local spawnArea = workspace.ItemSpawnAreas.Base
    character:PivotTo(CFrame.new(spawnArea.Position + Vector3.new(
        math.random(-spawnArea.Size.X / 2, spawnArea.Size.X / 2),
        spawnArea.Size.Y / 2 + 3,
        math.random(-spawnArea.Size.Z / 2, spawnArea.Size.Z / 2)
    )))

    local _, nameplateAttachment, playerBillboard = CharacterEvents._CreateSkin(character, skin)

    character.Parent = workspace
    character.Name = entity.Name

    character.Humanoid.WalkSpeed = GlobalConstants.StartSpeed
    nameplateAttachment.Nameplate.Frame.PlayerData.PlayerName.Text = entity.DisplayName

    entity.CameraMaxZoomDistance = StarterPlayer.CameraMaxZoomDistance

    local playerIcon = if isPlayer then Players:GetUserThumbnailAsync(entity.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60) else UserImages.GetImage(entity.UserId)
    playerBillboard.PlayerIcon.Image = playerIcon

    entity.Character = character
end

function CharacterEvents.KillEntity(entity: Player | BotServiceTypes.Bot, killer: Player | BotServiceTypes.Bot)
    local character = entity.Character
    if not character then return end

    local isPlayer = Players:GetPlayerFromCharacter(character) ~= nil

    character:Destroy()
    entity.Character = nil

    task.wait(0.5)

    if isPlayer then
        CharacterEvents.DeathScreenRemote:Fire(true, entity, "Show", {
            killerDisplayName = killer.DisplayName,
            value = ValueCache.GetPlayerValue(entity, "Value") or 0,
            canRevenge = ValueCache.GetPlayerValue(entity, "Killer") ~= nil
        })
    else
        entity:Kill()
    end
end

function CharacterEvents.ChangeSkin(entity: Player | BotServiceTypes.Bot, skinName: string)
    local isPlayer = Players:GetPlayerFromCharacter(entity.Character) ~= nil
    local skin = Assets.Skins[skinName]
    if not skin then return end

    local character = entity.Character
    if not character then return end

    local existingSkin = character:FindFirstChild("Visual")
    if existingSkin then existingSkin:Destroy() end

    local _, nameplateAttachment, playerBillboard = CharacterEvents._CreateSkin(character, skinName)
    nameplateAttachment.Nameplate.Frame.PlayerData.PlayerName.Text = entity.DisplayName

    local playerIcon = if isPlayer then Players:GetUserThumbnailAsync(entity.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60) else UserImages.GetImage(entity.UserId)
    playerBillboard.PlayerIcon.Image = playerIcon

    resizePlayer(entity)
end

function CharacterEvents._CreateSkin(character: Model, skinName: string)
    local skin = Assets.Skins[skinName]
    if not skin then return end

    local skinInstance = skin:Clone()
    skinInstance.Name = "Visual"
    skinInstance:PivotTo(character.HumanoidRootPart:GetPivot())
    skinInstance.Parent = character

    character.HumanoidRootPart.WeldConstraint.Part0 = character.HumanoidRootPart
    character.HumanoidRootPart.WeldConstraint.Part1 = skinInstance.PrimaryPart

    local nameplateAttachment = Assets.Ui.CharacterNameplate.NameplateAttachment:Clone()
    nameplateAttachment.Parent = skinInstance.PrimaryPart

    local playerBillboard = Assets.Ui.PlayerBillboard:Clone()
    playerBillboard.Parent = skinInstance.PrimaryPart

    for _,object in skinInstance:GetChildren() do
        if object:GetAttribute("Colorable") and object:IsA("BasePart") then
            object.Color = Color3.fromRGB(
                math.random(0, 255),
                math.random(0, 255),
                math.random(0, 255)
            )
        end
    end

    return skinInstance, nameplateAttachment, playerBillboard
end

function CharacterEvents._Added(character: Model, value: number?, speedMultiplier: number?, revives: number?)
    local entity = Players:GetPlayerFromCharacter(character) or CharacterEvents.BotService.GetBotFromCharacter(character)
    local isPlayer = Players:GetPlayerFromCharacter(character) ~= nil

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    ValueCache.SetPlayerValue(entity, "Value", value or 0, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "SpeedMultiplier", speedMultiplier or 0, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "Killer", nil)
    ValueCache.SetPlayerValue(entity, "Revives", revives or 0, Players:GetPlayers())
    ValueCache.SetPlayerValue(entity, "SpawnProtection", true)

    task.delay(5, function()
        ValueCache.SetPlayerValue(entity, "SpawnProtection", false)
    end)

    if isPlayer then
        CharacterEvents.DeathScreenRemote:Fire(true, entity, "Hide")
    end

    local valueConnection = ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= entity then return end
        resizePlayer(entity)
        adjustSpeed(entity)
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