local _, addon = ...
local spellBank = Enum.SpellBookSpellBank.Player
local spellItem = Enum.SpellBookItemType.Spell
local macroLimits = Constants.MacroConsts
local questionMarkIcon = "INV_Misc_QuestionMark"

local function say(message)
    print("|cff83c5ffMacroMan|r " .. message)
end

local function readSpellbook()
    local byName, byID = {}, {}
    for lineIndex = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local line = C_SpellBook.GetSpellBookSkillLineInfo(lineIndex)
        if line then
            for slot = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
                local item = C_SpellBook.GetSpellBookItemInfo(slot, spellBank)
                if item and item.itemType == spellItem and not item.isPassive and not item.isOffSpec
                    and item.spellID and item.name and item.name ~= "" then
                    local subtext = item.subName
                    if not subtext or subtext == "" then
                        subtext = C_Spell.GetSpellSubtext(item.spellID)
                    end
                    local rank = subtext and tonumber(subtext:match("%d+"))
                    local spell = {
                        name = item.name,
                        rank = rank or 0,
                        castName = rank and (item.name .. "(" .. subtext .. ")") or item.name,
                    }
                    local previous = byName[item.name]
                    if not previous or spell.rank >= previous.rank then
                        byName[item.name] = spell
                    end
                    byID[item.spellID] = spell
                    byID[item.actionID or item.spellID] = spell
                end
            end
        end
    end
    return byName, byID
end

local function readForms()
    local forms = {}
    for index = 1, GetNumShapeshiftForms() do
        local _, _, _, spellID = GetShapeshiftFormInfo(index)
        local name = spellID and C_Spell.GetSpellName(spellID)
        if name then
            forms[spellID] = { index = index, name = name }
        end
    end
    return forms
end

local function hasTalent(spellID)
    local group = C_SpecializationInfo.GetActiveSpecGroup()
    local configID = group and C_SpecializationInfo.GetCombatConfigIDForSpecGroup(group)
    local config = configID and C_Traits.GetConfigInfo(configID)
    if not config then
        return C_SpellBook.IsSpellKnownOrInSpellBook(spellID, spellBank)
    end
    for _, treeID in ipairs(config.treeIDs) do
        for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID)) do
            local node = C_Traits.GetNodeInfo(configID, nodeID)
            local active = node and node.activeEntry
            if active and node.currentRank > 0 then
                local entry = C_Traits.GetEntryInfo(configID, active.entryID)
                local definition = entry and C_Traits.GetDefinitionInfo(entry.definitionID)
                if definition and definition.spellID == spellID then
                    return true
                end
            end
        end
    end
    return false
end

