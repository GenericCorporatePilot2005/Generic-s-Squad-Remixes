local mod = modApi:getCurrentMod()
local scriptPath = mod.scriptPath
local BoardEvents = require(scriptPath.."libs/boardEvents")
local taunt = require(scriptPath.."taunt/taunt")
Nico_Jetmech = Brute_Jetmech:new{
	Name = "Aerial Taunting",
	Description = "Taunts the tile behind Mech, towards mech, and flies over a target, dropping an explosive smoke bomb.",
	Class = "Brute",
	Icon = "weapons/Nico_Jetmech.png",
	UpgradeList = { "+1 Damage", "+1 Range"},
	Rarity = 3,
	AttackAnimation = "ExploRaining1",
	Sound = "/general/combat/stun_explode",
	MinMove = 2,
	Range = 2,
	Damage = 1,
	Damage2 = 1,
	AnimDelay = 0.2,
	Smoke = 1,
	Acid = 0,
	PowerCost = 0, --AE Change
	DoubleAttack = 0, --does it attack again after stopping moving
	Upgrades = 2,
	UpgradeCost = {2,2},
	LaunchSound = "/weapons/bomb_strafe",
	BombSound = "/impact/generic/explosion",
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,2),
		Target = Point(2,1),
		Enemy2 = Point(2,4),
		Queued2 = Point(2,3),
		CustomEnemy = "Firefly2",
		CustomPawn = "Nico_Taunt_Jet"
	}
}
modApi:addWeaponDrop("Nico_Jetmech")
function Nico_Jetmech:GetTargetArea(point)
	local ret = PointList()
	for i = DIR_START, DIR_END do
		if not Board:IsBlocked(DIR_VECTORS[i] + point, Pawn:GetPathProf()) then
			ret:push_back(DIR_VECTORS[i] + point)
		end
		for k = self.MinMove, self.Range do
			if not Board:IsBlocked(DIR_VECTORS[i]*k + point, Pawn:GetPathProf()) then
				ret:push_back(DIR_VECTORS[i]*k + point)
			end
		end
	end
	
	return ret
end

function Nico_Jetmech:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	local dir = GetDirection(p2 - p1)
	local tauntPoint = p1 - DIR_VECTORS[dir]
	local taunted = taunt.addTauntEffectSpace(ret, tauntPoint,p1) or taunt.addTauntEffectSpace(ret, tauntPoint, p2)
	if taunted then ret:AddScript(string.format("Board:Ping(%s,GL_Color(255,108,22))", tauntPoint:GetString())) end
	local move = PointList()
	move:push_back(p1)
	move:push_back(p2)
	
	local distance = p1:Manhattan(p2)
	
	ret:AddBounce(p1,2)
	if distance == 1 then
		ret:AddLeap(move, 0.5)--small delay between move and the damage, attempting to make the damage appear when jet is overhead
	else
		ret:AddLeap(move, 0.25)
	end
		
	for k = 1, (self.Range-1) do
		
		if p1 + DIR_VECTORS[dir]*k == p2 then
			break
		end
		
		local damage = SpaceDamage(p1 + DIR_VECTORS[dir]*k, self.Damage)
		
		damage.iSmoke = self.Smoke
		damage.iAcid = self.Acid
		
		damage.sAnimation = self.AttackAnimation
		damage.sSound = self.BombSound
		
		if k ~= 1 then
			ret:AddDelay(self.AnimDelay) --was 0.2
		end
		
		ret:AddDamage(damage)
		
		ret:AddBounce(p1 + DIR_VECTORS[dir]*k,3)
		
	--	ret:AddSound(self.BombLaunchSound)
	end
	
	if self.DoubleAttack == 1 then
		ret:AddDamage(SpaceDamage(p1 + DIR_VECTORS[dir]*(self.Range+1), self.Damage2))
	end
	
	
	return ret
end

Nico_Jetmech_A = Nico_Jetmech:new{
	Damage = 2, 
	AttackAnimation = "ExploRaining2",
	UpgradeDescription = "Increases damage by 1.",
}

