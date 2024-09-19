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

local Leaderboard = require(script:WaitForChild("Leaderboard"))

local Hud = {}
Hud.Ui = nil
Hud.PlayerValueTween = nil
Hud.CurrencyTween = nil

local function updatePlayerValue(value: number)
    local playerValue = Hud.Ui.Left.PlayerValue

    if Hud.PlayerValueTween then
        Hud.PlayerValueTween:Cancel()
    end

    Hud.PlayerValueTween = TweenService:Create(playerValue.TweenValue, TweenInfo.new(0.25), {
        Value = value
    }):Play()
end

local function updateCurrency(value: number)
    local currency = Hud.Ui.Left.Currency

    if Hud.CurrencyTween then
        Hud.CurrencyTween:Cancel()
    end
    
    Hud.CurrencyTween = TweenService:Create(currency.TweenValue, TweenInfo.new(0.25), {
        Value = value
    }):Play()
end

function Hud.FrameworkInit()
   
end

function Hud.FrameworkStart()
    Hud.Ui = PlayerGui:WaitForChild("Hud")

    local left = Hud.Ui:WaitForChild("Left")
        local playerValue = left:WaitForChild("PlayerValue")
        local currency = left:WaitForChild("Currency")
    local right = Hud.Ui:WaitForChild("Right")
    local bottom = Hud.Ui:WaitForChild("Bottom")

    playerValue.TweenValue:GetPropertyChangedSignal("Value"):Connect(function()
        playerValue.Frame.Label.Text = SharedFunctions.Abbreviate(playerValue.TweenValue.Value)
    end)

    currency.TweenValue:GetPropertyChangedSignal("Value"):Connect(function()
        currency.Frame.Label.Text = SharedFunctions.CommaValue(currency.TweenValue.Value)
    end)

    ValueCache.GetPlayerValueAsync(LocalPlayer, "Value"):andThen(updatePlayerValue)
    ValueCache.GetPlayerValueAsync(LocalPlayer, "Diamonds"):andThen(updateCurrency)

    ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        Leaderboard.Update()
        
        if callbackData.player ~= LocalPlayer then return end
        updatePlayerValue(callbackData.value)
    end)

    ValueCache.SetCallback("Diamonds", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= LocalPlayer then return end
        updateCurrency(callbackData.value)
    end)

    Leaderboard.Initialize(Hud)
end

return Hud