local function makeBody(spell, rule, forms, byName, byID)
    local cast = (rule.preventToggle and "!" or "") .. spell.castName
    local stealth
    if rule.stealth then
        local known = byID[rule.stealth]
        local name = (known and known.name) or C_Spell.GetSpellName(rule.stealth)
        stealth = name and (byName[name] or known)
        if not stealth then
            return nil
        end
    end

    local branches = {}
    if rule.forms then
        local allowed = rule.forms
        if rule.talent and hasTalent(rule.talent) then
            allowed = rule.talentForms
        end
        local indices, fallback = {}, nil
        for _, spellID in ipairs(allowed) do
            local form = forms[spellID]
            if form then
                indices[#indices + 1] = form.index
                fallback = fallback or form.name
            end
        end
        if not fallback then
            return nil
        end
        local condition = "form:" .. table.concat(indices, "/")
        if stealth then
            branches[#branches + 1] = "[" .. condition .. ",stealth] " .. cast
            branches[#branches + 1] = "[" .. condition .. "] !" .. stealth.castName
        else
            branches[#branches + 1] = "[" .. condition .. "] " .. cast
        end
        branches[#branches + 1] = "!" .. fallback
    else
        branches[1] = "[stealth] " .. cast
        if rule.canCastWithProc then
            branches[2] = "[nocombat] !" .. stealth.castName
            branches[3] = cast
        else
            branches[2] = "!" .. stealth.castName
        end
    end
    return "#showtooltip " .. spell.castName .. "\n/cast " .. table.concat(branches, "; ")
end

local function readMacros()
    local accountCount, characterCount = GetNumMacros()
    local characterMacros, occupied = {}, {}
    for index = 1, accountCount do
        local name = GetMacroInfo(index)
        if name then
            occupied[name:lower()] = true
        end
    end
    for slot = 1, characterCount do
        local index = macroLimits.MAX_ACCOUNT_MACROS + slot
        local name, _, body = GetMacroInfo(index)
        if name then
            occupied[name:lower()] = true
            local matches = characterMacros[name] or {}
            matches[#matches + 1] = { index = index, body = body }
            characterMacros[name] = matches
        end
    end
    return characterMacros, occupied, characterCount
end

local function shortName(name, limit)
    local characters = {}
    for character in name:gmatch("[\1-\127\194-\244][\128-\191]*") do
        if #characters == limit then
            break
        end
        characters[#characters + 1] = character
    end
    return table.concat(characters)
end

local function availableName(spellName, occupied)
    local number = 1
    while true do
        local suffix = number == 1 and "" or (" " .. number)
        local name = "MM " .. shortName(spellName, 13 - #suffix) .. suffix
        if not occupied[name:lower()] then
            return name
        end
        number = number + 1
    end
end

local function saveMacro(entry, owned)
    local macros, occupied, characterCount = readMacros()
    local existing = owned and macros[owned.name]
    if existing then
        -- Re-read by name and body because creating a macro can renumber the slots.
        if #existing ~= 1 or existing[1].body ~= owned.body then
            return nil, "edited or duplicated"
        end
        if owned.body == entry.body then
            return owned, "unchanged"
        end
    elseif characterCount >= macroLimits.MAX_CHARACTER_MACROS then
        return nil, "no character slots"
    end

    local name = existing and owned.name or availableName(entry.name, occupied)
    local ok, index
    if existing then
        ok, index = pcall(EditMacro, existing[1].index, nil, nil, entry.body)
    else
        ok, index = pcall(CreateMacro, name, questionMarkIcon, entry.body, true)
    end
    if ok and index and index > macroLimits.MAX_ACCOUNT_MACROS then
        local savedName, _, savedBody = GetMacroInfo(index)
        if savedName == name and savedBody == entry.body then
            return { name = name, body = entry.body }, existing and "updated" or "created"
        end
    end
    return nil, "WoW did not save it"
end

local function sync(report)
    local _, class = UnitClass("player")
    local rules = addon.rules[class] or {}
    local byName, byID = readSpellbook()
    local forms = readForms()
    local entries, skipped = {}, {}
    for spellID, rule in pairs(rules) do
        local known = byID[spellID]
        local name = (known and known.name) or C_Spell.GetSpellName(spellID)
        local spell = name and (byName[name] or known)
        if spell then
            local body = makeBody(spell, rule, forms, byName, byID)
            if body and #body <= 255 then
                entries[#entries + 1] = { id = spellID, name = spell.name, body = body }
            else
                skipped[#skipped + 1] = spell.name .. (body and " (macro too long)" or " (form unavailable)")
            end
        end
    end
    table.sort(entries, function(a, b) return a.name < b.name end)

    local created, updated = 0, 0
    for _, entry in ipairs(entries) do
        local owned, status = saveMacro(entry, MacroManOwnedMacros[entry.id])
        if owned then
            MacroManOwnedMacros[entry.id] = owned
            if status == "created" then
                created = created + 1
            elseif status == "updated" then
                updated = updated + 1
            end
        else
            skipped[#skipped + 1] = entry.name .. " (" .. status .. ")"
        end
    end

    if report or created + updated > 0 then
        say(("%d created, %d updated, %d skipped. See the character tab in /macro."):format(created, updated, #skipped))
    end
    if #skipped > 0 then
        table.sort(skipped)
        local details = table.concat(skipped, ", ")
        if report or details ~= addon.lastSkipped then
            say("Skipped " .. details .. ".")
        end
        addon.lastSkipped = details
    else
        addon.lastSkipped = nil
    end
end

local timer, pending, reportPending
local function requestSync(report)
    pending = true
    reportPending = reportPending or report
    if timer or InCombatLockdown() then
        return
    end
    timer = C_Timer.NewTimer(0.25, function()
        timer = nil
        if not InCombatLockdown() then
            local shouldReport = reportPending
            pending, reportPending = false, false
            sync(shouldReport)
        end
    end)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:SetScript("OnEvent", function(_, event)
    if event ~= "PLAYER_REGEN_ENABLED" or pending then
        MacroManOwnedMacros = MacroManOwnedMacros or {}
        requestSync(false)
    end
end)

SLASH_MACROMAN1 = "/macroman"
SlashCmdList.MACROMAN = function()
    MacroManOwnedMacros = MacroManOwnedMacros or {}
    if InCombatLockdown() then
        say("Sync queued until combat ends.")
    end
    requestSync(true)
end
