local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Utility = ReplicatedStorage:WaitForChild("Utility")
local SharedFunctions = require(Utility:WaitForChild("SharedFunctions"))

export type ProductData = {
    Name: string,
    DisplayName: string,
    Description: string,
    Rarity: string,
    Image: string,
    Currency: string?,
    Value: number?,
    Price: number?,
}

local ProductData = {}
ProductData.Categories = {
    InGame = {
        Boosts = {
            Luck = {
                {
                    Name = "Luck Boost 1",
                    DisplayName = "Luck Boost I",
                    Description = "Boost your luck by 10%",
                    Rarity = "Rare",
                    Currency = "Gold",
                    Value = 0.1,
                    Price = 100,
                    Image = "rbxassetid://7059134236"
                },

                {
                    Name = "Luck Boost 2",
                    DisplayName = "Luck Boost II",
                    Description = "Boost your luck by 20%",
                    Rarity = "Epic",
                    Currency = "Gold",
                    Value = 0.2,
                    Price = 200,
                    Image = "rbxassetid://7059134236"
                },

                {
                    Name = "Luck Boost 3",
                    DisplayName = "Luck Boost III",
                    Description = "Boost your luck by 30%",
                    Rarity = "Legendary",
                    Currency = "Gold",
                    Value = 0.3,
                    Price = 300,
                    Image = "rbxassetid://7059134236"
                },
            },

            Speed = {
                {
                    Name = "Speed Boost 1",
                    DisplayName = "Speed Boost I",
                    Description = "Boost your speed by 10%",
                    Rarity = "Rare",
                    Currency = "Gold",
                    Value = 0.1,
                    Price = 100,
                    Image = "rbxassetid://17368152653"
                },

                {
                    Name = "Speed Boost 2",
                    DisplayName = "Speed Boost II",
                    Description = "Boost your speed by 20%",
                    Rarity = "Epic",
                    Currency = "Gold",
                    Value = 0.2,
                    Price = 200,
                    Image = "rbxassetid://17368152653"
                },

                {
                    Name = "Speed Boost 3",
                    DisplayName = "Speed Boost III",
                    Description = "Boost your speed by 30%",
                    Rarity = "Legendary",
                    Currency = "Gold",
                    Value = 0.3,
                    Price = 300,
                    Image = "rbxassetid://17368152653"
                },
            }
        }
    },
    GamePasses = {},
    DevProducts = {
        Gold = {
            
        }
    }
}

function ProductData.GetByProductId(productId: number)
    for categoryName,productCategory in ProductData.Categories do
        local wasFound, productData = SharedFunctions.SearchTable(productCategory, "Id", productId)
        if wasFound then
            return productData, categoryName
        end
    end

    return nil
end

function ProductData.GetByProductName(productName: string)
    for categoryName,productCategory in ProductData.Categories do
        local wasFound, productData = SharedFunctions.SearchTable(productCategory, "Name", productName)
        if wasFound then
            return productData, categoryName
        end
    end

    return nil
end

function ProductData.Get(...)
    local args = {...}

    local product = ProductData.Categories
    for _,arg in args do
        product = product[arg]
    end

    return product
end

return ProductData