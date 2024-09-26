local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Warp = require(Packages:WaitForChild("Warp"))

local ChatService = {}
ChatService.Remote = nil

function ChatService.FrameworkInit()
    if RunService:IsClient() then
        ChatService.Remote = Warp.Client("ChatService")

        ChatService.Remote:Connect(function(action: string, data: table)
            if action == "SendMessage" then
                ChatService.SendMessage(data.player, data.message)
            end
        end)
    else
        ChatService.Remote = Warp.Server("ChatService")
    end
end

function ChatService.SendMessage(player: Player, message: string)
    if RunService:IsServer() then
        ChatService.Remote:Fire(true, player, "SendMessage", {
            message = message
        })

        return
    end

    TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(message)
end

return ChatService
