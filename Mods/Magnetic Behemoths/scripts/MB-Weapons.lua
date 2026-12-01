
local path = mod_loader.mods[modApi.currentMod].scriptPath
local previewer = require(path .."libs/weaponPreview")

local path = mod_loader.mods[modApi.currentMod].resourcePath

local files = {
	"Nico_icon_swap_fire_glowA",
	"Nico_icon_swap_fire_glowB",
	"Nico_icon_swap_fire_off_glowA",
	"Nico_icon_swap_fire_off_glowB",
}
for _, file in ipairs(files) do
	modApi:appendAsset("img/combat/icons/".. file..".png", path.. "img/combat/icons/" .. file..".png")
	Location["combat/icons/"..file..".png"] = Point(-10,9)
	modApi:appendAsset("img/combat/icons/".. file.."_d.png", path.. "img/combat/icons/" .. file..".png")
	Location["combat/icons/"..file.."_d.png"] = Point(-22,9)
end
	--magnet icon
		modApi:appendAsset("img/combat/icons/nico_icon_magnet_glow.png", path.. "img/combat/icons/nico_icon_magnet_glow.png")
		Location["combat/icons/nico_icon_magnet_glow.png"] = Point(-10,9)
		modApi:appendAsset("img/combat/icons/nico_icon_magnet_glow_d.png", path.. "img/combat/icons/nico_icon_magnet_glow.png")
		Location["combat/icons/nico_icon_magnet_glow_d.png"] = Point(-28,10)
		modApi:appendAsset("img/combat/icons/nico_icon_magnet_off.png", path.. "img/combat/icons/nico_icon_magnet_off.png")
		Location["combat/icons/nico_icon_magnet_off.png"] = Point(-28,10)
		modApi:copyAsset("img/combat/icons/icon_fire_immune_glow.png", "img/combat/icons/Nico_icon_fire_immune_glow.png")
		Location["combat/icons/Nico_icon_fire_immune_glow.png"] = Point(-10,8)
	--animation for magnetizing a unit
		modApi:appendAsset("img/effects/Nico_magflare1.png",path.."img/effects/Nico_magflare1.png")
		ANIMS.Nico_magflare = Animation:new{
			Image = "effects/Nico_magflare1.png",
			PosX = -42,
			PosY = -8,
			Time = 0.03,
			NumFrames = 9,
		}
	--magnetic icon's animation
		modApi:appendAsset("img/combat/icons/nico_icon_magnet_glowAnim.png",path.."img/combat/icons/nico_icon_magnet_glowAnim.png")
		Location["combat/icons/nico_icon_magnet_glowAnim.png"] = Point(-22,10)

		ANIMS.Nico_magnetic_icon = Animation:new{
			Image = "combat/icons/nico_icon_magnet_glowAnim.png",
			PosX = -28,
			PosY = 10,
			Time = 0.15,
			Loop = true,
			NumFrames = 4,
		}
	--magnetic fire icon's animation
		modApi:appendAsset("img/combat/icons/nico_icon_magnet_fire_glowAnim.png",path.."img/combat/icons/nico_icon_magnet_fire_glowAnim.png")
		Location["combat/icons/nico_icon_magnet_fire_glowAnim.png"] = Point(-22,10)

		ANIMS.Nico_magnetic_fire_icon = ANIMS.Nico_magnetic_icon:new{
			Image = "combat/icons/nico_icon_magnet_fire_glowAnim.png",}
	--dummy magnet anim
	
		ANIMS.Nico_magnetic_dummy_icon = ANIMS.Nico_magnetic_icon:new{
			Image = "combat/icons/nico_icon_magnet_glow_d.png",
			NumFrames = 1,}
		ANIMS.Nico_magnetic_dummy_tip = ANIMS.Nico_magnetic_dummy_icon:new{Loop = false, Time = 2}
		ANIMS.Nico_demagnetic_dummy_icon = ANIMS.Nico_magnetic_dummy_icon:new{
			Image = "combat/icons/nico_icon_magnet_off.png",}

local function IsMagnetic(point)
	if not Board:IsPawnSpace(point) then return false end

	if not Board:IsTipImage() then
		if GAME then
			GAME.tosx_PosPolarities = GAME.tosx_PosPolarities or {}
			if GAME.tosx_PosPolarities[Board:GetPawn(point):GetId()] then return true end
		end
	else
		if Board:GetPawn(point):GetType() == "Scorpion1" then return true end
	end
	
	return false
end

