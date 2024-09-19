local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Framework = require(ReplicatedStorage.Framework)

local function recursivelyGetModules(parent: any, modules: {ModuleScript})
    for _,child in parent:GetChildren() do
        if child:IsA("ModuleScript") then
            table.insert(modules, child)
        elseif child:IsA("Folder") then
            recursivelyGetModules(child, modules)
        end
    end
end

local modules = {}
recursivelyGetModules(ServerScriptService.Services, modules)
recursivelyGetModules(ReplicatedStorage.Data, modules)
recursivelyGetModules(ReplicatedStorage.Utility, modules)
recursivelyGetModules(ReplicatedStorage.Modules, modules)

require(ReplicatedStorage.Packages.Warp)
Framework.Load(modules)