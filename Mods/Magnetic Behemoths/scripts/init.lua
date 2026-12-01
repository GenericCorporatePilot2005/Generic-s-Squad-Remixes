
local mod = {
	id = "Nico_Squad_magnet",
	name = "Magnetic Behemoths",
	description = "Adds adds a new squad, a remix of the Vanilla's Flame Behemoths, powered with the Magnetism System, making weapons behave differently on specific targets!\nOriginal mechanic by Tosx.",
	version = "0.1",
	icon = "mod_icon.png",
	dependencies = {
		modApiExt = "1.21",
		memedit = "1.2.0",
	}
}
function mod:init()
	require(mod.scriptPath.."MB-Weapons")--weapons for a magnet based squad
	require(mod.scriptPath.."assets")
	require(mod.scriptPath.."pawns")
    require(self.scriptPath.."libs/MagnetFireIcon")--icon for when on fire + magnetized
end

function mod:load(options, version)
	modApi:addSquad(
		{
			"Magnetic Behemoths",		-- title
			"Nico_Mag_Flame",	-- mech #2
			"Nico_Mag_Meteor",-- mech #1
			"Nico_Mag_Tele",	-- mech #3
			id="Nico_Squad_magnet_sqd"
		},
		"Magnetic Behemoths",
		"Healing from flames through the help of a Titanite-Magnetite allow, these Mechs aim to burn any threat to ashes.",
		self.resourcePath .."mod_icon.png"
	)
end
return mod