local function ShowPolarities()
	local allpawns = extract_table(Board:GetPawns(TEAM_ANY))
	for i,id in pairs(allpawns) do
		local point = Board:GetPawnSpace(id)
		if IsMagnetic(point) then
            if Board:GetPawn(point):IsFire() then
			    previewer:AddAnimation(point, "Nico_magnetic_fire_icon")
            else
    			previewer:AddAnimation(point, "Nico_magnetic_icon")
            end
		end
	end
end

Nico_Mag_Flamethrower = Prime_Flamethrower:new{
    Name = "Magnetitanite Flame Thrower",
    Description = "Push target tile and light tiles on Fire, Magnetizes targets. Damage units already on Fire, Magnetized or not.\nLights all magnetized units on fire within a radius of Range + 1.\nIf magnetized, increases range by 1, but loses magnetism and fire.", 
	Class = "Prime",
	Icon = "weapons/Nico_Mag_Flamethrower.png",
	Rarity = 3,
	Range = 1,
	PathSize = 1,
	TwoClick = true,
	Damage = 2,
	FireDamage = 2,
	MagnetDamage = 0,
	Push = 1,
	Upgrades = 2,
	UpgradeList = { "+1 Range",  "+1 Range and Damage"  },
	UpgradeCost = { 1 , 3 },
	LaunchSound = "/weapons/flamethrower",
	CustomTipImage = "Nico_Mag_Flamethrower_Tip"
}

function Nico_Mag_Flamethrower:GetTargetArea(point)
	local ret = PointList()
	local addRange = 0
	if IsMagnetic(point) then addRange = 1 end
	for i = DIR_START, DIR_END do
		for k = 1, self.PathSize + addRange do
			local curr = DIR_VECTORS[i]*k + point
			ret:push_back(curr)
			if not Board:IsValid(curr) then
				break
			end
		end
	end
	ShowPolarities()
	return ret
end
local function TipImageCheck(point1,point2,point3)
	if Board:IsTipImage() then
		if point1 and point2 then
			if point3 then
				return point1 == point3 or point2 == point3
			end
		end
		if point1 and point2 then
            return point1 == point2
        end
	end
	return false
end
function Nico_Mag_Flamethrower:GetSkillEffect(p1, p2)
    local ret = SkillEffect()
    local direction = GetDirection(p2 - p1)
    local distance = p1:Manhattan(p2)
    local selfMag = IsMagnetic(p1)
    local pathTiles = {}

    for i = 1, distance do
        local curr = p1 + DIR_VECTORS[direction] * i
        pathTiles[curr:GetString()] = true
        
        local isPawn = Board:IsPawnSpace(curr)
        local magnetic = IsMagnetic(curr)
        local magthis = false
        
        if isPawn and not magnetic then 
            magthis = Board:GetPawn(curr):GetId() 
        end
        
        local exploding = isPawn and Board:GetPawn(curr):IsFire()
        local push = (i == distance) and direction * self.Push or DIR_NONE
        
        local damage = SpaceDamage(curr, 0, push)
        
		if exploding then
            damage.iDamage = damage.iDamage + self.FireDamage
            damage.sAnimation = "ExploAir1"
		end
		
        if self.MagnetDamage>0 and (magnetic or TipImageCheck(self.TipImage.Enemy,curr)) then
            damage.iDamage = damage.iDamage + self.MagnetDamage
        end
        
        if magthis then damage.sImageMark = "combat/icons/nico_icon_magnet_glow_d.png" end
        damage.iFire = EFFECT_CREATE
        
        if i == distance then     
            damage.sAnimation = "flamethrower"..distance.."_"..direction 
        end
        
        if magthis then
            if not Board:IsTipImage() then
                local turn = IsTestMechScenario() and 1 or Game:GetTurnCount()
                ret:AddScript("GAME.tosx_PosPolarities["..magthis.."] = "..turn)
            end
            
            local damage2 = SpaceDamage(curr, 0)
            damage2.sAnimation = "Nico_magflare"
            damage2.bHide = true
            ret:AddDelay(0.2)
            ret:AddDamage(damage2)
        end
        
        ret:AddDamage(damage)
    end

    local board_size = Board:GetSize()
    for i = 0, board_size.x - 1 do
        for j = 0, board_size.y - 1 do
            local curr = Point(i, j)
            local magDamage = SpaceDamage(curr)
            magDamage.sAnimation = "Nico_magflare"
            if curr ~= p1 and not pathTiles[curr:GetString()] and p1:Manhattan(curr) <= (1+self.Range) then
                if IsMagnetic(curr) or 
				(TipImageCheck(self.TipImage.Enemy2,self.TipImage.Enemy3,curr)) then
					magDamage.iDamage = self.MagnetDamage
                    if Board:GetPawn(curr):IsFire() or TipImageCheck(self.TipImage.Fire3,curr) then
                        magDamage.iDamage = magDamage.iDamage + self.FireDamage/2
						magDamage.sScript = string.format("Board:AddAnimation(%s, 'ExploAir1', NO_DELAY)", magDamage.loc:GetString())
                    else
                        magDamage.iFire = EFFECT_CREATE
                    end
            		ret:AddDamage(magDamage)
                end
			elseif selfMag and distance > self.Range and curr == p1 then
        		ret:AddScript("GAME.tosx_PosPolarities["..Board:GetPawn(p1):GetId().."] = nil") -- Remove Self from magnetic list
				ret:AddScript("Board:AddAlert("..p1:GetString()..",\"Magnetism Lost\")")
                magDamage.iFire = EFFECT_REMOVE
				magDamage.sImageMark = "combat/icons/Nico_icon_fire_immune_glow.png"
				previewer:AddAnimation(p1, "Nico_demagnetic_dummy_icon")
            	ret:AddDamage(magDamage)
            end
        end
    end
    return ret
