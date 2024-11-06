local ServerScriptService = game:GetService("ServerScriptService")
local UserService = game:GetService("UserService")

local Services = ServerScriptService:WaitForChild("Services")
local CharacterEvents = require(Services.CharacterEvents)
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
    local userId = nil
    repeat
        userId = math.random(100000, 100000000)
        local success, result = pcall(function()
            return UserService:GetUserInfosByUserIdsAsync({userId})
        end)

        userInfo = result[1]
    until success and userInfo ~= nil
    
    self.UserId = userId
    self.DisplayName = userInfo.DisplayName
    self.Name = userInfo.Username

    return self
end

function Bot:CreateCharacter()
    CharacterEvents.CreateCharacter(self)

    local spawnArea = workspace.ItemSpawnAreas.Base
    self.Character:PivotTo(CFrame.new(spawnArea.Position + Vector3.new(
        math.random(-spawnArea.Size.X / 2, spawnArea.Size.X / 2),
        spawnArea.Size.Y / 2 + 3,
        math.random(-spawnArea.Size.Z / 2, spawnArea.Size.Z / 2)
    )))
    self.Character.Parent = workspace.Bots
    CharacterEvents._Added(self.Character)
end

function Bot:Start()
    AutoFarmService.Start(self)
end

function Bot:Kill()
    AutoFarmService.Stop(self)
    task.delay(1, function()
        self:CreateCharacter()
        self:Start()
    end)
end

function Bot:Destroy()
    self.Character:Destroy()
end

return Bot