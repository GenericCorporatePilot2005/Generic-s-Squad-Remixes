-- SS-Weapons.lua
local AbsorbShield = require(mod_loader.mods[modApi.currentMod].scriptPath.."libs/absorbShield/absorbShield")
modApi:appendAssets("img/weapons/","img/weapons/")
modApi:appendAssets("img/effects/","img/effects/")

	Location["effects/SS_laserbend_U.png"] = Point(-12,3)
	Location["effects/SS_laserbend_U1.png"] = Point(-12,3)
	Location["effects/SS_laserbend_U2.png"] = Point(-12,3)
	Location["effects/SS_laserbend_R.png"] = Point(-12,3)
	Location["effects/SS_laserbend_R1.png"] = Point(-12,3)
	Location["effects/SS_laserbend_R2.png"] = Point(-12,3)
	Location["effects/SS_laserbend_hit.png"] = Point(-12,3)
	Location["effects/SS_laserbend_start.png"] = Point(-12,3)

            local dummyMap = {
                ["AbsorbShield_Front_Partial_dummy"] = "AbsorbShield_Front_Partial",
                ["AbsorbShield_Back_Partial_dummy"] = "AbsorbShield_Back_Partial",
                ["AbsorbShield_Front_dummy"]         = "AbsorbShield_Front",
                ["AbsorbShield_Back_dummy"]          = "AbsorbShield_Back"
            }

            for dummyName, baseName in pairs(dummyMap) do
                if ANIMS[baseName] then
                    ANIMS[dummyName.."0.7"] = ANIMS[baseName]:new{ Time = 0.7 }
                end
            end
Nico_SS_BendLaser = LaserDefault:new{
	Name = "Refractor Beam",
	Description = "A laser that can bend, only on mountains and buildings, doesn't damage them, dealing more damage to nearby tiles, when the damage decays by 2 points, applies Partial Absorbent Shields.",
	Class = "Prime",
	PowerCost = 1,
	Icon = "weapons/Nico_SS_BendLaser.png",
	LaunchSound = "/weapons/bend_beam",
	Damage = 3,
	Shield = 1,
	LaserArt = "effects/SS_laserbend",
	shieldEffect = nil,
	FriendlyDamage = true,
	TwoClick = true,
	Upgrades = 2,
	UpgradeList = {"Friendly Immune","+2 Damage"},
	UpgradeCost = { 1, 3 },
	TipImage = {
		Unit = Point(1,3),
		Target = Point(1,1),
		Mountain = Point(1,1),
		Enemy = Point(1,2),
		Enem2 = Point(4,1),
		Enemy3 = Point(3,1),
		Second_Click = Point(2,1),
		CustomPawn = "Nico_SS_Laser_Mech",
	}
}

function Nico_SS_BendLaser:AddLaser(ret,point,direction,forced_end, baseDamage)
	local minDamage = self.MinDamage or 1
	local referenceDamage = baseDamage or self.Damage
	local minLaser = math.max(minDamage, referenceDamage - 2)
	local damage = self.Damage
	local start = point - DIR_VECTORS[direction]
	
	while Board:IsValid(point) do
		local temp_damage = damage
		
		if not self.FriendlyDamage and Board:IsPawnTeam(point, TEAM_PLAYER) then
			temp_damage = DAMAGE_ZERO
		end
		
		local dam = SpaceDamage(point, temp_damage)
		if Board:IsBuilding(dam.loc) or Board:GetTerrain(dam.loc) == TERRAIN_MOUNTAIN then
			if not self.FriendlyDamage then
				dam.iDamage = 0
				dam.iShield = self.Shield
			else
				dam.iDamage = DAMAGE_ZERO
				dam.iShield = 0
			end
		elseif temp_damage <= minLaser then
			AbsorbShield:PreviewAndApply(ret, dam, {ignoreNextDamage = true, shieldEffect = self.shieldEffect })
		end

		if forced_end == point or Board:IsBuilding(point) or Board:GetTerrain(point) == TERRAIN_MOUNTAIN or not Board:IsValid(point + DIR_VECTORS[direction]) then
			ret:AddProjectile(start,dam,self.LaserArt,FULL_DELAY)
			break
		else
			ret:AddDamage(dam)
		end

		damage = damage - 1
		if damage < minDamage then damage = minDamage end
					
		point = point + DIR_VECTORS[direction]	
	end
