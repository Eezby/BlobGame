local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function registerScreenGui(screenGui: ScreenGui)
    screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
        if screenGui.Enabled then
            for _,otherScreenGui in PlayerGui:GetChildren() do
                if otherScreenGui.Name == "Hud" then continue end
                if otherScreenGui:IsA("ScreenGui") and otherScreenGui ~= screenGui then
                    otherScreenGui.Enabled = false
                end
            end
        end
    end)
end

PlayerGui.ChildAdded:Connect(function(child: Instance)
    if child:IsA("ScreenGui") then
        registerScreenGui(child)
    end
end)

for _,screenGui in PlayerGui:GetChildren() do
    if screenGui:IsA("ScreenGui") then
        registerScreenGui(screenGui)
    end
end
