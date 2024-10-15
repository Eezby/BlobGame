local CollectionService = game:GetService("CollectionService")

local Components = {}

function Components.FrameworkInit()
    for _,component in script:GetChildren() do
        CollectionService:GetInstanceAddedSignal(component.Name):Connect(function(instance: Instance)
            Components.ApplyComponent(component.Name, instance)
        end)
    end
end

function Components.FrameworkStart()
    for _,component in script:GetChildren() do
        local taggedInstances = CollectionService:GetTagged(component.Name)
        print(taggedInstances)
        for _,instance in taggedInstances do
            Components.ApplyComponent(component.Name, instance)
        end
    end
end

function Components.ApplyComponent(componentName: string, adornee: Instance)
    local component = require(script:FindFirstChild(componentName))
    return component.new(adornee)
end

return Components