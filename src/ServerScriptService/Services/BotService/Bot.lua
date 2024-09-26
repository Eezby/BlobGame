local ServerScriptService = game:GetService("ServerScriptService")
local UserService = game:GetService("UserService")

local Services = ServerScriptService:WaitForChild("Services")
local CharacterEvents = require(Services.OnJoin.CharacterEvents)
local AutoFarmService = require(Services.AutoFarmService)

local Bot = {}
Bot.__index = Bot

function Bot.new()
    local self = setmetatable({
        UserId = 1,
        DisplayName = "Player123456",
        Name = "Player123456",
        CameraMaxZoomDistance = 70,
        Character = nil
    }, Bot)

    local userInfo = nil

    repeat
        local userId = math.random(100000, 100000000)
        local success, result = pcall(function()
            return UserService:GetUserInfosByUserIdsAsync({userId})
        end)

        userInfo = result[1]
    until success
    
    self.DisplayName = userInfo.DisplayName
    self.Name = userInfo.Username

    CharacterEvents.CreateCharacter(self)

    self.Character.Parent = workspace.Bots

    return self
end

function Bot:Start()
    AutoFarmService.Start(self)
end

function Bot:Kill()
end

return Bot