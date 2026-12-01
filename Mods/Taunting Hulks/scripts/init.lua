
local mod = {
	id = "Nico_Squad_Taunt",
	name = "Taunting Hulks",
	description = "Adds adds a new squad, a remix of the Vanilla's Rusting Hulks, powered with the help of the criminally underused Taunt Library, which allows for Vek manipulation like never seen before!\nTaunt Library by NamesAreHard and Truelch.",
	version = "1",
	icon = "mod_icon.png",
	dependencies = {
		modApiExt = "1.21",
		memedit = "1.2.0",
	}
}

function mod:init()
	require(mod.scriptPath.."libs/boardEvents")
	require(mod.scriptPath.."assets")
	require(mod.scriptPath.."TH-Weapons")--weapons for a taunt based squad
	require(mod.scriptPath.."pawns")
end

function mod:load(options, version)
	modApi:addSquad(
		{
			"Taunting Hulks",		-- title
			"Nico_Taunt_Jet",	-- mech #2
			"Nico_Taunt_Rocket",-- mech #1
			"Nico_Taunt_Pulse",	-- mech #3
			id="Nico_Squad_Taunt_sqd"
		},
		"Taunting Hulks",
		"Alternate R.S.T. weather manipulators allow these Mechs to take advantage of pheromone filled smoke everywhere.",
		self.resourcePath .."mod_icon.png"
	)
end
return mod