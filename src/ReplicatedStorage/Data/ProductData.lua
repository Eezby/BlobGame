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
    },
    GamePasses = {
        Magnet = {
            Name = "Magnet",
            Id = 945533473
        },

        DoubleCurrency = {
            Name = "DoubleCurrency",
            Id = 945433616
        },

        DoubleGrowth = {
            Name = "DoubleGrowth",
            Id = 945855342
        }
    },
    DevProducts = {
        ValuePurchases = {
            SmallValue = {
                Name = "SmallValue",
                Id = 1936715406,
                Value = 5000
            },
            MediumValue = {
                Name = "MediumValue",
                Id = 1936715460,
                Value = 50000
            },
            LargeValue = {
                Name = "LargeValue",
                Id = 1936715518,
                Value = 500000

            },
        },
        DoubleValue = {
            Name = "DoubleValue",
            Id = 1936715296,
            Value = 2

        },
        DoubleSpeed = {
            Name = "DoubleSpeed",
            Id = 1936715191,
            Value = 1
        },

        KillAll = {
            Name = "KillAll",
            Id = 1936715252
        },

        Revenge = {
            Name = "Revenge",
            Id = 1944521101
        },

        Revive1 = {
            Name = "Revive1",
            Id = 1944521211
        },

        Revive2 = {
            Name = "Revive2",
            Id = 1944521289
        },

        Revive3 = {
            Name = "Revive3",
            Id = 1944521359
        },

        StarterPack = {
            Name = "StarterPack",
            Id = 2156000998,
            Values = {
                Currency = 10000,
                Value = 5000,
                Speed = 1
            }
        },

        VIPZone = {
            Day1 = {
                Name = "Day1",
                Id = 2577965819,
                Value = 86400
            },

            Month1 = {
                Name = "Month1",
                Id = 2577973398,
                Value = 86400 * 30
            },

            Forever = {
                Name = "Forever",
                Id = 2577980778,
                Value = 86400 * 365 * 100
            }
        },

        Diamonds = {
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