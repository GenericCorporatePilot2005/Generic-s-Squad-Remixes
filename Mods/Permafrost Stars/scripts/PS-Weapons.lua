
Gen_PS_Orbital_Frost = Skill:new{
	Name = "Falling Comet",
	Description = "Freezes an ally unit, then fire again near allies, freezing target and pushing adjacent tiles. Range increases with mech movement.",
	Class = "Ranged",
	Icon = "weapons/Gen_PS_Orbital_Frost.png",
	Rarity = 3,
    TwoClick = true,
	Orbital = true, -- orbital lib
	ImmuneB = false, -- Upgrade 1
	KillEffect = false, -- Upgrade 2
	PowerCost = 1,
	Upgrades = 0,
	UpgradeCost = {2,3},
	LaunchSound = "/weapons/freeze_beam",
	TipImage = {
		Unit = Point(0,5),
		Friendly = Point(1,2),
		Enemy = Point(2,1),
		Enemy2 = Point(3,1),
		Target = Point(2,1),
		CustomEnemy = "Leaper1",
	}
}

Gen_PS_Orbital_Frost_A = Gen_PS_Orbital_Frost:new{
	-- UpgradeDescription = "This attack will no longer damage Grid Buildings.",
	UpgradeDescription = "Cause no damage to Grid Buildings and may always target them.",
	ImmuneB = true,
	TipImage = {
		Unit = Point(0,5),
		Friendly = Point(1,2),
		Building = Point(2,1),
		Enemy = Point(3,1),
		Target = Point(2,1),
		CustomEnemy = "Leaper1",
	}
}

Gen_PS_Orbital_Frost_B = Gen_PS_Orbital_Frost:new{
	UpgradeDescription = "This attack will damage adjacent tiles on kill.",
	KillEffect = true,
	TipImage = {
		Unit = Point(0,5),
		Friendly = Point(1,2),
		Enemy = Point(2,1),
		Enemy2 = Point(3,1),
		Target = Point(2,1),
		CustomEnemy = "Leaper1",
	}
}

Gen_PS_Orbital_Frost_AB = Gen_PS_Orbital_Frost:new{
	ImmuneB = true,
	KillEffect = true,
	TipImage = {
		Unit = Point(0,5),
		Friendly = Point(1,2),
		Enemy = Point(2,1),
		Target = Point(2,1),
		Building = Point(2,2),
		Enemy2 = Point(3,1),
		CustomEnemy = "Leaper1",
	}
}

-- Weapon_Texts.Gen_PS_Orbital_Frost_Upgrade1 = "Buildings Immune"
Weapon_Texts.Gen_PS_Orbital_Frost_Upgrade1 = "Building Target"
Weapon_Texts.Gen_PS_Orbital_Frost_Upgrade2 = "Damage on Kill"

function Gen_PS_Orbital_Frost:GetTargetArea(point)
	local ret = PointList()
	local pawnList = extract_table(Board:GetPawns(TEAM_PLAYER))
	for x = 0,7 do
		for y = 0,7 do
			local curr = Point(x,y)
			if self.ImmuneB and Board:IsTerrain(curr,TERRAIN_BUILDING) then
				--ret:push_back(curr)
			else
				for _,id in pairs(pawnList) do
					local pawn = Board:GetPawn(id)
					local p = pawn:GetSpace()
					if Pawn:GetId() ~= id and Board:IsValid(p) and Board:IsValid(curr) and curr == p then
						ret:push_back(curr)
					end
				end
			end
		end
	end
	return ret
end

