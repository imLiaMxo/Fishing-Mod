-- Fishing Bait Entity
-- Created when player casts fishing line

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Fishing Bait"
ENT.Author = "Fishing Addon"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_junk/PopCan01a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableGravity(false)
        end
        
        -- Make it small
        self:SetModelScale(0.3, 0)
        self:SetColor(Color(255, 100, 100))
        
        self.SpawnTime = CurTime()
        self.FishAttached = nil
        
        self:SetNWBool("IsBait", true)
    end
    
    function ENT:Think()
        -- Remove after bait time expires
        if CurTime() - self.SpawnTime > Fishing.Config.BaitTime then
            if IsValid(self.Owner) then
                self.Owner:ChatPrint("Your line expired!")
                self.Owner.FishingBait = nil
            end
            self:Remove()
            return false
        end
        
        self:NextThink(CurTime() + 0.1)
        return true
    end
    
    function ENT:OnRemove()
        if IsValid(self.Owner) then
            self.Owner.FishingBait = nil
        end
        
        if self.FishAttached and IsValid(self.FishAttached) then
            self.FishAttached:SetNWEntity("AttachedToBait", NULL)
        end
    end
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        
        -- Draw bobber effect
        local pos = self:GetPos()
        local effectData = EffectData()
        effectData:SetOrigin(pos)
        
        -- Could add splash particles here
    end
end
