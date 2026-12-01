-- AbsorbShieldIcon UI Override Bridge
-- Based of the version by Lemonymous and tosx

local VERSION = "1.0.0"

local icon = sdlext.surface("img/combat/icons/icon_shield.png")
local mod = modApi:getCurrentMod()
local path = mod.scriptPath
local menu = require(path.."libs/absorbShield/menu")
local UiCover = require(path.."libs/absorbShield/ui/cover")
local clip = require(path.."libs/absorbShield/clip")

local newicon
local pawnTypeShown = false
local AbsorbShield = require(mod.scriptPath.."libs/absorbShield/absorbShield")

local function IsEnergyShieldActive(pawn)
	if not pawn then 
		if pawnTypeShown then
			return false 
		end
		return false 
	end
	
	local shieldType, shieldData = AbsorbShield:getShield(pawn:GetId())
	return shieldType == 3
end

function GetUIEnabledPawn()
	local pawn = Board:GetSelectedPawn()
	
	if not pawn then
		local highlighted = Board:GetHighlighted()
		
		if highlighted and Board then
			pawn = Board:GetPawn(highlighted)
		end
	end
	
	return pawn
end

local missionSmallWidget
local missionLargeWidget

local function UiRootCreatedHook(screen, uiRoot)
	
	local decoDrawFn = function(self, screen, widget)
		local oldX = widget.rect.x
		local oldY = widget.rect.y
		
		widget.rect.x = widget.rect.x - 2
		widget.rect.y = widget.rect.y + 2
		
		DecoSurfaceOutlined.draw(self, screen, widget)
		
		widget.rect.x = oldX
		widget.rect.y = oldY
	end
	
	missionSmallWidget = Ui()
		:widthpx(21):heightpx(21)
		:addTo(uiRoot)
	local mask = UiCover({size = {21, 21}})
		:addTo(missionSmallWidget)
	local child = Ui()
		:widthpx(21):heightpx(21)
		:decorate({ DecoSurfaceOutlined(newicon, 1, deco.colors.buttonborder, deco.colors.focus, 1) })
		:addTo(missionSmallWidget)
	missionSmallWidget.translucent = true
	missionSmallWidget.visible = false
	child.translucent = true
	child.decorations[1].draw = function(self, screen, widget)
		self.surface = self.surface or self.surfacenormal
		DecoSurface.draw(self, screen, widget)
	end
	
	missionLargeWidget = Ui()
		:widthpx(42):heightpx(42)
		:addTo(uiRoot)
	local child = Ui()
		:widthpx(42):heightpx(42)
		:decorate({ DecoSurfaceOutlined(newicon, 1, deco.colors.buttonborder, deco.colors.buttonborder, 2) })
		:addTo(missionLargeWidget)
	child.translucent = true
	missionLargeWidget.translucent = true
	missionLargeWidget.visible = false

	missionSmallWidget.draw = function(self, screen)
		self.visible = false
		if	icon:wasDrawn()					and
			GetCurrentMission()				and
			not missionSmallWidget.isMasked then
			
			local pawn = GetUIEnabledPawn()
			
			if IsEnergyShieldActive(pawn) then
				if not sdlext:isStatusTooltipWindowVisible() then
					self.x = icon.x
					self.y = icon.y
					
					self.children[2].decorations[1].surface = self.children[2].decorations[1].surfacenormal
				elseif sdlext:isStatusTooltipWindowVisible() then
					if Board:IsValid(Board:GetHighlighted()) then
					else
						self.children[2].decorations[1].surface = self.children[2].decorations[1].surfacehl
					end
				end
				
				self.visible = true
			end
		end
		
		clip(Ui, self, screen)
	end
	
	missionLargeWidget.draw = function(self, screen)
		self.visible = false
		if icon:wasDrawn() and GetCurrentMission() then
			
			local pawn = GetUIEnabledPawn()
			if IsEnergyShieldActive(pawn) then
				if sdlext:isStatusTooltipWindowVisible() and not sdlext:isEscapeMenuWindowVisible() then
					self.x = icon.x
					self.y = icon.y
					
					self.visible = true
				end
			end
		end
		
		Ui.draw(self, screen)
	end
end

local delayOnce = 0
local function onModsLoaded()
	require(path.."libs/absorbShield/menu"):load()
	
	modApi.events.onFrameDrawStart:subscribe(function()
		if delayOnce > 0 then
			delayOnce = delayOnce - 1
		else
			pawnTypeShown = false
		end
	end)
end

local function finalizeInit(self)	
    newicon = sdlext.surface(mod.scriptPath .."libs/absorbShield/img/combat/icons/icon_shieldabsorb_icon_replace.png")
	
	sdlext.addUiRootCreatedHook(UiRootCreatedHook)
	
	local original_GetStatusTooltip = GetStatusTooltip
	function GetStatusTooltip(id, ...)
		if id == "shield" then
			local pawn = GetUIEnabledPawn()
			if IsEnergyShieldActive(pawn) then
				return {
					"Absorbent Shield", 
					"Blocks damage and negative effects. When removed, deals its stored damage to this unit. Healing reduces stored damage; if it reaches 0, reverts to a standard Shield next turn.\nCan heal units if stored damage is negative. Stored Damage doesn't trigger terrain."
				}
			end
		end
		return original_GetStatusTooltip(id, ...)
	end
	
	modApi.events.onModsLoaded:subscribe(onModsLoaded)
	
	local oldGetText = GetText
	function GetText(id, ...)
		if Pawn_Texts[id] then
			pawnTypeShown = id
			delayOnce = 2
		end

		return oldGetText(id, ...)
	end
end

local function onModsInitialized()
	local isHighestVersion = true
		and AbsorbShieldIcon.initialized ~= true
		and AbsorbShieldIcon.version == VERSION

	if isHighestVersion then
		AbsorbShieldIcon:finalizeInit()
		AbsorbShieldIcon.initialized = true
	end
end

local isNewerVersion = AbsorbShieldIcon == nil 
    or AbsorbShieldIcon.version == nil 
    or VERSION > AbsorbShieldIcon.version

if isNewerVersion then
	AbsorbShieldIcon = AbsorbShieldIcon or {}
	AbsorbShieldIcon.version = VERSION
	AbsorbShieldIcon.finalizeInit = finalizeInit

	modApi.events.onModsInitialized:subscribe(onModsInitialized)
end

return AbsorbShieldIcon