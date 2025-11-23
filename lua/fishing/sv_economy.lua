-- Server-side Economy Integration
-- Handles money transactions (compatible with DarkRP and other gamemodes)

Fishing.Economy = Fishing.Economy or {}

-- Get player's money (works with multiple gamemodes)
function Fishing.Economy.GetMoney(ply)
    if not IsValid(ply) then return 0 end
    
    -- DarkRP
    if DarkRP then
        return ply:getDarkRPVar("money") or 0
    end
    
    -- Pointshop
    if ply.PS_Wallet then
        return ply.PS_Wallet or 0
    end
    
    -- Custom money system (add your own here)
    if ply.Money then
        return ply.Money
    end
    
    -- Fallback
    return 0
end

-- Give player money
function Fishing.Economy.AddMoney(ply, amount)
    if not IsValid(ply) then return false end
    
    -- DarkRP
    if DarkRP then
        ply:addMoney(amount)
        return true
    end
    
    -- Pointshop
    if ply.PS_Wallet then
        ply.PS_Wallet = (ply.PS_Wallet or 0) + amount
        return true
    end
    
    -- Custom money system
    if ply.Money then
        ply.Money = (ply.Money or 0) + amount
        return true
    end
    
    -- Fallback: just give them the item anyway
    return true
end

-- Take player money
function Fishing.Economy.TakeMoney(ply, amount)
    if not IsValid(ply) then return false end
    
    local currentMoney = Fishing.Economy.GetMoney(ply)
    if currentMoney < amount then
        return false
    end
    
    -- DarkRP
    if DarkRP then
        ply:addMoney(-amount)
        return true
    end
    
    -- Pointshop
    if ply.PS_Wallet then
        ply.PS_Wallet = (ply.PS_Wallet or 0) - amount
        return true
    end
    
    -- Custom money system
    if ply.Money then
        ply.Money = (ply.Money or 0) - amount
        return true
    end
    
    return false
end

-- Format money for display
function Fishing.Economy.FormatMoney(amount)
    -- DarkRP formatting
    if DarkRP and DarkRP.formatMoney then
        return DarkRP.formatMoney(amount)
    end
    
    -- Default formatting
    return "$" .. string.Comma(amount)
end

print("[Fishing Addon] Economy system loaded!")
