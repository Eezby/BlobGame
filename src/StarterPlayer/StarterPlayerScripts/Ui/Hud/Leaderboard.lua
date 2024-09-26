local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local LocalPlayer = Players.LocalPlayer

local Leaderboard = {}
Leaderboard.Ui = nil
Leaderboard.Hud = nil
Leaderboard.Templates = nil
Leaderboard.Loading = {}

function Leaderboard.Initialize(hud: any)
    Leaderboard.Hud = hud
    Leaderboard.Templates = hud.Ui:WaitForChild("Templates")
    Leaderboard.Ui = hud.Ui:WaitForChild("Right"):WaitForChild("Leaderboard")

    for _,player in Players:GetPlayers() do
        Leaderboard._AddPlayer(player)
    end

    Players.ChildRemoved:Connect(function(player: Player)
        Leaderboard._RemovePlayer(player)
        Leaderboard.Update()
    end)

    Players.ChildAdded:Connect(function(player: Player)
        Leaderboard._AddPlayer(player)
        Leaderboard.Update()
    end)

    Leaderboard.Update()
end

function Leaderboard.Update()
    local players = Players:GetPlayers()
    local placements = {}

    for _,player in players do
        local ui = Leaderboard.Ui.Container:FindFirstChild(player.UserId)
        if not ui then
            ui = Leaderboard._AddPlayer(player)
        end

        if not ui then continue end

        local existingValue = ui.Container.ValueLabel.Text
        local newValue = ValueCache.GetPlayerValue(player, "Value") or tonumber(existingValue)

        ui.Container.ValueLabel.Text = if newValue ~= nil then SharedFunctions.Abbreviate(newValue) else existingValue

        table.insert(placements, {
            player = player,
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

function Leaderboard._AddPlayer(player: Player)
    if Leaderboard.Loading[player.UserId] then return end
    Leaderboard.Loading[player.UserId] = true

    local ui = Leaderboard.Templates.LeaderboardEntry:Clone()
    ui.Name = player.UserId

    local playerIcon = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size60x60)
    ui.Container.PlayerIcon.Image = playerIcon

    local shortedName = player.DisplayName:sub(1, 17)
    ui.Container.PlayerName.Text = if shortedName:len() < player.DisplayName:len() then shortedName .. "..." else player.DisplayName
    ui.Container.Placement.Text = `{#Players:GetPlayers()}.`
    ui.Container.ValueLabel.Text = "0"
    ui.LayoutOrder = 0
    ui.Visible = true

    ui.Parent = Leaderboard.Ui.Container

    Leaderboard.Loading[player.UserId] = nil

    return ui
end

function Leaderboard._RemovePlayer(player: Player)
    local ui = Leaderboard.Ui.Container:FindFirstChild(player.UserId)
    if not ui then return end

    ui:Destroy()
end

return Leaderboard