local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local AudioService = require(Utility:WaitForChild("AudioService"))

AudioService.Music(ReplicatedStorage.Assets.Music.Main)
