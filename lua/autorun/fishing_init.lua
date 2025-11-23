-- Fishing Addon Initialization
-- Auto-run file to load all addon components

Fishing = Fishing or {}
Fishing.Version = "1.0"

-- Load shared config
if SERVER then
    AddCSLuaFile("fishing/sh_config.lua")
    AddCSLuaFile("fishing/cl_hud.lua")
    AddCSLuaFile("fishing/cl_ui.lua")
    
    include("fishing/sh_config.lua")
    include("fishing/sv_fish_spawn.lua")
    include("fishing/sv_fishing.lua")
    include("fishing/sv_economy.lua")
    include("fishing/sv_npc.lua")
else
    include("fishing/sh_config.lua")
    include("fishing/cl_hud.lua")
    include("fishing/cl_ui.lua")
end

print("[Fishing Addon] Version " .. Fishing.Version .. " loaded!")
