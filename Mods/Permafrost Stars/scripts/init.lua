
local mod = {
	id = "Nico_Squad_PS",
	name = "Permafrost Stars",
	description = "Adds adds a new squad, a remix of the Vanilla's Frozen Giants, powered with the help of the Orbital Pawn library, adding a new type of Mech \"Sub-class\"!\nOrbital Pawn Lib made by Tatu.",
	version = "0",
	icon = "mod_icon.png",
	dependencies = {
		modApiExt = "1.21",
		memedit = "1.2.0",
	}
}

function mod:init()
	--require(mod.scriptPath.."assets")
	require(mod.scriptPath.."PS-Weapons")
	--require(mod.scriptPath.."pawns")
	require(self.scriptPath .."libs/orbitalPawn")
	require(self.scriptPath .."libs/orbitalIcon")
	require(self.scriptPath .."libs/rotate/rotate")
end

function mod:load(options, version)
--[[ 	modApi:addSquad(
		{
			"Permafrost Stars",		-- title
			"Nico_SS_Laser_Mech",	-- mech #2
			"Nico_SS_Charge_Mech",-- mech #1
			"Nico_SS_Science_Mech",	-- mech #3
			id="Nico_Squad_AS_sqd"
		},
		"Permafrost Stars",
		"Detritus' Beam technology and Apex Mechanics' Absorbent Shield technology create a powerful combination.",
		self.resourcePath .."mod_icon.png"
	) ]]
end
return mod