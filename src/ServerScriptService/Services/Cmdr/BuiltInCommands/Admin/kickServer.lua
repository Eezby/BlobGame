local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

return function (context, players, reason)
	local returnMessage = ""

	for _,player in players do
		player:Kick(reason)
    end

	return returnMessage
end