end

function Nico_Mag_Flamethrower:GetSecondTargetArea(p1,p2)
	local ret = PointList()
	targets = extract_table(general_DiamondTarget(p1, self.PathSize+1))
    for k = 1, #targets do
		if targets[k] ~= p1 then
			ret:push_back(targets[k])
		end
	end

	return ret
end

function Nico_Mag_Flamethrower:IsTwoClickException(p1,p2)
	return not Board:IsTipImage()
end

Nico_Mag_Flamethrower_A = Nico_Mag_Flamethrower:new{
    UpgradeDescription = "Extends flamethrower range by 1 tile, and the radius for Magnetized units.",
	PathSize = 2, 
	Range = 2,
	CustomTipImage = "Nico_Mag_Flamethrower_Tip_A"
}
Nico_Mag_Flamethrower_B = Nico_Mag_Flamethrower_A:new{MagnetDamage = 1,
    UpgradeDescription = "Extends flamethrower range by 1 tile, and the radius for Magnetized units, increases Damage to Magnetized units attacked directly by 1, stacks with Damage to units on Fire.",
	CustomTipImage = "Nico_Mag_Flamethrower_Tip_B",}
Nico_Mag_Flamethrower_AB = Nico_Mag_Flamethrower_B:new{
	MagnetDamage = 1,
	PathSize = 3, 
	Range = 3,
	CustomTipImage = "Nico_Mag_Flamethrower_Tip_AB"
}
Nico_Mag_Flamethrower_Tip = Nico_Mag_Flamethrower:new{TwoClick = false,
	TipImage = {
		Unit = Point(2,2),
		Enemy = Point(2,1),
		Enemy2 = Point(0,2),
		Enemy3 = Point(3,3),
		Fire3 = Point(3,3),
		Target = Point(2,1),
	}
}
Nico_Mag_Flamethrower_Tip_A = Nico_Mag_Flamethrower_A:new{TwoClick = false,
	TipImage = {
		Unit = Point(2,2),
		Enemy = Point(2,1),
		Enemy2 = Point(0,2),
		Enemy3 = Point(3,3),
		Fire3 = Point(3,3),
		Target = Point(2,0),
	}
}
Nico_Mag_Flamethrower_Tip_B = Nico_Mag_Flamethrower_B:new{TwoClick = false,
	TipImage = {
		Unit = Point(2,2),
		Enemy = Point(2,1),
		Enemy2 = Point(0,2),
		Enemy3 = Point(3,3),
		Fire3 = Point(3,3),
		Target = Point(2,0),
	}
}
Nico_Mag_Flamethrower_Tip_AB = Nico_Mag_Flamethrower_AB:new{TwoClick = false,
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,1),
		Enemy2 = Point(0,2),
		Enemy3 = Point(3,3),
		Fire3 = Point(3,3),
		Target = Point(2,0),
	}
}

