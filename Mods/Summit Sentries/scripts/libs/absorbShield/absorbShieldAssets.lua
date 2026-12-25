-- Pathing
    local scriptPath = mod_loader.mods[modApi.currentMod].scriptPath
    local path = scriptPath.."libs/absorbShield/"
    local imagePath = path.."img/"
    local readPath = imagePath.."combat/"
    local iconPath = readPath.."icons/"
-- Asset Loading
    -- Board Icons
    --partial A.Shield Icon
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial.png", iconPath.."icon_shieldabsorbpartial.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_glow.png", iconPath.."icon_shieldabsorbpartial_glow.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_glow_miss.png", iconPath.."icon_shieldabsorbpartial_glow_miss.png")

        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_glow_rem.png", iconPath.."icon_shieldabsorbpartial_glow_rem.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_glow_rem_miss.png", iconPath.."icon_shieldabsorbpartial_glow_rem_miss.png")
        
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_anim.png", iconPath.."icon_shieldabsorbpartial_anim.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_zoltan.png", iconPath.."icon_shieldabsorbpartial_zoltan.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorbpartial_shield.png", iconPath.."icon_shieldabsorbpartial_shield.png")
    -- full A.Shield Icon
        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_glow.png", iconPath.."icon_shieldabsorb_glow.png")
        modApi:copyAsset("img/combat/icons/icon_shield_miss.png", "img/combat/icons/icon_shieldabsorb_glow_miss.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_glow_effects.png", iconPath.."icon_shieldabsorb_glow_effects.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_explode_glow.png", iconPath.."icon_shieldabsorb_explode_glow.png")

        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_glow_rem.png", iconPath.."icon_shieldabsorb_glow_rem.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_glow_rem_miss.png", iconPath.."icon_shieldabsorb_glow_rem_miss.png")
        modApi:appendAsset("img/combat/icons/icon_shieldabsorb_glow_rem_full.png", iconPath.."icon_shieldabsorb_glow_rem_full.png")

    -- Shield sprites (partial)
        modApi:appendAsset("img/combat/shieldabsorb_front_partial.png", readPath.."shieldabsorb_front_partial.png")
        modApi:appendAsset("img/combat/shieldabsorb_back_partial.png", readPath.."shieldabsorb_back_partial.png")

        modApi:appendAsset("img/combat/shieldabsorb2_front_partial.png", readPath.."shieldabsorb2_front_partial.png")
        modApi:appendAsset("img/combat/shieldabsorb2_back_partial.png", readPath.."shieldabsorb2_back_partial.png")
    
        modApi:appendAsset("img/combat/shieldabsorbdam_front_partial.png", readPath.."shieldabsorbdam_front_partial.png")
        modApi:appendAsset("img/combat/shieldabsorbdam_back_partial.png", readPath.."shieldabsorbdam_back_partial.png")
        
        modApi:appendAsset("img/combat/shieldabsorbtrain_back_partial.png", readPath.."shieldabsorbtrain_back_partial.png")
        modApi:appendAsset("img/combat/shieldabsorbtrain_front_partial.png", readPath.."shieldabsorbtrain_front_partial.png")
    -- Shield sprites (full)
        modApi:appendAsset("img/combat/shieldabsorb_front.png", readPath.."shieldabsorb_front.png")
        modApi:appendAsset("img/combat/shieldabsorb_back.png", readPath.."shieldabsorb_back.png")
        
        modApi:appendAsset("img/combat/shieldabsorb2_front.png", readPath.."shieldabsorb2_front.png")
        modApi:appendAsset("img/combat/shieldabsorb2_back.png", readPath.."shieldabsorb2_back.png")
        
        modApi:appendAsset("img/combat/shieldabsorbdam_front.png", readPath.."shieldabsorbdam_front.png")
        
        modApi:appendAsset("img/combat/shieldabsorbtrain_back.png", readPath.."shieldabsorbtrain_back.png")
        modApi:appendAsset("img/combat/shieldabsorbtrain_front.png", readPath.."shieldabsorbtrain_front.png")
    -- Damage sprites
        --for i = 0, 18 do
        --    modApi:appendAsset("img/combat/icons/damage_" .. i .. ".png", iconPath.."damage_" .. i .. ".png")
        --end
        modApi:appendAsset("img/combat/icons/damagedoubled.png", iconPath.."damagedoubled.png")
        modApi:copyAsset("img/combat/icons/damage_dash.png","img/combat/icons/damage_dash.png")

    -- Animation Registrations
        --Shield anims (partial)
            ANIMS.AbsorbShield_Front_Partial = Animation:new{
                Image = "combat/shieldabsorb_front_partial.png",
                NumFrames = 1, Loop = false, PosX = -23,
                PosY = -4, Time = 0, Layer = LAYER_FRONT}
            ANIMS.AbsorbShield_Back_Partial = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorb_back_partial.png",
                Layer = LAYER_BACK}

            ANIMS.AbsorbShield2_Front_Partial = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorb2_front_partial.png",
                PosX = -26, PosY = -15,}
            ANIMS.AbsorbShield2_Back_Partial = ANIMS.AbsorbShield2_Front_Partial:new{
                Image = "combat/shieldabsorb2_back_partial.png",
                Layer = LAYER_BACK}

            ANIMS.AbsorbShield_Dam_Front_Partial = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorbdam_front_partial.png",
                PosX = -25, PosY = -8,}
            ANIMS.AbsorbShield_Dam_Back_Partial = ANIMS.AbsorbShield_Dam_Front_Partial:new{
                Image = "combat/shieldabsorbdam_back_partial.png",}
            ANIMS.AbsorbShield_Train_Front_Partial = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorbtrain_front_partial.png",
                PosX = -51, PosY = -6}
            ANIMS.AbsorbShield_Train_Back_Partial = ANIMS.AbsorbShield_Train_Front_Partial:new{
                Image = "combat/shieldabsorbtrain_back_partial.png"}
                
            local dummyMap = {
                ["AbsorbShield_Front_Partial_dummy"] = "AbsorbShield_Front_Partial",
                ["AbsorbShield_Back_Partial_dummy"] = "AbsorbShield_Back_Partial",
                ["AbsorbShield_Front_dummy"]         = "AbsorbShield_Front",
                ["AbsorbShield_Back_dummy"]          = "AbsorbShield_Back"
            }

            for dummyName, baseName in pairs(dummyMap) do
                if ANIMS[baseName] then
                    ANIMS[dummyName] = ANIMS[baseName]:new{ Time = 2 }
                end
            end
            for dummyName, baseName in pairs(dummyMap) do
                if ANIMS[baseName] then
                    ANIMS[dummyName.."1.5"] = ANIMS[baseName]:new{ Time = 1.5 }
                end
            end
            for dummyName, baseName in pairs(dummyMap) do
                if ANIMS[baseName] then
                    ANIMS[dummyName.."1"] = ANIMS[baseName]:new{ Time = 1 }
                end
            end
        --Shield anims (full)
            ANIMS.AbsorbShield_Front = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorb_front.png"
            }
            ANIMS.AbsorbShield_Back = ANIMS.AbsorbShield_Front_Partial:new{
                Image = "combat/shieldabsorb_back.png",
                Layer = LAYER_BACK,
            }
            ANIMS.AbsorbShield2_Front = ANIMS.AbsorbShield2_Front_Partial:new{
                Image = "combat/shieldabsorb2_front.png"
            }
            ANIMS.AbsorbShield2_Back = ANIMS.AbsorbShield2_Front_Partial:new{
                Image = "combat/shieldabsorb2_back.png",
                Layer = LAYER_BACK,
            }

        -- Damage Icon animations
            for i = 0, 18 do
                ANIMS["StoredDamageNumber_"..i] = Animation:new{
                    Image = "combat/icons/damage_"..i..".png" ,
                    NumFrames = 1, Loop = false, PosX = -9,
                    PosY = -4, Time = 0, Layer = LAYER_SKY
                }
            end
            ANIMS.StoredDamage_x2 = ANIMS.StoredDamageNumber_0:new{
                Image = "combat/icons/damagedoubled.png", PosX = 1,
            }
            ANIMS.StoredDamage_Dash = Animation:new{
                Image = "combat/icons/damage_dash.png",
                NumFrames = 1, Loop = false, PosX = -19,
                PosY = -4, Time = 0, Layer = LAYER_SKY
            }
        -- Icon-Animations for shields
            ANIMS.icon_shieldabsorb_dummy = Animation:new{
                Image = "combat/icons/icon_shieldabsorbpartial_glow.png",
                NumFrames = 1,
                Loop = false,
                PosX = -30,
                PosY = 7,
                Time = 0,
                Layer = LAYER_FRONT
            }
            ANIMS.icon_shieldabsorb_dummy2 = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorb_glow.png",
            }
            ANIMS.icon_shieldabsorb_dummy_off = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorbpartial_glow_miss.png",}
            ANIMS.icon_shieldabsorb_dummy_off2 = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorb_glow_miss.png",}
            ANIMS.icon_shieldabsorb_dummy_rem = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorbpartial_glow_rem.png",}
            ANIMS.icon_shieldabsorb_dummy_rem2 = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorb_glow_rem.png",}
            ANIMS.icon_shieldabsorb_dummy_rem_full = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorb_glow_rem_full.png",}
            ANIMS.icon_shieldabsorb_dummy_rem_miss = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorbpartial_glow_rem_miss.png",}
            ANIMS.icon_shieldabsorb_dummy_rem_miss2 = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorb_glow_rem_miss.png",}
            ANIMS.icon_shieldabsorb_dummy_zoltan = ANIMS.icon_shieldabsorb_dummy:new{
                Image = "combat/icons/icon_shieldabsorbpartial_zoltan.png",}
            ANIMS.icon_shieldabsorb_anim = Animation:new{
                Image = "combat/icons/icon_shieldabsorbpartial_anim.png",
                NumFrames = 6,
                Loop = false,
                PosX = 5,
                PosY = 7,
                Time = 0.15,
                Layer = LAYER_FRONT
            }
            ANIMS.icon_shieldabsorb_explode = ANIMS.icon_shieldabsorb_anim:new{
                Image = "combat/icons/icon_shieldabsorb_explode_glow.png",
                NumFrames = 1,
                Time = 0,
            }
            ANIMS.AbsorbShield_Glow_fire = Animation:new{ 
                Image = "combat/icons/icon_shieldabsorb_glow_effects.png", 
                NumFrames = 6, 
                Frames = {0},
                PosX = -12, PosY = 10,
            }
            ANIMS.AbsorbShield_Glow_frozen = ANIMS.AbsorbShield_Glow_fire:new{
                Frames = {1} 
            }
            ANIMS.AbsorbShield_Glow_acid = ANIMS.AbsorbShield_Glow_fire:new{
                Frames = {2} 
            }
            ANIMS.AbsorbShield_Glow_smoke = ANIMS.AbsorbShield_Glow_fire:new{
                Frames = {3} 
            }
            ANIMS.AbsorbShield_Glow_crack = ANIMS.AbsorbShield_Glow_fire:new{
                Frames = {4}
            }
            ANIMS.AbsorbShield_Glow_flip = ANIMS.AbsorbShield_Glow_fire:new{
                Frames = {5}
            }
    -- Icon locations
        Location["combat/icons/icon_shieldabsorb_glow.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorb_glow_miss.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorbpartial.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorbpartial_glow.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorbpartial_glow_miss.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorbpartial_glow_rem.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorb_glow_rem.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorb_glow_rem_full.png"] = Point(-30, 7)
        Location["combat/icons/icon_shieldabsorb_glow_effects.png"] = Point(-12,10)
