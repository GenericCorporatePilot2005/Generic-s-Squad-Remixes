-- absorbShield.lua
local AbsorbShield = {}
AbsorbShield.events = AbsorbShield.events or {}
AbsorbShield.events.onPawnIsAbsorbShielded = Event()
local processedUnits = {} --THIS IS USED FOR onPawnIsAbsorbShielded
local currentHoveredShieldPawnId = nil

-- Pathing
	local scriptPath = mod_loader.mods[modApi.currentMod].scriptPath
	local path = scriptPath.."libs/absorbShield/"
	local imagePath = path.."img/"
	local readPath = imagePath.."combat/"
	local iconPath = readPath.."icons/"

-- Dependencies
	local CustomAnim = require(scriptPath.."libs/customAnim")
	local trait = require(scriptPath.."libs/trait")
	local previewer = require(scriptPath.."libs/weaponPreview")
	require(path .."absorbShieldAssets")
	local suppressDialog = require(scriptPath .."libs/suppressDialog")

--Trait Logic (Second is deprecated, check absorbShieldIcon.lua)
	trait:add({
		func = function(self, pawn, loc)
			local shieldType = AbsorbShield:getShield(pawn:GetId())
			return shieldType == 2
		end,
		icon = iconPath.."icon_shieldabsorbpartial.png",
		--icon_glow = iconPath.."icon_shieldabsorbpartial_glow.png",
		--icon_offset = Point(-13.4, 7),
		desc = {
			"Partial A. Shield",
			"Attack to fully activate, regardless of damage. Does not block damage or effects, but stores damage done.\nOverwritten by normal Energy Shields."
		}
	})--[[
	trait:add({
		func = function(self, pawn, loc)
			local shieldType = AbsorbShield:getShield(pawn:GetId())
			return shieldType == 3
		end,
		icon = iconPath.."icon_shieldabsorb.png",
		--icon_glow = iconPath.."icon_shieldabsorb_glow.png",
		icon_offset = Point(-13.4, 7),
		desc = {
			"Absorbent Shield",
			"Blocks damage and negative effects. When removed, deals its stored damage to this unit. Healing reduces stored damage; if it reaches 0, reverts to a standard Shield next turn."
		}
	}) ]]

-- Clear CustomAnim animations for a pawn
local function ClearShieldAnimations(pawnId)
	-- partial layer animations
	CustomAnim:rem(pawnId, "AbsorbShield_Back_Partial")
	CustomAnim:rem(pawnId, "AbsorbShield_Front_Partial")
	CustomAnim:rem(pawnId, "AbsorbShield2_Back_Partial")
	CustomAnim:rem(pawnId, "AbsorbShield2_Front_Partial")
	
	-- full layer animations
	CustomAnim:rem(pawnId, "AbsorbShield_Front")
	CustomAnim:rem(pawnId, "AbsorbShield_Back")
	CustomAnim:rem(pawnId, "AbsorbShield2_Front")
	CustomAnim:rem(pawnId, "AbsorbShield2_Back")

	-- damage numbers (0 to 18)
	for i = 0, 18 do
		CustomAnim:rem(pawnId, "StoredDamageNumber_"..i)
	end
	CustomAnim:rem(pawnId, "StoredDamage_x2")
	CustomAnim:rem(pawnId, "StoredDamage_Dash")
end

local function GetShieldPrefix(pawn)
	if not pawn then return "AbsorbShield" end
	
	local pawnType = _G[pawn:GetType()]
	
	if not pawnType then return "AbsorbShield" end

	if pawnType.ExtraSpaces then
		for _, offset in ipairs(pawnType.ExtraSpaces) do
			if offset.x == 0 and offset.y == 1 then
				return "AbsorbShield_Train"
			elseif offset.x == 1 and offset.y == 0 then
				return "AbsorbShield_Dam"
			end
		end
	end

	if pawnType.LargeShield then
		return "AbsorbShield2"
	end

	return "AbsorbShield"
end