end

function Nico_SS_BendLaser:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	local direction = GetDirection(p2 - p1)
	if Board:IsTipImage() and self.TipImage.Second_Click and p2 == self.TipImage.Target then
        self:AddLaser(ret, p1 + DIR_VECTORS[direction], direction, p2, self.Damage)
        return ret
    end
	local target = p1 + DIR_VECTORS[direction]
	
	self:AddLaser(ret, target, direction, nil, self.Damage)
	
	return ret
end

function Nico_SS_BendLaser:IsTwoClickException(p1, p2)
	local direction = GetDirection(p2 - p1)
	local target = p1 + DIR_VECTORS[direction]
	
	while Board:IsValid(target) do
		if Board:IsBuilding(target) or Board:GetTerrain(target) == TERRAIN_MOUNTAIN or Board:IsTipImage() then
			return false
		end
		target = target + DIR_VECTORS[direction]
	end
	return true
end

function Nico_SS_BendLaser:TranslateFirstClick(p1, p2)
	local direction = GetDirection(p2 - p1)
	local target = p1 + DIR_VECTORS[direction]
	
	while Board:IsValid(target) do
		if Board:IsBuilding(target) or Board:GetTerrain(target) == TERRAIN_MOUNTAIN then
			return target
		end
		target = target + DIR_VECTORS[direction]
	end
	
	return GetProjectileEnd(p1, p2, PATH_PROJECTILE)  
end

function Nico_SS_BendLaser:GetSecondTargetArea(p1, p2)
	local ret = PointList()
	if Board:IsTipImage() and self.TipImage.Second_Click then
		ret:push_back(self.TipImage.Second_Click)
		return ret
	end
	
	local direction = GetDirection(p2 - p1)
	local laserTarget = p1 + DIR_VECTORS[direction]
	local foundBend = false
	
	while Board:IsValid(laserTarget) do
		if Board:IsBuilding(laserTarget) or Board:GetTerrain(laserTarget) == TERRAIN_MOUNTAIN then
			foundBend = true
			break
		end
		laserTarget = laserTarget + DIR_VECTORS[direction]
	end
	
	if foundBend then
		ret = self:GetTargetArea(laserTarget)
		self:RemoveBackwards(ret, p1, laserTarget)
		self:RemoveForwards(ret, p1, laserTarget) 
	end
	return ret
end

function Nico_SS_BendLaser:GetFinalEffect(p1,p2,p3)
	local ret = self:GetSkillEffect(p1,p2)
	local start_distance = p1:Manhattan(p2)
	local direction = GetDirection(p3-p2)
	local target = p2 + DIR_VECTORS[direction]
	local bonus = 0
	if Board:IsBuilding(p2) or Board:GetTerrain(p2) == TERRAIN_MOUNTAIN then
		bonus = bonus + 1
	end
	local base_damage = self.Damage
	self.Damage = math.max(1, self.Damage - start_distance + bonus)
	self:AddLaser(ret, target, direction, nil, base_damage)
	
	self.Damage = base_damage
	
	ret:AddBounce(p1,2)
	ret:AddBounce(p2,1)
	return ret
end

Nico_SS_BendLaser_A = Nico_SS_BendLaser:new{
	UpgradeDescription = "This weapon won't damage ally units. Shields buildings and mountains.",
	FriendlyDamage = false,
	TipImage = {
		Unit = Point(1,3),
		Target = Point(1,1),
		Mountain = Point(1,1),
		Friendly = Point(2,1),
		Enemy = Point(1,2),
		Enem2 = Point(3,1),
		Enemy3 = Point(4,1),
		Second_Click = Point(2,1),
		CustomPawn = "Nico_SS_Laser_Mech",
	}
}