Nico_Jetmech_B = Nico_Jetmech:new{
	UpgradeDescription = "Allows jumping over and attacking an additional target.",
	Range = 3, 
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,2),
		Enemy2 = Point(2,1),
		Target = Point(2,0),
		Enemy3 = Point(2,4),
		Queued3 = Point(2,3),
		CustomPawn = "Nico_Taunt_Jet"
	}
}

Nico_Jetmech_AB = Nico_Jetmech_B:new{Damage = 2}

Nico_Ranged_Rocket = Ranged_Rocket:new{
	Name = "Taunting Artillery",
	Description = "Fires a pushing artillery and creates Smoke behind the shooter, taunts the target to Mech.\nIf it taunts a target and smokes another, can sidestep by Damage divided by two tiles.", 
	Class = "Ranged",
	Damage = 2,
	PowerCost = 0, --AE Change
	LaunchSound = "/weapons/rocket_launcher",
	ImpactSound = "/impact/generic/explosion_large",
	Icon = "weapons/Nico_Ranged_Rocket.png",
	UpShot = "effects/shotup_taunt_missile.png",
	Explosion = "",
	BounceAmount = 2,
	Smoke = 0,
	Upgrades = 2,
	UpgradeList = { "+1 Damage",  "+1 Damage"  },
	UpgradeCost = { 2,2 },
	TipImage = {
		Unit = Point(2,3),
		Enemy1 = Point(2,1),
		Queued1 = Point(2,2),
		Target = Point(2,1),
		Enemy2 = Point(2,4),
		Queued2 = Point(2,3),
		CustomEnemy = "Firefly2",
		Length = 5,
		CustomPawn = "Nico_Taunt_Rocket"
	}
}
modApi:addWeaponDrop("Nico_Ranged_Rocket")

function Nico_Ranged_Rocket:GetSkillEffect(p1,p2)
	local ret = SkillEffect()
	local direction = GetDirection(p2 - p1)
	local mechId = Board:GetPawn(p1):GetId()
	
	ret:AddBounce(p1, 1)
	local smoked = false
	local smoke = SpaceDamage(p1 - DIR_VECTORS[direction],0)
	smoke.iSmoke = 1
	smoke.sAnimation = "exploout0_"..GetDirection(p1 - p2)
	ret:AddDamage(smoke)
	if Board:IsPawnSpace(p1 - DIR_VECTORS[direction]) then
		smoked = true
	end
	local damage = SpaceDamage(p2)
	damage.sAnimation = "explopush2_"..direction
	local sideStep = math.ceil(self.Damage/2)
	ret:AddArtillery(damage, self.UpShot)
	local taunted = taunt.addTauntEffectSpace(ret, p2,p2 - DIR_VECTORS[direction],0,DIR_NONE,false,"",false,true)
	if taunted then
		taunted = taunt.addTauntEffectSpace(ret, p2,p2 - DIR_VECTORS[direction],self.Damage,direction)
	elseif not taunted then
		if Board:IsBlocked(p2 + DIR_VECTORS[direction], PATH_PROJECTILE) or
		(Board:IsPawnSpace(p2 + DIR_VECTORS[direction]) and Board:GetPawn(p2 + DIR_VECTORS[direction]):IsGuarding()) then
			taunted = taunt.addTauntEffectSpace(ret, p2, p1,self.Damage,direction)
		else
			taunted = taunt.addTauntEffectSpace(ret, p2, p1 - DIR_VECTORS[direction],self.Damage,direction)
		end
	end
	if taunted and smoked then
		ret:AddScript(string.format([[
			modApi:runLater(function()
				local mission = GetCurrentMission()
				local pawn = Board:GetPawn(%d)
				if mission and pawn then
					local currentBonus = pawn:GetBonusMove()
					pawn:SetBonusMove(currentBonus + %d)
					pawn:SetMovementSpent(false)
					pawn:SetActive(true)
					Board:AddAlert(pawn:GetSpace(), "BONUS MOVE")
				end
			end)
		]], mechId, sideStep))
	end
	if Board:GetSize() == Point(6,6) then
		ret:AddDelay(FULL_DELAY)
		ret:AddMove(Board:GetPath(Point(2,3), Point(3,3), Pawn:GetPathProf()), FULL_DELAY)
	end
	
	return ret
end