Nico_Mag_Ignite = Ranged_Ignite:new{
    Name = "Polar Artillery",
    Description = "Light the target on fire and magnetize it; pushes adjacent tiles and flips magnetized units. If user is magnetized, also magnetizes tiles lateral to the target, but loses fire and magnetism.",
	Class = "Ranged",
	Icon = "weapons/Nico_Mag_Ignite.png",
	Rarity = 3,
	UpShot = "effects/shotup_ignite_fireball.png",
	BuildingDamage = true,
	PowerCost = 0, --AE Change
	Damage = 0,
	Backhit = 0,
	BounceAmount = 1,
	Upgrades = 2,
	UpgradeCost = {1,3},
	UpgradeList = { "Backburn", "+2 Damage"  },
	LaunchSound = "/weapons/fireball",
	ImpactSound = "/props/fire_damage",
	TipImage = {
		Unit = Point(3,3),
		Enemy = Point(3,1),
		Enemy2 = Point(4,1),
		Enemy3 = Point(1,3),
		Target = Point(3,1),
		Second_Origin = Point(3,3),
		Second_Target = Point(1,3),
		Building = Point(1,2),
		Queued3 = Point(1,2),
	}
}
local function flipFireIcon(point,damage)
	damage = damage or 0
	local pawn = false
	local icon = ""
	local suffix = (damage > 0 and damage ~= DAMAGE_DEATH and damage ~= DAMAGE_ZERO) and "_d" or ""
	if Board:IsPawnSpace(point) then pawn = Board:GetPawn(point) end
	if (not Board:IsTerrain(point,TERRAIN_WATER) and pawn)
	or (Board:IsTerrain(point,TERRAIN_WATER) and pawn:IsFlying()) then
		icon = "combat/icons/Nico_icon_swap_fire_glowA"..suffix..".png"
	elseif not Board:IsTerrain(point,TERRAIN_WATER) and not (pawn or pawn:IsQueued()) then
		icon = "combat/icons/Nico_icon_swap_fire_off_glowB"..suffix..".png"
	elseif Board:IsTerrain(point,TERRAIN_WATER) and not pawn then
		icon = "combat/icons/Nico_icon_swap_fire_off_glowA"..suffix..".png"
	else
		icon = "combat/icons/Nico_icon_swap_fire_off_glowB"..suffix..".png"
	end
	return icon
end

function Nico_Mag_Ignite:GetTargetArea(point)
	local ret = PointList()
	
	for dir = DIR_START, DIR_END do
		for i = 2, self.ArtillerySize do
			local curr = Point(point + DIR_VECTORS[dir] * i)
			if not Board:IsValid(curr) then
				break
			end
			
			if not self.OnlyEmpty or not Board:IsBlocked(curr,PATH_GROUND) then
				ret:push_back(curr)
			end

		end
	end
	ShowPolarities()
	return ret
end
function Nico_Mag_Ignite:GetSkillEffect(p1,p2)
	local ret = SkillEffect()
	local direction = GetDirection(p1 - p2)
	local magthis = {false,false,false}
	local magSelf = IsMagnetic(p1)
	
	ret:AddBounce(p1, 1)
	if self.Backhit == 1 then
		local back = SpaceDamage(p1 + DIR_VECTORS[direction], 0)
		back.iFire = 1
		ret:AddDamage(back)
	end
	
	local damage = SpaceDamage(p2,self.Damage)
	if Board:IsPawnSpace(damage.loc) then
		if IsMagnetic(damage.loc) or TipImageCheck(damage.loc,self.TipImage.Enemy3) then
			damage.iPush = DIR_FLIP
			damage.sImageMark = flipFireIcon(damage.loc,damage.iDamage)
		else
			magthis[1] = Board:GetPawn(p2):GetId()
			damage.sImageMark = "combat/icons/nico_icon_magnet_glow_d.png"
		end
	end
	damage.sAnimation = "ExploArt2"
	damage.iFire = 1
	ret:AddArtillery(damage, self.UpShot)
	local directionS = {direction + 1, direction - 1}
	for dir = DIR_START, DIR_END do
		damage = SpaceDamage(p2 + DIR_VECTORS[dir], 0)
		for i = 2, 3 do
			if magSelf and damage.loc == p2 + DIR_VECTORS[(directionS[i-1])% 4] then
				if not magthis[i] then
					if Board:IsPawnSpace(damage.loc) then
						magthis[i] = Board:GetPawn(damage.loc):GetId()
						damage.sScript = string.format("Board:AddAnimation(%s,\"Nico_magflare\", %s)",damage.loc:GetString(),ANIM_DELAY)
					end
					damage.sImageMark = "combat/icons/nico_icon_magnet_glow.png"
				end
			end
		end
		damage.iPush = dir
		damage.sAnimation = "airpush_"..dir
		ret:AddDamage(damage)
	end
	ret:AddBounce(p2, self.BounceAmount)
	
	local damage3 = SpaceDamage(p2,0)
	damage3.sAnimation = "Nico_magflare"
	damage3.bHide = true
	ret:AddDamage(damage3)
	
	for i = 1, 3 do
		if magthis[i] and not Board:IsTipImage() then
			local turn = IsTestMechScenario() and 1 or Game:GetTurnCount()
			ret:AddScript("GAME.tosx_PosPolarities["..magthis[i].."] = "..turn) -- Add to magnetic list
		end
	end
	if magSelf
	and (magthis[2] and not GAME.tosx_PosPolarities[magthis[2]]
	or magthis[3] and not GAME.tosx_PosPolarities[magthis[3]]) then
		local selfDamage = SpaceDamage(p1)
        ret:AddScript("GAME.tosx_PosPolarities["..Board:GetPawn(p1):GetId().."] = nil") -- Remove Self from magnetic list
		ret:AddScript("Board:AddAlert("..p1:GetString()..",\"Magnetism Lost\")")
        selfDamage.iFire = EFFECT_REMOVE
		selfDamage.sAnimation = ""
		selfDamage.sScript = string.format("Board:AddAnimation(%s,\"Nico_magflare\", %s)",selfDamage.loc:GetString(),ANIM_REVERSE + ANIM_DELAY)
		selfDamage.sImageMark = "combat/icons/Nico_icon_fire_immune_glow.png"
		previewer:AddAnimation(p1, "Nico_demagnetic_dummy_icon")
    	ret:AddDamage(selfDamage)
	end

	return ret
