-- Fish Entity
-- Swims around and can be attracted to fishing bait

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Fish"
ENT.Author = "Fishing Addon"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "FishName")
    self:NetworkVar("String", 1, "FishRarity")
    self:NetworkVar("Float", 0, "FishSize")
    self:NetworkVar("Int", 0, "FishValue")
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(self.FishModel or "models/props/de_tides/vending_turtle.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_FLY)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableGravity(false)
            phys:SetMass(10)
        end
        
        -- Set fish size
        local size = self:GetFishSize()
        if size > 0 then
            self:SetModelScale(size, 0)
        end
        
        -- Initialize fish behavior
        self.NextThink = CurTime()
        self.NextDirectionChange = CurTime() + math.random(2, 5)
        self.SwimDirection = VectorRand()
        self.SwimDirection.z = math.Rand(-0.3, 0.3) -- Limit vertical movement
        self.SwimDirection:Normalize()
        
        self.SpawnTime = CurTime()
        self.ChargingBait = false
        self.BaitTarget = nil
        
        self:SetNWBool("IsFish", true)
    end
    
    function ENT:Think()
        if not IsValid(self) then return end
        
        -- Despawn after lifetime
        if CurTime() - self.SpawnTime > Fishing.Config.FishLifetime then
            self:Remove()
            return
        end
        
        -- Check for bait nearby
        if not self.ChargingBait then
            self:CheckForBait()
        end
        
        -- Movement logic
        if self.ChargingBait and IsValid(self.BaitTarget) then
            -- Chase bait
            local baitPos = self.BaitTarget:GetPos()
            local direction = (baitPos - self:GetPos()):GetNormalized()
            
            local phys = self:GetPhysicsObject()
            if IsValid(phys) then
                local speed = Fishing.Config.FishSwimSpeed * 2 -- Faster when chasing
                phys:SetVelocity(direction * speed)
            end
            
            -- Check if reached bait
            if self:GetPos():Distance(baitPos) < 30 then
                self.BaitTarget.FishAttached = self
                self:SetNWEntity("AttachedToBait", self.BaitTarget)
                self.ChargingBait = false
            end
        else
            -- Normal swimming
            if CurTime() >= self.NextDirectionChange then
                self.SwimDirection = VectorRand()
                self.SwimDirection.z = math.Rand(-0.3, 0.3)
                self.SwimDirection:Normalize()
                self.NextDirectionChange = CurTime() + math.random(2, 5)
            end
            
            local phys = self:GetPhysicsObject()
            if IsValid(phys) then
                phys:SetVelocity(self.SwimDirection * Fishing.Config.FishSwimSpeed)
            end
            
            -- Face movement direction
            local ang = self.SwimDirection:Angle()
            self:SetAngles(ang)
        end
        
        self:NextThink(CurTime() + 0.1)
        return true
    end
    
    function ENT:CheckForBait()
        -- Look for fishing bait nearby
        for _, ent in ipairs(ents.FindInSphere(self:GetPos(), Fishing.Config.FishDetectionRange)) do
            if ent:GetClass() == "fishing_bait" and not ent.FishAttached then
                -- Random chance to chase bait (70% chance)
                if math.random(1, 100) <= 70 then
                    self.ChargingBait = true
                    self.BaitTarget = ent
                    break
                end
            end
        end
    end
    
    function ENT:OnRemove()
        -- Clean up
    end
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        
        -- Draw name and rarity above fish
        local pos = self:GetPos() + Vector(0, 0, 20)
        local ang = LocalPlayer():EyeAngles()
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Right(), 90)
        
        cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.1)
            local name = self:GetFishName()
            local rarity = self:GetFishRarity()
            local rarityData = Fishing.Config.Rarities[rarity]
            
            if rarityData then
                draw.SimpleText(name, "DermaLarge", 0, 0, rarityData.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        cam.End3D2D()
    end
end
