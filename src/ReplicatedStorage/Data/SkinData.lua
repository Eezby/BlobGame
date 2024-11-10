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
    }
}

for name,skin in SkinData.Skins do
    skin.Name = name
end

return SkinData