end

Nico_Mag_Ignite_A = Nico_Mag_Ignite:new{
    UpgradeDescription = "Light the tile behind the Mech on Fire.",
	Backhit = 1,}

Nico_Mag_Ignite_B = Nico_Mag_Ignite:new{
    UpgradeDescription = "Adds 2 damage to targeted tiles.",
	Damage = 2,
	BounceAmount = 2,
}	
Nico_Mag_Ignite_AB = Nico_Mag_Ignite_B:new{Backhit = 1}

Nico_Mag_Swap = Science_Swap:new{
    Name = "Field Teleporter",
    Description = "Swap places with a nearby unit and magnetize it. Swaps all other magnetized units in the same direction. If user is magnetized, +1 range but loses magnetism and fire.\nCannot target magnetized units.",
	Class = "Science",
	Icon = "weapons/Nico_Mag_Swap.png",
	Rarity = 1,
	Explosion = "",
	Range = 1,
	Damage = 0,
	PowerCost = 0,
	Upgrades = 2,
	UpgradeList = { "+1 Range",  "+2 Range"  },
	UpgradeCost = { 1 , 2 },
	LaunchSound = "/weapons/swap",
	TipImage = {
		Unit = Point(2,2),
		Enemy = Point(2,1),
		Target = Point(2,1),
		Enemy2 = Point(0,2),
		Enemy3 = Point(0,1),
		Fire = Point(0,1)
	}	
}

function Nico_Mag_Swap:GetTargetArea(point)
	local ret = PointList()
	local addRange = 0
	if IsMagnetic(point) then addRange = 1 end
	for dir = DIR_START, DIR_END do
		for range = 1, self.Range+addRange do
			local curr = point + DIR_VECTORS[dir]*range
			if (Board:IsPawnSpace(curr) and not Board:GetPawn(curr):IsGuarding() and not IsMagnetic(curr))
				or not Board:IsBlocked(curr, PATH_FLYER) then
				ret:push_back(curr)
			end
		end
	end
	ShowPolarities()
	return ret
end

local function stableCheck(point,magCheck)
	if not Board:IsPawnSpace(point) then return end
	local magCheck = magCheck or false
	local stable = Board:GetPawn(point):IsGuarding()
	return stable == false and IsMagnetic(point)
end

