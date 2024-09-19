local Window = require(script.Parent.CmdrInterface.Window)
local TextChatService = game:GetService("TextChatService")

return function (Cmdr)
	Cmdr:HandleEvent("Message", function (text)
		text = ("<font color='#F9D938'> [Announcement] </font> %s"):format(text); 
		TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(text)
	end)

	Cmdr:HandleEvent("AddLine", function (...)
		Window:AddLine(...)
	end)
end