Nico_SS_BendLaser_B = Nico_SS_BendLaser:new{
	UpgradeDescription = "+2 Starting damage. Absorbent Shields applied by this weapon will flip the unit after they break.",
	shieldEffect = "iFlip",
	Damage = 5,
}

Nico_SS_BendLaser_AB = Nico_SS_BendLaser_A:new{Damage = 5}

Nico_SS_Pullmech = 	Science_Pullmech:new{
	Name = "Conductive Pull",
	Description = "Pull target towards you 1 tile. Removes shields on target and applies them to self, if possible.",
	Class = "Science",
	Icon = "weapons/Nico_SS_Pullmech.png",
	Rarity = 3,
	Sound = "",
	Damage = 0,
	Range = RANGE_PROJECTILE,
	PathSize = INT_MAX,
	Explosion = "",
	Acid = 0,
	Shield = 0,
	Push = 1,--TOOLTIP
	PowerCost = 0,
	LaunchSound = "/weapons/enhanced_tractor",
	ImpactSound = "/impact/generic/tractor_beam",
	Upgrades = 0,
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,0),
		Target = Point(2,0),
		Shield = Point(2,0)
	},
	ZoneTargeting = ZONE_DIR,
	--UpgradeCost = {1,2},
	--UpgradeList = { "Shield Ally",  "Acid Enemy"  }
}
		
function Nico_SS_Pullmech:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	local direction = GetDirection(p2 - p1)
	local pawn = Board:GetPawn(p1)
	local pawnId = pawn and pawn:GetId()
	local selfShield = pawnId and AbsorbShield:getShield(pawnId) or 0
	local target = GetProjectileEnd(p1, p2)
	local damage = SpaceDamage(target, self.Damage, GetDirection(p1 - p2))

	ret:AddProjectile(damage, "effects/shot_SS_Pull", NO_DELAY)

	local temp = p1
	while temp ~= target do
		ret:AddDelay(0.05)
		ret:AddBounce(temp, -1)
		temp = temp + DIR_VECTORS[direction]
	end
	ret:AddDelay(0.1)

	local targetPawn = Board:GetPawn(target)
	local isStructure = Board:IsBuilding(target) or Board:GetTerrain(target) == TERRAIN_MOUNTAIN
	local userShield = SpaceDamage(p1)
	local appliedAbsorb = false

	if targetPawn then
		local targetId = targetPawn:GetId()
		local shieldType, data = AbsorbShield:getShield(targetId)

		if shieldType == 2 or shieldType == 3 then
			AbsorbShield:PreviewAndRemove(ret, damage, true)

			if targetId ~= pawnId and selfShield == 0 and data then
				local options = {
					state = (shieldType == 2) and "partial" or "shielded",
					amount = data.damage or 0,
					shieldEffect = data.effect,
				}
				AbsorbShield:PreviewAndApply(ret, userShield, options)
				appliedAbsorb = true
				if shieldType == 3 then
					ret:AddScript(string.format("Board:Ping(%s, GL_Color(227, 100, 210))", p1:GetString()))
				end
			end
		elseif shieldType == 1 then
			AbsorbShield:PreviewAndRemove(ret, damage, true)
			if targetId ~= pawnId and (selfShield == 0 or selfShield == 2) then
				userShield.iShield = 1
				if Board:IsTipImage() then
					ret:AddScript(string.format("Board:GetPawn(%d):SetShield(false)", targetId))
				end
			end
		end
	elseif isStructure and Board:IsShield(target) then
		local dummy = SpaceDamage(target)
		dummy.sImageMark = "combat/icons/icon_shieldabsorb_glow_rem_full.png"
		ret:AddScript(string.format("Board:SetShield(%s, false)", target:GetString()))
		ret:AddDamage(dummy)
		if selfShield == 0 or selfShield == 2 then
			userShield.iShield = 1
		end
	end

	if not appliedAbsorb then
		ret:AddDamage(userShield)
	end

	return ret