Nico_Ranged_Rocket_A = Nico_Ranged_Rocket:new{
	Damage = 3,
	UpgradeDescription = "Increases damage by 1.",
	BounceAmount = 2.5,
}

Nico_Ranged_Rocket_B = Nico_Ranged_Rocket_A:new{}

Nico_Ranged_Rocket_AB = Nico_Ranged_Rocket:new{
	Damage = 4,
	BounceAmount = 3,
}

Nico_Science_Repulse = Science_Repulse:new{
	Name = "Taunting Repulse",
	Description = "Push all adjacent tiles, taunts all enemies to a specific direction.",
	PathSize = 1,
	Class = "Science",
	Icon = "weapons/Nico_Science_Repulse.png",
	LaunchSound = "/weapons/science_repulse",
	Explosion = "ExploRepulse1",
	Damage = 0,
	TwoClick = true,
	PowerCost = 0, --AE Change
	Upgrades = 2,
	ShieldSelf = false,
	ShieldFriendly = false,
	ZoneTargeting = ZONE_ALL,
	UpgradeCost = { 1,2 },
	UpgradeList = {"Shield Self","Shield Friendly"},
	upgrade = "",
	TipImage = {
		Unit = Point(2,2),
		Target = Point(2,2),
		Second_Click = Point(3,2),
		Enemy1 = Point(2,3),
		Queued1 = Point(2,2),
		Enemy2 = Point(3,2),
		Queued2 = Point(2,2),
		Enemy3 = Point(2,1),
		Queued3 = Point(2,2),
		Length = 5,
		CustomEnemy = "Firefly2",
		CustomPawn = "Nico_Taunt_Pulse"
	}
}

function Nico_Science_Repulse:GetTauntStatus(point)
    if not Board:IsValid(point) then return false end
	if Board:IsTipImage() and (point == self.TipImage.Enemy1
	or point == self.TipImage.Enemy2 or point == self.TipImage.Enemy3) then
		return true
	end
	
    local pawn = Board:GetPawn(point)
    if pawn then
        return pawn:IsQueued()
    end
    return false
end
function Nico_Science_Repulse:GetTauntDistance(point)
	local pawn = Board:GetPawn(point)
	if self:GetTauntStatus(point) then
		local target = pawn:GetQueuedTarget()
		local dist = point:Manhattan(target)
		return dist
	end
	return 0
end
function Nico_Science_Repulse:GetTargetArea(p1)
    local ret = PointList()
    local tauntAvailable = false

        ret:push_back(p1)
    for i = DIR_START, DIR_END do
        if self:GetTauntStatus(p1 + DIR_VECTORS[i]) then
            tauntAvailable = true
            break
        end
    end

    if not tauntAvailable then
        for i = DIR_START, DIR_END do
            ret:push_back(p1 + DIR_VECTORS[i])
        end
    end
    return ret
end
function Nico_Science_Repulse:GetSkillEffect(p1, p2)
    local ret = SkillEffect()
    for i = DIR_START, DIR_END do
        if self:GetTauntStatus(p1 + DIR_VECTORS[i]) then
			ret:AddDamage(SpaceDamage(p1))
            return ret 
        end
    end
    return Science_Repulse.GetSkillEffect(self, p1, p1)
end
function Nico_Science_Repulse:IsTwoClickException(p1, p2)
    for i = DIR_START, DIR_END do
        if self:GetTauntStatus(p1 + DIR_VECTORS[i]) then
            return false
        end
    end
    return true
end
function Nico_Science_Repulse:GetSecondTargetArea(p1,p2)
	local ret = PointList()
	local count = 0
	local range = 1
	for i = DIR_START, DIR_END do
		if self:GetTauntStatus(p1 + DIR_VECTORS[i]) then
			count = count + 1
		end
		if range < self:GetTauntDistance(p1 + DIR_VECTORS[i]) then
			range = 5
		end
	end
	if count > 0 then
        for i = DIR_START, DIR_END do
            ret:push_back(p1 + DIR_VECTORS[i])
			if range > 1 then
				for j = 2, range do
					ret:push_back(p1 + DIR_VECTORS[i]*j)
				end
			end
        end
	end
	return ret
