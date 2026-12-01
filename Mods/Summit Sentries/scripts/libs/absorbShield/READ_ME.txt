USER GUIDE:

The "AbsorbShield" library adds a new mechanic: Absorbent Shields. This status effect can be applied to Mechs or Vek. It has 2 separate states: Partial and Full Absorbent Shields.

1. Partial Absorbent Shield: Grants no protection whatsoever. When the unit that has this shield is damaged, without avoiding the damage, shields the unit, and stores the amount of damage that activated it.
2. Full Absorbent Shield: Counts as an Energy Shield. When this shield is broken or removed, it will deal the stored damage back to the unit, plus any additional effect.

Notes:
1. Any damage triggers a Partial Shield, not just weapon damage (fire, bumping, etc.).
2. Applying a regular vanilla Energy Shield overwrites an existing Partial Absorbent Shield.
3. Full Absorbent Shields show the damage they'll apply (from 0 to 18), with a minus sign if negative, and a "x2" if the unit is coated in acid or on an acid tile.
4. Because Full Absorbent Shields use the vanilla's standard Energy Shields, anything that removes an energy shield, will also trigger the stored damage.
5. Healing a unit with a Full Absorbent Shield reduces the stored damage. (Going under zero will store healing instead of damage)
6. If stored damage is reduced to zero (0), it turns into an energy shield on the next turn. (This won't happen it the shield holds negative damage)
7. Shields can only be applied to pawns/units, no buildings.
8. Shields do not "follow" units during standard movement pathing graphics, unlike vanilla shields. (technical limitation)
9. If an Absorbent Shield has an elemental effect (fire, smoke, ice, acid) it will show a small shield icon with the effect
10. Shift key + click on a unit with an absorbent shield of any type will show what type of shield it has
11. Mafan is naturarly immune to Absorbent Shields

---------------------------------------------------------------------
MODDER GUIDE:

The AbsorbShield folder contains everything needed to make this library work. 
DEPENDENCIES: customAnim, weaponPreview (or previewer), trait, modApiExt, and some spare UI related files.

CORE FUNCTIONS:
-- AbsorbShield:getShield(pawnId)
    gets a numeric value, and if it's an Absorbent Shield, it gets you the data they have

-- AbsorbShield:CanApply(point)
    point: point on the board
    boolean. Checks if there's a unit, and if it has no shields of any type.

-- AbsorbShield:Apply(effect, point, options)
    Adds a Absorbent Shield to a unit if CanApply returned true.
    effect: a SkillEffect, uses :AddScript() to apply the Absorbent Shield.
    point: gets the unit on this point and its Id
    options: table, adds customization
    {
        state = "partial" or "shielded",        -- "partial" by default. Set to "shielded" to apply a full shield instantly.
        amount = number,                        -- The initial amount of damage stored (Defaults to 0).
        ignoreNextDamage = boolean,             -- If true, the partial shield ignores the first damage event that happens after it's applied, useful if applied next to damage.
        shieldEffect = "iFire" | "iFrozen" | nil-- a spaceDamage field, adds the respective effect to when the full shield is broken. (accepts any interger key, but was only tested iFire, iSmoke, iFrozen, & iAcid, iFlip counts as iPush = DIR_FLIP)
    }

-- AbsorbShield:AddPreview(damage)
    damage: spaceDamage, will use weaponPreview on it's location, or access its sImageMark field for tipImages, used to preview the addition of an Absorbent Shield

-- AbsorbShield:PreviewAndApply(effect, damage, options)
    uses Apply and AddPreview, simplest way to apply the shields

-- AbsorbShield:Remove(pawnId, shieldVanilla)
    pawnId: id of the unit it will remove the partial/full Absorbent Shield
    shieldVanilla: boolean, if true also removes Energy Shields from Full Shields

-- AbsorbShield:EasyRemove(effect, point, shieldVanilla)
    easy way to remove Shields
    effect: SkillEffect like in Apply, calls Remove through a AddScript
    gives parameters "point", and "shieldVanilla" to Remove

-- AbsorbShield:AddPreviewRemove(damage, shieldVanilla)
    like AddPreview, but for removing shields
    same "damage" parameter as AddPreview, same "shieldVanilla" parameter as Remove

-- AbsorbShield:PreviewAndRemove(effect, damage, shieldVanilla)
    calls both EasyRemove and AddPreviewRemove, requires its parameters

-- AbsorbShield:GetStoredDamage(pawnId)
    gets the stored damage of a unit with a Absorbent Shield

-- AbsorbShield:GetEffect(pawnId)
    pawnId: unit Id, obtains the effect that will trigger on Full Absorbent Shield removal.

-- AbsorbShield:SetEffect(pawnId, effect)
    effect: interger key
    sets the effect that will trigger on Full Absorbent Shield removal. CAN SUPPORT MORE THAN JUST THE FOUR EFFECT KEYS BUT WON'T DISPLAY ICONS

--AbsorbShield:ModifyStoredDamage(pawnId, amount)
    amount: gets the original value, and adds "amount" into it, supports negative values, but has to be an interger

---------------------------------------------------------------------
UNDER THE HOOD TRACKING (GAME.as_Active):

When a shield is applied, it initializes a tracked state inside a global table indexed by Pawn ID:
GAME.as_Active[pawnId] = {
    state = "partial" or "shielded",
    damage = number,             -- Damage stored in the shield.
    pendingDamage = number,     -- Damage to inflict the unit, safety measure.
    ignoreNextDamage = boolean, -- avoid unwanted triggers.
    effect = string or nil,     -- Effect that triggers on Full Absorbent Shield removal.
    pendingTrigger = boolean,    -- Tracks if a partial shield took a hit this frame.
    pinged = boolean,            -- Makes visual effects trigger once.
    currentUIDamage = number    -- Visual indicator of damage/healing stored in shield.
}

HOOKS & EVENTS:
- addPawnDamagedHook: Activates change of state for absorbent shields if ignoreNextDamage is false.
- addMissionUpdateHook: Constantly runs `OnUpdate(mission)`, a local variable that handles all the heavylifting.
- addPawnUndoMoveHook: YET TO BE TESTED
- addPawnIsShieldedHook: Removes Partial Absorbent Shields if shielded.
- addPawnHealedHook: Removes stored damage in Full Absorbent Shields.
- addNextTurnHook: All shields with zero stored damage turn into vanilla energy shields.
- addMissionStartHook / addMissionEndHook / addTestMechEnteredHook: Deletes all data regarding shields.
- previewer (onSkillEffectShown / Hidden): Handles when hovering weapons over units with Absorbent Shields of any type.

AbsorbShield.events.onPawnIsAbsorbShielded: new event, when an Absorbent Shield is applied, or removed, a modder can choose whhat type of shield (USES onPawnIsShielded)