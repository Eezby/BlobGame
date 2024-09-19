local AudioService = {}

function AudioService.Play(sound: Instance, parent: Instance)
    local soundClone = sound:Clone()
    soundClone.Parent = parent

    soundClone.Ended:Once(function()
        soundClone:Destroy()
    end)
    
    soundClone:Play()

    return soundClone
end

return AudioService