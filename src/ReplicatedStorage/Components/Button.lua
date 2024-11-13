local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local AudioService = require(Utility:WaitForChild("AudioService"))

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Sounds = Assets:WaitForChild("Sounds")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Trove = require(Packages:WaitForChild("Trove"))

local Button = {}
Button.__index = Button

export type Button = typeof(Button)

function Button.new(adornee: Instance): Button
    local self: Button = setmetatable({
        trove = Trove.new()
    }, Button)

    self.trove:Connect(adornee.Activated, function()
        AudioService.Play(Sounds.ButtonClick, SoundService.Sfx, nil, {
            variance = 0.25
        })
    end)

    return self
end

return Button