end
function Nico_Science_Repulse:GetFinalEffect(p1, p2, p3)
    local ret = SkillEffect()
    ret:AddBounce(p1, -2)
	local amount = 0
    for i = DIR_START, DIR_END do
        local curr = p1 + DIR_VECTORS[i]
		local currp3 = p3 + DIR_VECTORS[i]
        if Board:IsValid(curr) then
            if self:GetTauntStatus(curr) then
				local tauntA = taunt.addTauntEffectSpace(ret, curr, currp3, 0, DIR_NONE,false,"",true,true)
				local tauntB = false
				if tauntA then taunt.addTauntEffectSpace(ret, curr, currp3, 0, i)
					amount = amount + 1
				elseif not tauntA then
					tauntB = taunt.addTauntEffectSpace(ret, curr, p3, 0, DIR_NONE,false,"",true,true) and curr ~= p3
					if tauntB then
						taunt.addTauntEffectSpace(ret, curr, p3, 0, i)
						amount = amount + 1
					end
				end
            elseif not (self:GetTauntStatus(curr) and
			self.ShieldFriendly and (Board:IsBuilding(curr) or Board:GetPawnTeam(curr) == TEAM_PLAYER)) then
                local spaceDamage = SpaceDamage(curr, 0)
                spaceDamage.iPush = i
                spaceDamage.sAnimation = "airpush_"..i
                ret:AddDamage(spaceDamage)
            end
            
            if self.ShieldFriendly and (Board:IsBuilding(curr) or Board:GetPawnTeam(curr) == TEAM_PLAYER) then
                local shield = SpaceDamage(curr, 0)
                shield.iShield = 1
                ret:AddDamage(shield)
            end
            ret:AddBounce(curr, -1)
        end
    end
    
    local selfDamage = SpaceDamage(p1, 0)
    if self.ShieldSelf then selfDamage.iShield = 1
		for i = DIR_START, DIR_END do
			local curr = p1 + DIR_VECTORS[i]
			if Board:IsValid(curr) and Board:GetPawnTeam(curr) == TEAM_PLAYER then
				local spaceDamage = SpaceDamage(curr, -amount)
				spaceDamage.iPush = i
				spaceDamage.sAnimation = "airpush_"..i
				ret:AddDamage(spaceDamage)
			end
		end
	end
    selfDamage.sAnimation = "ExploRepulse1"
    ret:AddDamage(selfDamage)
	
    return ret
end

Nico_Science_Repulse_A = Nico_Science_Repulse:new{
	ShieldSelf = true,
	upgrade = "_A",
	UpgradeDescription = "Creates a personal Shield when used, heals adjacent ally on amount of taunts.",
	TipImage = {
		Unit = Point(2,2),
		Target = Point(2,2),
		Second_Click = Point(3,2),
		Enemy1 = Point(2,3),
		Queued1 = Point(2,2),
		Enemy2 = Point(3,2),
		Queued2 = Point(2,2),
		Enemy3 = Point(2,1),
		Queued3 = Point(2,2),
		Length = 5,
		CustomEnemy = "Firefly2",
		CustomPawn = "Nico_Taunt_Pulse",
		Friendly_Damaged = Point(1,2)
	}
}

Nico_Science_Repulse_B = Nico_Science_Repulse:new{
	ShieldFriendly = true,
	upgrade = "_B",
	UpgradeDescription = "Shield adjacent ally or Building.",
	TipImage = {
		Unit = Point(2,2),
		Target = Point(2,2),
		Second_Click = Point(3,2),
		Enemy1 = Point(2,3),
		Queued1 = Point(2,2),
		Friendly = Point(3,2),
		Building = Point(2,1),
		Length = 5,
		CustomEnemy = "Firefly2"
	}
}

Nico_Science_Repulse_AB = Nico_Science_Repulse_B:new{
	upgrade = "_AB",
	ShieldSelf = true,
}