function AbsorbShield_Register(pawnId, ignoreNextDamage, state, amount, shieldEffect)
	GAME.as_Active = GAME.as_Active or {}
	
	GAME.as_Active[pawnId] = {
		state			 = state or "partial",
		damage			 = amount or 0,
		ignoreNextDamage = ignoreNextDamage or false,
		effect			 = shieldEffect or nil,
		pendingTrigger	 = false,
		pinged			 = false
	}
	if state == "shielded" then
		modApi:runLater(function()
			local pawn = Board:GetPawn(pawnId)
			if pawn then
				pawn:SetShield(true)
			end
		end)
	end
end

local function ReleaseStoredDamage(id, data, loc)
	if not loc or not Board:IsValid(loc) then 
		AbsorbShield:Remove(id, false)
		return
	end
	local effect = SkillEffect()
	local damage = SpaceDamage(loc, data.damage)

	if damage.iDamage > 0 then
		damage.sScript = string.format("Board:Ping(%s, GL_Color(161, 34, 70))", damage.loc:GetString())
	end

	local activeEffect = AbsorbShield:GetEffect(id)
	if activeEffect then
		if activeEffect == "iFlip" then
			damage.iPush = DIR_FLIP
		else
			damage[activeEffect] = 1
		end
	end

	AbsorbShield:SetEffect(id, nil)
	effect:AddSafeDamage(damage)
	effect:AddBounce(damage.loc,1)
	Board:AddEffect(effect)
	Game:TriggerSound("/weapons/enhanced_tractor")

	AbsorbShield:Remove(id, false)
end

function AbsorbShield:getShield(pawnId)
	-- This checks if we have either Absorbent shields, a vanilla shield, or no shields
	-- Returns: Status ID, associated data table (if any)
	-- 0: none
	-- 1: vanilla shield
	-- 2: Partial Absorbent Shield
	-- 3: Full Absorbent shield
	local pawn = Board:GetPawn(pawnId)
	if not pawn then return 0, nil end
	local data = GAME and GAME.as_Active and GAME.as_Active[pawnId]
	
	if data then
		if data.state == "partial" then
			return 2, data
		elseif data.state == "shielded" then
			return 3, data
		end
	end

	if pawn:IsShield() then
		return 1, nil
	end

	return 0, nil
end

function AbsorbShield:GetStoredDamage(pawnId)
	local shieldType, data = self:getShield(pawnId)
	if shieldType == 3 and data then
		return data.damage or 0
	end
	return 0
end

function AbsorbShield:ModifyStoredDamage(pawnId, amount)
	local shieldType, data = self:getShield(pawnId)
	if (shieldType == 2 or shieldType == 3) and data then
		data.damage = data.damage + amount
	end
end