end

Nico_SS_ChargeMech = Brute_Beetle:new{
	Name = "Kinetic Engines",
	Description = "Fly in a line and slam into the target, pushing it and hurting yourself if Shielded.\nApplies a Partial Absorbent Shield on self.",
	Class = "Brute",
	Icon = "weapons/Nico_SS_ChargeMech.png",
	Push = 1,--TOOLTIP HELPER
	Fly = 1,
	Explosion = "",
	Damage = 2,
	SelfDamage = 0,
	Upgrades = 2,
	UpgradeCost = {1,3},
	UpgradeList = {"+1 Damage Each","+2 Damage"},
	TipImage = {
		Unit = Point(2,4),
		Enemy = Point(2,1),
		Target = Point(2,1)
	}
}

function Nico_SS_ChargeMech:GetSkillEffect(p1,p2)
	local ret = SkillEffect()
	local direction = GetDirection(p2 - p1)
	local pathing = PATH_PROJECTILE
	if self.Fly == 0 then pathing = Pawn:GetPathProf() end
	
	local pawnId = nil
	if Board:IsPawnSpace(p1) then pawnId = Board:GetPawn(p1):GetId() end
	local amount = AbsorbShield:IsAbsorbantShield(pawnId) and 1 or 0
	local sDamAmount = self.SelfDamage + amount

	local doDamage = true
	local target = GetProjectileEnd(p1,p2,pathing)
	local distance = p1:Manhattan(target)
	local tipImageDummy = SpaceDamage(target - DIR_VECTORS[direction])--Only for tip images, Duh
	if Board:IsTipImage() then
		AbsorbShield:AddPreview(tipImageDummy)
		ret:AddDamage(tipImageDummy)
		local point = target - DIR_VECTORS[direction]
		ret:AddScript(string.format("Board:Ping(%s, GL_Color(227, 100, 210))", point:GetString()))
		ret:AddScript(string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", point:GetString(), "AbsorbShield_Front_Partial_dummy1.5"))
		ret:AddScript(string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", point:GetString(), "AbsorbShield_Back_Partial_dummy1.5"))
	else
		local dam = SpaceDamage(p1)
		AbsorbShield:PreviewAndApply(ret, dam)
	end

	if not Board:IsBlocked(target,pathing) then
		doDamage = false
		target = target + DIR_VECTORS[direction]
	end
	
	local damage = SpaceDamage(target, self.Damage, direction)
	damage.sAnimation = "ExploAir2"
	damage.sSound = self.ImpactSound
	
	if distance == 1 and doDamage then
		ret:AddMelee(p1,damage, NO_DELAY)
		if sDamAmount > self.SelfDamage and doDamage then ret:AddDamage(SpaceDamage( target - DIR_VECTORS[direction] , sDamAmount)) end
	else
		ret:AddCharge(Board:GetSimplePath(p1, target - DIR_VECTORS[direction]), NO_DELAY)--FULL_DELAY)

		local temp = p1
		while temp ~= target  do
			ret:AddBounce(temp,-3)
			temp = temp + DIR_VECTORS[direction]
			if temp ~= target then
				ret:AddDelay(0.06)
			end
		end
		
		if doDamage then
			ret:AddDamage(damage)
			if sDamAmount > self.SelfDamage then ret:AddDamage(SpaceDamage( target - DIR_VECTORS[direction] , sDamAmount)) end
		end
	
	end

	return ret
end

Nico_SS_ChargeMech_A = Nico_SS_ChargeMech:new{
	UpgradeDescription = "+1 Damage and Self Damage.",
	Damage = 3,
	SelfDamage = 1,
}
Nico_SS_ChargeMech_B = Nico_SS_ChargeMech:new{
	UpgradeDescription = "+2 Damage.",
	Damage = 3,
}
Nico_SS_ChargeMech_AB = Nico_SS_ChargeMech_A:new{
	Damage = 4,
}

Nico_SS_ShieldMech = Science_Shield:new{  
	Name = "Shield Disruptor",
	Description = "Shield mountains and buildings from damage. Applies Partial Absorbent Shields on units.\nConsumes Mech's shield, of any type, instead of a use.",
	Class = "Science",
	Icon = "weapons/Nico_SS_ShieldMech.png",
	Rarity = 1,
	Shield = 1, --TOOLTIP HELP,
	Upgrades = 2,
	UpgradeCost = {2,2},
	LaunchSound = "/weapons/area_shield",
	UpgradeList = { "+1 Use", "+3 Area" },
	Limited = 2,
	WideArea = false,
	TipImage = {
		Unit = Point(2,3),
		Building = Point(2,1),
		Friendly = Point(2,0),
		Target = Point(2,1)
	}
}

function Nico_SS_ShieldMech:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	local direction = GetDirection(p2 - p1)
    local pawn = Board:GetPawn(p1)
	
	local tipImageScripts = {}
	
	local function applyShield(targetPoint)
		local damage = SpaceDamage(targetPoint, 0)
		damage.bHidePath = true
		
		if Board:IsBuilding(targetPoint) or Board:GetTerrain(targetPoint) == TERRAIN_MOUNTAIN then
			damage.iShield = 1
			ret:AddArtillery(damage, "effects/shot_pull_U.png", NO_DELAY)
		elseif Board:IsPawnSpace(targetPoint) then
			ret:AddArtillery(damage, "effects/shot_SS_Pull_U.png", NO_DELAY)
			
			if Board:IsTipImage() then
				AbsorbShield:AddPreview(damage)
				ret:AddDamage(damage)
				
				table.insert(tipImageScripts, string.format("Board:Ping(%s, GL_Color(227, 100, 210))", targetPoint:GetString()))
				table.insert(tipImageScripts, string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", targetPoint:GetString(), "AbsorbShield_Front_Partial_dummy0.7"))
				table.insert(tipImageScripts, string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", targetPoint:GetString(), "AbsorbShield_Back_Partial_dummy0.7"))
			else
				AbsorbShield:PreviewAndApply(ret, damage, {
					state = "partial",
					amount = 0,
					ignoreNextDamage = false
				})
			end
		else
			damage.iShield = 1
			ret:AddArtillery(damage, "effects/shot_SS_Pull_U.png", NO_DELAY)
		end
	end

	applyShield(p2)

	for i = DIR_START, DIR_END do
		local neighborTile = p2 + DIR_VECTORS[i]
		if self.WideArea or i == direction then
			applyShield(neighborTile)
		end
	end

	if Board:IsTipImage() and #tipImageScripts > 0 then
		ret:AddDelay(-1)
		for _, scriptCode in ipairs(tipImageScripts) do
			ret:AddScript(scriptCode)
		end
	end
	
	local weapSlot, weapUses = 0, 0
    if pawn:GetArmedWeapon() then
        for i = 1,2 do
            if pawn:GetArmedWeapon() == pawn:GetWeaponType(i) then
                weapSlot = i
                weapUses = pawn:GetWeaponLimitedRemaining(i)
                break
            end
        end
    end
	
	local userShield, data = AbsorbShield:getShield(Board:GetPawn(p1):GetId())
	local dummyRemove = SpaceDamage(p1)
	if userShield > 0 then
		AbsorbShield:PreviewAndRemove(ret, dummyRemove, true)
		ret:AddScript(
			string.format(
				"Board:GetPawn(%s):SetWeaponLimitedRemaining(%s,%s)",
				pawn:GetId(),weapSlot,weapUses
			)
		)
	end

	return ret
end

Nico_SS_ShieldMech_A = Nico_SS_ShieldMech:new{
	UpgradeDescription = "Increases uses per battle by 1.",
	Limited = 3,
}
Nico_SS_ShieldMech_B = Nico_SS_ShieldMech:new{
	WideArea = true,
	UpgradeDescription = "Shields 3 additional tiles.",
}
Nico_SS_ShieldMech_AB = Nico_SS_ShieldMech_A:new{
	WideArea = true
}