-- Client-side HUD
-- Display fishing status and notifications

surface.CreateFont("FishingHUD", {
    font = "Arial",
    size = 24,
    weight = 600
})

surface.CreateFont("FishingHUDSmall", {
    font = "Arial",
    size = 18,
    weight = 500
})

-- Draw fishing status HUD
hook.Add("HUDPaint", "Fishing_DrawHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Check if player has fishing rod equipped
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "weapon_fishing_rod" then return end
    
    local scrW, scrH = ScrW(), ScrH()
    
    -- Draw fishing instructions
    local y = scrH - 150
    
    draw.SimpleText("Fishing Rod Equipped", "FishingHUD", scrW / 2, y, Color(100, 200, 255), TEXT_ALIGN_CENTER)
    y = y + 30
    
    draw.SimpleText("Left Click: Cast Line | Right Click: Reel In | Reload: Inventory", "FishingHUDSmall", scrW / 2, y, Color(200, 200, 200), TEXT_ALIGN_CENTER)
    
    -- Check if line is cast
    if ply.FishingBait and IsValid(ply.FishingBait) then
        y = y + 40
        
        local bait = ply.FishingBait
        
        -- Check if fish is attached
        local attachedFish = bait:GetNWEntity("AttachedToBait")
        if IsValid(attachedFish) then
            draw.SimpleText("FISH ON THE LINE!", "FishingHUD", scrW / 2, y, Color(255, 100, 100), TEXT_ALIGN_CENTER)
            y = y + 25
            draw.SimpleText("Reel it in! (Right Click)", "FishingHUDSmall", scrW / 2, y, Color(255, 200, 100), TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Waiting for a bite...", "FishingHUDSmall", scrW / 2, y, Color(150, 255, 150), TEXT_ALIGN_CENTER)
        end
    end
    
    -- Draw fish count in inventory
    if ply.FishInventory and #ply.FishInventory > 0 then
        local fishCount = #ply.FishInventory
        draw.SimpleText("Fish in Inventory: " .. fishCount, "FishingHUDSmall", 20, scrH - 50, Color(100, 200, 255), TEXT_ALIGN_LEFT)
    end
end)

-- Draw nearby fish (for debugging/awareness)
hook.Add("HUDPaint", "Fishing_DrawNearbyFish", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Only show when fishing rod is equipped
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "weapon_fishing_rod" then return end
    
    local nearbyFish = 0
    for _, ent in ipairs(ents.FindInSphere(ply:GetPos(), 500)) do
        if ent:GetNWBool("IsFish") then
            nearbyFish = nearbyFish + 1
        end
    end
    
    if nearbyFish > 0 then
        draw.SimpleText("Nearby Fish: " .. nearbyFish, "FishingHUDSmall", 20, ScrH() - 80, Color(150, 200, 255), TEXT_ALIGN_LEFT)
    end
end)

-- Draw 3D line from player to bait
hook.Add("PostDrawTranslucentRenderables", "Fishing_DrawLine", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "weapon_fishing_rod" then return end
    
    if ply.FishingBait and IsValid(ply.FishingBait) then
        local bait = ply.FishingBait
        local startPos = ply:GetShootPos()
        local endPos = bait:GetPos()
        
        render.SetColorMaterial()
        render.DrawBeam(startPos, endPos, 2, 0, 1, Color(200, 200, 200, 200))
    end
end)