local function OnUpdate(mission)
	if not (GAME and mission) then return end
	GAME.as_Active = GAME.as_Active or {}

	local busy = Board:GetBusyState() > 0
	if busy then return end 

	for id, data in pairs(GAME.as_Active) do
		local pawn = Board:GetPawn(id)
		
		if not pawn then
			if data and data.state == "shielded" and data.damage ~= 0 then
				local lastKnownLoc = Point(data.x or 0, data.y or 0)
				ReleaseStoredDamage(id, data, lastKnownLoc)
			else
				AbsorbShield:Remove(id, false)
			end
		else
			trait:update(pawn:GetSpace())
			local loc = pawn:GetSpace()
			local shieldType, _ = AbsorbShield:getShield(id)

			if shieldType == 0 then
				AbsorbShield:Remove(id, false)
			else
				data.x = loc.x
				data.y = loc.y

				if shieldType == 2 then -- Partial Absorbent Shield
					trait:update(pawn:GetSpace())
					local prefix = GetShieldPrefix(pawn)
					if not data.pinged then
						Board:Ping(loc, GL_Color(227, 100, 210))
						data.pinged = true

						CustomAnim:add(id, prefix .. "_Back_Partial", nil)
						CustomAnim:add(id, prefix .. "_Front_Partial")
					end

					if data.pendingTrigger then
						trait:update(pawn:GetSpace())
						data.pendingTrigger = false
						data.state = "shielded"
						data.damage = data.damage or 0 
						ClearShieldAnimations(id)
						local shield = SpaceDamage(loc)
						shield.iShield = 1
						Board:DamageSpace(shield)

						if not CustomAnim:get(id, prefix .. "_Front") and
						not CustomAnim:get(id, prefix .. "_Back") then
							CustomAnim:add(id, prefix .. "_Front", nil)
							CustomAnim:add(id, prefix .. "_Back")
						end
						local Damage = math.min(data.damage, 18)
						local displayDamage = math.abs(Damage)
						if not CustomAnim:get(id, "StoredDamageNumber_"..displayDamage) then
							CustomAnim:add(id, "StoredDamageNumber_"..displayDamage)
						end

						local activeEffect = AbsorbShield:GetEffect(id)
						if activeEffect and type(activeEffect) == "string" then
							local animName = activeEffect:sub(2):lower()
							modApi:runLater(function()
								if Board:GetPawn(id) then
									CustomAnim:add(id, "AbsorbShield_Glow_"..animName)
								end
							end)
						end

						if Damage > 0 then
							if pawn:IsAcid() or Board:IsAcid(loc) then
								if not CustomAnim:get(id, "StoredDamage_x2") then
									CustomAnim:add(id, "StoredDamage_x2")
								end
							else
								CustomAnim:rem(id, "StoredDamage_x2")
							end
						elseif Damage < 0 then
							if not CustomAnim:get(id, "StoredDamage_Dash") then
    							CustomAnim:add(id, "StoredDamage_Dash")
    						end
						else
							CustomAnim:rem(id, "StoredDamage_Dash")
						end
						data.currentUIDamage = displayDamage
					end
				elseif shieldType == 3 then -- Full Absorbent Shield
					if data.resolving then return end
					local prefix = GetShieldPrefix(pawn)

					if not pawn:IsShield() then
						data.resolving = true

						local currentLoc = pawn:GetSpace()
						local currentId = id
						local currentData = data

						modApi:runLater(function()
							ReleaseStoredDamage(currentId, currentData, currentLoc)
						end)
					else
						if not CustomAnim:get(id, prefix .. "_Front") then
							CustomAnim:add(id, prefix .. "_Front", nil)
							if ANIMS[prefix .. "_Back"] then CustomAnim:add(id, prefix .. "_Back") end
						end

						local Damage = math.min(data.damage, 18)
						local displayDamage = math.abs(Damage)
						if data.currentUIDamage ~= displayDamage then
							CustomAnim:rem(id, "StoredDamageNumber_"..tostring(data.currentUIDamage or 0))
							CustomAnim:add(id, "StoredDamageNumber_"..displayDamage)
							data.currentUIDamage = displayDamage
						end

						local activeEffect = AbsorbShield:GetEffect(id)
						if activeEffect and type(activeEffect) == "string" then
							local animName = activeEffect:sub(2):lower()
							if not CustomAnim:get(id, "AbsorbShield_Glow_"..animName) then
								CustomAnim:add(id, "AbsorbShield_Glow_"..animName)
							end
						end
						if Damage > 0 then
							if pawn:IsAcid() or Board:IsAcid(loc) then
								if not CustomAnim:get(id, "StoredDamage_x2") then
									CustomAnim:add(id, "StoredDamage_x2")
								end
							else
								CustomAnim:rem(id, "StoredDamage_x2")
							end
						elseif Damage < 0 then
							if not CustomAnim:get(id, "StoredDamage_Dash") then
								CustomAnim:add(id, "StoredDamage_Dash")
							end
						else
							CustomAnim:rem(id, "StoredDamage_Dash")
						end
					end
				end
			end
		end
	end
end

local function isZoltan(p)
	if not Board:IsPawnSpace(p) then return false end
	local pawn = Board:GetPawn(p)
	if pawn and pawn:IsAbility("Zoltan_Skill") then
		return true
	end
	return false
end

function AbsorbShield:CanApply(p)
	if not Board:IsPawnSpace(p) then return false end
	if isZoltan(p) then return false end

	local pawn = Board:GetPawn(p)
	if not pawn then return false end
	
	local pawnId = pawn:GetId()
	return self:getShield(pawnId) == 0
end

