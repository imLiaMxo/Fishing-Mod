-- Server-side Fish Spawning System
-- Automatically spawns fish in the world

Fishing.SpawnedFish = Fishing.SpawnedFish or {}

-- Find valid spawn positions for fish
local function FindFishSpawnPosition()
    -- Try to find a position near water or just in the air for simplicity
    -- In a real implementation, you'd check for water volumes
    
    local spawnPos = nil
    local attempts = 0
    
    while not spawnPos and attempts < 20 do
        -- Random position in the map
        local randPos = Vector(
            math.random(-4000, 4000),
            math.random(-4000, 4000),
            math.random(-500, 500)
        )
        
        -- Trace down to find ground/water
        local tr = util.TraceLine({
            start = randPos + Vector(0, 0, 1000),
            endpos = randPos - Vector(0, 0, 1000),
            mask = MASK_WATER
        })
        
        if tr.Hit then
            spawnPos = tr.HitPos + Vector(0, 0, 50)
        end
        
        attempts = attempts + 1
    end
    
    -- Fallback to random position if no water found
    if not spawnPos then
        spawnPos = Vector(
            math.random(-2000, 2000),
            math.random(-2000, 2000),
            math.random(100, 300)
        )
    end
    
    return spawnPos
end

-- Spawn a fish
function Fishing.SpawnFish()
    -- Check if we're at max capacity
    local fishCount = 0
    for _, fish in ipairs(Fishing.SpawnedFish) do
        if IsValid(fish) then
            fishCount = fishCount + 1
        end
    end
    
    if fishCount >= Fishing.Config.MaxFishInWorld then
        return
    end
    
    -- Get random fish type
    local fishData = Fishing.GetRandomFishType()
    local spawnPos = FindFishSpawnPosition()
    
    -- Create fish entity
    local fish = ents.Create("fishing_fish")
    if not IsValid(fish) then return end
    
    fish:SetPos(spawnPos)
    fish.FishModel = fishData.model
    
    -- Generate random size within range
    local size = math.Rand(fishData.minSize, fishData.maxSize)
    fish:SetFishSize(size)
    fish:SetFishName(fishData.name)
    fish:SetFishRarity(fishData.rarity)
    fish:SetFishValue(Fishing.GetFishValue(fishData, size))
    
    fish:Spawn()
    fish:Activate()
    
    table.insert(Fishing.SpawnedFish, fish)
    
    return fish
end

-- Clean up invalid fish references
local function CleanupFishList()
    local newList = {}
    for _, fish in ipairs(Fishing.SpawnedFish) do
        if IsValid(fish) then
            table.insert(newList, fish)
        end
    end
    Fishing.SpawnedFish = newList
end

-- Spawning timer
timer.Create("Fishing_SpawnFish", Fishing.Config.FishSpawnInterval, 0, function()
    CleanupFishList()
    Fishing.SpawnFish()
end)

-- Initial spawn
hook.Add("InitPostEntity", "Fishing_InitialSpawn", function()
    timer.Simple(5, function()
        -- Spawn initial batch of fish
        for i = 1, math.floor(Fishing.Config.MaxFishInWorld / 2) do
            Fishing.SpawnFish()
            -- Stagger spawning
            if i % 5 == 0 then
                timer.Simple(0.5, function() end)
            end
        end
    end)
end)

-- Console command to manually spawn fish (admin only)
concommand.Add("fishing_spawnfish", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin to use this command!")
        return
    end
    
    local count = tonumber(args[1]) or 1
    for i = 1, count do
        Fishing.SpawnFish()
    end
    
    local msg = "Spawned " .. count .. " fish!"
    if IsValid(ply) then
        ply:ChatPrint(msg)
    else
        print(msg)
    end
end)

-- Console command to clear all fish
concommand.Add("fishing_clearfish", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin to use this command!")
        return
    end
    
    local count = 0
    for _, fish in ipairs(ents.FindByClass("fishing_fish")) do
        if IsValid(fish) then
            fish:Remove()
            count = count + 1
        end
    end
    
    Fishing.SpawnedFish = {}
    
    local msg = "Removed " .. count .. " fish!"
    if IsValid(ply) then
        ply:ChatPrint(msg)
    else
        print(msg)
    end
end)
