local path = mod_loader.mods[modApi.currentMod].resourcePath
local mechPath = "img/units/player/"

-- ============================================================================
-- 1. MECH ASSET LOADING (Loot & Append)
-- ============================================================================

modApi:appendAssets(mechPath,mechPath)

local a = ANIMS
a.Nico_Refractor_Laser=a.MechLaser:new{Image = "units/player/Nico_Refractor_Laser.png"}
a.Nico_Refractor_Lasera=a.MechLasera:new{Image = "units/player/Nico_Refractor_Laser_a.png"}
a.Nico_Refractor_Laserw=a.MechLaserw:new{Image = "units/player/Nico_Refractor_Laser_w.png"}
a.Nico_Refractor_Laser_broken=a.MechLaser_broken:new{Image = "units/player/Nico_Refractor_Laser_broken.png"}
a.Nico_Refractor_Laserw_broken=a.MechLaserw_broken:new{Image = "units/player/Nico_Refractor_Laser_w_broken.png"}
a.Nico_Refractor_Laser_ns =a.MechLaser_ns:new{Image = "units/player/Nico_Refractor_Laser_ns.png"}

a.Nico_Chariot=a.MechCharge:new{Image = "units/player/Nico_Chariot.png"}
a.Nico_Chariota=a.MechChargea:new{Image = "units/player/Nico_Chariot_a.png"}
a.Nico_Chariotw=a.MechChargew:new{Image = "units/player/Nico_Chariot_w.png"}
a.Nico_Chariot_broken=a.MechCharge_broken:new{Image = "units/player/Nico_Chariot_broken.png"}
a.Nico_Chariotw_broken=a.MechChargew_broken:new{Image = "units/player/Nico_Chariot_w_broken.png"}
a.Nico_Chariot_ns=a.MechCharge_ns:new{Image = "units/player/Nico_Chariot_ns.png" }