
local mod = modApi:getCurrentMod()
local path = mod.scriptPath
local AbsorbShield = require(path.."libs/absorbShield/absorbShield")
local traitReplace = require(path.."libs/traitReplace")

modApi:addPalette{
	ID = "Nico_A.Shield_Squad",
	Name = "Summit Sentries Green Grey",
	PlateHighlight = {183,194,255},--lights
	PlateLight     = {207,207,207},--main highlight
	PlateMid       = {148,148,148},--main light
	PlateDark      = {110,135,108},--main mid
	PlateOutline   = {22,43,20},--main dark
	BodyHighlight  = {208,154,203},--metal light
	BodyColor      = {139,67,165},--metal mid
	PlateShadow    = {66,29,122},--metal dark
}

Nico_SS_Laser_Mech = RocketMech:new{
    Name = "Refractor Mech",
	Image = "Nico_Refractor_Laser",
	ImageOffset = modApi:getPaletteImageOffset("Nico_A.Shield_Squad"),
	Class = "Prime",
	Health = 3,
	MoveSpeed = 3,
	SkillList = { "Nico_SS_BendLaser"},
	SoundLocation = "/mech/prime/laser_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}
AddPawn("Nico_SS_Laser_Mech")

Nico_SS_Charge_Mech = ChargeMech:new{
	Name = "Chariot Mech",
	Class = "Brute",
	Health = 3,
	Image = "Nico_Chariot",
	ImageOffset = modApi:getPaletteImageOffset("Nico_A.Shield_Squad"),
	MoveSpeed = 3,
	SkillList = {"Nico_SS_ChargeMech"},
	SoundLocation = "/mech/brute/charge_mech/",
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true
}
AddPawn("Nico_SS_Charge_Mech")

Nico_SS_Science_Mech = ScienceMech:new{
	Name = "Conduit Mech",
	Class = "Science",
	Health = 2,
	Image = "MechScience",
	ImageOffset = modApi:getPaletteImageOffset("Nico_A.Shield_Squad"),
	MoveSpeed = 4,
	SkillList = {"Nico_SS_Pullmech", "Nico_SS_ShieldMech" }, --"Science_Pullmech", "Science_Shield" 
	SoundLocation = "/mech/science/science_mech/",
	Flying = true,
	DefaultTeam = TEAM_PLAYER,
	ImpactMaterial = IMPACT_METAL,
	Massive = true,
	LargeShield = true,
}
AddPawn("Nico_SS_Science_Mech")

traitReplace:add{
	targetTrait = "massive",
	func = function(trait, pawn)
		if pawn:GetType() == "Nico_SS_Charge_Mech" then
			return true
		end
		return false
	end,
	icon = "img/combat/icons/Nico_A-ShieldHeal.png",
	--icon_offset = Point(0,9),
	desc_title = "Summit's Guard",
	desc_text = "Stored Damage in this Mech's Absorbent Shields is turned into Healing.",
}

local function SummitGuardFlip(mission, pawn, isAbsorbantShield, shieldType, data)
	if not pawn then return end
	if pawn:GetType() ~= "Nico_SS_Charge_Mech" then return end

	local id = pawn:GetId()
	local currentType, currentData = AbsorbShield:getShield(id)
	shieldType = shieldType or currentType
	data = data or currentData

	if shieldType == 3 and data and (data.damage or 0) > 0 then
		data.damage = -data.damage
		if Board and Board:IsValid(pawn:GetSpace()) then
			Board:Ping(pawn:GetSpace(), GL_Color(227, 100, 210))
		end
	end
end

AbsorbShield.events.onPawnIsAbsorbantShield:subscribe(SummitGuardFlip)

modApi.events.onModsLoaded:subscribe(function()
	modapiext:addPawnDamagedHook(function(mission, pawn, damageTaken)
		SummitGuardFlip(mission, pawn)
	end)

	modApi:addNextTurnHook(function(mission)
		if not (GAME and GAME.as_Active and Board) then return end
		for id, _ in pairs(GAME.as_Active) do
			local pawn = Board:GetPawn(id)
			if pawn then
				SummitGuardFlip(mission, pawn)
			end
		end
	end)

	modApi:addMissionUpdateHook(function(mission)
		if not (GAME and GAME.as_Active and Board) then return end
		if Board:GetBusyState() > 0 then return end
		for id, data in pairs(GAME.as_Active) do
			if data and data.state == "shielded" and (data.damage or 0) > 0 then
				local pawn = Board:GetPawn(id)
				if pawn then
					SummitGuardFlip(mission, pawn, true, 3, data)
				end
			end
		end
	end)
end)