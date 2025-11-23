-- Server-side Economy System
-- NPC for buying rods and selling fish

util.AddNetworkString("Fishing_OpenShop")

-- Create shop NPC entity
local function CreateFishingNPC()
    -- Find a good spawn position (you'll want to set this per map)
    local npcPos = Vector(0, 0, 100) -- Change this to your desired position
    
    local npc = ents.Create("npc_citizen")
    if not IsValid(npc) then return end
    
    npc:SetPos(npcPos)
    npc:SetAngles(Angle(0, 0, 0))
    npc:Spawn()
    npc:Activate()
    
    -- Make NPC friendly
    npc:SetMaxHealth(99999)
    npc:SetHealth(99999)
    npc:SetName("Fish Merchant")
    
    -- Prevent NPC from moving
    local phys = npc:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
    end
    
    npc:SetKeyValue("citizentype", "4") -- Unique citizen
    npc:SetModel("models/odessa.mdl") -- Change to your preferred model
    
    -- Store that this is our fishing NPC
    npc.IsFishingNPC = true
    
    return npc
end

-- Spawn NPC on map start
hook.Add("InitPostEntity", "Fishing_CreateNPC", function()
    timer.Simple(2, function()
        CreateFishingNPC()
    end)
end)

-- Console command to create NPC at player's position (admin only)
concommand.Add("fishing_createnpc", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin to use this command!")
        return
    end
    
    local pos = ply:GetPos() + ply:GetForward() * 100
    
    local npc = ents.Create("npc_citizen")
    if not IsValid(npc) then return end
    
    npc:SetPos(pos)
    npc:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
    npc:Spawn()
    npc:Activate()
    
    npc:SetMaxHealth(99999)
    npc:SetHealth(99999)
    
    local phys = npc:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
    end
    
    npc.IsFishingNPC = true
    
    ply:ChatPrint("Created Fish Merchant NPC!")
end)

-- Handle player interaction with NPC
hook.Add("PlayerUse", "Fishing_NPCInteract", function(ply, ent)
    if ent.IsFishingNPC then
        -- Open shop menu
        net.Start("Fishing_OpenShop")
        net.Send(ply)
        return false
    end
end)

-- Alternative: Use a prop-based shop instead of NPC
local function CreateFishingShop()
    local shopPos = Vector(0, 0, 100) -- Change this
    
    local shop = ents.Create("prop_physics")
    shop:SetModel("models/props_c17/FurnitureTable001a.mdl")
    shop:SetPos(shopPos)
    shop:Spawn()
    
    local phys = shop:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
    end
    
    shop.IsFishingShop = true
    
    return shop
end

-- Alternative shop interaction
hook.Add("PlayerUse", "Fishing_ShopInteract", function(ply, ent)
    if ent.IsFishingShop then
        net.Start("Fishing_OpenShop")
        net.Send(ply)
        return false
    end
end)
