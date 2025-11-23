-- Workshop Content Configuration
-- Place this file in: garrysmod/lua/autorun/server/workshop.lua
-- Or add the workshop ID to your existing workshop.lua file

-- Fish Models Workshop Content
-- Required for the Fishing Addon to display fish models correctly
resource.AddWorkshop("812514557") -- Fish Models Pack

-- If you have a workshop collection, add this ID to it instead:
-- Collection ID: 812514557

-- To find model paths after downloading:
-- 1. Join your server
-- 2. Open spawn menu
-- 3. Go to "Browse" tab
-- 4. Search for "fish"
-- 5. Right-click models and "Copy to clipboard" to get paths
-- 6. Update the paths in: fishing_addon/lua/fishing/sh_config.lua

print("[Fishing Addon] Workshop content configured!")
