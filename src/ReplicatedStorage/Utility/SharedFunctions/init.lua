local SharedFunctions = {}

for _,module in script:GetChildren() do
    local requiredModule = require(module)

    for name,func in requiredModule do
        if SharedFunctions[name] ~= nil then
            warn("SharedFunctions: Duplicate function name '" .. name .. "'", debug.traceback())
        end

        SharedFunctions[name] = func
    end
end

return SharedFunctions