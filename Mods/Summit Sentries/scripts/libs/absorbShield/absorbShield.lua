-- absorbShield.lua V:0.0.4
local AbsorbShield = {}
AbsorbShield.events = AbsorbShield.events or {}
AbsorbShield.events.onPawnIsAbsorbantShield = Event()
local processedUnits = {} --THIS IS USED FOR onPawnIsAbsorbantShield
--local currentHoveredShieldPawnId = nil
local movePreviewDraws = {} -- { { loc = Point, anims = { ... } }, ... }
local lastMovePreviewHighlight = nil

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
	local weaponArmed = require(scriptPath.."libs/weaponArmed")
	local MovePreview = require(scriptPath.."libs/MovePreview")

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
			"Attack to fully activate, regardless of damage. Does not block damage or effects, but stores damage taken.\nOverwritten by normal Energy Shields."
		}
	})
	--[[
		desc = {
			"Absorbent Shield",
			"Blocks damage and negative effects. When removed, deals its stored damage to this unit. Healing reduces stored damage; if it reaches 0, reverts to a standard Shield next turn."}
	]]

-- Helper functions
local function GetShieldPrefix(pawn)-- Function that checks what type of animations should be displayed on this unit
	--, has support for regular units, Big Shield (usually flying) units, train like units, and dam like units
	-- I should add support for 4 tiled units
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

