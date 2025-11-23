-- Shared Configuration
-- Fish definitions, rarities, prices, and spawn rates

Fishing.Config = {}

-- Fishing rod settings
Fishing.Config.RodPrice = 500 -- Price to buy a fishing rod
Fishing.Config.RodDistance = 300 -- Maximum casting distance
Fishing.Config.BaitTime = 15 -- How long bait stays in water
Fishing.Config.FishDetectionRange = 200 -- Range fish can detect bait

-- Fish spawn settings
Fishing.Config.MaxFishInWorld = 50 -- Maximum fish that can exist
Fishing.Config.FishSpawnInterval = 10 -- Seconds between spawn attempts
Fishing.Config.FishLifetime = 120 -- How long fish live (seconds)
Fishing.Config.FishSwimSpeed = 50 -- Base swimming speed

-- Rarity definitions
Fishing.Config.Rarities = {
    Common = {
        name = "Common",
        color = Color(200, 200, 200),
        spawnChance = 60, -- 60% chance
        priceMultiplier = 1.0
    },
    Uncommon = {
        name = "Uncommon",
        color = Color(100, 255, 100),
        spawnChance = 25, -- 25% chance
        priceMultiplier = 2.0
    },
    Rare = {
        name = "Rare",
        color = Color(100, 150, 255),
        spawnChance = 10, -- 10% chance
        priceMultiplier = 4.0
    },
    Epic = {
        name = "Epic",
        color = Color(200, 100, 255),
        spawnChance = 4, -- 4% chance
        priceMultiplier = 8.0
    },
    Legendary = {
        name = "Legendary",
        color = Color(255, 170, 0),
        spawnChance = 1, -- 1% chance
        priceMultiplier = 20.0
    }
}

-- Fish type definitions
-- Models from: https://steamcommunity.com/workshop/filedetails/?id=812514557
Fishing.Config.FishTypes = {
    {
        name = "Bass",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 50,
        rarity = "Common",
        minSize = 0.8,
        maxSize = 1.2
    },
    {
        name = "Trout",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 75,
        rarity = "Common",
        minSize = 0.7,
        maxSize = 1.1
    },
    {
        name = "Salmon",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 100,
        rarity = "Uncommon",
        minSize = 0.9,
        maxSize = 1.3
    },
    {
        name = "Tuna",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 150,
        rarity = "Uncommon",
        minSize = 1.0,
        maxSize = 1.4
    },
    {
        name = "Marlin",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 200,
        rarity = "Rare",
        minSize = 1.2,
        maxSize = 1.6
    },
    {
        name = "Swordfish",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 250,
        rarity = "Rare",
        minSize = 1.3,
        maxSize = 1.7
    },
    {
        name = "Shark",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 400,
        rarity = "Epic",
        minSize = 1.5,
        maxSize = 2.0
    },
    {
        name = "Golden Koi",
        model = "models/props/de_tides/vending_turtle.mdl", -- Replace with actual fish models
        basePrice = 1000,
        rarity = "Legendary",
        minSize = 0.8,
        maxSize = 1.2
    }
}

-- Helper function to get a random fish type based on rarity
function Fishing.GetRandomFishType()
    -- Calculate total spawn chance
    local totalChance = 0
    for _, rarity in pairs(Fishing.Config.Rarities) do
        totalChance = totalChance + rarity.spawnChance
    end
    
    -- Roll for rarity
    local roll = math.random(1, totalChance)
    local current = 0
    local selectedRarity = nil
    
    for rarityName, rarity in pairs(Fishing.Config.Rarities) do
        current = current + rarity.spawnChance
        if roll <= current then
            selectedRarity = rarityName
            break
        end
    end
    
    -- Get all fish of this rarity
    local validFish = {}
    for _, fishData in ipairs(Fishing.Config.FishTypes) do
        if fishData.rarity == selectedRarity then
            table.insert(validFish, fishData)
        end
    end
    
    -- Return random fish of selected rarity
    if #validFish > 0 then
        return validFish[math.random(1, #validFish)]
    end
    
    -- Fallback to first fish
    return Fishing.Config.FishTypes[1]
end

-- Calculate fish value
function Fishing.GetFishValue(fishData, size)
    local rarity = Fishing.Config.Rarities[fishData.rarity]
    local sizeMultiplier = size or 1.0
    return math.floor(fishData.basePrice * rarity.priceMultiplier * sizeMultiplier)
end