function Nico_Mag_Swap:GetSkillEffect(p1, p2)
	local ret = SkillEffect()
	local magthis = false
	local delay = Board:IsPawnSpace(p2) and 0 or FULL_DELAY
	local direction = GetDirection(p2 - p1)
	local selfMag = IsMagnetic(p1)
	local manhattan = p1:Manhattan(p2)
	if selfMag and manhattan > self.Range then
        ret:AddScript("GAME.tosx_PosPolarities["..Board:GetPawn(p1):GetId().."] = nil") -- Remove Self from magnetic list
		ret:AddScript("Board:AddAlert("..p2:GetString()..",\"Magnetism Lost\")")
		ret:AddScript("Board:SetFire("..Board:GetPawn(p1):GetId()..",false)")
		if delay ~= FULL_DELAY then
			ret:AddScript("Board:SetFire("..Board:GetPawn(p2):GetId()..",false)")
		end
		previewer:AddAnimation(p2, "Nico_demagnetic_dummy_icon")
	end
	ret:AddTeleport(p1,p2, delay)

	if delay ~= FULL_DELAY then
		previewer:AddAnimation(p1, "Nico_magnetic_dummy_icon")
		magthis = Board:GetPawn(p2):GetId()
		ret:AddTeleport(p2,p1, FULL_DELAY)
        if magthis then
            if not Board:IsTipImage() then
                local turn = IsTestMechScenario() and 1 or Game:GetTurnCount()
                ret:AddScript("GAME.tosx_PosPolarities["..magthis.."] = "..turn) -- Add to magnetic list
            end
            
            -- Add magnetic animation
            local damage2 = SpaceDamage(p1,0)
            damage2.sAnimation = "Nico_magflare"
            damage2.bHide = true
            ret:AddDelay(0.2)
            ret:AddDamage(damage2)
        end
	end
	
	if magthis and not Board:IsTipImage() then
		local turn = IsTestMechScenario() and 1 or Game:GetTurnCount()
		ret:AddScript("GAME.tosx_PosPolarities["..magthis.."] = "..turn) -- Add to magnetic list
	end
	local board_size = Board:GetSize()
	for i = 0, board_size.x - 1 do
		for j = 0, board_size.y - 1 do
			local curr = Point(i, j)
            if direction == DIR_RIGHT then
                point = Point(7 - j, i)
            elseif direction == DIR_UP then
                point = Point(i,j)
            elseif direction == DIR_DOWN then
                point = Point(i,7-j)
            end
			
			local isTipTarget = Board:IsTipImage() and TipImageCheck(curr, self.TipImage.Enemy2)
			local isMagneticPawn = not Board:IsTipImage() and IsMagnetic(curr) and curr ~= p1 and curr ~= p2
			local GuardIcon = SpaceDamage(curr)
			GuardIcon.sImageMark = "combat/icons/icon_guard_glow.png"
			if Board:IsPawnSpace(curr) and Board:GetPawn(curr):IsGuarding() then
				ret:AddDamage(GuardIcon)
			end
			if isTipTarget or (isMagneticPawn and not Board:GetPawn(curr):IsGuarding()) then
				local currTarget = curr + DIR_VECTORS[direction] * manhattan
				local isMagneticTarget = not Board:IsTipImage() and IsMagnetic(currTarget)
				and currTarget ~= p1 and currTarget ~= p2
				if Board:IsValid(currTarget) then
					if Board:IsPawnSpace(currTarget) and not isMagneticTarget and not Board:GetPawn(currTarget):IsGuarding() then
						ret:AddTeleport(curr, currTarget, 0)
						ret:AddTeleport(currTarget, curr, FULL_DELAY)
					elseif not Board:IsBlocked(currTarget, PATH_FLYER) then
						ret:AddTeleport(curr, currTarget, FULL_DELAY)
					end
				end
			end
		end
	end
	return ret
end

Nico_Mag_Swap_A = Nico_Mag_Swap:new{
    UpgradeDescription = "Extends range of the swap by 1 tile.",
	Range = 2,
	TipImage = {
		Unit = Point(2,2),
		Enemy = Point(2,0),
		Target = Point(2,0),
		Enemy2 = Point(0,2),
		Enemy3 = Point(0,0),
		Fire = Point(0,0),
	}
}

Nico_Mag_Swap_B = Nico_Mag_Swap:new{
    UpgradeDescription = "Extends range of the swap by 2 tiles.",
	Range = 3,
	TipImage = {
		Unit = Point(2,3),
		Enemy = Point(2,0),
		Target = Point(2,0),
		Enemy2 = Point(0,3),
		Enemy3 = Point(0,0),
		Fire = Point(0,0),
	}
}

Nico_Mag_Swap_AB = Nico_Mag_Swap:new{
	Range = 4,
	TipImage = {
		Unit = Point(3,3),
		Enemy = Point(3,0),
		Target = Point(3,0),
		Enemy2 = Point(1,3),
		Enemy3 = Point(1,0),
		Fire = Point(1,0),
	}
}

