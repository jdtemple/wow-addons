--[[ ==============================================================================
    Knowledge Biggins - Detection Engine
    ------------------------------------------------------------------------------
    Universal profession knowledge and skill item detection via dynamic tooltip line
    scanning and instant block list exclusion.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local ipairs                   = ipairs
local type                     = type
local math_max                 = math.max
local table_insert             = table.insert
local table_sort               = table.sort

local C_Container              = C_Container
local C_TooltipInfo            = C_TooltipInfo
local C_Item                   = C_Item
local TooltipUtil              = TooltipUtil

local NUM_TOTAL_EQUIPPED_BAG_SLOTS = NUM_TOTAL_EQUIPPED_BAG_SLOTS
local ITEM_OPENABLE                = ITEM_OPENABLE
local ITEM_ALREADY_KNOWN           = ITEM_ALREADY_KNOWN
local LOCKED                       = LOCKED

addon.knowledgeItemCache = {}

function addon:IsDefaultKnowledgeItem(bag, slot, itemID, itemLink)
    if not itemID then return false end

    -- Check if item data is cached by client; request if missing
    if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
    end

    if not C_TooltipInfo then return false end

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
        return false
    end

    if TooltipUtil and TooltipUtil.SurfaceArgs then
        TooltipUtil.SurfaceArgs(data)
    end

    for _, line in ipairs(data.lines) do
        local text = line.leftText
        if not text and line.args then
            for _, arg in ipairs(line.args) do
                if arg and arg.stringVal and type(arg.stringVal) == "string" and arg.stringVal ~= "" then
                    text = arg.stringVal
                    break
                end
            end
        end

        if text and type(text) == "string" then
            local lower = text:lower()
            -- Match standard Blizzard profession knowledge and skill patterns (case-insensitive)
            if lower:find("study to")
                or lower:find("increase.-knowledge")
                or lower:find("grant.-knowledge")
                or lower:find("gain.-knowledge")
                or lower:find("increase your .- skill") then
                return true
            end
        end
    end

    return false
end

function addon:IsOpenableItem(bag, slot, itemID, itemLink)
    if not itemID then return false end

    -- Check if item data is cached by client; request if missing
    if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
    end

    if not C_TooltipInfo then
        if bag and slot and C_Container and C_Container.GetContainerItemInfo then
            local info = C_Container.GetContainerItemInfo(bag, slot)
            return (info and info.hasLoot) or false
        end
        return false
    end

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
        if bag and slot and C_Container and C_Container.GetContainerItemInfo then
            local info = C_Container.GetContainerItemInfo(bag, slot)
            return (info and info.hasLoot) or false
        end
        return false
    end

    if TooltipUtil and TooltipUtil.SurfaceArgs then
        TooltipUtil.SurfaceArgs(data)
    end

    local isOpenable = false
    local isLocked = false

    for _, line in ipairs(data.lines) do
        local text = line.leftText
        if not text and line.args then
            for _, arg in ipairs(line.args) do
                if arg and arg.stringVal and type(arg.stringVal) == "string" and arg.stringVal ~= "" then
                    text = arg.stringVal
                    break
                end
            end
        end

        if text and type(text) == "string" then
            -- Check for locked requirement (e.g. locked lockbox)
            if (LOCKED and text:find(LOCKED, 1, true)) or text:lower() == "locked" then
                isLocked = true
            end

            -- Check for Blizzard's localized ITEM_OPENABLE (<Right Click to Open>)
            if ITEM_OPENABLE and text:find(ITEM_OPENABLE, 1, true) then
                isOpenable = true
            end

            local lower = text:lower()
            if lower:find("right click to open")
                or lower:find("<right click to open>")
                or lower:find("click to open")
                or lower:find("^use: open ")
                or lower:find("^use: open to ") then
                isOpenable = true
            end
        end
    end

    if isLocked then
        return false
    end

    if isOpenable then
        return true
    end

    -- Fall back to hasLoot if tooltip didn't explicitly have the line but engine marked hasLoot
    if bag and slot and C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and info.hasLoot then
            return true
        end
    end

    return false
end

function addon:IsCollectionItem(bag, slot, itemID, itemLink)
    if not itemID then return false end

    -- Check if item data is cached by client; request if missing
    if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
    end

    local link = itemLink
    if not link and bag and slot and C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and info.hyperlink then
            link = info.hyperlink
        end
    end

    if not C_TooltipInfo then return false end

    local data = nil
    if bag and slot and C_TooltipInfo.GetBagItem then
        data = C_TooltipInfo.GetBagItem(bag, slot)
    end
    if (not data or not data.lines or #data.lines == 0) and link and C_TooltipInfo.GetHyperlink then
        data = C_TooltipInfo.GetHyperlink(link)
    end
    if (not data or not data.lines or #data.lines == 0) and C_TooltipInfo.GetItemByID then
        data = C_TooltipInfo.GetItemByID(itemID)
    end

    if not data or not data.lines or #data.lines == 0 then
        return false
    end

    if TooltipUtil and TooltipUtil.SurfaceArgs then
        TooltipUtil.SurfaceArgs(data)
    end

    local isCollection = false
    local alreadyKnown = false

    for _, line in ipairs(data.lines) do
        local text = line.leftText
        if not text and line.args then
            for _, arg in ipairs(line.args) do
                if arg and arg.stringVal and type(arg.stringVal) == "string" and arg.stringVal ~= "" then
                    text = arg.stringVal
                    break
                end
            end
        end

        if text and type(text) == "string" then
            -- Guardrail: Skip if already collected/learned
            if (ITEM_ALREADY_KNOWN and text:find(ITEM_ALREADY_KNOWN, 1, true)) or text:lower() == "already known" then
                alreadyKnown = true
            end

            local lower = text:lower()

            -- 1. Midnight Player Housing Decor
            if lower:find("add.-decor to your house chest")
                or lower:find("add this decor to your house chest")
                or lower:find("housing decor") then
                isCollection = true
            end

            -- 2. Toys
            if lower:find("adds this toy to your toy box")
                or lower:find("add this toy to your toy box") then
                isCollection = true
            end

            -- 3. Mounts
            if lower:find("teaches you how to summon this mount")
                or lower:find("teach you how to summon this mount") then
                isCollection = true
            end
        end
    end

    if alreadyKnown then
        return false
    end

    return isCollection
end

function addon:IsKnowledgeItem(bag, slot, itemID, itemLink)
    if not itemID then return false, nil end

    local db = KnowledgeBigginsDB or addon.defaults

    -- 1. Blacklist / Block List Check (Highest Priority - instant discard)
    if db.blacklist and db.blacklist[itemID] then
        return false, nil
    end

    -- 2. Cache Check (Instant hit for confirmed knowledge items)
    if addon.knowledgeItemCache[itemID] then
        return true, 1
    end

    -- 3. Dynamic Tooltip Evaluation for Profession Knowledge
    if addon:IsDefaultKnowledgeItem(bag, slot, itemID, itemLink) then
        addon.knowledgeItemCache[itemID] = true
        return true, 1
    end

    -- 4. Dynamic Evaluation for Openable Containers & Pouches (Default: Enabled)
    if (db.detectOpenable ~= false) and addon:IsOpenableItem(bag, slot, itemID, itemLink) then
        addon.knowledgeItemCache[itemID] = true
        return true, 2
    end

    -- 5. Dynamic Evaluation for Collections (Decor, Mounts, Toys)
    -- Intentionally evaluated dynamically without static caching to ensure "Already known" status is fresh
    if (db.detectCollections ~= false) and addon:IsCollectionItem(bag, slot, itemID, itemLink) then
        return true, 3
    end

    return false, nil
end

function addon:ScanBagsForKnowledge()
    local found = {}
    if not C_Container or not C_Container.GetContainerNumSlots then
        return found
    end

    local db = KnowledgeBigginsDB or addon.defaults
    local maxBag = math_max(5, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5)
    for bag = 0, maxBag do
        local numSlots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local isMatch, category = addon:IsKnowledgeItem(bag, slot, info.itemID, info.hyperlink)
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
                    })
                end
            end
        end
    end

    if #found > 1 then
        local sortOrder = db.sortOrder or "name"

        table_sort(found, function(a, b)
            -- 1. Primary sort by user-configured order
            if sortOrder == "category" then
                if a.category ~= b.category then
                    return a.category < b.category
                end
            elseif sortOrder == "quality" then
                if a.quality ~= b.quality then
                    return a.quality > b.quality -- Higher quality first
                end
            elseif sortOrder == "loot" then
                if a.lootIndex ~= b.lootIndex then
                    return a.lootIndex < b.lootIndex -- Earlier looted items first
                end
            else -- "name" (Default)
                local aName = a.name:lower()
                local bName = b.name:lower()
                if aName ~= bName then
                    return aName < bName
                end
            end

            -- 2. Secondary: Group identical items together
            if a.itemID ~= b.itemID then
                local aName = a.name:lower()
                local bName = b.name:lower()
                if aName ~= bName then
                    return aName < bName
                end
                return a.itemID < b.itemID
            end

            -- 3. Tertiary: Deterministic bag slot ordering (Bag 0 -> 5, Slot 1 -> N)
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

