local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

--local CmdrPermissions = require(ReplicatedStorage.CmdrPermissions)

return function(registry)
    registry:RegisterHook("BeforeRun", function(context)
        if RunService:IsStudio() then
            return nil
        end

        -- local hasPermission = CmdrPermissions.hasCommandAccess(context.Executor, context.Name)
        -- if not hasPermission then
        --     return "You don't have permission to run this command."
        -- end

        -- for _,arg in context.Arguments do
        --     if arg.Name == "player" then
        --         for _,value in arg.TransformedValues do
        --             for _,players in value do
        --                 for _,player in players do
        --                     local canRun, permissionReason = CmdrPermissions.canRunCommandOn(context.Executor, player)
        --                     if not canRun then
        --                         return permissionReason
        --                     end
        --                 end
        --             end
        --         end
        --     end
        -- end

        return nil
    end)
end