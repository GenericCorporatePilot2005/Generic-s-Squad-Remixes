	
modApi:addPalette{
	ID = "Nico_Taunt_Squad",
	Name = "Taunting Hulks Light Grey",
	PlateHighlight = {237,178,70},--lights
	PlateLight     = {186,186,186},--main highlight
	PlateMid       = {148,148,148},--main light
	PlateDark      = {40,40,40},--main mid
	PlateOutline   = {17,17,17},--main dark
	BodyHighlight  = {92,92,92},--metal light
	BodyColor      = {54,54,54},--metal mid
	PlateShadow    = {21,21,19},--metal dark
}

Nico_Taunt_Rocket = RocketMech:new{
    Name = "Rocket Mech MKII",
	Image = "Nico_Taunt_Rocket",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Taunt_Squad"),
	Class = "Ranged",
	Health = 3,
	MoveSpeed = 3,
	SkillList = { "Nico_Ranged_Rocket", "Nico_Passive_Taunt"  },
	SoundLocation = "/mech/prime/rock_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}

AddPawn("Nico_Taunt_Rocket")

Nico_Taunt_Jet = JetMech:new{
    Name = "Jet Mech MKII",
	Image = "Nico_Taunt_Jet",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Taunt_Squad"),
	Class = "Brute",
	Health = 2,
	MoveSpeed = 4,
	SkillList = { "Nico_Jetmech" },  --Brute_Jetmech   
	Flying = true,
	SoundLocation = "/mech/flying/jet_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}
	
AddPawn("Nico_Taunt_Jet") 


Nico_Taunt_Pulse = PulseMech:new{
    Name = "Pulse Mech MKII",
	Image = "Nico_Taunt_Pulse",
	ImageOffset = modApi:getPaletteImageOffset("Nico_Taunt_Squad"),
	Class = "Science",
	Health = 3,
	MoveSpeed = 4,
	SkillList = { "Nico_Science_Repulse" },  --Science_Repulse   
	SoundLocation = "/mech/science/pulse_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}

AddPawn("Nico_Taunt_Pulse")