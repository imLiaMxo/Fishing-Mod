-- Server-side Fishing Logic
-- Handles fishing mechanics and player data

util.AddNetworkString("Fishing_OpenInventory")
util.AddNetworkString("Fishing_SellFish")
util.AddNetworkString("Fishing_ReleaseFish")
util.AddNetworkString("Fishing_UpdateInventory")
util.AddNetworkString("Fishing_BuyRod")

-- Initialize player fishing data
hook.Add("PlayerInitialSpawn", "Fishing_InitPlayer", function(ply)
    ply.FishInventory = ply.FishInventory or {}
    ply.FishingBait = nil
end)

-- Buy fishing rod command
net.Receive("Fishing_BuyRod", function(len, ply)
    -- Check if player has enough money (integrate with your economy system)
    -- For this example, we'll use DarkRP's money system if available
    local canAfford = false
    local currentMoney = 0
    
    if DarkRP then
        currentMoney = ply:getDarkRPVar("money") or 0
        canAfford = currentMoney >= Fishing.Config.RodPrice
    else
        -- Fallback: just give them the rod
        canAfford = true
    end
    
    if canAfford then
        if DarkRP then
            ply:addMoney(-Fishing.Config.RodPrice)
        end
        
        ply:Give("weapon_fishing_rod")
        ply:ChatPrint("You purchased a fishing rod for $" .. Fishing.Config.RodPrice .. "!")
    else
        ply:ChatPrint("You need $" .. Fishing.Config.RodPrice .. " to buy a fishing rod! You have $" .. currentMoney)
    end
end)

-- Sell fish
net.Receive("Fishing_SellFish", function(len, ply)
    local index = net.ReadInt(32)
    
    if not ply.FishInventory or not ply.FishInventory[index] then
        return
    end
    
    local fish = ply.FishInventory[index]
    local value = fish.value
    
    -- Give player money
    if DarkRP then
        ply:addMoney(value)
    end
    
    ply:ChatPrint("Sold " .. fish.rarity .. " " .. fish.name .. " for $" .. value .. "!")
    
    -- Remove from inventory
    table.remove(ply.FishInventory, index)
    
    -- Update inventory
    net.Start("Fishing_UpdateInventory")
    net.WriteTable(ply.FishInventory)
    net.Send(ply)
end)

-- Release fish
net.Receive("Fishing_ReleaseFish", function(len, ply)
    local index = net.ReadInt(32)
    
    if not ply.FishInventory or not ply.FishInventory[index] then
        return
    end
    
    local fish = ply.FishInventory[index]
    ply:ChatPrint("Released " .. fish.rarity .. " " .. fish.name .. " back into the water.")
    
    -- Remove from inventory
    table.remove(ply.FishInventory, index)
    
    -- Update inventory
    net.Start("Fishing_UpdateInventory")
    net.WriteTable(ply.FishInventory)
    net.Send(ply)
end)

-- Send inventory to client
net.Receive("Fishing_OpenInventory", function(len, ply)
    net.Start("Fishing_UpdateInventory")
    net.WriteTable(ply.FishInventory or {})
    net.Send(ply)
end)

-- Console command to give fishing rod
concommand.Add("fishing_giverod", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    ply:Give("weapon_fishing_rod")
    ply:ChatPrint("You received a fishing rod!")
end)
