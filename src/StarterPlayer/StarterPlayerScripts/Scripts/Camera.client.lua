local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local LocalPlayer = Players.LocalPlayer

ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
    if callbackData.player ~= LocalPlayer then
        return
    end

    local camera = workspace.CurrentCamera
end)

LocalPlayer.CharacterAdded:Connect(function(character: Model)

    local camera = workspace.CurrentCamera
    camera.CameraSubject = character:WaitForChild("Humanoid")
end)
