--[[ MovePreview 2.0 -- "is the mouse still over the movement target area?"

   v1.0 did this the long way: `mouseTile()` plus the pawn's own `MoveSkill:GetTargetArea()` list. It
   worked, but WitheredPlate is right that it is vastly more machinery than the question needs, and he
   named the two calls that make it unnecessary:

     * `Pawn:GetArmedWeaponId()` -- 0 is "Move" (ModLoader's `GetArmedWeapon` maps 0 -> "Move",
       1/2 -> weapon slots, 50 -> "Skill_Repair"; the native getter is just `mov eax, [ecx+0x40]`, and
       -1 means nothing armed, which is what `IsWeaponArmed` tests).
     * `Pawn:GetTarget()` -- the target of the *armed weapon*. Native `0x6295E0` reads the armed weapon
       id from `[esi+0x40]`, asks `0x629BB0` for that weapon's target and returns the space; with no
       target it writes **(-1, -1)** and returns that.

   So when the move skill is armed, the engine is already tracking the destination for you, and it
   follows the mouse. The overlay needs no projection, no area list and no cursor maths:

       local id = pawn:GetArmedWeaponId()
       local t  = pawn:GetTarget()
       if id == 0 and t.x >= 0 and not (t == own space) then draw at t end

   Which is exactly what he said: check the armed weapon is Move, and that the target is not the pawn's
   current space.

       MovePreview.destination(pawn)  -- Point while the move preview is up, nil otherwise
       MovePreview.isAway(pawn)       -- the question, answered
       MovePreview.onChange(fn)       -- fn(dest or nil), only when the answer changes
       MovePreview.tileToScreen(loc)  -- where to put the overlay, if you draw it yourself

   No memhack, no native patching, no per-frame cost beyond one frame callback. ]]

local MP = {}

MP.VERSION = "2.0"
MP.WEAPON_MOVE = 0
MP.WEAPON_REPAIR = 50
MP.debug = false
MP.changes = 0
MP.last = nil

local function say(msg)
	if type(LOG) == "function" then
		pcall(LOG, "[MovePreview] " .. msg)
	elseif type(modApi) == "table" and type(modApi.log) == "function" then
		pcall(modApi.log, modApi, "[MovePreview] " .. msg)
	end
end

--[[ the armed weapon: an integer, 0 = Move. Falls back to the ModLoader's string form on a build that
     does not expose the id, so the check still reads "Move". ]]
function MP.weaponId(pawn)
	if pawn == nil then return nil end
	local ok, id = pcall(function() return pawn:GetArmedWeaponId() end)
	if ok and type(id) == "number" then return id end
	local ok2, name = pcall(function() return pawn:GetArmedWeapon() end)
	if ok2 and type(name) == "string" then
		if name == "Move" then return MP.WEAPON_MOVE end
		if name == "Skill_Repair" then return MP.WEAPON_REPAIR end
		return -1
	end
	return nil
end

--[[ the answer. nil means "not previewing a move for this pawn" -- which is the moment the overlay goes
     away. Two reasons for nil, both cheap: the armed weapon is not Move, or the target is the pawn's own
     space (the engine uses "target == self" for "no destination"), or there is no target at all. ]]
function MP.destination(pawn)
	if pawn == nil then return nil end
	if MP.weaponId(pawn) ~= MP.WEAPON_MOVE then return nil end
	local ok, t = pcall(function() return pawn:GetTarget() end)
	if not ok or t == nil then return nil end
	local x, y = t.x, t.y
	if type(x) ~= "number" or type(y) ~= "number" then return nil end
	if x < 0 or y < 0 then return nil end            -- (-1, -1): nothing targeted
	local okSpace, here = pcall(function() return pawn:GetSpace() end)
	if okSpace and here ~= nil and here.x == x and here.y == y then return nil end
	return t
end

function MP.isAway(pawn)
	return MP.destination(pawn) == nil
end

local function same(a, b)
	if a == nil or b == nil then return false end
	local ok, ax, ay = pcall(function() return a.x, a.y end)
	local ok2, bx, by = pcall(function() return b.x, b.y end)
	if not (ok and ok2) then return false end
	return ax == bx and ay == by
end
MP.same = same

--[[ fire only when the answer changes: one call when the shield starts following, one when it stops.
     Generic does not want a SetCustomAnim per frame. ]]
function MP.onChange(fn)
	if type(fn) ~= "function" then return false end
	local events = type(modApi) == "table" and modApi.events or nil
	local ev = events and events.onFrameDrawStart
	if ev == nil or type(ev.subscribe) ~= "function" then
		say("onFrameDrawStart is not here -- no per-frame watch")
		return false
	end
	local pawn_ref = nil
	MP.watch = function(pawn) pawn_ref = pawn end
	ev:subscribe(function()
		if pawn_ref == nil then return end
		local dest = MP.destination(pawn_ref)
		local changed = (dest == nil) ~= (MP.last == nil) or (dest ~= nil and not same(dest, MP.last))
		if not changed then return end
		MP.changes = MP.changes + 1
		MP.last = dest
		if MP.debug then
			say(dest and string.format("following %d,%d", dest.x, dest.y) or "off the move area")
		end
		local ok, err = pcall(fn, dest)
		if not ok then say("the handler raised: " .. tostring(err)) end
	end)
	say("watching the move preview (MovePreview.watch(pawn))")
	return true
end

--[[ where to put the overlay if you draw it yourself. Inverse of the ModLoader's screenPointToTile,
     using its own getScreenRefs:  screen = tile00 + (tw*(x-y), th*(x+y)+th) * scale. The +th is the
     tile centre. Derived, not measured -- check it once against a tile you are hovering. ]]
function MP.tileToScreen(loc, scale)
	if loc == nil then return nil end
	local refs = rawget(_G, "getScreenRefs")
	if type(refs) ~= "function" then
		say("getScreenRefs is not here -- the projection is not available")
		return nil
	end
	local s = scale
	if s == nil then
		local okScale, sc = pcall(function() return GetBoardScale() end)
		s = (okScale and type(sc) == "number") and sc or 1
	end
	local ok, tile00, _, _, tw, th = pcall(refs, s)
	if not ok or type(tile00) ~= "table" then
		say("getScreenRefs did not answer -- the projection is not available")
		return nil
	end
	return {
		x = tile00.x + (tw * (loc.x - loc.y)) * s,
		y = tile00.y + (th * (loc.x + loc.y) + th) * s,
	}
end

if rawget(_G, "MovePreview") == nil then _G.MovePreview = MP end

say("2.0 loaded -- MovePreview.destination(pawn) / .isAway(pawn) / .onChange(fn)")

return MP
