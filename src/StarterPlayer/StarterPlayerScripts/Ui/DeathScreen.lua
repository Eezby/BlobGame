local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
local Ui = PlayerScripts:WaitForChild("Ui")

local DeathScreen = {}
DeathScreen.Ui = nil
DeathScreen.Remote = nil
DeathScreen.CharacterEventsRemote = nil
DeathScreen.PurchaseLock = false
DeathScreen.Hud = nil

function DeathScreen.FrameworkInit()
    DeathScreen.Remote = Warp.Client("DeathScreenRemote")
    DeathScreen.CharacterEventsRemote = Warp.Client("CharacterEventsRemote")

    DeathScreen.Remote:Connect(function(action: string, data: any)
        if action == "Show" then
            DeathScreen.Open(data.killerDisplayName, data.value, data.canRevenge)
            DeathScreen.Hud.Close()
        elseif action == "Hide" then
            DeathScreen.Close()
            DeathScreen.Hud.Open()
        end
    end)
end

function DeathScreen.FrameworkStart()
    DeathScreen.Ui = PlayerGui:WaitForChild("DeathScreen")
    DeathScreen.Hud = require(Ui:WaitForChild("Hud"))

    local frame = DeathScreen.Ui:WaitForChild("Frame")
        local respawn = frame:WaitForChild("Respawn")
        local revenge = frame:WaitForChild("Revenge")
        local revive = frame:WaitForChild("Revive")

    respawn.Activated:Connect(function()
        DeathScreen.Hud.Open()
        DeathScreen.Close()
        DeathScreen.CharacterEventsRemote:Fire(true, "Respawn")
    end)

    revenge.Activated:Connect(function()
        if DeathScreen.PurchaseLock then return end

        DeathScreen.PurchaseLock = true

        local wasPurchased = TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "Revenge")
        if wasPurchased then
            revenge.Visible = false
        end

        DeathScreen.PurchaseLock = false
    end)

    revive.Activated:Connect(function()
        if DeathScreen.PurchaseLock then return end

        local reviveNumber = ValueCache.GetPlayerValue(LocalPlayer, "Revives") + 1

        DeathScreen.PurchaseLock = true
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "Revive"..reviveNumber)
        DeathScreen.PurchaseLock = false
    end)
end

function DeathScreen.Toggle()
    if DeathScreen.Ui.Enabled then
        DeathScreen.Close()
    else
        DeathScreen.Open()
    end
end

function DeathScreen.Open(killerDisplayName: string, value: number, canRevenge: boolean)
    DeathScreen.Ui.Enabled = true

    local frame = DeathScreen.Ui:WaitForChild("Frame")
    local revenge = frame:WaitForChild("Revenge")
    local deathLabel = frame:WaitForChild("DeathLabel")

    revenge.Visible = canRevenge

    deathLabel.Text = `You died to <font color="rgb(255,0,0)">{killerDisplayName}</font> and lost <font color="rgb(183,42,255)">{SharedFunctions.CommaValue(value)}</font> Size!`
end

function DeathScreen.Close()
    DeathScreen.Ui.Enabled = false
end

return DeathScreen