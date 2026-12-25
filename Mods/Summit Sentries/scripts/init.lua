
local mod = {
	id = "Nico_Squad_AS",
	name = "Summit Sentries",
	description = "Adds adds a new squad, a remix of the Vanilla's Zenith Guard, powered with the help of the Absorbent Shield library, which adds depth to shields!\nAS Lib made by me using one of ATLAS's/Arfy's abandoned mods.\nWeapon icons by Withered and Truelch (50/50)",
	version = "1",
	icon = "mod_icon.png",
	dependencies = {
		modApiExt = "1.21",
		memedit = "1.2.0",
	}
}

function mod:init()
	--require(mod.scriptPath.."libs/boardEvents")
	require(mod.scriptPath.."libs/absorbShield/absorbShieldIcon")--this seems to be needed on the init I gotta fix that :/
	--require(mod.scriptPath.."libs/traitReplace")
	
	require(mod.scriptPath.."assets")
	require(mod.scriptPath.."SS-Weapons")
	require(mod.scriptPath.."pawns")
end

function mod:load(options, version)
	modApi:addSquad(
		{
			"Summit Sentries",		-- title
			"Nico_SS_Laser_Mech",	-- mech #2
			"Nico_SS_Charge_Mech",-- mech #1
			"Nico_SS_Science_Mech",	-- mech #3
			id="Nico_Squad_AS_sqd"
		},
		"Summit Sentries",
		"Detritus' Beam technology and Apex Mechanics' Absorbent Shield technology create a powerful combination.",
		self.resourcePath .."mod_icon.png"
	)
end
return mod