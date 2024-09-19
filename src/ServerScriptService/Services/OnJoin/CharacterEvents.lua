local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Ui = Assets:WaitForChild("Ui")

local Data = ReplicatedStorage:WaitForChild("Data")
local ItemData = require(Data:WaitForChild("ItemData"))
local GlobalConstants = require(Data:WaitForChild("GlobalConstants"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local Services = ServerScriptService:WaitForChild("Services")
local ToolService = require(Services:WaitForChild("ToolService"))
local DataService = require(Services:WaitForChild("DataService"))

local Components = require(ReplicatedStorage.Components)

local CharacterEvents = {}

local function _warn(...)
    print("[CharacterEvents]", ..., debug.traceback())
end

function CharacterEvents._Added(character: Model)
    local player = Players:GetPlayerFromCharacter(character)

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local gotEquippedSwordSuccess, equippedSword = DataService.GetData(player, "Equipped", "Sword")
    if not gotEquippedSwordSuccess then
        _warn("Failed to get equipped sword for player: ", equippedSword, player)
    end

    local itemData = ItemData.GetItemFromName(equippedSword.name)

    local rootPart = character:WaitForChild("HumanoidRootPart")
    local nameplate = Ui.Nameplate:Clone()
    nameplate.Frame.PlayerName.Text = `{player.DisplayName} (@{player.Name})`
    nameplate.Frame.SwordName.Text = equippedSword.name or "None"
    nameplate.Frame.Chance.Text = if itemData then `1 in {itemData.chance}` else ""
    nameplate.Frame.Chance.TextColor3 = if itemData then GlobalConstants.RarityColors[itemData.rarity] else Color3.fromRGB(255, 255, 255)
    nameplate.Frame.SwordName.UIGradient.Color = if itemData then itemData.color else ColorSequence.new(Color3.fromRGB(255, 255, 255))
    nameplate.Parent = rootPart

    if itemData then
        ToolService.GiveTool(player, equippedSword.name)
    end

    local parentConnection
    parentConnection = character:GetPropertyChangedSignal("Parent"):Connect(function()
        if not character.Parent then
            nameplate:Destroy()
            parentConnection:Disconnect()
        end
    end)
end

return CharacterEvents