Nico_Passive_Taunt = PassiveSkill:new {
	Name = "Pheromone Generator",
	Description = "Smoke made on Player's turn taunts all units in a two tile range, to Smoked Enemies.",
	Passive = "Nico_Passive_TauntEffect",
	Icon = "weapons/Nico_Passive_Taunt.png",
	UpgradeList = {"Smoke Immunity","Thicker Pheromones"},
	Upgrades = 2,
	UpgradeCost = {1,2},
	PowerCost = 0,
	IgnoreSmoke = false,
	Empty = false,
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,2),
		Target = Point(2,1),
		Enemy2 = Point(1,2),
		Enemy3 = Point(3,2),
		Queued2 = Point(1,1),
		Queued3 = Point(3,1),
		Building1 = Point(1,1),
		Building2 = Point(3,1),
		CustomEnemy = "Scorpion2",
		CustomPawn = "JetMech"
	}
}
modApi:addWeaponDrop("Nico_Passive_Taunt")
Nico_Passive_Taunt_A = Nico_Passive_Taunt:new{
	UpgradeDescription = "Grants immunity to Smoke to all Mechs.",
	Passive = "Nico_Passive_TauntEffect_A",
	IgnoreSmoke = true,
}
Nico_Passive_Taunt_B = Nico_Passive_Taunt:new{
	UpgradeDescription = "Now also triggers on empty smoke tiles, when smoke is created.",
	Passive = "Nico_Passive_TauntEffect_B",
	Empty = true,
}
Nico_Passive_Taunt_AB = Nico_Passive_Taunt_A:new{
	Empty = true,
	Passive = "Nico_Passive_TauntEffect_AB"}
function Nico_Passive_Taunt:GetSkillEffect(p1,p2)
	local ret = SkillEffect()
	if self.Empty then Board:RemovePawn(self.TipImage.Enemy) end
	if self.IgnoreSmoke then Board:SetSmoke(p1,true,true) end
	local dir1 = GetDirection(self.TipImage.Enemy - self.TipImage.Enemy2)
	local dir2 = GetDirection(self.TipImage.Enemy - self.TipImage.Enemy3)
	local dir3 = GetDirection(self.TipImage.Enemy - self.TipImage.Unit)
	Board:GetPawn(self.TipImage.Unit):FireWeapon(self.TipImage.Target, 1)
	ret:AddDelay(-1)
	local dam1 = SpaceDamage(self.TipImage.Enemy2)
	local dam2 = SpaceDamage(self.TipImage.Enemy3)
	local dam3 = SpaceDamage(self.TipImage.Enemy)
	dam1.sImageMark = "combat/icons/tauntIcon_"..tostring(dir1)..".png"
	dam2.sImageMark = "combat/icons/tauntIcon_"..tostring(dir2)..".png"
	dam1.sAnimation,dam2.sAnimation = "taunted","taunted"
	dam3.sAnimation = "taunting"
	ret:AddDamage(dam1)
	ret:AddDamage(dam2)
	ret:AddDamage(dam3)
    ret:AddScript(string.format(
			"Board:GetPawn(%s):FireWeapon(%s, 1)",
			self.TipImage.Enemy2:GetString(),
			self.TipImage.Enemy:GetString()
		))
    ret:AddScript(string.format(
			"Board:GetPawn(%s):FireWeapon(%s, 1)",
			self.TipImage.Enemy3:GetString(),
			self.TipImage.Enemy:GetString()
		))
			
	ret:AddDelay(1)
	
	return ret
end

