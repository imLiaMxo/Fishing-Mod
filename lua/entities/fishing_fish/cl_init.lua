-- Fish Entity Client
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
    
    -- Draw name and rarity above fish (only if close enough)
    if LocalPlayer():GetPos():Distance(self:GetPos()) > 500 then return end
    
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
