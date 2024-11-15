local SoundService = game:GetService("SoundService")
export type CustomProperties = {
    variance: number?
}

local AudioService = {}
AudioService.Random = Random.new()

local function applyCustomProperties(sound: Instance, customProperties: CustomProperties?)
    if customProperties.variance then
        sound.PlaybackSpeed = 1 + AudioService.Random:NextNumber(-customProperties.variance, customProperties.variance)
    end
end

function AudioService.Play(sound: Instance, parent: Instance, audioProperties: table, customProperties: CustomProperties?)
    local soundClone = sound:Clone()

    if audioProperties then
        for property, value in audioProperties do
            soundClone[property] = value
        end
    end

    if customProperties then
        applyCustomProperties(soundClone, customProperties)
    end

    soundClone.Parent = parent

    soundClone.Ended:Once(function()
        soundClone:Destroy()
    end)
    
    soundClone:Play()

    return soundClone
end

function AudioService.Music(sound: Instance)
    return AudioService.Play(sound, SoundService.Music, {
        Looped = true
    })
end

function AudioService.ToggleMusic(toggle: boolean)
    for _,music in SoundService.Music:GetChildren() do
        if toggle then
            music:Resume()
        else
            music:Pause()
        end
    end
end

return AudioService