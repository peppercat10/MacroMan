local _, addon = ...

local battle, defensive, berserker = 2457, 71, 2458
local cat, bear, direBear = 768, 5487, 9634
local bearForms = { direBear, bear }
local catForm = { cat }
local feralForms = { direBear, bear, cat }
local battleStance = { battle }
local defensiveStance = { defensive }
local berserkerStance = { berserker }
local battleOrDefensive = { battle, defensive }
local battleOrBerserker = { battle, berserker }

-- Keys are representative spell IDs. Other ranks match the client's localized name.
addon.rules = {
    DRUID = {
        [5211] = { forms = bearForms }, -- Bash
        [417141] = { forms = feralForms }, -- Berserk
        [5209] = { forms = bearForms }, -- Challenging Roar
        [1082] = { forms = catForm }, -- Claw
        [8998] = { forms = catForm }, -- Cower
        [1850] = { forms = catForm }, -- Dash
        [99] = { forms = bearForms }, -- Demoralizing Roar
        [5229] = { forms = bearForms }, -- Enrage
        [1238122] = { forms = feralForms }, -- Feral Charge
        [1328618] = { forms = catForm }, -- Ferocious Bite
        [22842] = { forms = bearForms }, -- Frenzied Regeneration
        [6795] = { forms = bearForms }, -- Growl
        [414644] = { forms = bearForms }, -- Lacerate
        [6807] = { forms = bearForms }, -- Maul
        [9005] = { forms = catForm, stealth = 5215 }, -- Pounce
        [407995] = { forms = bearForms }, -- Primal Bite
        [5215] = { forms = catForm, preventToggle = true }, -- Prowl
        [1822] = { forms = catForm }, -- Rake
        [6785] = { forms = catForm, stealth = 5215 }, -- Ravage
        [1079] = { forms = catForm }, -- Rip
        [1322605] = { forms = catForm }, -- Shifting Power
        [5221] = { forms = catForm }, -- Shred
        [410176] = { forms = feralForms }, -- Skull Bash
        [779] = { forms = bearForms }, -- Swipe
        [5225] = { forms = catForm }, -- Track Humanoids
    },
    WARRIOR = {
        [18499] = { forms = berserkerStance }, -- Berserker Rage
        [100] = { forms = battleStance, talent = 1310317, talentForms = battleOrDefensive }, -- Charge / Vanguard
        [676] = { forms = defensiveStance }, -- Disarm
        [5308] = { forms = battleOrBerserker }, -- Execute
        [1715] = { forms = battleOrBerserker }, -- Hamstring
        [20252] = { forms = berserkerStance }, -- Intercept
        [694] = { forms = battleStance }, -- Mocking Blow
        [7384] = { forms = battleStance }, -- Overpower
        [6552] = { forms = berserkerStance }, -- Pummel
        [1719] = { forms = berserkerStance }, -- Recklessness
        [772] = { forms = battleOrDefensive }, -- Rend
        [20230] = { forms = battleStance }, -- Retaliation
        [6572] = { forms = defensiveStance }, -- Revenge
        [72] = { forms = battleOrDefensive }, -- Shield Bash
        [2565] = { forms = defensiveStance }, -- Shield Block
        [871] = { forms = defensiveStance }, -- Shield Wall
        [1310222] = { forms = battleStance }, -- Spearing Strike
        [12292] = { forms = battleStance }, -- Sweeping Strikes
        [355] = { forms = defensiveStance }, -- Taunt
        [6343] = { forms = battleOrDefensive }, -- Thunder Clap
        [1680] = { forms = berserkerStance }, -- Whirlwind
    },
    ROGUE = {
        [8676] = { stealth = 1784, canCastWithProc = true }, -- Ambush
        [1833] = { stealth = 1784 }, -- Cheap Shot
        [703] = { stealth = 1784, canCastWithProc = true }, -- Garrote
        [921] = { stealth = 1784 }, -- Pick Pocket
        [6770] = { stealth = 1784 }, -- Sap
    },
}