Nico_Mag_Passive = PassiveSkill:new {
	Name = "Magnetitanite Shielding",
	Description = "Units set on fire are magnetized. Magnetized Mechs lose fire when set on fire again, or before fire damage occurs.",
	Passive = "Nico_Passive_MagEffect",
	Icon = "weapons/Nico_Mag_Passive.png",
	UpgradeList = {"Improved Alloy"},
	Upgrades = 1,
	UpgradeCost = {2},
	PowerCost = 1,
	TipImage = {
		Unit = Point(2,0),
		Fire1 = Point(2,2),
		Fire2 = Point(2,0),
		Enemy1 = Point(1,2),
		Enemy2 = Point(3,2),
	}
}
modApi:addWeaponDrop("Nico_Mag_Passive")
Nico_Mag_Passive_A = Nico_Mag_Passive:new{
	UpgradeDescription = "Magnetized Mechs get Healed a third of their Health on top of losing Fire, spreads Fire to adjacent Magnetized Vek.",
	Passive = "Nico_Passive_MagEffect_A",
}

function Nico_Mag_Passive:GetSkillEffect(p1,p2)
	local ret = SkillEffect()
	if Board:IsTipImage() then
        Board:AddAnimation(self.TipImage.Fire2, "Nico_magflare", ANIM_DELAY)
        Board:AddAnimation(self.TipImage.Fire2, "Nico_magnetic_dummy_tip", 1)
		ret:AddMove(Board:GetPath(self.TipImage.Fire2,self.TipImage.Fire1, Pawn:GetPathProf()), FULL_DELAY)
		local damage = SpaceDamage(self.TipImage.Fire1,0)
        damage.iFire = EFFECT_REMOVE
        damage.sScript = string.format("Board:AddAnimation(%s,\"Nico_magflare\", %s)",self.TipImage.Fire1:GetString(),ANIM_REVERSE + ANIM_DELAY)
		damage.sScript = damage.sScript.." Board:AddAlert("..self.TipImage.Fire1:GetString()..",\"Fire Removed\")"
		ret:AddBounce(damage.loc,-1)
		if IsPassiveSkill("Nico_Passive_MagEffect_A") then
			damage.iDamage = -1
            local fireDamage = SpaceDamage(self.TipImage.Enemy2, 0)
            fireDamage.iFire = EFFECT_CREATE
			fireDamage.sAnimation = "Nico_magflare"
			ret:AddDamage(fireDamage)
        	Board:AddAnimation(self.TipImage.Enemy2, "Nico_magnetic_dummy_tip", ANIM_DELAY)
		end
        ret:AddDamage(damage)
	end
	return ret
end

local function MagnetFirePassive(mission, pawn, isFire)
	if not (GAME and GAME.tosx_PosPolarities and mission and pawn and isFire and
	(IsPassiveSkill("Nico_Passive_MagEffect") or IsPassiveSkill("Nico_Passive_MagEffect_A"))) then
		return
	end
	local id = pawn:GetId()
	local space = pawn:GetSpace()
	
    if not GAME.tosx_PosPolarities[id] then
        GAME.tosx_PosPolarities[id] = -Game:GetTurnCount()
        Board:AddAnimation(space, "Nico_magflare", ANIM_DELAY)
	elseif GAME.tosx_PosPolarities[id] and pawn:GetTeam() == TEAM_PLAYER and pawn:IsMech() then
		local effect = SkillEffect()
        local damage = SpaceDamage(space,0)
		if IsPassiveSkill("Nico_Passive_MagEffect_A") then
            damage.iDamage = -math.max(math.floor(pawn:GetMaxHealth()/3),1) -- Heal the Mech
            for dir = DIR_START, DIR_END do
                local adj = space + DIR_VECTORS[dir]
                if Board:IsValid(adj) and IsMagnetic(adj) and Board:GetPawnTeam(adj) == TEAM_ENEMY then
                	local fireDamage = SpaceDamage(adj, 0)
                    fireDamage.iFire = EFFECT_CREATE
					fireDamage.sAnimation = "Nico_magflare"
        			effect:AddDamage(fireDamage)
                end
			end
		end
        damage.iFire = EFFECT_REMOVE
        damage.sAnimation = "Nico_magflare"
        damage.sScript = string.format("Board:AddAnimation(%s,\"Nico_magflare\", %s)",space:GetString(),ANIM_REVERSE + ANIM_DELAY)
		damage.sScript = damage.sScript.." Board:AddAlert("..damage.loc:GetString()..",\"Fire Removed\")"
		effect:AddBounce(damage.loc,-1)
        effect:AddDamage(damage)
		Board:AddEffect(effect)
    end
