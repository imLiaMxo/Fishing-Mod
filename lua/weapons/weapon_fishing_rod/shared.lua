-- Fishing Rod SWEP
AddCSLuaFile()

SWEP.PrintName = "Fishing Rod"
SWEP.Author = "Fishing Addon"
SWEP.Instructions = "Left Click: Cast line | Right Click: Reel in | Reload: Open inventory"
SWEP.Category = "Fishing"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_crowbar.mdl" -- Replace with fishing rod model
SWEP.WorldModel = "models/weapons/w_crowbar.mdl" -- Replace with fishing rod model

SWEP.UseHands = true

function SWEP:Initialize()
    self:SetHoldType("melee")
end

function SWEP:PrimaryAttack()
    if CLIENT then return end
    
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    
    -- Check if already fishing
    if ply.FishingBait and IsValid(ply.FishingBait) then
        ply:ChatPrint("You already have a line cast!")
        return
    end
    
    -- Cast fishing line
    local tr = ply:GetEyeTrace()
    local castPos = tr.HitPos
    
    -- Check if casting into water (or just allow any position for simplicity)
    local distanceFromPlayer = ply:GetPos():Distance(castPos)
    if distanceFromPlayer > Fishing.Config.RodDistance then
        castPos = ply:GetPos() + (tr.Normal * Fishing.Config.RodDistance)
    end
    
    -- Create bait entity
    local bait = ents.Create("fishing_bait")
    if IsValid(bait) then
        bait:SetPos(castPos)
        bait:Spawn()
        bait:SetOwner(ply)
        bait.Owner = ply
        ply.FishingBait = bait
        
        ply:ChatPrint("Line cast! Wait for a fish to bite...")
    end
    
    self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:SecondaryAttack()
    if CLIENT then return end
    
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    
    -- Reel in
    if ply.FishingBait and IsValid(ply.FishingBait) then
        local bait = ply.FishingBait
        
        if bait.FishAttached and IsValid(bait.FishAttached) then
            -- Fish is on the line! Attempt to catch it
            -- Success chance based on timing (simple for now)
            local catchChance = 75 -- 75% catch rate
            
            if math.random(1, 100) <= catchChance then
                -- Success!
                local fish = bait.FishAttached
                
                -- Add fish to player inventory
                ply.FishInventory = ply.FishInventory or {}
                table.insert(ply.FishInventory, {
                    name = fish:GetFishName(),
                    rarity = fish:GetFishRarity(),
                    size = fish:GetFishSize(),
                    value = fish:GetFishValue()
                })
                
                ply:ChatPrint("You caught a " .. fish:GetFishRarity() .. " " .. fish:GetFishName() .. "! Worth $" .. fish:GetFishValue())
                
                fish:Remove()
            else
                -- Failed to catch
                ply:ChatPrint("The fish got away!")
                if IsValid(bait.FishAttached) then
                    bait.FishAttached:SetNWEntity("AttachedToBait", NULL)
                end
            end
        else
            ply:ChatPrint("No fish on the line!")
        end
        
        -- Remove bait
        bait:Remove()
        ply.FishingBait = nil
    end
    
    self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:Reload()
    if CLIENT then return end
    
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    
    -- Open fishing inventory
    net.Start("Fishing_OpenInventory")
    net.Send(ply)
    
    self:SetNextPrimaryFire(CurTime() + 0.5)
end

function SWEP:Think()
    -- Check if bait expired
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) and ply.FishingBait and not IsValid(ply.FishingBait) then
            ply.FishingBait = nil
        end
    end
end
