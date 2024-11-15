local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local Data = ReplicatedStorage:WaitForChild("Data")
local UserImages = require(Data:WaitForChild("UserImages"))

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local LocalPlayer = Players.LocalPlayer

local Leaderboard = {}
Leaderboard.Ui = nil
Leaderboard.Hud = nil
Leaderboard.Templates = nil
Leaderboard.Remote = nil
Leaderboard.Loading = {}
Leaderboard.Entities = {}

function Leaderboard.Initialize(hud: any)
    Leaderboard.Hud = hud
    Leaderboard.Templates = hud.Ui:WaitForChild("Templates")
    Leaderboard.Ui = hud.Ui:WaitForChild("Right"):WaitForChild("Leaderboard")

    Leaderboard.Remote = Warp.Client("LeaderboardService")
    
    Leaderboard.Entities = Leaderboard.Remote:Invoke(30)
    Leaderboard.Update()

    task.spawn(function()
        while true do
            task.wait(1)
            Leaderboard.Entities = Leaderboard.Remote:Invoke(30)
            Leaderboard.Update()
        end
    end)
end

function Leaderboard.Update(forceEntity: Player | any?, forceValue: number?)
    if not Leaderboard.Entities then return end

    local placements = {}

    for _,entityData in Leaderboard.Entities do
        local entity = entityData.entity
        local value = entityData.value

        if forceEntity == entity then
            value = forceValue
        end

        local ui, newValue = Leaderboard.UpdateEntity(entity, value)
        if not ui then continue end

        table.insert(placements, {
            entity = entity,
            value = newValue,
            ui = ui
        })
    end

    table.sort(placements, function(a, b)
        return a.value > b.value
    end)

    for i,placement in placements do
        placement.ui.Container.Placement.Text = `{i}.`
        placement.ui.LayoutOrder = i
        placement.ui.Trophy.Visible = (i == 1)
    end
end

function Leaderboard.UpdateEntity(entity: Player | any, value: number?)
    value = value or ValueCache.GetPlayerValue(entity, "Value") or 0

    local ui = Leaderboard.Ui.Container:FindFirstChild(entity.UserId)
    if not ui then
        ui = Leaderboard._AddEntity(entity)
    end

    if not ui then return end

    local existingValue = ui.Container.ValueLabel.Text
    local newValue = value or tonumber(existingValue)

    ui.Container.ValueLabel.Text = if newValue ~= nil then SharedFunctions.Abbreviate(newValue) else existingValue

    return ui, newValue
end

function Leaderboard._AddEntity(entity: Player | any)
    if Leaderboard.Loading[entity.UserId] then return end
    Leaderboard.Loading[entity.UserId] = true

    local isPlayer = Players:GetPlayerFromCharacter(entity.Character) ~= nil

    local ui = Leaderboard.Templates.LeaderboardEntry:Clone()
    ui.Name = entity.UserId

    local playerIcon = if isPlayer then Players:GetUserThumbnailAsync(entity.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size60x60) else UserImages.GetImage(entity.UserId)
    ui.Container.PlayerIcon.Image = playerIcon

    local shortedName = entity.DisplayName:sub(1, 17)
    ui.Container.PlayerName.Text = if shortedName:len() < entity.DisplayName:len() then shortedName .. "..." else entity.DisplayName
    ui.Container.Placement.Text = `{#Players:GetPlayers()}.`
    ui.Container.ValueLabel.Text = "0"
    ui.LayoutOrder = 0
    ui.Visible = true

    ui.Parent = Leaderboard.Ui.Container

    Leaderboard.Loading[entity.UserId] = nil

    return ui
end

function Leaderboard._RemoveEntity(entity: Player | any)
    local ui = Leaderboard.Ui.Container:FindFirstChild(entity.UserId)
    if not ui then return end

    ui:Destroy()
end

return Leaderboard