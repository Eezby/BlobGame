local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local isServer = RunService:IsServer()
local isClient = RunService:IsClient()

local PlayerControl = {}
PlayerControl.Remote = nil
PlayerControl.LocalControls = nil

function PlayerControl.FrameworkInit()
    if isClient then
        PlayerControl.Remote = Warp.Client("PlayerControl")

        local localPlayer = Players.LocalPlayer
        local playerScripts = localPlayer:WaitForChild("PlayerScripts")
        local playerModule = require(playerScripts:WaitForChild("PlayerModule"))
        PlayerControl.LocalControls = playerModule:GetControls()

        PlayerControl.Remote:Connect(function(action: string)
            if action == "disable" then
                PlayerControl.Disable()
            elseif action == "enable" then
                PlayerControl.Enable()
            end
        end)
    elseif isServer then
        PlayerControl.Remote = Warp.Server("PlayerControl")
    end
end

function PlayerControl.Disable(player: Player?)
    if isServer then
        PlayerControl.Remote:Fire(player, "disable")
    elseif isClient then
        PlayerControl.LocalControls:Disable()
    end
end

function PlayerControl.Enable(player: Player?)
    if isServer then
        PlayerControl.Remote:Fire(player, "enable")
    elseif isClient then
        PlayerControl.LocalControls:Enable()
    end
end

function PlayerControl.GetMoveVector()
    if isServer then return end
    return PlayerControl.LocalControls:GetMoveVector()
end

return PlayerControl