	
modApi:addPalette{
	ID = "Nico_Magnet_Squad",
	Name = "Magnetic Behemoths Grey",
	PlateHighlight = {208,132,255},--lights
	PlateLight     = {156,160,154},--main highlight
	PlateMid       = {78,85,76},--main light
	PlateDark      = {46,55,43},--main mid
	PlateOutline   = {21,2,2},--main dark
	BodyHighlight  = {169,60,60},--metal light
	BodyColor      = {92,29,29},--metal mid
	PlateShadow    = {48,6,6},--metal dark
}

Nico_Mag_Flame = FlameMech:new{
	Name = "Thermic Mech",
	Class = "Prime",
	Image = "Nico_Magnet_Flame",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Magnet_Squad"),
	Health = 3,
	MoveSpeed = 3,
	SkillList = { "Nico_Mag_Flamethrower", "Nico_Mag_Passive"  },  
	SoundLocation = "/mech/prime/punch_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}

AddPawn("Nico_Mag_Flame")

Nico_Mag_Meteor = IgniteMech:new{
	Name = "Pole Mech",
	Class = "Ranged",
	Image = "Nico_Magnet_Ignite",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Magnet_Squad"),
	Health = 3,
	MoveSpeed = 3,
	SkillList = { "Nico_Mag_Ignite" },
	SoundLocation = "/mech/distance/artillery/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}
	
AddPawn("Nico_Mag_Meteor") 

Nico_Mag_Tele = TeleMech:new{
	Name = "Displace Mech",
	Class = "Science",
	Image = "Nico_Magnet_Tele",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Magnet_Squad"),
	MoveSpeed = 4,
	Health = 2,
	SkillList = { "Nico_Mag_Swap" },
	SoundLocation = "/mech/science/science_mech/",
	Flying = true,
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}

AddPawn("Nico_Mag_Tele")