end

local function MagnetFireCleanup(mission, forceExecute)
    if not (GAME and GAME.tosx_PosPolarities and mission) then return end
    
    GAME.Nico_CleanedMechs = GAME.Nico_CleanedMechs or {}

    if forceExecute or (Game:GetTeamTurn() == TEAM_ENEMY) then
        local hasA = IsPassiveSkill("Nico_Passive_MagEffect_A")
        
        for i = 0, 2 do 
            local pawn = Board:GetPawn(i)
            if pawn then
                local id = pawn:GetId()
                local space = pawn:GetSpace()
                
                if GAME.tosx_PosPolarities[id] and pawn:IsFire() and not GAME.Nico_CleanedMechs[id] then
                    GAME.Nico_CleanedMechs[id] = true
                    
                    local effect = SkillEffect()
                    local damage = SpaceDamage(space, 0)
                    damage.iFire = EFFECT_REMOVE 
        			damage.sScript = string.format("Board:AddAnimation(%s,\"Nico_magflare\", %s)",space:GetString(),ANIM_REVERSE + ANIM_DELAY)
                    
                    if hasA then
                        damage.iDamage = -math.max(math.floor(pawn:GetMaxHealth()/3),1)
                        for dir = DIR_START, DIR_END do
                            local adj = space + DIR_VECTORS[dir]
                            if Board:IsValid(adj) and IsMagnetic(adj) and Board:GetPawnTeam(adj) == TEAM_ENEMY then
                                local fireDamage = SpaceDamage(adj, 0)
                                fireDamage.iFire = EFFECT_CREATE
								fireDamage.sAnimation = "Nico_magflare"
                                effect:AddDamage(fireDamage)
                            end
                        end
                    end
                    
                    damage.sScript = damage.sScript.." Board:AddAlert("..damage.loc:GetString()..",\"Fire Removed\")"
					effect:AddBounce(damage.loc,-1)
                    effect:AddDamage(damage)
                    Board:AddEffect(effect)
                end
            end
        end
    end
end
--this section detects the event that triggers when End Turn is pressed
EXCL = {"GetAmbience", "GetBonusStatus", "BaseUpdate", "UpdateMission", "GetCustomTile", "GetDamage", "GetTurnLimit", "BaseObjectives", "UpdateObjectives",} 

for i,v in pairs(Mission) do 
    if type(v) == 'function' then 
        local oldfn = v 
        Mission[i] = function(...)
			if not list_contains(_G["EXCL"], i) then
				if i == "IsEnvironmentEffect" then
					MagnetFireCleanup(GetCurrentMission(), true)
				end
            end
            return oldfn(...) 
        end
    end
end

local function RemPolarityALL(mission)
    if not GAME then return end
	GAME.tosx_PosPolarities = nil
end

local function EVENT_onModsLoaded()
	modApi:addTestMechEnteredHook(RemPolarityALL)
	modApi:addMissionStartHook(RemPolarityALL)
	modApi:addMissionNextPhaseCreatedHook(RemPolarityALL)

    modapiext:addPawnIsFireHook(MagnetFirePassive)
	--modApi:addMissionUpdateHook(MagnetFirePassive)
    
	modApi:addMissionUpdateHook(MagnetFireCleanup)
	modApi:addNextTurnHook(function(mission)
		if Game:GetTeamTurn() == TEAM_PLAYER then
			GAME.Nico_CleanedMechs = {}
		end
	end)
    modapiext:addPawnUndoMoveHook(function(mission, pawn, undonePosition)
        if not (GAME and GAME.tosx_PosPolarities) then return end
        local id = pawn:GetId()
        local currentSpace = pawn:GetSpace()
        
        if GAME.tosx_PosPolarities[id] and
		(GAME.tosx_PosPolarities[id] < 0
		or GAME.tosx_PosPolarities[id] == -Game:GetTurnCount()) then
            if not Board:IsFire(currentSpace) and Board:IsFire(undonePosition) then
                GAME.tosx_PosPolarities[id] = nil
            end
        end
    end)
end

modApi.events.onModsLoaded:subscribe(EVENT_onModsLoaded)