local HttpService = game:GetService("HttpService")

local ProfileTemplate = {}

function ProfileTemplate.Get()
    return {
        IsFirstTimeUser = true,
        Currencies = {
            Diamonds = 0,
        },
        Skin = "Default",
        Inventory = {
            Skins = {
                "Default"
            }
        },
        Stats = {
            Kills = 0,
            Deaths = 0,
            Streak = 0,
        },
        VIPStatus = {
            Active = false,
            Expiration = 0,
        },
        PurchaseHistory = {}
    }
end

return ProfileTemplate