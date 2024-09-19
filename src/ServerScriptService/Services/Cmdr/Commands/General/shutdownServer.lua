local Players = game:GetService("Players")

return function(context)
    repeat
        for _,player in Players:GetChildren() do
            if player ~= context.Executor then
                player:Kick("Server is shutting down, please rejoin")
            end
        end

        task.wait()
    until #Players:GetChildren() == 1

    context.Executor:Kick("Successfully shutdown server")
end