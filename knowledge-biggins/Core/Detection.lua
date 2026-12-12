--[[ ==============================================================================
    Knowledge Biggins - Detection Engine
    ------------------------------------------------------------------------------
    Universal profession knowledge, openable container, and collection item
    detection via single-pass tooltip scanning with positive & negative caching.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local ipairs                   = ipairs
local type                     = type
local wipe                     = wipe
local math_max                 = math.max
local table_insert             = table.insert
local table_sort               = table.sort

local C_Container              = C_Container
local C_TooltipInfo            = C_TooltipInfo
local C_Item                   = C_Item
local C_Spell                  = C_Spell
local C_SpellBook              = C_SpellBook
local TooltipUtil              = TooltipUtil
local GetTime                  = GetTime
local IsPlayerSpell            = IsPlayerSpell
local GetSpellInfo             = GetSpellInfo

local PICK_LOCK_SPELL_IDS      = { 1804, 312480 } -- Rogue Pick Lock, Mechagnome Skeleton Pinkie Pick Lock

--- Returns the localized Pick Lock spell name if the player knows Rogue or Mechagnome Pick Lock.
function addon:GetPickLockSpellName()
    for _, spellID in ipairs(PICK_LOCK_SPELL_IDS) do
        local known = (C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(spellID))
            or (IsPlayerSpell and IsPlayerSpell(spellID))
        if known then
            local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID))
                or (GetSpellInfo and GetSpellInfo(spellID))
            return name or "Pick Lock"
        end
    end
    return nil
end

local NUM_TOTAL_EQUIPPED_BAG_SLOTS = NUM_TOTAL_EQUIPPED_BAG_SLOTS
local ITEM_OPENABLE                = ITEM_OPENABLE
local ITEM_ALREADY_KNOWN           = ITEM_ALREADY_KNOWN
local LOCKED                       = LOCKED

-- Positive & negative per-session caches (itemID -> category / true)
addon.knowledgeItemCache = {}
addon.openableItemCache  = {}
addon.nonMatchCache      = {}
addon.nonMatchPending    = {}

function addon:ClearDetectionCache()
    wipe(addon.knowledgeItemCache)
    wipe(addon.openableItemCache)
    wipe(addon.nonMatchCache)
    wipe(addon.nonMatchPending)
end

local function ExtractLineText(line)
    local text = line.leftText
    if not text and line.args then
        for _, arg in ipairs(line.args) do
            if arg and arg.stringVal and type(arg.stringVal) == "string" and arg.stringVal ~= "" then
                return arg.stringVal
            end
        end
    end
    return text
end

