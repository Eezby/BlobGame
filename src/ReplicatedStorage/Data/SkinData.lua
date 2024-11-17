local SkinData = {}
SkinData.Skins = {
    ["Default"] = {
        Rarity = "Common",
        NotPurchasable = true
    },

    ["Wood"] = {
        Rarity = "Common",
        Price = 100
    },

    ["Pebble"] = {
        Rarity = "Common",
        Price = 200
    },

    ["Glass"] = {
        Rarity = "Rare",
        Price = 300
    },

    ["Basketball"] = {
        Rarity = "Epic",
        Price = 400
    },

    ["Soccerball"] = {
        Rarity = "Epic",
        Price = 500
    },

    ["Meteor"] = {
        Rarity = "Legendary",
        Price = 600
    },

    ["Black Hole"] = {
        Rarity = "Legendary",
        Price = 700
    },

    ["Bowling Ball"] = {
        Rarity = "Legendary",
        Price = 800
    },

    ["Earth"] = {
        Rarity = "Legendary",
        Price = 900
    },

    ["Fireball"] = {
        Rarity = "Legendary",
        Price = 1000
    },

    ["Eyeball"] = {
        Rarity = "Legendary",
        Price = 1100
    },

    ["Melon"] = {
        Rarity = "Legendary",
        Price = 1200
    },

    ["Beach Ball"] = {
        Rarity = "Legendary",
        Price = 1300
    },

    ["Happy Face"] = {
        Rarity = "Legendary",
        Price = 1400
    },

    ["Spike Ball"] = {
        Rarity = "Legendary",
        Price = 1500
    },

    ["Volleyball"] = {
        Rarity = "Legendary",
        Price = 1600
    },

    ["Sun"] = {
        Rarity = "Legendary",
        Price = 1700
    }
}

for name,skin in SkinData.Skins do
    skin.Name = name
end

return SkinData