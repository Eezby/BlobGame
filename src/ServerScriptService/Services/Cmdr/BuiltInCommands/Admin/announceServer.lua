local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- local RepModules = ReplicatedStorage:WaitForChild("Modules")
-- local ChatManager = require(RepModules:WaitForChild("ChatManager"))

return function (context, text)
	-- local filterResult = TextService:FilterStringAsync(text, context.Executor.UserId, Enum.TextFilterContext.PublicChat)
	-- local color = Color3.fromRGB(249, 217, 56)

	-- ChatManager.SendSystemMessage(text, color)

	return "Created announcement."
end