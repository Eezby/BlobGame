local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
local Ui = PlayerScripts:WaitForChild("Ui")

local Hud = {}
Hud.Ui = nil

function Hud.FrameworkInit()
   
end

function Hud.FrameworkStart()
    Hud.RollDisplay = require(Ui:WaitForChild("RollDisplay"))
    Hud.Ui = PlayerGui:WaitForChild("Hud")
end

return Hud