function Gen_PS_Orbital_Frost:GetSecondTargetArea(p1, p2)
	local ret = PointList()
	local pawnList = extract_table(Board:GetPawns(TEAM_PLAYER))
	for x = 0,7 do
		for y = 0,7 do
			local curr = Point(x,y)
			local occupant = Board:GetPawn(curr)
			local isAlly = occretyupant and (occupant:GetTeam() == TEAM_PLAYER or occupant:IsPlayer())
			if not isAlly and curr ~= p2 then
				if self.ImmuneB and Board:IsTerrain(curr,TERRAIN_BUILDING) then
					--ret:push_back(curr)
				else
					for _,id in pairs(pawnList) do
						local pawn = Board:GetPawn(id)
						local p = pawn:GetSpace()
						if Pawn:GetId() ~= id and Board:IsValid(p) and Board:IsValid(curr) and curr ~= p then
							if curr:Manhattan(p) <= Pawn:GetMoveSpeed() then
								ret:push_back(curr)
								break
							end
						end
					end
				end
			end
		end
	end
	return ret
end

function Gen_PS_Orbital_Frost:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	ret:AddDamage(SpaceDamage(p2))
	return ret
end

function Gen_PS_Orbital_Frost:GetFinalEffect(p1, p2, p3)
	local ret = self:GetSkillEffect(p1,p2)
	
	local d = 0--math.floor(Pawn:GetMaxHealth()/2)
	local boost = 0--Pawn:IsBoosted() and 1 or 0
	local dam = SpaceDamage(p3,d)
    dam.iFrozen = 1
	local tpawn = Board:GetPawn(p3)
	local KO = (self.KillEffect and Board:IsDeadly(dam, Pawn) and tpawn and not _G[tpawn:GetType()].Orbital)
	local building = (self.ImmuneB and Board:IsBuilding(p3))
	
	if self.ImmuneB and Board:IsBuilding(p3) then
		ret:AddAnimation(p3,"ExploRaining1")
	else
		ret:AddAnimation(p3,"ExploRaining"..math.max(1,math.min(d+boost,3)))
	end
	ret:AddDelay(0.2)
	if d+boost < 2 or building then
		-- ret:AddSound("/impact/generic/general")
		ret:AddSound("/impact/generic/explosion")
	elseif d+boost == 2 then
		ret:AddSound("/impact/generic/explosion_large")
	else
		ret:AddSound("/impact/generic/explosion_large")
		ret:AddSound("/props/exploding_mine")
		-- ret:AddSound("/props/airstrike_explosion")
	end
	
	ret:AddBurst(p3,"Emitter_Burst_$tile",DIR_NONE)
	
	if KO then
		dam.bKO_Effect = true
	end
	
	if d == 0 then dam.iDamage = DAMAGE_ZERO end
	
	if building then
		dam.iDamage = DAMAGE_ZERO
		dam.sSound = "/props/shield_destroyed"
		dam.sAnimation = "PulseBlast"
	end
	ret:AddDamage(dam)
	if d > 0 then ret:AddBounce(p3, math.min(d,3)*2) end
	-- ret:AddDelay(0.5)
	local p2Where = false

	for i = DIR_START, DIR_END do
		curr = p3 + DIR_VECTORS[i]
		damage = SpaceDamage(p3 + DIR_VECTORS[i], 0)
		damage.iPush = i
		damage.sAnimation = "airpush_"..i
        damage.iFrozen = curr == p2 and 1 or 0
        if damage.iFrozen > 0 then p2Where = true end
		if KO then
			damage.iDamage = self.FullKillDamage and d or 1
			damage.sAnimation = "explopush"..math.min(d+boost,2).."_"..i
			if self.ImmuneB and Board:IsBuilding(curr) then
				damage.sAnimation = "airpush_"..i
				damage.iDamage = DAMAGE_ZERO
			end
		end
		ret:AddDamage(damage)
	end

    if not p2Where then
        local iFrozen = SpaceDamage(p2)
        iFrozen.iFrozen = 1
        ret:AddDamage(iFrozen)
    end
	
	-- drone in tip image
	if Board:GetSize() == Point(6,6) then
		Board:RemovePawn(Point(1,2))
		local drone = PAWN_FACTORY:CreatePawn("tatu_TestDrone")
		Board:AddPawn(drone, Point(1,2))
	end
	
	return ret
end