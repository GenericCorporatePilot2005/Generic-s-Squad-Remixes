local path = mod_loader.mods[modApi.currentMod].resourcePath
local mechPath = "img/units/player/"
modApi:appendAssets(mechPath,mechPath)

local a = ANIMS
------[RUST 2]-----
a.Nico_Magnet_Flame = 		a.MechFlame:new{ Image = "units/player/Nico_Magnet_Flame.png", PosX = -20, PosY = -3}
a.Nico_Magnet_Flamea = 		a.MechFlamea:new{ Image = "units/player/Nico_Magnet_Flame_a.png", PosX = -21, PosY = -3, NumFrames = 4 }
a.Nico_Magnet_Flamew = 		a.MechFlamew:new{ Image = "units/player/Nico_Magnet_Flame_w.png", PosX = -19, PosY = 6 }
a.Nico_Magnet_Flame_broken = 	a.MechFlame_broken:new{ Image = "units/player/Nico_Magnet_Flame_broken.png", PosX = -16, PosY = 2 }
a.Nico_Magnet_Flamew_broken = a.MechFlamew_broken:new{ Image = "units/player/Nico_Magnet_Flame_w_broken.png", PosX = -17, PosY = 8 }
a.Nico_Magnet_Flame_ns = 		a.MechFlame_ns:new{ Image = "units/player/Nico_Magnet_Flame_ns.png" }
  ----
a.Nico_Magnet_Ignite = 			a.MechIgnite:new{ Image = "units/player/Nico_Magnet_Ignite.png", PosX = -18, PosY = -4 }
a.Nico_Magnet_Ignitea = 			a.MechIgnitea:new{ Image = "units/player/Nico_Magnet_Ignite_a.png", PosX = -19, PosY = -5, NumFrames = 4 }
a.Nico_Magnet_Ignitew = 			a.MechIgnitew:new{ Image = "units/player/Nico_Magnet_Ignite_w.png", PosX = -19, PosY = 6}
a.Nico_Magnet_Ignite_broken = 	a.MechIgnite_broken:new{ Image = "units/player/Nico_Magnet_Ignite_broken.png", PosX = -14, PosY = 0 }
a.Nico_Magnet_Ignitew_broken = 	a.MechIgnitew_broken:new{ Image = "units/player/Nico_Magnet_Ignite_w_broken.png", PosX = -16, PosY = 9 }
a.Nico_Magnet_Ignite_ns = 		a.MechIgnite_ns:new{ Image = "units/player/Nico_Magnet_Ignite_ns.png" }
  ----
a.Nico_Magnet_Tele = 		a.MechTele:new{ Image = "units/player/Nico_Magnet_Tele.png", PosX = -15, PosY = -5 }
a.Nico_Magnet_Telea = 	a.MechTelea:new{ Image = "units/player/Nico_Magnet_Tele_a.png", PosX = -15, PosY = -5, NumFrames = 4 }
a.Nico_Magnet_Tele_broken = 	a.MechTele_broken:new{ Image = "units/player/Nico_Magnet_Tele_broken.png", PosX = -13, PosY = 1 }
a.Nico_Magnet_Telew_broken = a.MechTelew_broken:new{ Image = "units/player/Nico_Magnet_Tele_w_broken.png", PosX = -15, PosY = 14 }
a.Nico_Magnet_Tele_ns = 	a.MechTele_ns:new{ Image = "units/player/Nico_Magnet_Tele_ns.png" }
-----------------------weapons

modApi:appendAsset("img/weapons/Nico_Mag_Flamethrower.png", path .. "img/weapons/Nico_Mag_Flamethrower.png")
modApi:appendAsset("img/weapons/Nico_Mag_Ignite.png", path .. "img/weapons/Nico_Mag_Ignite.png")
modApi:appendAsset("img/weapons/Nico_Mag_Swap.png", path .. "img/weapons/Nico_Mag_Swap.png")
modApi:appendAsset("img/weapons/Nico_Mag_Passive.png", path .. "img/weapons/Nico_Mag_Passive.png")