local function onPawnSmoked(pawn)
    local effect = SkillEffect()
    local turn = Game:GetTurnCount()
    GAME = GAME or {}
    GAME.tauntedPairs = GAME.tauntedPairs or {}
    GAME.usedSmokeTiles = GAME.usedSmokeTiles or {}
    GAME.playerSmoke = GAME.playerSmoke or {}

    if Game:GetTeamTurn() ~= TEAM_PLAYER then return end

    if IsPassiveSkill("Nico_Passive_TauntEffect") or IsPassiveSkill("Nico_Passive_TauntEffect_A") or IsPassiveSkill("Nico_Passive_TauntEffect_AB") then
        local foes = extract_table(Board:GetPawns(TEAM_ENEMY))
        for _, id in ipairs(foes) do
            local enemyPawn = Board:GetPawn(id)
            local loc = enemyPawn:GetSpace()
            local pairKey = string.format("%d_%s_%d", id, loc:GetString(), turn)
            
            if Board:IsSmoke(loc) and GAME.tauntedPairs[pairKey] == nil then
                local triggered = false
                for dir = 0, 3 do
                    for distance = 1, 2 do
                        local targetPos = loc + DIR_VECTORS[dir] * distance
                        if Board:IsValid(targetPos) and Board:IsPawnSpace(targetPos) then
                            local targetPawn = Board:GetPawn(targetPos)
                            local pType = targetPawn:GetType()
                            local ignores = _G[pType].IgnoreSmoke or false

                            local isSilenced = Board:IsSmoke(targetPos) and not ignores
                            
                            if not isSilenced and targetPawn:IsQueued() then
                                if taunt.addTauntEffectSpace(effect, targetPos, loc) then
                                    triggered = true
                                end
                            end
                        end
                    end
                end
                if triggered then GAME.tauntedPairs[pairKey] = true end
            end
        end
    end

    if IsPassiveSkill("Nico_Passive_TauntEffect_B") or IsPassiveSkill("Nico_Passive_TauntEffect_AB") then
        for i = 0, 7 do
            for j = 0, 7 do
                local loc = Point(i, j)
                local locStr = loc:GetString()
                local smokeKey = string.format("smoke_%s_%d", locStr, turn)
                
                if Board:IsSmoke(loc) and 
                   not Board:IsPawnSpace(loc) and 
                   GAME.playerSmoke[locStr] == turn and 
                   GAME.usedSmokeTiles[smokeKey] == nil then
                    
                    local smokeTriggered = false
                    for dir = 0, 3 do
                        for distance = 1, 2 do
                            local targetPos = loc + DIR_VECTORS[dir] * distance
                            
                            if Board:IsValid(targetPos) and Board:IsPawnSpace(targetPos) then
                                local targetPawn = Board:GetPawn(targetPos)
                                local pType = targetPawn:GetType()
                                local ignores = _G[pType].IgnoreSmoke or false

                                local isSilenced = Board:IsSmoke(targetPos) and not ignores

                                if not isSilenced and targetPawn:GetTeam() == TEAM_ENEMY and targetPawn:IsQueued() then
                                    if taunt.addTauntEffectSpace(effect, targetPos, loc) then
                                        smokeTriggered = true
                                    end
                                end
                            end
                        end
                    end
                    
                    if smokeTriggered then
                        GAME.usedSmokeTiles[smokeKey] = true
                        effect:AddScript(string.format("Board:Ping(%s, GL_Color(255, 255, 255))", locStr))
                    end
                end
            end
        end
    end
    Board:AddEffect(effect)
end

local function OnNextTurn(mission)
	if not (Board and mission) then return end
	local foes = extract_table(Board:GetPawns(TEAM_ENEMY))
	for _, id in pairs(foes) do
		local pawn = Board:GetPawn(id)
		onPawnSmoked(pawn)
	end
end

local orig_ignoreSmoke = {} 

modApi.events.onModLoaded:subscribe(function(id)
    if id ~= mod.id then return end

    modapiext:addPawnSelectedHook(function(_, pawn)
        local pType = pawn:GetType()
        
        if (IsPassiveSkill("Nico_Passive_TauntEffect_A") or IsPassiveSkill("Nico_Passive_TauntEffect_AB")) and pawn:IsMech() then
            if orig_ignoreSmoke[pType] == nil then
                orig_ignoreSmoke[pType] = _G[pType].IgnoreSmoke or false
            end
            
            _G[pType].IgnoreSmoke = true
        end
    end)

    modapiext:addPawnDeselectedHook(function(_, pawn)
        local pType = pawn:GetType()
        if orig_ignoreSmoke[pType] ~= nil then
            _G[pType].IgnoreSmoke = orig_ignoreSmoke[pType]
            orig_ignoreSmoke[pType] = nil 
        end
    end)

	modApi:addNextTurnHook(OnNextTurn)
end)

BoardEvents.onSmokeCreated:subscribe(function(loc)
    GAME = GAME or {}
    GAME.playerSmoke = GAME.playerSmoke or {}
    
    if Game:GetTeamTurn() == TEAM_PLAYER then
        GAME.playerSmoke[loc:GetString()] = Game:GetTurnCount()
    end
    
    onPawnSmoked()
end)
modapiext.events.onPawnPositionChanged:subscribe(onPawnSmoked)