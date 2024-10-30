local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))

local VipWall = workspace:WaitForChild("VipWall")

local function onVIPStatusChanged(isActive: boolean)
    VipWall.CanCollide = not isActive
    VipWall.SurfaceGui.Enabled = not isActive
end

local function setupTransactionConnections()
    for _,product in {"Day1", "Month1", "Forever"} do
        VipWall.SurfaceGui.Frame.Buttons[product].Activated:Connect(function()
            TransactionHandler.Purchase(LocalPlayer, LocalPlayer, product)
        end)
    end
end

local currentVIPStatus = ValueCache.GetPlayerValueAsync(LocalPlayer, "VIPStatus"):expect()
ValueCache.SetCallback("VIPStatus", function(callbackData: ValueCache.CallbackData)
    if callbackData.player ~= LocalPlayer then return end

    onVIPStatusChanged(callbackData.value.Active)
end)

onVIPStatusChanged(currentVIPStatus.Active)
setupTransactionConnections()