function AbsorbShield_RegisterPawn(pawnId, ignoreNextDamage, state, amount, shieldEffect)
	GAME.as_Active = GAME.as_Active or {}

	GAME.as_Active[pawnId] = {
		state            = state or "partial",
		damage           = amount or 0,
		ignoreNextDamage = ignoreNextDamage or false,
		effect           = shieldEffect or nil,
		pendingTrigger   = false,
		pinged           = false,
		visualReady      = true,
	}
	if state == "shielded" then
		modApi:runLater(function()
			local pawn = Board:GetPawn(pawnId)
			if pawn and GAME.as_Active and GAME.as_Active[pawnId] then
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

function AbsorbShield:IsAbsorbantShield(pawnId)
	local shieldType, data = self:getShield(pawnId)
	if shieldType == 2 or shieldType == 3 then
		return true, data
	end
	
	return false, nil
end

function AbsorbShield:GetStoredDamage(pawnId)
	local shieldType, data = self:getShield(pawnId)
	if shieldType == 3 and data then
		return data.damage or 0
	end
	return 0
end

function AbsorbShield:ModifyStoredDamage(pawnId, amount)
	local shieldType, data = AbsorbShield:IsAbsorbantShield(pawnId)
	
	if shieldType and data then
		data.damage = data.damage + amount
	end
end

function AbsorbShield:GetEffect(pawnId)
	local shieldType, data = self:getShield(pawnId)
	if AbsorbShield:IsAbsorbantShield(pawnId) and data then
		return data.effect
	end
	return nil
end

function AbsorbShield:SetEffect(pawnId, shieldEffect)
	local _, data = self:getShield(pawnId)
	if not data then return end

	data.effect = shieldEffect or nil
end

-- Start of shield behavior logic
local activeShieldAnims = {}

local function SetPawnAnim(pawnId, animName, enabled)
	if not pawnId or not animName then return end
	if not ANIMS[animName] then return end

	activeShieldAnims[pawnId] = activeShieldAnims[pawnId] or {}
	if enabled then
		activeShieldAnims[pawnId][animName] = true
	else
		activeShieldAnims[pawnId][animName] = nil
	end
end

local function RemoveMatchingPawnAnims(pawnId, filterFn)
	local overlays = activeShieldAnims[pawnId]
	if not overlays then return end

	if not filterFn then
		activeShieldAnims[pawnId] = nil
		return
	end

	for animName in pairs(overlays) do
		if filterFn(animName) then
			overlays[animName] = nil
		end
	end

	if next(overlays) == nil then
		activeShieldAnims[pawnId] = nil
	end
end
	
local function ClearFullShieldAnims(pawnId)
	RemoveMatchingPawnAnims(pawnId, function(animName)
		return animName:match("^AbsorbShield")
			or animName:match("^StoredDamage")
	end)
end

local activeShieldEffect = {} -- [pawnId] = animName

local function ClearShieldEffect(id)
	local current = activeShieldEffect[id]
	if current then
		CustomAnim:rem(id, current, "_as_glow")
		activeShieldEffect[id] = nil
	end
end

local function UpdateShieldEffect(id, activeEffect)
	if not id then return end

	if activeEffect == nil then
		activeEffect = AbsorbShield:GetEffect(id)
	end

	local shieldType = AbsorbShield:getShield(id)
	local desired = nil
	if shieldType == 3 and type(activeEffect) == "string" and #activeEffect > 1 then
		local candidate = "AbsorbShield_Glow_" .. activeEffect:sub(2):lower()
		if ANIMS[candidate] then
			desired = candidate
		end
	end

	local current = activeShieldEffect[id]
	if current == desired then return end

	ClearShieldEffect(id)

	if desired then
		CustomAnim:add(id, desired, "_as_glow")
		activeShieldEffect[id] = desired
	end
end

local function SetShieldAnimsForPawn(id, pawn, loc, shieldType, data)
	local prefix = GetShieldPrefix(pawn)

	ClearFullShieldAnims(id)

	if shieldType == 2 then
		ClearShieldEffect(id)
		SetPawnAnim(id, prefix .. "_Back_Partial", true)
		SetPawnAnim(id, prefix .. "_Front_Partial", true)
	elseif shieldType == 3 then
		SetPawnAnim(id, prefix .. "_Front", true)
		if ANIMS[prefix .. "_Back"] then
			SetPawnAnim(id, prefix .. "_Back", true)
		end

		local rawDamage = data and data.damage or 0
		local displayDamage = math.min(math.abs(math.min(rawDamage, 18)), 18)
		SetPawnAnim(id, "StoredDamageNumber_" .. displayDamage, true)

		if rawDamage > 0 then
			if pawn:IsAcid() or Board:IsAcid(loc) then
				SetPawnAnim(id, "StoredDamage_x2", true)
			end
		elseif rawDamage < 0 then
			SetPawnAnim(id, "StoredDamage_Dash", true)
		end

		UpdateShieldEffect(id)
	else
		ClearShieldEffect(id)
	end
end

local function ClearAllPawnAnims(pawnId)
	ClearFullShieldAnims(pawnId)
	SetPawnAnim(pawnId, "icon_shieldabsorb_anim", false)
	SetPawnAnim(pawnId, "icon_shieldabsorb_explode", false)
end

local function AddPawnShieldAnims(id, loc)
	local overlays = activeShieldAnims[id]
	if not overlays then return end
	if not (loc and Board and Board:IsValid(loc)) then return end

	for animName in pairs(overlays) do
		if ANIMS[animName] then
			Board:AddAnimation(loc, animName, ANIM_NO_DELAY)
		end
	end
end

local function IsMoveWeaponArmed(pawn)
	if not pawn then return false end
	local armed = pawn:GetArmedWeapon()
	if armed == "Move" then
		return true
	end
	return weaponArmed and weaponArmed:isWeaponArmed(Move) or false
end

local movePreviewGraceFrames = 0

local function SamePoint(a, b)
	return a and b and a.x == b.x and a.y == b.y
end

local activeMovePreviewPawnId = nil

local function ClearMovePreviewDraws()
	movePreviewDraws = {}
	lastMovePreviewHighlight = nil
	activeMovePreviewPawnId = nil
	movePreviewGraceFrames = 0
end

local function GetPawnShieldOverlayAnims(pawnId)
	local overlays = activeShieldAnims[pawnId]
	if not overlays then return nil end

	local anims = {}
	for name in pairs(overlays) do
		if name:match("^AbsorbShield") or name:match("^StoredDamage") then
			anims[#anims + 1] = name
		end
	end
	return (#anims > 0) and anims or nil
end

local function ComputeFallbackMovePreviewDraws(selectedPawn)
	if not (selectedPawn and Board and Move) then return nil end
	if not selectedPawn:IsSelected() then return nil end

	local dest = nil
	if MovePreview and type(MovePreview.destination) == "function" then
		dest = MovePreview.destination(selectedPawn)
	end

	if not dest then
		local hl = Board:GetHighlighted()
		if hl and Board:IsValid(hl) and hl ~= selectedPawn:GetSpace() then
			local targets = Move:GetTargetArea(selectedPawn:GetSpace())
			if targets then
				for i = 1, targets:size() do
					if targets:index(i) == hl then
						dest = hl
						break
					end
				end
			end
		end
	end

	if not dest then return nil end

	local pawnId = selectedPawn:GetId()
	local anims = GetPawnShieldOverlayAnims(pawnId)
	if not anims then return nil end

	return {
		{ loc = Point(dest.x, dest.y), anims = anims }
	}
end

local function OnUpdateVisuals(mission)
	if not (mission and Board) then return end
	if not (GAME and GAME.as_Active) then
		for id in pairs(activeShieldAnims) do
			activeShieldAnims[id] = nil
		end
		for id in pairs(activeShieldEffect) do
			ClearShieldEffect(id)
		end
		return
	end

	for id in pairs(activeShieldAnims) do
		local pawn = Board:GetPawn(id)
		if not GAME.as_Active[id] or not pawn then
			activeShieldAnims[id] = nil
			ClearShieldEffect(id)
		end
	end

	for id, data in pairs(GAME.as_Active) do
		local pawn = Board:GetPawn(id)
		if not pawn then
			activeShieldAnims[id] = nil
			ClearShieldEffect(id)
		else
			local loc = pawn:GetSpace()
			local shieldType = AbsorbShield:getShield(id)

			if shieldType == 0 or (data and data.visualReady == false) then
				activeShieldAnims[id] = nil
				ClearShieldEffect(id)
			else
				if data then
					data.x = loc.x
					data.y = loc.y
				end
				SetShieldAnimsForPawn(id, pawn, loc, shieldType, data)
				AddPawnShieldAnims(id, loc)
			end
		end
	end
	
	local selectedPawn = Board:GetSelectedPawn()
	local isMoveArmed = IsMoveWeaponArmed(selectedPawn)

	if Board:GetBusyState() > 0 or not selectedPawn or not isMoveArmed then
		ClearMovePreviewDraws()
	else
		local fallbackDraws = ComputeFallbackMovePreviewDraws(selectedPawn)
		if fallbackDraws then
			movePreviewDraws = fallbackDraws
		elseif #movePreviewDraws > 0 and movePreviewGraceFrames > 0 then
			movePreviewGraceFrames = movePreviewGraceFrames - 1
		else
			ClearMovePreviewDraws()
		end
	end

	for _, entry in ipairs(movePreviewDraws) do
		for _, animName in ipairs(entry.anims) do
			if ANIMS[animName] then
				Board:AddAnimation(entry.loc, animName, ANIM_NO_DELAY)
			end
		end
	end
end

local function OnUpdateEffects(mission)
	if not (GAME and mission and Board and GAME.as_Active) then return end
	if Board:GetBusyState() > 0 then return end

	for id, data in pairs(GAME.as_Active) do
		if data then
			local pawn = Board:GetPawn(id)
			if not pawn then
				if data.state == "shielded" and (data.damage or 0) ~= 0 then
					ReleaseStoredDamage(id, data, Point(data.x or 0, data.y or 0))
				else
					AbsorbShield:Remove(id, false)
				end
			else
				local loc = pawn:GetSpace()
				local shieldType = AbsorbShield:getShield(id)

				if shieldType == 0 then
					AbsorbShield:Remove(id, false)
				elseif shieldType == 2 then
					if data.visualReady == false then
						data.visualReady = true
					end
					if not data.pinged then
						Board:Ping(loc, GL_Color(227, 100, 210))
						data.pinged = true
						trait:update(loc)
					end

					if data.pendingTrigger then
						local prefix = GetShieldPrefix(pawn)
						data.pendingTrigger = false
						data.state = "shielded"
						data.damage = data.damage or 0

						ClearFullShieldAnims(id)

						local shield = SpaceDamage(loc)
						shield.iShield = 1
						Board:DamageSpace(shield)
						trait:update(loc)

						SetShieldAnimsForPawn(id, pawn, loc, 3, data)
					end
				elseif shieldType == 3 then
					if data.visualReady == false then
						data.visualReady = true
					end
					if not data.resolving and not pawn:IsShield() then
						data.resolving = true
						local currentLoc = loc
						modApi:runLater(function()
							ReleaseStoredDamage(id, data, currentLoc)
							ClearShieldEffect(id)
						end)
					end
				end
			end
		end
	end
end
-- End of shield behavior logic

-- Applying Shields
local function isZoltan(p)-- I think it'd be fun if Mafan should be immune to absorbent shields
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

function AbsorbShield:Apply(effect, point, options, delay)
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
			"AbsorbShield_RegisterPawn(%d, %s, '%s', %d, %s)",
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

--Removing Shields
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

	ClearAllPawnAnims(pawnId)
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

function AbsorbShield_RemoveByScript(pawnId, shieldVanilla)
	modApi:runLater(function()
		AbsorbShield:Remove(pawnId, shieldVanilla)
	end)
end

function AbsorbShield:AddRemovePreview(damage, shieldVanilla)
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
		effect:AddScript(string.format("AbsorbShield_RemoveByScript(%d, %s)", pawnId, tostring(shieldVanilla)))
	end
end

function AbsorbShield:PreviewAndRemove(effect, damage, shieldVanilla)
	if damage then
		self:AddRemovePreview(damage, shieldVanilla)
	end

	if effect and damage then
		self:EasyRemove(effect, damage.loc, shieldVanilla)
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

	modApi:addMissionUpdateHook(OnUpdateVisuals)
	modApi:addMissionUpdateHook(OnUpdateEffects)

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
		
		local IsAbsorbantShield = AbsorbShield:IsAbsorbantShield(id)
		if shieldType == 0 or shieldType == 1 then
			processedUnits[id] = nil
			return
		end
		if processedUnits[id] == shieldType then
			return
		end
		processedUnits[id] = shieldType
		AbsorbShield.events.onPawnIsAbsorbantShield:dispatch(
			mission,
			pawn,
			IsAbsorbantShield,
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
			movePreviewDraws = {}
		end
	end

 	--[[local function ShowShieldPreview()
		local targetedPoint = Board:GetHighlighted()
		if not targetedPoint or not Board:IsPawnSpace(targetedPoint) then return end

		local pawn = Board:GetPawn(targetedPoint)
		local id = pawn:GetId()
		local shieldType, _ = AbsorbShield:getShield(id)

		if shieldType > 1 then
			currentHoveredShieldPawnId = id
			if shieldType == 2 then -- Partial Absorbent Shield
				SetPawnAnim(id, "icon_shieldabsorb_explode", false)
				SetPawnAnim(id, "icon_shieldabsorb_anim", true)
			elseif shieldType == 3 then -- Full Absorbent Shield
				SetPawnAnim(id, "icon_shieldabsorb_anim", false)
				SetPawnAnim(id, "icon_shieldabsorb_explode", true)
			end
		else
			currentHoveredShieldPawnId = nil
		end
	end

	local function HideShieldPreview()
		if currentHoveredShieldPawnId then
			SetPawnAnim(currentHoveredShieldPawnId, "icon_shieldabsorb_anim", false)
			SetPawnAnim(currentHoveredShieldPawnId, "icon_shieldabsorb_explode", false)
			currentHoveredShieldPawnId = nil
		end
	end

	previewer.events.onSkillEffectShown:subscribe(ShowShieldPreview)
	previewer.events.onSkillEffectHidden:subscribe(HideShieldPreview)
	previewer.events.onFinalEffectShown:subscribe(ShowShieldPreview)
	previewer.events.onFinalEffectHidden:subscribe(HideShieldPreview) ]]
	
	modapiext:addResetTurnHook(function(mission) processedUnits = {} end)
	modApi.events.onMissionChanged:subscribe(function(mission)
		if not mission then processedUnits = {} end
	end)
	--[[
	--THIS EVENT ALLOWS YOU TO CHECK WHEN A PARTIAL SHIELD IS MADE, AND WHAT TYPE
	AbsorbShield.events.onPawnIsAbsorbantShield:subscribe(function(mission, pawn, IsAbsorbantShield, shieldType, data)
		local id = pawn:GetId()
		
		if IsAbsorbantShield and shieldType == 3 then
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

	local function OnMovePreviewBuild(mission, pawn, weaponId, p1, p2, skillEffect)
		if weaponId ~= "Move" then
			return
		end

		if not (Board and skillEffect and skillEffect.effect) or Board:IsTipImage() then
			ClearMovePreviewDraws()
			return
		end

		local nextDraws = {}
		local moveCount = 0

		for i = 1, skillEffect.effect:size() do
			local d = skillEffect.effect:index(i)
			if d and d:IsMovement() and d:GetMoveType() ~= 3 then
				moveCount = moveCount + 1
				local start, endpoint = d:MoveStart(), d:MoveEnd()
				local movePawn = (start and Board:IsValid(start) and Board:GetPawn(start)) or pawn
				local movePawnId = movePawn and movePawn:GetId()
				local activeData = movePawnId and GAME and GAME.as_Active and GAME.as_Active[movePawnId]
				local overlays = movePawnId and activeShieldAnims[movePawnId]

				if activeData and overlays and endpoint and Board:IsValid(endpoint) and endpoint ~= start then
					local anims = {}
					for name in pairs(overlays) do
						if name:match("^AbsorbShield") or name:match("^StoredDamage") then
							anims[#anims + 1] = name
						end
					end
					if #anims > 0 then
						nextDraws[#nextDraws + 1] = {
							loc = Point(endpoint.x, endpoint.y),
							anims = anims,
						}
					end
				end
			end
		end

		movePreviewDraws = nextDraws
		lastMovePreviewHighlight = (p2 and Board:IsValid(p2)) and Point(p2.x, p2.y) or nil
		movePreviewGraceFrames = 0
	end

	modapiext:addSkillBuildHook(OnMovePreviewBuild)
	modapiext:addFinalEffectBuildHook(function(mission, pawn, weaponId, p1, p2, p3, skillEffect)
		OnMovePreviewBuild(mission, pawn, weaponId, p1, p2, skillEffect)
	end)

	if previewer and previewer.events then
		previewer.events.onSkillEffectHidden:subscribe(function()
			ClearMovePreviewDraws()
		end)
		previewer.events.onFinalEffectHidden:subscribe(function()
			ClearMovePreviewDraws()
		end)
	end
	modApi:addMissionStartHook(clear)
	modApi:addMissionEndHook(clear)
	modApi:addTestMechEnteredHook(clear)
end

weaponArmed.events.onWeaponUnarmed:subscribe(function(skill, pawnId)
	ClearMovePreviewDraws()
end)

modApi.events.onModsLoaded:subscribe(EVENT_onModsLoaded)

return AbsorbShield
