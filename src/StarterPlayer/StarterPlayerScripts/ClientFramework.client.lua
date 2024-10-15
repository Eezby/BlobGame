local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local RepModules = ReplicatedStorage:WaitForChild("Modules")
local Components = ReplicatedStorage:WaitForChild("Components")

local LocalPlayer = Players.LocalPlayer
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
local Ui = PlayerScripts:WaitForChild("Ui")
local PlayerModules = PlayerScripts:WaitForChild("Modules")

local Framework = require(ReplicatedStorage:WaitForChild("Framework"))

local function recursivelyGetModules(parent: any, modules: {ModuleScript})
    for _,child in ipairs(parent:GetChildren()) do
        if child:IsA("ModuleScript") then
            table.insert(modules, child)
        elseif child:IsA("Folder") then
            recursivelyGetModules(child, modules)
        end
    end
end

local function linearlyGetModules(parent: any, modules: {ModuleScript})
    for _,child in parent:GetChildren() do
        if child:IsA("ModuleScript") then
            table.insert(modules, child)
        end
    end
end

local clientModules = {}
recursivelyGetModules(Utility, clientModules)
recursivelyGetModules(RepModules, clientModules)
recursivelyGetModules(PlayerModules, clientModules)
table.insert(clientModules, Components)

Framework.Load(clientModules)
Framework.SetClientLoaded("Loaded")

local uiModules = {}
linearlyGetModules(Ui, uiModules)
Framework.LoadUi(uiModules)