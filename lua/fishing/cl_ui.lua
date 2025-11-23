-- Client-side UI
-- Shop and Inventory interfaces

surface.CreateFont("FishingTitle", {
    font = "Arial",
    size = 32,
    weight = 700
})

surface.CreateFont("FishingText", {
    font = "Arial",
    size = 20,
    weight = 500
})

surface.CreateFont("FishingSmall", {
    font = "Arial",
    size = 16,
    weight = 400
})

-- Shop UI
local function OpenShopUI()
    local frame = vgui.Create("DFrame")
    frame:SetSize(600, 400)
    frame:Center()
    frame:SetTitle("Fish Merchant - Shop")
    frame:MakePopup()
    frame:SetDraggable(true)
    frame:ShowCloseButton(true)
    
    -- Shop info
    local info = vgui.Create("DLabel", frame)
    info:SetPos(20, 40)
    info:SetSize(560, 30)
    info:SetText("Welcome to the Fish Merchant! Buy rods or sell your catch.")
    info:SetFont("FishingText")
    
    -- Buy Fishing Rod button
    local buyRod = vgui.Create("DButton", frame)
    buyRod:SetPos(20, 80)
    buyRod:SetSize(560, 50)
    buyRod:SetText("Buy Fishing Rod - $" .. Fishing.Config.RodPrice)
    buyRod:SetFont("FishingText")
    buyRod.DoClick = function()
        net.Start("Fishing_BuyRod")
        net.SendToServer()
        frame:Close()
    end
    
    -- Sell Fish button
    local sellBtn = vgui.Create("DButton", frame)
    sellBtn:SetPos(20, 140)
    sellBtn:SetSize(560, 50)
    sellBtn:SetText("Open Inventory to Sell Fish")
    sellBtn:SetFont("FishingText")
    sellBtn.DoClick = function()
        frame:Close()
        net.Start("Fishing_OpenInventory")
        net.SendToServer()
    end
    
    -- Instructions
    local instructions = vgui.Create("DLabel", frame)
    instructions:SetPos(20, 220)
    instructions:SetSize(560, 150)
    instructions:SetText([[
Instructions:
1. Buy a fishing rod from this shop
2. Find water and cast your line (Left Click)
3. Wait for a fish to bite
4. Reel in when you see a fish (Right Click)
5. Press Reload to open your inventory
6. Return here to sell your fish!
    ]])
    instructions:SetFont("FishingSmall")
    instructions:SetWrap(true)
    instructions:SetAutoStretchVertical(true)
end

-- Inventory UI
local function OpenInventoryUI(inventory)
    local frame = vgui.Create("DFrame")
    frame:SetSize(700, 500)
    frame:Center()
    frame:SetTitle("Fish Inventory")
    frame:MakePopup()
    frame:SetDraggable(true)
    frame:ShowCloseButton(true)
    
    if not inventory or #inventory == 0 then
        local empty = vgui.Create("DLabel", frame)
        empty:SetPos(20, 40)
        empty:SetSize(660, 400)
        empty:SetText("Your inventory is empty! Go catch some fish!")
        empty:SetFont("FishingTitle")
        empty:SetContentAlignment(5)
        return
    end
    
    -- Scroll panel for fish list
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(10, 40)
    scroll:SetSize(680, 450)
    
    -- List fish
    for i, fish in ipairs(inventory) do
        local panel = vgui.Create("DPanel", scroll)
        panel:SetSize(660, 80)
        panel:Dock(TOP)
        panel:DockMargin(5, 5, 5, 5)
        
        local rarityData = Fishing.Config.Rarities[fish.rarity]
        panel.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 50, 200))
            if rarityData then
                draw.RoundedBox(4, 2, 2, 5, h - 4, rarityData.color)
            end
        end
        
        -- Fish info
        local name = vgui.Create("DLabel", panel)
        name:SetPos(15, 10)
        name:SetSize(300, 25)
        name:SetFont("FishingText")
        if rarityData then
            name:SetTextColor(rarityData.color)
            name:SetText(fish.rarity .. " " .. fish.name)
        else
            name:SetText(fish.name)
        end
        
        local details = vgui.Create("DLabel", panel)
        details:SetPos(15, 35)
        details:SetSize(300, 20)
        details:SetFont("FishingSmall")
        details:SetText("Size: " .. math.Round(fish.size, 2) .. "x | Value: $" .. fish.value)
        
        -- Sell button
        local sellBtn = vgui.Create("DButton", panel)
        sellBtn:SetPos(450, 15)
        sellBtn:SetSize(100, 50)
        sellBtn:SetText("Sell\n$" .. fish.value)
        sellBtn.DoClick = function()
            net.Start("Fishing_SellFish")
            net.WriteInt(i, 32)
            net.SendToServer()
            
            -- Refresh inventory
            timer.Simple(0.1, function()
                if IsValid(frame) then
                    frame:Close()
                end
            end)
        end
        
        -- Release button
        local releaseBtn = vgui.Create("DButton", panel)
        releaseBtn:SetPos(560, 15)
        releaseBtn:SetSize(90, 50)
        releaseBtn:SetText("Release")
        releaseBtn.DoClick = function()
            net.Start("Fishing_ReleaseFish")
            net.WriteInt(i, 32)
            net.SendToServer()
            
            -- Refresh inventory
            timer.Simple(0.1, function()
                if IsValid(frame) then
                    frame:Close()
                end
            end)
        end
    end
end

-- Network receivers
net.Receive("Fishing_OpenShop", function()
    OpenShopUI()
end)

net.Receive("Fishing_UpdateInventory", function()
    local inventory = net.ReadTable()
    OpenInventoryUI(inventory)
end)

-- Console command to open shop
concommand.Add("fishing_shop", function()
    OpenShopUI()
end)

-- Console command to open inventory
concommand.Add("fishing_inventory", function()
    net.Start("Fishing_OpenInventory")
    net.SendToServer()
end)
