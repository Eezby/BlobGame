local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local RepModules = ReplicatedStorage:WaitForChild("Modules")
local TransactionHandler = require(RepModules:WaitForChild("TransactionHandler"))
local PlayerControl = require(RepModules:WaitForChild("PlayerControl"))

local Packages = ReplicatedStorage:WaitForChild("Packages")

local Warp = require(Packages:WaitForChild("Warp"))

local Utility = ReplicatedStorage:WaitForChild("Utility")
local ValueCache = require(Utility:WaitForChild("ValueCache"))
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))
local AudioService = require(Utility:WaitForChild("AudioService"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
local Ui = PlayerScripts:WaitForChild("Ui")
local Shop = require(Ui:WaitForChild("Shop"))
local Skins = require(Ui:WaitForChild("Skins"))
local CurrencyProducts = require(Ui:WaitForChild("CurrencyProducts"))
local ValueProducts = require(Ui:WaitForChild("ValueProducts"))

local Leaderboard = require(script:WaitForChild("Leaderboard"))

local Hud = {}
Hud.AutoFarmServiceRemote = nil
Hud.Ui = nil
Hud.PlayerValueTween = nil
Hud.CurrencyTween = nil
Hud.AutoFarmState = false

local function toggleAutoFarm()
    local setSuccess, serverState = Hud.AutoFarmServiceRemote:Invoke(30, "Toggle", {
        State = not Hud.AutoFarmState
    })

    Hud.AutoFarmState = serverState

    if Hud.AutoFarmState then
        Hud.Ui.Right.AutoFarm.Label.Text = "Auto Farm ON"
    else
        Hud.Ui.Right.AutoFarm.Label.Text = "Auto Farm OFF"
    end
end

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
    Hud.AutoFarmServiceRemote = Warp.Client("AutoFarmService")

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end

        task.defer(function()
            local moveVector = PlayerControl.GetMoveVector()
            if moveVector.Magnitude > 0 then
                if Hud.AutoFarmState then
                    toggleAutoFarm()
                end
            end
        end)
    end)
end

function Hud.FrameworkStart()
    Hud.Ui = PlayerGui:WaitForChild("Hud")

    local left = Hud.Ui:WaitForChild("Left")
        local playerValue = left:WaitForChild("PlayerValue")
        local currency = left:WaitForChild("Currency")
        local buttons = left:WaitForChild("Buttons")
            local shop = buttons:WaitForChild("Shop")
            local skins = buttons:WaitForChild("Skins")
            local music = buttons:WaitForChild("Music")
    local right = Hud.Ui:WaitForChild("Right")
        local largeValue = right:WaitForChild("LargeValue")
        local mediumValue = right:WaitForChild("MediumValue")
        local smallValue = right:WaitForChild("SmallValue")
        local autoFarm = right:WaitForChild("AutoFarm")
    local bottom = Hud.Ui:WaitForChild("Bottom")
        local doubleValue = bottom:WaitForChild("2xValue")
        local doubleSpeed = bottom:WaitForChild("2xSpeed")
        local killAll = bottom:WaitForChild("KillAll")

    shop.Button.Icon.Activated:Connect(function()
        Shop.Toggle()
    end)

    skins.Button.Icon.Activated:Connect(function()
        Skins.Toggle()
    end)

    music.Button.On.Activated:Connect(function()
        AudioService.ToggleMusic(false)
        music.Button.On.Visible = false
        music.Button.Off.Visible = true
    end)

    music.Button.Off.Activated:Connect(function()
        AudioService.ToggleMusic(true)
        music.Button.On.Visible = true
        music.Button.Off.Visible = false
    end)

    smallValue.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "SmallValue")
    end)

    mediumValue.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "MediumValue")
    end)

    largeValue.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "LargeValue")
    end)

    autoFarm.Activated:Connect(toggleAutoFarm)

    doubleValue.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "DoubleValue")
    end)

    doubleSpeed.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "DoubleSpeed")
    end)


    killAll.Activated:Connect(function()
        TransactionHandler.Purchase(LocalPlayer, LocalPlayer, "KillAll")
    end)

    playerValue.Plus.Activated:Connect(ValueProducts.Toggle)
    currency.Plus.Activated:Connect(CurrencyProducts.Toggle)

    playerValue.TweenValue:GetPropertyChangedSignal("Value"):Connect(function()
        playerValue.Frame.Label.Text = SharedFunctions.Abbreviate(playerValue.TweenValue.Value)
    end)

    currency.TweenValue:GetPropertyChangedSignal("Value"):Connect(function()
        currency.Frame.Label.Text = SharedFunctions.CommaValue(currency.TweenValue.Value)
    end)

    ValueCache.GetPlayerValueAsync(LocalPlayer, "Value"):andThen(updatePlayerValue)
    ValueCache.GetPlayerValueAsync(LocalPlayer, "Diamonds"):andThen(updateCurrency)

    ValueCache.SetCallback("Value", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= LocalPlayer then return end
        Leaderboard.Update(LocalPlayer, callbackData.value)
        updatePlayerValue(callbackData.value)
    end)

    ValueCache.SetCallback("Diamonds", function(callbackData: ValueCache.CallbackData)
        if callbackData.player ~= LocalPlayer then return end
        updateCurrency(callbackData.value)
    end)

    Leaderboard.Initialize(Hud)
end

function Hud.Toggle()
    if Hud.Ui.Enabled then
        Hud.Close()
    else
        Hud.Open()
    end
end

function Hud.Open()
    Hud.Ui.Enabled = true
end

function Hud.Close()
    Hud.Ui.Enabled = false
end

return Hud