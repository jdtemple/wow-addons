--[[ ==============================================================================
    Knowledge Biggins - Zero-Maintenance Profession Knowledge Popup Consumer
    ------------------------------------------------------------------------------
    Author: Biggins (US-Whisperwind)
    Compatibility: World of Warcraft: Midnight / The War Within (Patch 11.x - 12.x)
    License: All Rights Reserved
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame              = CreateFrame
local InCombatLockdown         = InCombatLockdown
local PlaySound                = PlaySound
local SOUNDKIT                 = SOUNDKIT
local print                    = print
local type                     = type
local pairs                    = pairs
local ipairs                   = ipairs
local tonumber                 = tonumber
local table_insert             = table.insert
local string_format            = string.format
local CopyTable                = CopyTable
local C_Timer                  = C_Timer
local Settings                 = Settings
local LibBigginsSuite          = LibBigginsSuite

-- Defaults
addon.defaults = {
    enabled = true,
    point = "CENTER",
    xOfs = 0,
    yOfs = -140,
    scale = 1.0,
    locked = false,
    alwaysShow = false,
    glowWhenQueued = true,
    detectOpenable = true,
    detectCollections = true,
    sortOrder = "name",
    pickupSound = "wow_levelup",
    pickupSoundChannel = "SFX",
    blacklist = {},
}

local KnowledgeBiggins = {}
_G["KnowledgeBiggins"] = KnowledgeBiggins
KnowledgeBiggins.version = "2.8.0"

-- Native Blizzard Keybinding strings
_G["BINDING_HEADER_KNOWLEDGEBIGGINS_HEADER"] = "Knowledge Biggins"
_G["BINDING_CATEGORY_KNOWLEDGEBIGGINS"] = "Knowledge Biggins"
_G["BINDING_NAME_CLICK KnowledgeBigginsButton:LeftButton"] = "Use / Open / Study"

addon.isUpdatePending = false
addon.currentLootedItem = nil
addon.optionsPanel = nil
addon.lootOrderHistory = {}
addon.lootSequence = 0
addon.pendingLootSound = {}

local SELF_LOOT_PATTERNS = {}
do
    local globals = {
        LOOT_ITEM_SELF,
        LOOT_ITEM_SELF_MULTIPLE,
        LOOT_ITEM_PUSHED_SELF,
        LOOT_ITEM_PUSHED_SELF_MULTIPLE,
        LOOT_ITEM_CREATED_SELF,
        LOOT_ITEM_CREATED_SELF_MULTIPLE,
    }
    for _, fmt in ipairs(globals) do
        if type(fmt) == "string" and fmt ~= "" then
            local pat = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
            pat = pat:gsub("%%%%s", ".+"):gsub("%%%%d", "%%d+")
            SELF_LOOT_PATTERNS[#SELF_LOOT_PATTERNS + 1] = "^" .. pat .. "$"
        end
    end
end

local function IsSelfLootMessage(text)
    for i = 1, #SELF_LOOT_PATTERNS do
        if text:match(SELF_LOOT_PATTERNS[i]) then
            return true
        end
    end
    return false
end

local SKILL_RANK_UP_PATTERN
do
    local fmt = _G.SKILL_RANK_UP
    if type(fmt) == "string" and fmt ~= "" then
        local pat = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        pat = pat:gsub("%%%%%d*%%?%$?s", "(.+)"):gsub("%%%%%d*%%?%$?d", "(%%d+)")
        SKILL_RANK_UP_PATTERN = "^" .. pat .. "$"
    end
end

local FISHING_SKILL_LINES = {
    356,  -- Classic Fishing
    2592, -- Outland Fishing
    2591, -- Northrend Fishing
    2590, -- Cataclysm Fishing
    2589, -- Pandaria Fishing
    2588, -- Draenor Fishing
    2587, -- Legion Fishing
    2585, -- Kul Tiran Fishing
    2586, -- Zandalari Fishing
    2754, -- Shadowlands Fishing
    2826, -- Dragon Isles Fishing
    2876, -- Khaz Algar Fishing
    2911, -- Midnight Fishing
}

local function PrintSkillMsg(msg)
    local formatted = "|cFFFFD100Knowledge Biggins:|r " .. msg
    local numWindows = _G.NUM_CHAT_WINDOWS or 10
    if not _G.GetChatWindowMessages or not _G.GetChatWindowInfo then
        print(formatted)
        return
    end
    for i = 1, numWindows do
        local chatFrame = _G["ChatFrame" .. i]
        local _, _, _, _, _, _, isShown, _, isDocked = _G.GetChatWindowInfo(i)
        if chatFrame and (isShown or isDocked) then
            for _, msgType in ipairs({ _G.GetChatWindowMessages(i) }) do
                if msgType == "SKILL" then
                    chatFrame:AddMessage(formatted)
                    break
                end
            end
        end
    end
end

local function GetSkillMaxLevel(skillName)
    if C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID then
        if C_TradeSkillUI.GetAllProfessionTradeSkillLines then
            local lines = C_TradeSkillUI.GetAllProfessionTradeSkillLines()
            if lines then
                for _, skillLineID in ipairs(lines) do
                    local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLineID)
                    if info and info.professionName == skillName and info.maxSkillLevel and info.maxSkillLevel > 0 then
                        return info.maxSkillLevel
                    end
                end
            end
        end
        for _, skillLineID in ipairs(FISHING_SKILL_LINES) do
            local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLineID)
            if info and info.professionName == skillName and info.maxSkillLevel and info.maxSkillLevel > 0 then
                return info.maxSkillLevel
            end
        end
    end
    if GetProfessions and GetProfessionInfo then
        for _, profIndex in ipairs({ GetProfessions() }) do
            if profIndex then
                local name, _, _, maxSkillLevel = GetProfessionInfo(profIndex)
                if name == skillName and maxSkillLevel and maxSkillLevel > 0 then
                    return maxSkillLevel
                end
            end
        end
    end
    return nil
end

addon.PICKUP_SOUNDS = {
    { id = "none",               name = "None (Muted)" },
    { id = "ratchet",            name = "Clockwork Ratchet",       type = "fileid", value = 2906067 },
    { id = "gnome_f_cheer",      name = "Gnome Female Cheer",      type = "fileid", value = 540434 },
    { id = "gnome_m_cheer",      name = "Gnome Male Cheer",        type = "fileid", value = 540493 },
    { id = "goblin_f_cheer",     name = "Goblin Female Cheer",     type = "fileid", value = 541792 },
    { id = "goblin_m_cheer",     name = "Goblin Male Cheer",       type = "fileid", value = 542010 },
    { id = "mechagnome_f_cheer", name = "Mechagnome Female Cheer", type = "fileid", value = 3107638 },
    { id = "mechagnome_m_cheer", name = "Mechagnome Male Cheer",   type = "fileid", value = 3107169 },
    { id = "wow_levelup",        name = "WoW Level Up",            type = "fileid", value = 569593 },
}

function addon:PlayPickupSound(soundId, channel)
    local db = KnowledgeBigginsDB or addon.defaults
    local targetId = soundId or db.pickupSound or "wow_levelup"
    if targetId == "none" then return end

    local targetChannel = channel or db.pickupSoundChannel or "SFX"
    for i = 1, #addon.PICKUP_SOUNDS do
        local entry = addon.PICKUP_SOUNDS[i]
        if entry.id == targetId and entry.value then
            if entry.type == "soundkit" and PlaySound then
                PlaySound(entry.value, targetChannel)
            elseif PlaySoundFile then
                PlaySoundFile(entry.value, targetChannel)
            end
            return
        end
    end
end

local math_max = math.max
local NUM_TOTAL_EQUIPPED_BAG_SLOTS = NUM_TOTAL_EQUIPPED_BAG_SLOTS
local C_Container = C_Container

local seenLootIDs = {}
function addon:UpdateLootOrderTracking()
    if not C_Container or not C_Container.GetContainerNumSlots then return end
    local maxBag = math_max(5, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5)
    wipe(seenLootIDs)
    for bag = 0, maxBag do
        local numSlots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, numSlots do
            local itemID = C_Container.GetContainerItemID and C_Container.GetContainerItemID(bag, slot)
            if itemID then
                seenLootIDs[itemID] = true
                if not addon.lootOrderHistory[itemID] then
                    addon.lootSequence = (addon.lootSequence or 0) + 1
                    addon.lootOrderHistory[itemID] = addon.lootSequence
                end
            end
        end
    end
    for id in pairs(addon.lootOrderHistory) do
        if not seenLootIDs[id] then
            addon.lootOrderHistory[id] = nil
        end
    end
end

function addon:PrintMsg(msg)
    print("|cFFFFD100Knowledge Biggins:|r " .. msg)
end

function KnowledgeBiggins:ResetPosition()
    addon:ResetPosition()
end

function KnowledgeBiggins:OpenSettings()
    addon:PrintMsg("Settings panel available in Esc -> Options -> AddOns -> Biggins AddOns -> Knowledge. Type |cFFFFD100/knowledgeb help|r for commands.")
end

-- ==============================================================================
-- EVENT DISPATCHER
-- ==============================================================================

local eventFrame = CreateFrame("Frame", "KnowledgeBigginsEventFrame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("CHAT_MSG_LOOT")
eventFrame:RegisterEvent("CHAT_MSG_SKILL")
eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

eventFrame:SetScript("OnEvent", function(self, event, arg1, ...)
    if event == "ADDON_LOADED" and arg1 == addonName then
        if not KnowledgeBigginsDB then
            KnowledgeBigginsDB = CopyTable(addon.defaults)
        else
            for k, v in pairs(addon.defaults) do
                if KnowledgeBigginsDB[k] == nil then
                    if type(v) == "table" then
                        KnowledgeBigginsDB[k] = CopyTable(v)
                    else
                        KnowledgeBigginsDB[k] = v
                    end
                end
            end
        end
    elseif event == "PLAYER_LOGIN" then
        addon:ApplyPosition()
        addon:RegisterSettingsUI()
    elseif event == "PLAYER_ENTERING_WORLD" then
        addon:UpdateLootOrderTracking()
        addon:UpdateKnowledgeButton()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function()
                if not InCombatLockdown() and addon.UpdateKnowledgeButton then
                    addon:UpdateLootOrderTracking()
                    addon:UpdateKnowledgeButton()
                end
            end)
        end
    elseif event == "BAG_UPDATE_DELAYED" then
        if addon.scanTimerLoot then
            addon.scanTimerLoot:Cancel()
            addon.scanTimerLoot = nil
        end
        if addon.scanTimerFollowup then
            addon.scanTimerFollowup:Cancel()
            addon.scanTimerFollowup = nil
        end
        if addon.scanTimerPending then
            addon.scanTimerPending:Cancel()
            addon.scanTimerPending = nil
        end
        addon:UpdateLootOrderTracking()
        addon:UpdateKnowledgeButton()
        if C_Timer and C_Timer.NewTimer then
            addon.scanTimerFollowup = C_Timer.NewTimer(0.35, function()
                addon.scanTimerFollowup = nil
                if not InCombatLockdown() and addon.UpdateKnowledgeButton then
                    addon:UpdateLootOrderTracking()
                    addon:UpdateKnowledgeButton()
                    if addon.nonMatchPending and next(addon.nonMatchPending) ~= nil then
                        addon.scanTimerPending = C_Timer.NewTimer(1.5, function()
                            addon.scanTimerPending = nil
                            if not InCombatLockdown() and addon.UpdateKnowledgeButton then
                                addon:UpdateLootOrderTracking()
                                addon:UpdateKnowledgeButton()
                            end
                        end)
                    end
                end
            end)
        end
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        local loadedItemID, success = arg1, ...
        if success and loadedItemID and not (addon.nonMatchCache and addon.nonMatchCache[loadedItemID]) then
            addon:UpdateKnowledgeButton()
        end
    elseif event == "CHAT_MSG_SKILL" then
        if type(arg1) == "string" and SKILL_RANK_UP_PATTERN then
            local skillName, rankStr = arg1:match(SKILL_RANK_UP_PATTERN)
            local newRank = tonumber(rankStr)
            if skillName and newRank then
                local maxSkill = GetSkillMaxLevel(skillName)
                if maxSkill then
                    if newRank >= maxSkill then
                        PrintSkillMsg(string_format("%s |cFF00FF00%d/%d (Maxed!)|r", skillName, newRank, maxSkill))
                    else
                        PrintSkillMsg(string_format("%s |cFFFFD100%d/%d|r", skillName, newRank, maxSkill))
                    end
                end
            end
        end
    elseif event == "CHAT_MSG_LOOT" then
        if type(arg1) == "string" and IsSelfLootMessage(arg1) then
            local itemID = tonumber(arg1:match("|Hitem:(%d+):"))
            if itemID then
                addon.pendingLootSound[itemID] = (GetTime and GetTime() or 0) + 10.0
                if not (addon.nonMatchCache and addon.nonMatchCache[itemID]) then
                    if addon.scanTimerLoot then
                        addon.scanTimerLoot:Cancel()
                    end
                    if C_Timer and C_Timer.NewTimer then
                        addon.scanTimerLoot = C_Timer.NewTimer(0.05, function()
                            addon.scanTimerLoot = nil
                            if not InCombatLockdown() and addon.UpdateKnowledgeButton then
                                addon:UpdateKnowledgeButton()
                            end
                        end)
                    end
                end
            end
        end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local _, spellID = ...
        local pickLockName = addon.GetPickLockSpellName and addon:GetPickLockSpellName()
        local castName = spellID and C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
        if spellID == 1804 or spellID == 312480 or (pickLockName and castName == pickLockName) then
            if C_Timer and C_Timer.After then
                for _, delay in ipairs({ 0.15, 0.5, 1.0 }) do
                    C_Timer.After(delay, function()
                        if not InCombatLockdown() and addon.UpdateKnowledgeButton then
                            addon:UpdateKnowledgeButton()
                        end
                    end)
                end
            end
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- In combat: lock button state
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- Out of combat: process any pending updates
        if addon.isUpdatePending then
            addon.isUpdatePending = false
            addon:UpdateKnowledgeButton()
        end
    end
end)

-- ==============================================================================
-- SLASH COMMANDS
-- ==============================================================================

SLASH_KNOWLEDGEBIGGINS1 = "/knowledgeb"
SLASH_KNOWLEDGEBIGGINS2 = "/knowledgebiggins"

SlashCmdList["KNOWLEDGEBIGGINS"] = function(msg)
    local cmd = (msg or ""):trim():lower()

    if cmd == "" or cmd == "options" or cmd == "config" or cmd == "opt" or cmd == "settings" then
        KnowledgeBiggins:OpenSettings()
    elseif cmd == "blocklist" or cmd == "bl" or cmd == "blacklist" or cmd == "manager" or cmd == "manage" then
        if addon.OpenBlockListWindow then
            addon:OpenBlockListWindow()
        else
            KnowledgeBiggins:OpenSettings()
        end
    elseif cmd == "list" or cmd == "queue" then
        local queue, totalItems, totalSlots = addon:GetQueueSummary()
        if not queue or #queue == 0 then
            addon:PrintMsg("No unconsumed knowledge or collection items in your bags.")
            return
        end
        local db = KnowledgeBigginsDB or addon.defaults
        local sortName = (db.sortOrder or "name"):upper()
        if db.sortOrder == "name" then sortName = "Name (A-Z)"
        elseif db.sortOrder == "category" then sortName = "Category"
        elseif db.sortOrder == "quality" then sortName = "Quality"
        elseif db.sortOrder == "loot" then sortName = "Loot Order"
        end

        addon:PrintMsg(string_format("Queue (%d item(s) across %d slot(s), sorted by %s):", totalItems, totalSlots, sortName))
        for i, entry in ipairs(queue) do
            local countStr = entry.totalCount > 1 and string_format(" |cFFFFD100(x%d)|r", entry.totalCount) or ""
            local locStr = entry.slotCount > 1 and string_format("|cFF888888(%d slots)|r", entry.slotCount) or string_format("|cFF888888(Bag %d, Slot %d)|r", entry.bag, entry.slot)
            local itemName = entry.link or (entry.name and ("[" .. entry.name .. "]")) or ("Item " .. entry.itemID)
            print(string_format("  |cFFFFD100%d.|r %s%s %s", i, itemName, countStr, locStr))
        end
    elseif cmd == "toggle" or cmd == "enable" or cmd == "disable" then
        local db = KnowledgeBigginsDB or addon.defaults
        db.enabled = not (db.enabled ~= false)
        local status = db.enabled and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Knowledge Biggins is now " .. status .. ".")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshControls then
            addon.optionsPanel.RefreshControls()
        end
    elseif cmd == "lock" or cmd == "unlock" then
        local db = KnowledgeBigginsDB or addon.defaults
        db.locked = not db.locked
        local status = db.locked and "|cFFFF0000Locked|r" or "|cFF00FF00Unlocked|r"
        addon:PrintMsg("Button position is now " .. status .. ".")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshControls then
            addon.optionsPanel.RefreshControls()
        end
    elseif cmd == "show" or cmd == "alwaysshow" then
        local db = KnowledgeBigginsDB or addon.defaults
        db.alwaysShow = not db.alwaysShow
        local status = db.alwaysShow and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Always Show Button is now " .. status .. ".")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshControls then
            addon.optionsPanel.RefreshControls()
        end
    elseif cmd:find("^ignore%s*") or cmd:find("^blacklist%s*") or cmd:find("^block%s*") then
        local arg = cmd:match("^%S+%s*(.*)$")
        local itemID = tonumber(arg) or (arg and tonumber(arg:match("item:(%d+)")))
        local itemLink = (arg and arg:find("%|Hitem:")) and arg or nil

        if itemID then
            addon:AddItemToBlacklist(itemID, itemLink)
        elseif addon.currentLootedItem then
            addon:AddItemToBlacklist(addon.currentLootedItem.itemID, addon.currentLootedItem.link)
        else
            addon:PrintMsg("Usage: /knowledgeb block <itemID> (or hold Alt + Right-Click on an active button)")
        end
    elseif cmd:find("^unignore%s*") or cmd:find("^unblock%s*") then
        local arg = cmd:match("^%S+%s*(.*)$")
        local itemID = tonumber(arg) or (arg and tonumber(arg:match("item:(%d+)")))
        if itemID then
            local db = KnowledgeBigginsDB or addon.defaults
            if db.blacklist and db.blacklist[itemID] then
                db.blacklist[itemID] = nil
                addon.knowledgeItemCache[itemID] = nil
                PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
                addon:PrintMsg("Unblocked item " .. itemID .. ".")
                addon:UpdateKnowledgeButton()
                if addon.optionsPanel and addon.optionsPanel.RefreshTrays then
                    addon.optionsPanel.RefreshTrays()
                end
            else
                addon:PrintMsg("Item " .. itemID .. " is not on the block list.")
            end
        else
            addon:PrintMsg("Usage: /knowledgeb unblock <itemID>")
        end
    elseif cmd == "clear" or cmd == "resetblock" then
        local db = KnowledgeBigginsDB or addon.defaults
        db.blacklist = {}
        addon.knowledgeItemCache = {}
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        addon:PrintMsg("Cleared all blocked items.")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshTrays then
            addon.optionsPanel.RefreshTrays()
        end
    elseif cmd:find("^sort%s*") then
        local arg = cmd:match("^sort%s+(.*)$")
        local db = KnowledgeBigginsDB or addon.defaults
        if arg == "category" or arg == "cat" then
            db.sortOrder = "category"
        elseif arg == "quality" or arg == "qual" then
            db.sortOrder = "quality"
        elseif arg == "loot" or arg == "fifo" then
            db.sortOrder = "loot"
        elseif arg == "name" or arg == "alpha" then
            db.sortOrder = "name"
        else
            addon:PrintMsg("Current sort order: |cFFFFD100" .. (db.sortOrder or "name") .. "|r. Usage: /knowledgeb sort [name|category|quality|loot]")
            return
        end
        addon:PrintMsg("Item sort order set to |cFFFFD100" .. db.sortOrder .. "|r.")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshControls then
            addon.optionsPanel.RefreshControls()
        end
    elseif cmd == "reset" then
        KnowledgeBiggins:ResetPosition()
    elseif cmd == "scan" or cmd == "update" then
        if addon.ClearDetectionCache then
            addon:ClearDetectionCache()
        end
        addon:UpdateLootOrderTracking()
        addon:UpdateKnowledgeButton()
        addon:PrintMsg("Bag scan completed.")
    elseif cmd == "weekly" or cmd == "kp" then
        if addon.PrintWeeklySummary then
            addon:PrintWeeklySummary()
        end
    elseif cmd == "help" or cmd == "?" then
        addon:PrintMsg("Commands:")
        print("  |cFFFFD100/knowledgeb|r - Show settings menu path")
        print("  |cFFFFD100/knowledgeb list|r - Print ordered queue of items in bags")
        print("  |cFFFFD100/knowledgeb weekly|r - Print Midnight weekly knowledge and catch-up status")
        print("  |cFFFFD100/knowledgeb sort [name|category|quality|loot]|r - Change queue sort order")
        print("  |cFFFFD100/knowledgeb blocklist|r - Open the Block List Manager window")
        print("  |cFFFFD100/knowledgeb toggle|r - Toggle addon enabled/disabled")
        print("  |cFFFFD100/knowledgeb lock|r - Toggle button lock/unlock")
        print("  |cFFFFD100/knowledgeb show|r - Toggle always showing button")
        print("  |cFFFFD100/knowledgeb block [id]|r - Block the current or specified item")
        print("  |cFFFFD100/knowledgeb unblock <id>|r - Remove item from block list")
        print("  |cFFFFD100/knowledgeb clear|r - Clear all blocked items")
        print("  |cFFFFD100/knowledgeb reset|r - Reset button position to default")
    else
        addon:PrintMsg("Unknown command. Type |cFFFFD100/knowledgeb help|r for available commands.")
    end
end