local function FetchTooltipData(bag, slot, itemID, itemLink)
    if not itemID then return nil end

    if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        return nil
    end

    if not C_TooltipInfo then return nil end

    local data = nil
    if bag and slot and C_TooltipInfo.GetBagItem then
        data = C_TooltipInfo.GetBagItem(bag, slot)
    end
    if (not data or not data.lines or #data.lines == 0) and itemLink and C_TooltipInfo.GetHyperlink then
        data = C_TooltipInfo.GetHyperlink(itemLink)
    end
    if (not data or not data.lines or #data.lines == 0) and C_TooltipInfo.GetItemByID then
        data = C_TooltipInfo.GetItemByID(itemID)
    end

    if not data or not data.lines or #data.lines == 0 then
        return nil
    end

    if TooltipUtil and TooltipUtil.SurfaceArgs then
        TooltipUtil.SurfaceArgs(data)
    end

    return data
end

local function EvaluateTooltipLines(data)
    local isKnowledge      = false
    local isOpenable       = false
    local isLocked         = false
    local lockpickSkillMet = true
    local isCollection     = false
    local alreadyKnown     = false
    local isRetrieving     = false
    local hasUseLine       = false

    for _, line in ipairs(data.lines) do
        local text = ExtractLineText(line)
        if text and type(text) == "string" then
            local lower = text:lower()
            if lower:find("^use:") or lower:find("right click", 1, true) then
                hasUseLine = true
            end
            if (RETRIEVING_ITEM_INFO and text:find(RETRIEVING_ITEM_INFO, 1, true)) or lower:find("retrieving item information", 1, true) then
                isRetrieving = true
            end
            if (LOCKED and text:find(LOCKED, 1, true)) or lower == "locked" then
                isLocked = true
            end
            if lower:find("requires lockpicking", 1, true) then
                local c = line.leftColor
                if c and c.r and c.r > 0.8 and (c.g or 1) < 0.35 and (c.b or 1) < 0.35 then
                    lockpickSkillMet = false
                end
            end
            if ITEM_OPENABLE and text:find(ITEM_OPENABLE, 1, true) then
                isOpenable = true
            end
            if (ITEM_ALREADY_KNOWN and text:find(ITEM_ALREADY_KNOWN, 1, true)) or lower == "already known" then
                alreadyKnown = true
            end

            -- 1. Profession Knowledge & Skill Items
            if lower:find("study to")
                or lower:find("increase.-knowledge")
                or lower:find("grant.-knowledge")
                or lower:find("gain.-knowledge")
                or lower:find("increase your .- skill") then
                isKnowledge = true
            end

            -- 2. Openable Containers & Pouches
            if lower:find("right click to open")
                or lower:find("<right click to open>")
                or lower:find("click to open")
                or lower:find("^use: open ")
                or lower:find("^use: open to ") then
                isOpenable = true
            end

            -- 3. Collections (Housing Decor, Toys, Mounts)
            if lower:find("add.-decor to your house chest")
                or lower:find("add this decor to your house chest")
                or lower:find("housing decor")
                or lower:find("adds this toy to your toy box")
                or lower:find("add this toy to your toy box")
                or lower:find("teaches you how to summon this mount")
                or lower:find("teach you how to summon this mount") then
                isCollection = true
            end
        end
    end

    return isKnowledge, (isOpenable and not isLocked), (isCollection and not alreadyKnown), isRetrieving, hasUseLine, isLocked, lockpickSkillMet
end

function addon:IsDefaultKnowledgeItem(bag, slot, itemID, itemLink)
    local data = FetchTooltipData(bag, slot, itemID, itemLink)
    if not data then return false end
    local isKnowledge = EvaluateTooltipLines(data)
    return isKnowledge
end

function addon:IsOpenableItem(bag, slot, itemID, itemLink, containerInfo)
    local data = FetchTooltipData(bag, slot, itemID, itemLink)
    if data then
        local _, isOpenable = EvaluateTooltipLines(data)
        if isOpenable then
            return true
        end
    end
    local info = containerInfo or (bag and slot and C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot))
    return (info and info.hasLoot) or false
end

function addon:IsCollectionItem(bag, slot, itemID, itemLink)
    local link = itemLink
    if not link and bag and slot and C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and info.hyperlink then
            link = info.hyperlink
        end
    end
    local data = FetchTooltipData(bag, slot, itemID, link)
    if not data then return false end
    local _, _, isCollection = EvaluateTooltipLines(data)
    return isCollection
end

function addon:IsKnowledgeItem(bag, slot, itemID, itemLink, containerInfo)
    if not itemID then return false, nil end

    local db = KnowledgeBigginsDB or addon.defaults

    -- 1. Blacklist / Block List Check (Highest Priority - instant discard)
    if db.blacklist and db.blacklist[itemID] then
        return false, nil
    end

    -- 1b. Weekly-capped Treatise Check (auto-hides extra copies once read this week, returns on Tuesday reset)
    if addon.IsItemOnWeeklyCooldown and addon:IsItemOnWeeklyCooldown(itemID) then
        return false, nil
    end

    -- 2. Positive Cache Hits (Instant O(1); lockboxes are always checked per-slot for current Locked state)
    if addon.knowledgeItemCache[itemID] then
        return true, 1, false
    end
    if (db.detectOpenable ~= false) and addon.openableItemCache[itemID] == true then
        return true, 2, false
    end

    -- 3. Negative Cache Hit (Instant O(1) skip for reagents, gear, consumables, etc.)
    if addon.nonMatchCache[itemID] then
        return false, nil
    end

    -- 4. Single-pass tooltip evaluation (1 C_TooltipInfo call instead of 3)
    local data = FetchTooltipData(bag, slot, itemID, itemLink)
    if not data then
        if (db.detectOpenable ~= false) and containerInfo and containerInfo.hasLoot and addon.openableItemCache[itemID] ~= "lockbox" then
            addon.openableItemCache[itemID] = true
            return true, 2, false
        end
        return false, nil
    end

    local isKnowledge, isOpenable, isCollection, isRetrieving, hasUseLine, isLocked, lockpickSkillMet = EvaluateTooltipLines(data)

    if isKnowledge then
        addon.knowledgeItemCache[itemID] = true
        return true, 1, false
    end

    if isLocked then
        -- Locked and unlocked lockboxes share the same itemID; mark as "lockbox" so each slot is checked live.
        addon.openableItemCache[itemID] = "lockbox"
        if db.detectOpenable == false then
            return false, nil
        end
        if lockpickSkillMet and addon:GetPickLockSpellName() ~= nil then
            return true, 2, true
        end
        return false, nil
    end

    if isOpenable or (containerInfo and containerInfo.hasLoot) then
        if addon.openableItemCache[itemID] ~= "lockbox" then
            addon.openableItemCache[itemID] = true
        end
        if db.detectOpenable ~= false then
            return true, 2, false
        end
        return false, nil
    end

    if isCollection then
        -- Not cached negatively so "Already known" status stays fresh
        if db.detectCollections ~= false then
            return true, 3
        end
        return false, nil
    end

    -- Confirmed non-knowledge / non-openable / non-collection item: cache negatively
    -- Skip negative caching if tooltip is incomplete (retrieving, < 2 lines, or usable spell without Use: line yet),
    -- and require a 1.5s grace period so freshly looted items are not locked out prematurely.
    local hasSpell = C_Item and C_Item.GetItemSpell and (C_Item.GetItemSpell(itemID) ~= nil)
    local tooltipIncomplete = isRetrieving or not data.lines or #data.lines < 2 or (hasSpell and not hasUseLine)
    if not tooltipIncomplete then
        local now = GetTime()
        local firstSeen = addon.nonMatchPending[itemID]
        if not firstSeen then
            addon.nonMatchPending[itemID] = now
        elseif (now - firstSeen) >= 1.5 then
            addon.nonMatchPending[itemID] = nil
            addon.nonMatchCache[itemID] = true
        end
    end
    return false, nil
end

function addon:ScanBagsForKnowledge()
    local found = {}
    if not C_Container or not C_Container.GetContainerNumSlots then
        return found
    end

    local db = KnowledgeBigginsDB or addon.defaults
    local blacklist = db.blacklist
    local nonMatchCache = addon.nonMatchCache
    local getItemID = C_Container.GetContainerItemID
    local maxBag = math_max(5, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5)
    for bag = 0, maxBag do
        local numSlots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, numSlots do
            local itemID = getItemID and getItemID(bag, slot)
            local skip = itemID and ((nonMatchCache and nonMatchCache[itemID]) or (blacklist and blacklist[itemID]))
            if (itemID or not getItemID) and not skip then
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID then
                    local isMatch, category, isLocked = addon:IsKnowledgeItem(bag, slot, info.itemID, info.hyperlink, info)
                    if isMatch then
                        local name = (info.hyperlink and info.hyperlink:match("%[(.-)%]")) or (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(info.itemID)) or ""
                        local quality = info.quality or (C_Item and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(info.itemID)) or 1
                        local lootIdx = (addon.lootOrderHistory and addon.lootOrderHistory[info.itemID]) or 999999
                        table_insert(found, {
                            bag = bag,
                            slot = slot,
                            itemID = info.itemID,
                            icon = info.iconFileID or 134400,
                            count = info.stackCount or 1,
                            link = info.hyperlink,
                            category = category or 1,
                            quality = quality,
                            name = name,
                            lootIndex = lootIdx,
                            isLocked = isLocked or false,
                        })
                    end
                end
            end
        end
    end

    if #found > 1 then
        local sortOrder = db.sortOrder or "name"

        table_sort(found, function(a, b)
            if sortOrder == "category" then
                if a.category ~= b.category then
                    return a.category < b.category
                end
            elseif sortOrder == "quality" then
                if a.quality ~= b.quality then
                    return a.quality > b.quality
                end
            elseif sortOrder == "loot" then
                if a.lootIndex ~= b.lootIndex then
                    return a.lootIndex < b.lootIndex
                end
            else
                local aName = a.name:lower()
                local bName = b.name:lower()
                if aName ~= bName then
                    return aName < bName
                end
            end

            if a.itemID ~= b.itemID then
                local aName = a.name:lower()
                local bName = b.name:lower()
                if aName ~= bName then
                    return aName < bName
                end
                return a.itemID < b.itemID
            end

            if a.bag ~= b.bag then
                return a.bag < b.bag
            end
            return a.slot < b.slot
        end)
    end

    return found
end

function addon:GetQueueSummary()
    local items = addon:ScanBagsForKnowledge()
    local queue = {}
    local totalItems = 0

    for _, it in ipairs(items) do
        totalItems = totalItems + (it.count or 1)
        local last = queue[#queue]
        if last and last.itemID == it.itemID then
            last.totalCount = last.totalCount + (it.count or 1)
            last.slotCount = last.slotCount + 1
        else
            table_insert(queue, {
                itemID = it.itemID,
                link = it.link,
                name = it.name,
                bag = it.bag,
                slot = it.slot,
                quality = it.quality,
                category = it.category,
                totalCount = it.count or 1,
                slotCount = 1,
            })
        end
    end

    return queue, totalItems, #items
end
