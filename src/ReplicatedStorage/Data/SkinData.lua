local SkinData = {}
SkinData.Skins = {
    ["Default"] = {
        Rarity = "Common",
        NotPurchasable = true
    },

    ["Wood"] = {
        Rarity = "Common",
        Price = 10000
    },

    ["Pebble"] = {
        Rarity = "Common",
        Price = 12500
    },

    ["Glass"] = {
        Rarity = "Common",
        Price = 15000
    },

    ["Basketball"] = {
        Rarity = "Rare",
        Price = 35000
    },

    ["Soccerball"] = {
        Rarity = "Rare",
        Price = 35000
    },

    ["Meteor"] = {
        Rarity = "Legendary",
        Price = 900000
    },

    ["Black Hole"] = {
        Rarity = "Legendary",
        Price = 1150000
    },

    ["Bowling Ball"] = {
        Rarity = "Rare",
        Price = 35000
    },

    ["Earth"] = {
        Rarity = "Epic",
        Price = 9000
    },

    ["Fireball"] = {
        Rarity = "Epic",
        Price = 150000
    },

    ["Eyeball"] = {
        Rarity = "Rare",
        Price = 50000
    },

    ["Melon"] = {
        Rarity = "Epic",
        Price = 90000
    },

    ["Beach Ball"] = {
        Rarity = "Rare",
        Price = 35000
    },

    ["Happy Face"] = {
        Rarity = "Rare",
        Price = 50000
    },

    ["Spike Ball"] = {
        Rarity = "Epic",
        Price = 250000
    },

    ["Volleyball"] = {
        Rarity = "Rare",
        Price = 35000
    },

    ["Sun"] = {
        Rarity = "Epic",
        Price = 85000
    }
}

for name,skin in SkinData.Skins do
    skin.Name = name
end

return SkinData