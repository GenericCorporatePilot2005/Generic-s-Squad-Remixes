local path = mod_loader.mods[modApi.currentMod].resourcePath
local mechPath = "img/units/player/"

-- ============================================================================
-- 1. MECH ASSET LOADING (Loot & Append)
-- ============================================================================

modApi:appendAssets(mechPath,mechPath)

local a = ANIMS
a.Nico_Taunt_Rocket=a.MechRocket:new{ Image = "units/player/Nico_Taunt_Rocket.png"}
a.Nico_Taunt_Rocketa=a.MechRocketa:new{ Image = "units/player/Nico_Taunt_Rocket_a.png"}
a.Nico_Taunt_Rocketw=a.MechRocketw:new{ Image = "units/player/Nico_Taunt_Rocket_w.png"}
a.Nico_Taunt_Rocket_broken=a.MechRocket_broken:new{ Image = "units/player/Nico_Taunt_Rocket_broken.png"}
a.Nico_Taunt_Rocketw_broken=a.MechRocketw_broken:new{ Image = "units/player/Nico_Taunt_Rocket_w_broken.png"}
a.Nico_Taunt_Rocket_ns =a.MechRocket_ns:new{ Image = "units/player/Nico_Taunt_Rocket_ns.png" }
  ----
a.Nico_Taunt_Jet=a.MechJet:new{ Image = "units/player/Nico_Taunt_Jet.png"}
a.Nico_Taunt_Jeta=a.MechJeta:new{ Image = "units/player/Nico_Taunt_Jet_a.png"}
a.Nico_Taunt_Jet_broken=a.MechJet_broken:new{ Image = "units/player/Nico_Taunt_Jet_broken.png"}
a.Nico_Taunt_Jetw_broken=a.MechJetw_broken:new{ Image = "units/player/Nico_Taunt_Jet_w_broken.png"}
a.Nico_Taunt_Jet_ns=a.MechJet_ns:new{ Image = "units/player/Nico_Taunt_Jet_ns.png" }
  ----
a.Nico_Taunt_Pulse=a.MechPulse:new{ Image = "units/player/Nico_Taunt_Pulse.png"}
a.Nico_Taunt_Pulsea=a.MechPulsea:new{ Image = "units/player/Nico_Taunt_Pulse_a.png"}
a.Nico_Taunt_Pulsew= 	a.MechPulsew:new{ Image = "units/player/Nico_Taunt_Pulse_w.png"}
a.Nico_Taunt_Pulse_broken=a.MechPulse_broken:new{ Image = "units/player/Nico_Taunt_Pulse_broken.png"}
a.Nico_Taunt_Pulsew_broken=a.MechPulsew_broken:new{ Image = "units/player/Nico_Taunt_Pulse_w_broken.png"}
a.Nico_Taunt_Pulse_ns=a.MechPulse_ns:new{ Image = "units/player/Nico_Taunt_Pulse_ns.png" }
------WEAPONS-------

modApi:appendAsset("img/weapons/Nico_Jetmech.png", path .. "img/weapons/Nico_Jetmech.png")
modApi:appendAsset("img/weapons/Nico_Ranged_Rocket.png", path .. "img/weapons/Nico_Ranged_Rocket.png")
modApi:appendAsset("img/weapons/Nico_Science_Repulse.png", path .. "img/weapons/Nico_Science_Repulse.png")
modApi:appendAsset("img/weapons/Nico_Passive_Taunt.png", path .. "img/weapons/Nico_Passive_Taunt.png")

-----EFFECTS-------

modApi:appendAsset("img/effects/shotup_taunt_missile.png", path .. "img/effects/shotup_taunt_missile.png")