function AbsorbShield:AddPreview(damage, options)
	local p = damage.loc
	options = options or {}
	local isFullShield = (options.state == "shielded") and 2
	local fSAppend = isFullShield or ""

	if not Board:IsPawnSpace(p) then
		previewer:AddAnimation(p, "icon_shieldabsorb_dummy_off"..fSAppend, 0) end
	if Board:IsTipImage() then
		if isFullShield then
			damage.sImageMark = "combat/icons/icon_shieldabsorb_glow.png"
		else
			damage.sImageMark = "combat/icons/icon_shieldabsorbpartial_glow.png"
		end
	elseif isZoltan(p) then
		previewer:AddAnimation(p, "icon_shieldabsorb_dummy_zoltan", 0)
	elseif self:CanApply(p) then
		previewer:AddAnimation(p, "icon_shieldabsorb_dummy"..fSAppend, 0)
	else
		previewer:AddAnimation(p, "icon_shieldabsorb_dummy_off"..fSAppend, 0)
	end
end

function AbsorbShield:Apply(effect, point, options)
	if not Board:IsPawnSpace(point) or not self:CanApply(point) then return end

	local pawn = Board:GetPawn(point)
	local pawnId = pawn:GetId()
	if not (pawnId and pawn) then return end
	options = options or {}
	delay = delay or 0

	local state			   = options.state or "partial"
	local amount		   = options.amount or 0
	local ignoreNextDamage = options.ignoreNextDamage or false
	local shieldEffect	   = options.shieldEffect or nil
	if Board:IsTipImage() then
		effect:AddDelay(delay)
		local dummyState = (state == "partial") and "_Partial" or ""
		effect:AddScript(string.format("Board:Ping(%s, GL_Color(227, 100, 210))", point:GetString()))
		effect:AddScript(string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", point:GetString(), "AbsorbShield_Front" .. dummyState .. "_dummy"))
		effect:AddScript(string.format("Board:AddAnimation(%s, '%s', ANIM_NO_DELAY)", point:GetString(), "AbsorbShield_Back" .. dummyState .. "_dummy"))
	else
		effect:AddScript(string.format(
			"AbsorbShield_Register(%d, %s, '%s', %d, %s)",
			pawnId,
			tostring(ignoreNextDamage),
			state,
			amount,
			shieldEffect and ("'" .. shieldEffect .. "'") or "nil"
		))
	end
end

function AbsorbShield:PreviewAndApply(effect, damage, options)
	local targetPawn = Board:GetPawn(damage.loc)

	if damage then
		self:AddPreview(damage, options)
	end
	if targetPawn then
		if effect and damage then
			self:Apply(effect, damage.loc, options, delay)
		end
	end
end

function AbsorbShield:CanRemove(p)
	if not Board:IsPawnSpace(p) then return false end

	local pawn = Board:GetPawn(p)
	if not pawn then return false end
	
	local pawnId = pawn:GetId()
	return self:getShield(pawnId) > 0
end

function AbsorbShield:Remove(pawnId, shieldVanilla)
	self:SetEffect(pawnId, nil)

	suppressDialog:AddPawnEvent(pawnId, "Mech_ShieldDown")

	ClearShieldAnimations(pawnId)
	if GAME and GAME.as_Active then
		GAME.as_Active[pawnId] = nil
	end
	if shieldVanilla then 
		local pawn = Board:GetPawn(pawnId)
		if pawn then pawn:SetShield(false) end
	end

	-- Remove the event suppression shortly after
	modApi:runLater(function()
		suppressDialog:RemPawnEvent(pawnId, "Mech_ShieldDown")
	end)
end

function AbsorbShield_Remove(pawnId, shieldVanilla)
	modApi:runLater(function()
		AbsorbShield:Remove(pawnId, shieldVanilla)
	end)
end

function AbsorbShield:AddPreviewRemove(damage, shieldVanilla)
	local p = damage.loc
	shieldVanilla = shieldVanilla or false
	
	if not Board:IsPawnSpace(p) then
		if Board:IsTipImage() then
			damage.sImageMark = "combat/icons/icon_shieldabsorb_glow_rem_miss.png"
		else
			previewer:AddAnimation(p, "icon_shieldabsorb_dummy_rem_miss2", 0)
		end
		return
	end

	local pawn = Board:GetPawn(p)
	if not pawn then return end

	local pawnId = pawn:GetId()
	local ShieldType = AbsorbShield:getShield(pawnId)
	local canRem = AbsorbShield:CanRemove(p)

	local config = {
		[1] = {},
		[2] = { anim = "icon_shieldabsorb_dummy_rem",	icon = "icon_shieldabsorbpartial_glow_rem" },
		[3] = { anim = "icon_shieldabsorb_dummy_rem2",	 icon = "icon_shieldabsorb_glow_rem" }
	}
	local configMiss = {
		[1] = {},
		[2] = { anim = "icon_shieldabsorb_dummy_rem_miss",	icon = "icon_shieldabsorbpartial_glow_rem_miss" },
		[3] = { anim = "icon_shieldabsorb_dummy_rem_miss2",	 icon = "icon_shieldabsorb_glow_rem_miss" }
	}

	if shieldVanilla then
		config[1].anim = "icon_shieldabsorb_dummy_rem_full"
		config[1].icon = "icon_shieldabsorb_glow_rem_full"
		config[3].anim = config[1].anim
		config[3].icon = config[1].icon
		configMiss[1].anim = configMiss[3].anim
		configMiss[1].icon = configMiss[3].icon
	end

	local targetIndex = (ShieldType > 0) and ShieldType or 3
	local state = canRem and config[targetIndex] or configMiss[targetIndex]
	
	if not state or not state.anim then return end

	local animation = state.anim
	local icon = state.icon

	if Board:IsTipImage() then
		damage.sImageMark = "combat/icons/" .. icon .. ".png"
	else
		previewer:AddAnimation(p, animation, 0)
	end
end

function AbsorbShield:EasyRemove(effect, point, shieldVanilla)
	if not Board:IsPawnSpace(point) then return end
	local pawn = Board:GetPawn(point)
	local pawnId = nil
	if pawn then
		pawnId = pawn:GetId()
	end
	if pawnId then
		effect:AddScript(string.format("Board:Ping(%s, GL_Color(161, 34, 70))", point:GetString()))
		effect:AddScript(string.format("AbsorbShield_Remove(%d, %s)", pawnId, tostring(shieldVanilla)))
	end
end

function AbsorbShield:PreviewAndRemove(effect, damage, shieldVanilla)
	if damage then
		self:AddPreviewRemove(damage, shieldVanilla)
	end

	if effect and damage then
		self:EasyRemove(effect, damage.loc, shieldVanilla)
	end
end

function AbsorbShield:GetEffect(pawnId)
	local shieldType, data = self:getShield(pawnId)
	if (shieldType == 2 or shieldType == 3) and data then
		return data.effect
	end
	return nil
end

function AbsorbShield:SetEffect(pawnId, shieldEffect)
	local shieldType, data = self:getShield(pawnId)
	if not data then return end

	local oldEffect = self:GetEffect(pawnId)
	if type(oldEffect) == "string" then
		CustomAnim:rem(pawnId, "AbsorbShield_Glow_" .. oldEffect:sub(2):lower())
	end

	data.effect = shieldEffect or nil

	if shieldType == 3 and type(shieldEffect) == "string"
	and not CustomAnim:get(pawnId, "AbsorbShield_Glow_" .. shieldEffect:sub(2):lower()) then
		CustomAnim:add(pawnId, "AbsorbShield_Glow_" .. shieldEffect:sub(2):lower())
	end
end

--[[TEST WEAPON STARTS HERE]]
	SA_Brute_Tankmech = TankDefault:new	{
		Description = "WEAPON TO TEST ABSORBENT SHIELDS, BY DEFAULT IT APPLIES AN ABSORBENT SHIELD AND DOES 1 DAMAGE, WITHOUT TRIGGERING IT",
		Class = "Brute", Damage = 1,
		Icon = "weapons/brute_tankmech.png", Explosion = "",
		Sound = "/general/combat/explode_small", Push = 1,
		PowerCost = 0, Upgrades = 0,
		LaunchSound = "/weapons/modified_cannons", ImpactSound = "/impact/generic/explosion",
		TipImage = StandardTips.Ranged, ZoneTargeting = ZONE_DIR,
	}
	function SA_Brute_Tankmech:GetSkillEffect(p1,p2)
		local ret = SkillEffect()
		local direction = GetDirection(p2 - p1)

		local pathing = self.Phase and PATH_PHASING or PATH_PROJECTILE
		local target = GetProjectileEnd(p1,p2,pathing)
		
		local damage = SpaceDamage(target, self.Damage)
		if self.Push == 1 then
			damage.iPush = direction
		end
		damage.iAcid = self.Acid
		damage.iFrozen = self.Freeze
		damage.iFire = self.Fire
		damage.iShield = self.Shield
		damage.sAnimation = self.Explo..direction

		AbsorbShield:PreviewAndApply(ret, damage, { ignoreNextDamage = true, state = "partial", amount = 0, shieldEffect = nil })
		ret:AddProjectile(damage, self.ProjectileArt, NO_DELAY)
		
		return ret
	end
--[[TEST WEAPON ENDS HERE]]


local function EVENT_onModsLoaded()
	local oldGetSkillInfo = GetSkillInfo
	function GetSkillInfo(skill)
		if skill == "Zoltan_Skill" then
			return PilotSkill("Zoltan", "+1 Reactor Core.\nReduce Mech HP to 1.\nGain Shield every turn.\nImmune to Absorbent Shields.")
		end
		return oldGetSkillInfo(skill)
	end
	local original_GetStatusTooltip = GetStatusTooltip
	function GetStatusTooltip(id, ...)
		if id == "zoltan_shield" then
			return {
				"Zoltan Shield", 
				"Same as a normal Shield, but regenerates at the start of every turn. Grants immunity to Absorbent Shields."
			}
		end
		return original_GetStatusTooltip(id, ...)
	end

	modapiext:addPawnDamagedHook(function(mission, pawn, damageTaken)
		local id = pawn:GetId()
		local shieldType, data = AbsorbShield:getShield(id)

		if shieldType == 2 then -- partial
			if data.ignoreNextDamage then
				data.ignoreNextDamage = false
				return
			end
			
			data.pendingTrigger = true
			AbsorbShield:ModifyStoredDamage(id, damageTaken)
			trait:update(pawn:GetSpace())
		end
	end)

	modapiext:addPawnKilledHook(function(mission, pawn)
		local id = pawn:GetId()
		local shieldType, data = AbsorbShield:getShield(id)

		if not data then return end

		if shieldType == 2 and data.pendingTrigger then
			AbsorbShield:Remove(id, false)
		elseif shieldType == 3 then
			local loc = pawn:GetSpace()
			if data.damage ~= 0 then
				ReleaseStoredDamage(id, data, loc)
			else
				AbsorbShield:Remove(id, false)
			end
		end
	end)

	modApi:addMissionUpdateHook(OnUpdate)

	modapiext:addPawnIsShieldedHook(function(mission, pawn, isShield)
		if not (pawn and mission) then return end
		local id = pawn:GetId()

		local shieldType, data = AbsorbShield:getShield(id)
		--Remove partial absorbent shield in favor of regular energy shield
		if shieldType == 2 and isShield then
			AbsorbShield:Remove(id, false)
			shieldType = 0
			data = nil
		end

		local isAbsorbShielded = (shieldType == 2 or shieldType == 3)
		if shieldType == 0 or shieldType == 1 then
			processedUnits[id] = nil
			return
		end
		if processedUnits[id] == shieldType then
			return
		end
		processedUnits[id] = shieldType
		AbsorbShield.events.onPawnIsAbsorbShielded:dispatch(
			mission,
			pawn,
			isAbsorbShielded,
			shieldType,
			data
		)
	end)

	modapiext:addPawnHealedHook(function(mission, pawn, healingTaken)
		if not (mission and pawn) then return end
		local id = pawn:GetId()
		local shieldType, _ = AbsorbShield:getShield(id)

		if shieldType == 3 then -- Full Absorbent Shield
			AbsorbShield:ModifyStoredDamage(id, -healingTaken)
		end
	end)

	modApi:addNextTurnHook(function(mission)
		if not (GAME and GAME.as_Active) then return end

		local toRemove = {}

		for id, data in pairs(GAME.as_Active) do
			local shieldType, data = AbsorbShield:getShield(id)
			if shieldType == 3 and data.damage == 0 then
				table.insert(toRemove, id)
			end
		end

		for _, id in ipairs(toRemove) do
			AbsorbShield:Remove(id,false)
			local pawn = Board:GetPawn(id)
			if pawn then
				local loc = pawn:GetSpace()
				Board:Ping(loc, GL_Color(50, 168, 164))
				Board:AddAlert(loc,"Shield Stabilized")
			end
		end
	end)

	local function clear()
		if GAME then
			if GAME.as_Active then
				for id, _ in pairs(GAME.as_Active) do
					AbsorbShield:Remove(id,true)
				end
			end
			GAME.as_Active = {}
			processedUnits = {}
		end
	end

	modApi:addMissionStartHook(clear)
	modApi:addMissionEndHook(clear)
	modApi:addTestMechEnteredHook(clear)

	local function ShowShieldPreview()
		local targetedPoint = Board:GetHighlighted()
		if not targetedPoint or not Board:IsPawnSpace(targetedPoint) then return end

		local pawn = Board:GetPawn(targetedPoint)
		local id = pawn:GetId()
		local shieldType, _ = AbsorbShield:getShield(id)

		if shieldType > 1 then
			currentHoveredShieldPawnId = id
			if shieldType == 2 then -- Partial Absorbent Shield
				if not CustomAnim:get(id, "icon_shieldabsorb_anim") then
					CustomAnim:add(id, "icon_shieldabsorb_anim")
				end
			elseif shieldType == 3 then -- Full Absorbent Shield
				if not CustomAnim:get(id, "icon_shieldabsorb_explode") then
					CustomAnim:add(id, "icon_shieldabsorb_explode")
				end
			end
		else
			currentHoveredShieldPawnId = nil
		end
	end

	local function HideShieldPreview()
		if currentHoveredShieldPawnId then
			CustomAnim:rem(currentHoveredShieldPawnId, "icon_shieldabsorb_anim")
			CustomAnim:rem(currentHoveredShieldPawnId, "icon_shieldabsorb_explode")
			currentHoveredShieldPawnId = nil
		end
	end

	previewer.events.onSkillEffectShown:subscribe(ShowShieldPreview)
	previewer.events.onSkillEffectHidden:subscribe(HideShieldPreview)
	previewer.events.onFinalEffectShown:subscribe(ShowShieldPreview)
	previewer.events.onFinalEffectHidden:subscribe(HideShieldPreview)
	modapiext:addResetTurnHook(function(mission) processedUnits = {} end)
	modApi.events.onMissionChanged:subscribe(function(mission)
		if not mission then processedUnits = {} end
	end)
--[[
	--THIS EVENT ALLOWS YOU TO CHECK WHEN A PARTIAL SHIELD IS MADE, AND WHAT TYPE
	AbsorbShield.events.onPawnIsAbsorbShielded:subscribe(function(mission, pawn, isAbsorbShielded, shieldType, data)
		local id = pawn:GetId()
		
		if isAbsorbShielded and shieldType == 3 then
			LOG(pawn:GetMechName() .. " gained a Full Absorbent Shield holding " .. tostring(data.damage or 0) .. " damage!")
		elseif shieldType == 0 then
			LOG(pawn:GetMechName() .. " no longer has an Absorbent Shield.")
		end
	end)
]]
	modapiext:addPawnSelectedHook(function(mission, pawn)
		if not (pawn and sdlext.isShiftDown()) then
			return
		end

		local id = pawn:GetId()
		local shieldType, data = AbsorbShield:getShield(id)

		if shieldType == 0 or shieldType == 1 then
			return
		end

		local title = ""
		local desc = ""

		if shieldType == 2 then
			title = "Partial Absorbent Shield"
			desc = "The next damage taken will activate the shield and store the damage taken."
		elseif shieldType == 3 then
			title = "Full Absorbent Shield"
			desc =
				"Blocks damage and negative effects. But releases stored damage when removed.\n"..
				"Stored Damage: "..(data.damage or 0)
		end

		if data.effect then
			local activeEffect = tostring(data.effect)
			desc = desc ..
			"\nThe effect stored in this Absorbent Shield is: "..activeEffect:sub(2)..
			". This will trigger on Full Absorbent Shield removal."
		end

		Global_Texts["AbsorbShield_Title"] = title
		Global_Texts["AbsorbShield_Text"] = desc

		Game:AddTip("AbsorbShield", pawn:GetSpace())

		Global_Texts["AbsorbShield_Title"] = nil
		Global_Texts["AbsorbShield_Text"] = nil
	end)

end


modApi.events.onModsLoaded:subscribe(EVENT_onModsLoaded)

return AbsorbShield