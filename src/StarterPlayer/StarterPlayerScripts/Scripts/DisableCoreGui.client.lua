local StarterGui = game:GetService("StarterGui")

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)

repeat
    local success = pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", false)
    if not success then
        task.wait(0.1)
    end
until success