--[[ ==============================================================================
    Knowledge Biggins - Secure Action Button Module
    ------------------------------------------------------------------------------
    Secure popup consumer button with native action bar styling, Alt + Right-Click
    dismissal, and dynamic combat mitigation.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame                  = CreateFrame
local InCombatLockdown             = InCombatLockdown
local IsShiftKeyDown               = IsShiftKeyDown
local IsAltKeyDown                 = IsAltKeyDown
local IsControlKeyDown             = IsControlKeyDown
local PlaySound                    = PlaySound
local SOUNDKIT                     = SOUNDKIT
local GameTooltip                  = GameTooltip
local GameTooltip_SetDefaultAnchor = GameTooltip_SetDefaultAnchor
local UIParent                     = UIParent
local string_format                = string.format
local math_min                     = math.min
local GetCursorInfo                = GetCursorInfo
local ClearCursor                  = ClearCursor

local GetTime                      = GetTime
local C_Texture                    = C_Texture
local C_Item                       = C_Item
local GetItemCount                 = GetItemCount

-- Secure Action Button Creation
local button = CreateFrame("Button", "KnowledgeBigginsButton", UIParent, "SecureActionButtonTemplate")
button:SetSize(45, 45)
button:SetFrameStrata("HIGH")
button:SetFrameLevel(20)
button:SetToplevel(true)
button:SetMovable(true)
button:SetClampedToScreen(true)
button:RegisterForDrag("LeftButton")
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:SetAttribute("useOnKeyDown", false)
button:Hide()
addon.button = button

-- Native Action Bar Normal Bezel Frame (OVERLAY layer, stretched across full button)
local normalBorder = button:CreateTexture(nil, "OVERLAY", nil, 1)
if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame") then
    normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
elseif C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Border") then
    normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
else
    normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
end
normalBorder:ClearAllPoints()
normalBorder:SetAllPoints(button)
button.NormalBorder = normalBorder

-- Item Icon Texture (ARTWORK layer, inset by 3px on all sides so bezel frames it seamlessly)
button.Icon = button:CreateTexture(nil, "ARTWORK")
button.Icon:ClearAllPoints()
button.Icon:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
button.Icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
button.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
button.Icon:SetVertexColor(1, 1, 1, 1)

-- Native Action Bar Highlight Texture (Mouseover)
if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Mouseover") then
    button:SetHighlightAtlas("UI-HUD-ActionBar-IconFrame-Mouseover", "ADD")
else
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
end

-- Native Action Bar Pushed Texture
if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Pushed") then
    button:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Pushed")
else
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
end

-- Stack Count FontString (Matches native Blizzard ActionButton NumberFontNormal)
button.Count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
button.Count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
button.Count:SetJustifyH("RIGHT")

-- Dragging Scripts (When unlocked, Shift + Left-Click Drag moves the button)
button:SetScript("OnDragStart", function(self)
    if InCombatLockdown() then return end
    local db = KnowledgeBigginsDB or addon.defaults
    if not db.locked and IsShiftKeyDown() then
        self.isMoving = true
        local suite = _G["LibBigginsSuite"]
        if suite and suite.StartSnapDrag and suite:StartSnapDrag(self) then
            return
        end
        self:StartMoving()
    end
end)

button:SetScript("OnDragStop", function(self)
    if not self.isMoving then return end
    self.isMoving = false
    local suite = _G["LibBigginsSuite"]
    if suite and suite.StopSnapDrag then
        suite:StopSnapDrag(self)
    end
    self:StopMovingOrSizing()
    local point, _, _, xOfs, yOfs = self:GetPoint()
    local db = KnowledgeBigginsDB or addon.defaults
    db.point = point or "CENTER"
    db.xOfs = xOfs or 0
    db.yOfs = yOfs or -140
end)

-- Block list helpers
function addon:AddItemToBlacklist(itemID, itemLink)
    if not itemID then return false end
    local db = KnowledgeBigginsDB or addon.defaults
    db.blacklist = db.blacklist or {}
    if not db.blacklist[itemID] then
        db.blacklist[itemID] = true
        addon.knowledgeItemCache[itemID] = false
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        addon:PrintMsg("Added " .. (itemLink or ("item " .. itemID)) .. " to block list.")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshTrays then
            addon.optionsPanel.RefreshTrays()
        end
        if addon.RefreshBlockListWindow then
            addon:RefreshBlockListWindow()
        end
        return true
    else
        addon:PrintMsg((itemLink or ("Item " .. itemID)) .. " is already on block list.")
        return false
    end
end

function addon:RemoveItemFromBlacklist(itemID)
    if not itemID then return false end
    local db = KnowledgeBigginsDB or addon.defaults
    if db.blacklist and db.blacklist[itemID] then
        db.blacklist[itemID] = nil
        addon.knowledgeItemCache[itemID] = nil
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        local _, link = C_Item.GetItemInfo(itemID)
        local displayName = link or (C_Item.GetItemLinkByItemID and C_Item.GetItemLinkByItemID(itemID)) or ("item " .. itemID)
        addon:PrintMsg("Unblocked " .. displayName .. ".")
        addon:UpdateKnowledgeButton()
        if addon.optionsPanel and addon.optionsPanel.RefreshTrays then
            addon.optionsPanel.RefreshTrays()
        end
        if addon.RefreshBlockListWindow then
            addon:RefreshBlockListWindow()
        end
        return true
    end
    return false
end

-- PreClick: Alt + Right-Click to block current item, or intercept held cursor items
button:SetScript("PreClick", function(self, btn, down)
    if InCombatLockdown() then return end

    -- Intercept item on cursor: prevent accidental consumption when clicking with a held item
    local cursorType, cursorItemID, cursorItemLink = GetCursorInfo()
    if cursorType == "item" then
        self.ignoredCursorDrop = true
        self:SetAttribute("type", nil)
        self:SetAttribute("type1", nil)
        self:SetAttribute("type2", nil)
        self:SetAttribute("macrotext", nil)
        self:SetAttribute("macrotext1", nil)
        self:SetAttribute("macrotext2", nil)

        if not down then
            ClearCursor()
            local displayName = cursorItemLink or (cursorItemID and ("item " .. cursorItemID)) or "Item"
            addon:PrintMsg(displayName .. " was not consumed. To block an item, use Alt + Right-Click on this button, or drop into the Block List Manager (/knowledgeb blocklist).")
        end
        return
    end

    if btn == "LeftButton" and IsControlKeyDown() then
        if not down and addon.ToggleProfessionDrawer then
            addon:ToggleProfessionDrawer()
        end
        return
    end

    if btn == "RightButton" and IsAltKeyDown() then
        -- Disarm attributes so right-click cannot trigger secure action
        self.blockingItem = true
        self:SetAttribute("type", nil)
        self:SetAttribute("type1", nil)
        self:SetAttribute("type2", nil)
        self:SetAttribute("macrotext", nil)
        self:SetAttribute("macrotext1", nil)
        self:SetAttribute("macrotext2", nil)

        if not down and addon.currentLootedItem then
            local targetItemID = addon.currentLootedItem.itemID
            local targetLink = addon.currentLootedItem.link
            addon:AddItemToBlacklist(targetItemID, targetLink)
        end
        return
    end
end)

-- ReceiveDrag: safe handling if player drags an item and releases it over the button
button:SetScript("OnReceiveDrag", function(self)
    if InCombatLockdown() then return end
    local cursorType, cursorItemID, cursorItemLink = GetCursorInfo()
    if cursorType == "item" then
        ClearCursor()
        local displayName = cursorItemLink or (cursorItemID and ("item " .. cursorItemID)) or "Item"
        addon:PrintMsg(displayName .. " was not consumed. To block an item, use Alt + Right-Click on this button, or drop into the Block List Manager (/knowledgeb blocklist).")
        addon:UpdateKnowledgeButton()
    end
end)

-- PostClick: safely re-arm the button after click event has completely resolved
button:SetScript("PostClick", function(self, btn)
    if InCombatLockdown() then return end
    if self.blockingItem or self.ignoredCursorDrop then
        self.blockingItem = nil
        self.ignoredCursorDrop = nil
        addon:UpdateKnowledgeButton()
    end
end)

-- Tooltip Handling
local function ShowButtonTooltip(self)
    GameTooltip_SetDefaultAnchor(GameTooltip, self)
    local db = KnowledgeBigginsDB or addon.defaults
    local currentLootedItem = addon.currentLootedItem
    if currentLootedItem then
        if currentLootedItem.bag and currentLootedItem.slot then
            GameTooltip:SetBagItem(currentLootedItem.bag, currentLootedItem.slot)
        else
            GameTooltip:SetItemByID(currentLootedItem.itemID)
        end
        GameTooltip:AddLine(" ")
        if currentLootedItem.isLocked then
            GameTooltip:AddLine("|cFF00FF00Left-Click:|r Pick Lock")
        else
            GameTooltip:AddLine("|cFF00FF00Left-Click:|r Use / Open / Study")
        end
        if not db.locked then
            GameTooltip:AddLine("|cFF888888Shift + Drag:|r Move")
        else
            GameTooltip:AddLine("|cFF888888Position Locked (Unlock in Settings to move)|r")
        end
        GameTooltip:AddLine("|cFFFF5555Alt + Right-Click:|r Block Item from Showing")
        GameTooltip:AddLine("|cFF00CCFFCtrl + Left-Click:|r Toggle Professions Drawer")

        -- Queue preview: show upcoming items and sequence order
        if addon.GetQueueSummary then
            local queue, totalItems, totalSlots = addon:GetQueueSummary()
            if queue and #queue > 0 then
                GameTooltip:AddLine(" ")
                local sortName = (db.sortOrder or "name"):upper()
                if db.sortOrder == "name" then sortName = "Name (A-Z)"
                elseif db.sortOrder == "category" then sortName = "Category"
                elseif db.sortOrder == "quality" then sortName = "Quality"
                elseif db.sortOrder == "loot" then sortName = "Loot Order"
                end

                local headerText
                if totalItems == 1 then
                    headerText = "|cFFFFD100Queue (1 item):|r"
                else
                    headerText = string_format("|cFFFFD100Queue (%d items across %d slots, sorted by %s):|r",
                        totalItems, totalSlots, sortName)
                end
                GameTooltip:AddLine(headerText)

                local maxLines = 10
                for i = 1, math_min(#queue, maxLines) do
                    local entry = queue[i]
                    local countStr = entry.totalCount > 1 and string_format(" |cFFFFD100(x%d)|r", entry.totalCount) or ""
                    local marker = (i == 1) and "|cFF00FF00>|r " or "  "
                    local numStr = string_format("|cFFFFD100%d.|r ", i)
                    local itemName = entry.link or (entry.name and ("[" .. entry.name .. "]")) or ("Item " .. entry.itemID)
                    GameTooltip:AddLine(string_format("%s%s%s%s", marker, numStr, itemName, countStr))
                end

                if #queue > maxLines then
                    GameTooltip:AddLine(string_format("  |cFF888888... and %d more (/knowledgeb list)|r", #queue - maxLines))
                end
            end
        end
    else
        GameTooltip:AddLine("|cFFFFD100Knowledge Biggins|r")
        GameTooltip:AddLine("No unconsumed knowledge items in your bags.", 1, 1, 1)
        GameTooltip:AddLine(" ")
        if not db.locked then
            GameTooltip:AddLine("|cFF888888Shift + Drag:|r Move")
        else
            GameTooltip:AddLine("|cFF888888Position Locked (Unlock in Settings to move)|r")
        end
        GameTooltip:AddLine("|cFF888888Tip: Alt + Right-Click on an item to block it from showing.|r")
        GameTooltip:AddLine("|cFF00CCFFCtrl + Left-Click:|r Toggle Professions Drawer")
    end
    if addon.AppendWeeklyTooltipLines then
        addon:AppendWeeklyTooltipLines(GameTooltip)
    end
    GameTooltip:Show()
end

function addon:RefreshButtonTooltip()
    if button and button:IsShown() and button:IsMouseOver() and GameTooltip:IsOwned(button) then
        ShowButtonTooltip(button)
    end
end

button:SetScript("OnEnter", ShowButtonTooltip)

button:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Update the popup button with current unstudied items
local function EnsureButtonGlow()
    if button.kbGlow then return button.kbGlow end

    local glow = CreateFrame("Frame", nil, button)
    glow:SetPoint("CENTER", button, "CENTER", 0, 0)
    local w, h = button:GetSize()
    glow:SetSize((w or 45) * 1.4, (h or 45) * 1.4)
    glow:SetFrameLevel((button:GetFrameLevel() or 1) + 5)
    glow:Hide()

    local tex = glow:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(glow)
    tex:SetBlendMode("ADD")

    local hasFlipbook = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-Proc-Loop-Flipbook")
    if hasFlipbook then
        tex:SetAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook")
        local ag = glow:CreateAnimationGroup()
        ag:SetLooping("REPEAT")
        local fb = ag:CreateAnimation("FlipBook")
        fb:SetTarget(tex)
        fb:SetDuration(1.0)
        fb:SetFlipBookRows(6)
        fb:SetFlipBookColumns(5)
        fb:SetFlipBookFrames(30)
        glow.anim = ag
    else
        tex:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        tex:SetVertexColor(1, 0.85, 0.2, 0.85)
        local ag = glow:CreateAnimationGroup()
        ag:SetLooping("BOUNCE")
        local alpha = ag:CreateAnimation("Alpha")
        alpha:SetTarget(tex)
        alpha:SetFromAlpha(0.35)
        alpha:SetToAlpha(0.95)
        alpha:SetDuration(0.65)
        glow.anim = ag
    end

    button.kbGlow = glow
    return glow
end

local function SetButtonGlow(show)
    if show then
        local glow = EnsureButtonGlow()
        button.__bigginsGlowActive = true
        glow:Show()
        if glow.anim and not glow.anim:IsPlaying() then
            glow.anim:Play()
        end
    else
        button.__bigginsGlowActive = false
        if button.kbGlow then
            if button.kbGlow.anim and button.kbGlow.anim:IsPlaying() then
                button.kbGlow.anim:Stop()
            end
            button.kbGlow:Hide()
        end
    end
end

function addon:UpdateKnowledgeButton()
    if InCombatLockdown() then
        addon.isUpdatePending = true
        return
    end

    local db = KnowledgeBigginsDB or addon.defaults
    if db.enabled == false then
        addon.currentLootedItem = nil
        SetButtonGlow(false)
        button:Hide()
        if addon.HideProfessionDrawer then
            addon:HideProfessionDrawer()
        end
        if GameTooltip:IsOwned(button) then
            GameTooltip:Hide()
        end
        return
    end

    button:SetScale(db.scale or 1.0)

    -- Abort scan if Backpack (bag 0) has not finished loading yet (e.g., mid-loading-screen)
    if not C_Container or not C_Container.GetContainerNumSlots or (C_Container.GetContainerNumSlots(0) or 0) == 0 then
        return
    end

    local items = addon:ScanBagsForKnowledge()
    if addon.pendingLootSound and next(addon.pendingLootSound) ~= nil then
        local now = (GetTime and GetTime()) or 0
        local hasNewPickup = false
        for i = 1, #items do
            local itemID = items[i].itemID
            local expiresAt = addon.pendingLootSound[itemID]
            if expiresAt then
                addon.pendingLootSound[itemID] = nil
                if now <= expiresAt then
                    hasNewPickup = true
                end
            end
        end
        for itemID, expiresAt in pairs(addon.pendingLootSound) do
            if now > expiresAt then
                addon.pendingLootSound[itemID] = nil
            end
        end
        if hasNewPickup and addon.PlayPickupSound then
            addon:PlayPickupSound()
        end
    end

    if #items == 0 then
        addon.currentLootedItem = nil
        SetButtonGlow(false)
        if db.alwaysShow or not db.locked then
            button.Icon:SetTexture("Interface\\AddOns\\KnowledgeBiggins\\Media\\idle_icon.tga")
            button.Icon:SetDesaturated(false)
            button.Count:SetText("")
            button:SetAttribute("type", nil)
            button:SetAttribute("type1", nil)
            button:SetAttribute("type2", nil)
            button:SetAttribute("macrotext", nil)
            button:SetAttribute("macrotext1", nil)
            button:SetAttribute("macrotext2", nil)
            button:SetAttribute("shift-type", "")
            button:SetAttribute("shift-type1", "")
            button:SetAttribute("shift-type2", "")
            button:Show()
            if button:IsMouseOver() then
                ShowButtonTooltip(button)
            end
        else
            button:Hide()
            if GameTooltip:IsOwned(button) then
                GameTooltip:Hide()
            end
        end
        return
    end

    -- Target the first unconsumed item
    addon.currentLootedItem = items[1]
    local currentLootedItem = addon.currentLootedItem
    button.Icon:SetDesaturated(false)
    button.Icon:SetTexture(currentLootedItem.icon or 134400)

    -- Count total quantity of this specific item in bags
    local itemCount = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(currentLootedItem.itemID)) or (GetItemCount and GetItemCount(currentLootedItem.itemID)) or (currentLootedItem.count or 1)
    if itemCount > 1 then
        button.Count:SetText(itemCount)
    else
        button.Count:SetText("")
    end

    -- Configure Secure Action
    local macroText = "/use item:" .. currentLootedItem.itemID
    if currentLootedItem.bag and currentLootedItem.slot then
        if currentLootedItem.isLocked then
            local pickLockName = addon.GetPickLockSpellName and addon:GetPickLockSpellName()
            if pickLockName then
                macroText = string_format("/cast %s\n/use %d %d", pickLockName, currentLootedItem.bag, currentLootedItem.slot)
            else
                macroText = string_format("/use %d %d", currentLootedItem.bag, currentLootedItem.slot)
            end
        else
            macroText = string_format("/use %d %d", currentLootedItem.bag, currentLootedItem.slot)
        end
    end

    button:SetAttribute("type", "macro")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("type2", "macro")
    button:SetAttribute("macrotext", macroText)
    button:SetAttribute("macrotext1", macroText)
    button:SetAttribute("macrotext2", macroText)
    button:SetAttribute("shift-type", "")
    button:SetAttribute("shift-type1", "")
    button:SetAttribute("shift-type2", "")
    button:SetAttribute("shift-macrotext", "")
    button:SetAttribute("shift-macrotext1", "")
    button:SetAttribute("shift-macrotext2", "")
    button:SetAttribute("ctrl-type", "")
    button:SetAttribute("ctrl-type1", "")
    button:SetAttribute("ctrl-type2", "")
    button:SetAttribute("ctrl-macrotext", "")
    button:SetAttribute("ctrl-macrotext1", "")
    button:SetAttribute("ctrl-macrotext2", "")

    button:Show()
    SetButtonGlow(db.glowWhenQueued ~= false)

    -- Live refresh tooltip if player's mouse is currently hovering over the button
    if button:IsMouseOver() then
        ShowButtonTooltip(button)
    end
end

function addon:ApplyPosition()
    local db = KnowledgeBigginsDB or addon.defaults
    button:ClearAllPoints()
    button:SetPoint(db.point or "CENTER", UIParent, db.point or "CENTER", db.xOfs or 0, db.yOfs or -140)
    button:SetScale(db.scale or 1.0)
end

function addon:ResetPosition()
    if InCombatLockdown() then
        addon:PrintMsg("|cFFFF5555Cannot reset button position during combat lockdown.|r")
        return
    end
    local db = KnowledgeBigginsDB or addon.defaults
    db.point = "CENTER"
    db.xOfs = 0
    db.yOfs = -140
    db.scale = 1.0
    addon:ApplyPosition()
    addon:UpdateKnowledgeButton()
    addon:PrintMsg("Button position reset to default.")
end
