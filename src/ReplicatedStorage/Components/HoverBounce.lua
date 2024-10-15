local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Trove = require(Packages:WaitForChild("Trove"))

local HoverBounce = {}
HoverBounce.__index = HoverBounce

export type HoverBounce = typeof(HoverBounce)

function HoverBounce.new(adornee: Instance): HoverBounce
    local self: HoverBounce = setmetatable({
        trove = Trove.new()
    }, HoverBounce)

    local scaleValue = Instance.new("UIScale")
    scaleValue.Scale = 1
    scaleValue.Parent = adornee

    self.trove:Add(scaleValue)

    self.trove:Connect(adornee.MouseEnter, function()
        TweenService:Create(scaleValue, TweenInfo.new(0.15), {Scale = 1.05}):Play()
    end)

    self.trove:Connect(adornee.MouseLeave, function()
        TweenService:Create(scaleValue, TweenInfo.new(0.15), {Scale = 1}):Play()
    end)

    return self
end

function HoverBounce:Destroy()
    self.trove:Destroy()
end

return HoverBounce

