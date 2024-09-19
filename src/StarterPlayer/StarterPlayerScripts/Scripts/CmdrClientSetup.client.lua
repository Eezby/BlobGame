local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cmdr = require(ReplicatedStorage:WaitForChild("CmdrClient"))

--local CmdrPermissions = require(ReplicatedStorage:WaitForChild("CmdrPermissions"))

--if CmdrPermissions.canRunCommandOn(Players.LocalPlayer, Players.LocalPlayer) then
    Cmdr:SetActivationKeys({ Enum.KeyCode.F2, Enum.KeyCode.Quote })
--end

print'run'