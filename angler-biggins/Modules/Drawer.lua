--[[ ==============================================================================
    Angler Biggins - Custom Floating Button & Favorite Fishing Toys Drawer
    ------------------------------------------------------------------------------
    Independent, draggable, lockable floating button (Knowledge / SummonPet style)
    that opens a compact Favorite Toys drawer on Left-Click and swaps fishing
    poles on Right-Click:
      - Left-Click anchor button: Open / close Favorite Fishing Toys drawer
      - Right-Click anchor button: Swap Underlight Angler <-> Pinned Pole
      - Drag & drop a toy from the Toy Box onto the button (or empty '+') to add
      - Left-Click a toy in the drawer to use it (SecureActionButton)
      - Shift + Drag in the drawer to reorder
      - Shift + Right-Click in the drawer to remove
============================================================================== ]]--

local addonName, addon = ...

local CreateFrame         = CreateFrame
local UIParent            = UIParent
local GameTooltip         = GameTooltip
local PlaySound           = PlaySound
local SOUNDKIT            = SOUNDKIT
local GetCursorInfo       = GetCursorInfo
local ClearCursor         = ClearCursor
local GetCursorPosition   = GetCursorPosition
local IsShiftKeyDown      = IsShiftKeyDown
local IsMouseButtonDown   = IsMouseButtonDown
local InCombatLockdown    = InCombatLockdown
local PlayerHasToy        = PlayerHasToy
local C_ToyBox            = C_ToyBox
local C_Item              = C_Item
local C_Container         = C_Container
local C_Texture           = C_Texture
local ipairs              = ipairs
local math_floor          = math.floor
local math_max            = math.max
local math_min            = math.min
local table_remove        = table.remove
local table_insert        = table.insert

local ANCHOR_SIZE  = 45
local BTN_SIZE     = 38
local BTN_GAP      = 4
local PAD_X        = 6
local PAD_Y        = 6
local DEFAULT_ICON = "Interface\\AddOns\\AnglerBiggins\\logo.jpg"

local anchorButton = nil
local drawerFrame = nil
local drawerButtons = {}
local emptyPlusButton = nil
local draggingIndex = nil
local dragGhost = nil

local function EnsureDrawerToys()
    if not AnglerBigginsDB then AnglerBigginsDB = {} end
    if type(AnglerBigginsDB.drawerToys) ~= "table" then
        AnglerBigginsDB.drawerToys = {}
    end
    return AnglerBigginsDB.drawerToys
end

local function GetToyDisplayInfo(entryOrID)
    local itemID = type(entryOrID) == "table" and entryOrID.itemID or entryOrID
    if not itemID then return "Unknown Toy", DEFAULT_ICON end

    if C_ToyBox and C_ToyBox.GetToyInfo then
        local _, toyName, icon = C_ToyBox.GetToyInfo(itemID)
        if toyName or icon then
            return toyName or (type(entryOrID) == "table" and entryOrID.name) or ("Toy #" .. tostring(itemID)),
                   icon or (type(entryOrID) == "table" and entryOrID.icon) or DEFAULT_ICON
        end
    end
    if C_Item and C_Item.GetItemInfo then
        local itemName, _, _, _, _, _, _, _, _, itemIcon = C_Item.GetItemInfo(itemID)
        if itemName or itemIcon then
            return itemName or (type(entryOrID) == "table" and entryOrID.name) or ("Toy #" .. tostring(itemID)),
                   itemIcon or (type(entryOrID) == "table" and entryOrID.icon) or DEFAULT_ICON
        end
    end
    if type(entryOrID) == "table" then
        return entryOrID.name or ("Toy #" .. tostring(itemID)), entryOrID.icon or DEFAULT_ICON
    end
    return "Toy #" .. tostring(itemID), DEFAULT_ICON
end

local function IsValidToyItem(itemID)
    if not itemID then return false end
    if C_ToyBox and C_ToyBox.GetToyInfo then
        local id = C_ToyBox.GetToyInfo(itemID)
        if id then return true end
    end
    if PlayerHasToy and PlayerHasToy(itemID) then
        return true
    end
    return false
end

local function ApplyUIBigginsSkin(btn)
    if _G.UIBiggins and _G.UIBiggins.ActionBars and _G.UIBiggins.ActionBars.FlattenButton then
        local udb = _G.UIBigginsDB or _G.UIBiggins.DB_DEFAULTS
        if udb and udb.flattenActionBars then
            _G.UIBiggins.ActionBars:FlattenButton(btn)
        end
    end
end

local function ApplyActionBarFrameStyle(btn)
    local suite = _G["LibBigginsSuite"]
    if suite and suite.StyleActionButton then
        suite:StyleActionButton(btn)
        return
    end

    btn.Icon = btn:CreateTexture(nil, "ARTWORK")
    btn.Icon:SetPoint("TOPLEFT", btn, "TOPLEFT", 3, -3)
    btn.Icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -3, 3)
    btn.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    btn.NormalBorder = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    btn.NormalBorder:SetAllPoints(btn)
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame") then
        btn.NormalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
    end

    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Mouseover") then
        btn:SetHighlightAtlas("UI-HUD-ActionBar-IconFrame-Mouseover", "ADD")
    else
        btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    end

    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Pushed") then
        btn:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Pushed")
    else
        btn:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    end

    ApplyUIBigginsSkin(btn)
end

local function SaveButtonPosition(btn)
    if not AnglerBigginsDB then return end
    local point, _, relPoint, xOfs, yOfs = btn:GetPoint()
    AnglerBigginsDB.drawerPoint = point or "CENTER"
    AnglerBigginsDB.drawerRelPoint = relPoint or "CENTER"
    AnglerBigginsDB.drawerX = math_floor((xOfs or 0) + 0.5)
    AnglerBigginsDB.drawerY = math_floor((yOfs or 0) + 0.5)
end

function addon:AddToyToDrawer(itemID)
    if not itemID then return false end
    if not IsValidToyItem(itemID) then
        addon:PrintMsg("|cFFFF5555Only Toy Box toys can be added to the Favorite Toys Drawer.|r")
        return false
    end

    local toys = EnsureDrawerToys()
    for i = 1, #toys do
        if toys[i].itemID == itemID then
            addon:PrintMsg("|cFFFFD100" .. (toys[i].name or "Toy") .. "|r is already in the Favorite Toys Drawer.")
            return false
        end
    end

    local name, icon = GetToyDisplayInfo(itemID)
    toys[#toys + 1] = {
        itemID = itemID,
        name   = name,
        icon   = icon,
    }

    addon:PrintMsg("Added to Favorite Toys Drawer: |cFF00FF00" .. name .. "|r.")
    if addon.UpdateOptionsUI then addon:UpdateOptionsUI() end
    if addon.RefreshDrawer then addon:RefreshDrawer() end
    return true
end

function addon:RemoveToyFromDrawer(index)
    if InCombatLockdown() then
        addon:PrintMsg("|cFFFF5555Cannot modify toy drawer during combat.|r")
        return false
    end
    local toys = EnsureDrawerToys()
    local entry = toys[index]
    if not entry then return false end
    local name = entry.name or "Toy"
    table_remove(toys, index)
    addon:PrintMsg("Removed from Favorite Toys Drawer: |cFFFFD100" .. name .. "|r.")
    if addon.UpdateOptionsUI then addon:UpdateOptionsUI() end
    if addon.RefreshDrawer then addon:RefreshDrawer() end
    return true
end

function addon:MoveDrawerToyTo(fromIdx, toIdx)
    if InCombatLockdown() then return false end
    local toys = EnsureDrawerToys()
    local count = #toys
    if fromIdx < 1 or fromIdx > count or toIdx < 1 or toIdx > count or fromIdx == toIdx then
        return false
    end
    local entry = table_remove(toys, fromIdx)
    table_insert(toys, toIdx, entry)
    if addon.UpdateOptionsUI then addon:UpdateOptionsUI() end
    if addon.RefreshDrawer then addon:RefreshDrawer() end
    return true
end

local function TryAcceptCursorToy()
    if not GetCursorInfo then return false end
    local cursorType, itemID = GetCursorInfo()
    if (cursorType == "item" or cursorType == "toy") and itemID then
        if IsValidToyItem(itemID) then
            if ClearCursor then ClearCursor() end
            addon:AddToyToDrawer(itemID)
            return true
        end
    end
    return false
end

function addon:UpdateDrawerAnchorIcon()
    if not anchorButton or not anchorButton.Icon then return end
    if addon.GetMacroContent then
        local icon = addon:GetMacroContent()
        if icon then
            anchorButton.Icon:SetTexture(icon)
            return
        end
    end
    anchorButton.Icon:SetTexture(DEFAULT_ICON)
end

local function GetDropTargetIndex(frame, count)
    if not frame or count <= 1 then return 1 end
    local scale = frame:GetEffectiveScale() or 1.0
    local cx, cy = GetCursorPosition()
    local step = BTN_SIZE + BTN_GAP
    local isVertical = AnglerBigginsDB and AnglerBigginsDB.drawerOrientation == "VERTICAL"
    if isVertical then
        local cursorY = cy / scale
        local top = frame:GetTop() or 0
        local relY = top - cursorY - PAD_Y
        local idx = math_floor(relY / step) + 1
        return math_max(1, math_min(count, idx))
    end
    local cursorX = cx / scale
    local left = frame:GetLeft() or 0
    local relX = cursorX - left - PAD_X
    local idx = math_floor(relX / step) + 1
    return math_max(1, math_min(count, idx))
end

local function EnsureDragGhost()
    if dragGhost then return dragGhost end
    local ghost = CreateFrame("Frame", "AnglerBigginsDrawerDragGhost", UIParent)
    ghost:SetSize(BTN_SIZE, BTN_SIZE)
    ghost:SetFrameStrata("TOOLTIP")
    ghost:Hide()

    ghost.Icon = ghost:CreateTexture(nil, "ARTWORK")
    ghost.Icon:SetAllPoints(ghost)
    ghost.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    ghost:SetAlpha(0.85)
    if _G.UIBiggins and _G.UIBiggins.Skinning and _G.UIBiggins.Skinning.ApplySquircleMask then
        local udb = _G.UIBigginsDB or _G.UIBiggins.DB_DEFAULTS
        if udb and udb.flattenActionBars then
            _G.UIBiggins.Skinning:ApplySquircleMask(ghost.Icon, ghost)
        end
    end

    dragGhost = ghost
    return ghost
end

local function StopDrawerDrag()
    if drawerFrame then
        drawerFrame:SetScript("OnUpdate", nil)
    end
    if dragGhost then
        dragGhost:Hide()
    end
    for i = 1, #drawerButtons do
        drawerButtons[i]:SetAlpha(1.0)
    end
    draggingIndex = nil
end

local function Drag_OnUpdate()
    if not draggingIndex or not drawerFrame or not drawerFrame:IsShown() or InCombatLockdown()
       or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then
        StopDrawerDrag()
        return
    end

    if dragGhost and dragGhost:IsShown() then
        local ghostScale = dragGhost:GetEffectiveScale() or 1.0
        local cx, cy = GetCursorPosition()
        dragGhost:ClearAllPoints()
        dragGhost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx / ghostScale, cy / ghostScale)
    end

    local toys = EnsureDrawerToys()
    local count = #toys
    if count <= 1 then return end

    local hoverIdx = GetDropTargetIndex(drawerFrame, count)
    if hoverIdx ~= draggingIndex then
        local oldIdx = draggingIndex
        draggingIndex = hoverIdx
        addon:MoveDrawerToyTo(oldIdx, hoverIdx)
        for i = 1, #drawerButtons do
            drawerButtons[i]:SetAlpha((i == draggingIndex) and 0.25 or 1.0)
        end
    end
end

local function EnsureEmptyPlusButton(parent)
    if emptyPlusButton then return emptyPlusButton end

    local btn = CreateFrame("Button", "AnglerBigginsDrawerPlusButton", parent)
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp")
    ApplyActionBarFrameStyle(btn)
    btn.Icon:SetTexture("Interface\\PaperDollInfoFrame\\Character-Plus")
    btn.Icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

    btn:SetScript("OnClick", function()
        if TryAcceptCursorToy() then return end
        if ToggleCollectionsJournal then
            ToggleCollectionsJournal(3)
        end
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorToy()
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("No Favorite Toys Yet", 1, 0.82, 0)
        GameTooltip:AddLine("|cFF00FF00Drag & Drop:|r Drop any toy from the Toy Box", 1, 1, 1)
        GameTooltip:AddLine("|cFF00FF00Click:|r Open Toy Box", 1, 1, 1)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    emptyPlusButton = btn
    return btn
end

local function UpdateToyCooldown(btn, itemID)
    if not btn or not btn.Cooldown then return end
    if itemID then
        local start, duration, enable
        if C_Container and C_Container.GetItemCooldown then
            start, duration, enable = C_Container.GetItemCooldown(itemID)
        elseif GetItemCooldown then
            start, duration, enable = GetItemCooldown(itemID)
        end
        if start and duration and duration > 0 and enable == 1 then
            btn.Cooldown:SetCooldown(start, duration)
            return
        end
    end
    btn.Cooldown:Clear()
end

local function GetOrCreateDrawerToyButton(index)
    if drawerButtons[index] then
        return drawerButtons[index]
    end

    local btn = CreateFrame("Button", "AnglerBigginsDrawerToyButton" .. index, drawerFrame, "SecureActionButtonTemplate")
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp", "LeftButtonDown", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    ApplyActionBarFrameStyle(btn)

    btn.Cooldown = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
    btn.Cooldown:SetAllPoints(btn)
    btn.Cooldown:SetDrawEdge(false)

    btn:SetScript("PostClick", function(self, mouseButton, down)
        if down then return end
        if TryAcceptCursorToy() then return end
        if mouseButton == "RightButton" then
            if IsShiftKeyDown() and self.toyIndex then
                addon:RemoveToyFromDrawer(self.toyIndex)
            end
            return
        end
        if not InCombatLockdown() then
            addon:HideDrawer()
        end
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorToy()
    end)

    btn:SetScript("OnDragStart", function(self)
        if InCombatLockdown() then return end
        if IsShiftKeyDown() and self.toyIndex and self.toyEntry then
            draggingIndex = self.toyIndex
            self:SetAlpha(0.25)
            local _, icon = GetToyDisplayInfo(self.toyEntry)
            local ghost = EnsureDragGhost()
            ghost.Icon:SetTexture(icon)
            ghost:SetScale(drawerFrame and drawerFrame:GetEffectiveScale() / (UIParent:GetEffectiveScale() or 1.0) or 1.0)
            ghost:Show()
            if drawerFrame then
                drawerFrame:SetScript("OnUpdate", Drag_OnUpdate)
            end
        end
    end)

    btn:SetScript("OnDragStop", function()
        StopDrawerDrag()
    end)

    btn:SetScript("OnEnter", function(self)
        local entry = self.toyEntry
        if not entry then return end
        local name = GetToyDisplayInfo(entry)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(name, 1, 0.82, 0)
        GameTooltip:AddLine("|cFF00FF00Left-Click:|r Use Toy", 0.85, 0.85, 0.85)
        GameTooltip:AddLine("|cFF00FF00Shift + Drag:|r Reorder", 0.85, 0.85, 0.85)
        GameTooltip:AddLine("|cFF00FF00Shift + Right-Click:|r Remove", 0.85, 0.85, 0.85)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    drawerButtons[index] = btn
    return btn
end

function addon:UpdateDrawerBackdropAlpha()
    if not drawerFrame then return end
    local alpha = (AnglerBigginsDB and AnglerBigginsDB.drawerBgAlpha ~= nil)
        and AnglerBigginsDB.drawerBgAlpha
        or (addon.defaults and addon.defaults.drawerBgAlpha)
        or 0.45
    if drawerFrame.NineSlice then
        if drawerFrame.NineSlice.SetCenterColor then
            drawerFrame.NineSlice:SetCenterColor(0.06, 0.06, 0.08, alpha)
        end
        if drawerFrame.NineSlice.Center then
            drawerFrame.NineSlice.Center:SetAlpha(alpha)
        end
    elseif drawerFrame.SetBackdropColor then
        drawerFrame:SetBackdropColor(0.06, 0.06, 0.08, alpha)
    end
end

local function EnsureDrawerFrame()
    if drawerFrame then return drawerFrame end

    local template = (TooltipBackdropTemplateMixin and "TooltipBackdropTemplate")
        or (BackdropTemplateMixin and "BackdropTemplate")
        or nil
    drawerFrame = CreateFrame("Frame", "AnglerBigginsDrawerFrame", UIParent, template)
    drawerFrame:SetFrameStrata("DIALOG")
    drawerFrame:SetClampedToScreen(true)
    drawerFrame:Hide()

    if TooltipBackdropTemplateMixin and SharedTooltip_SetBackdropStyle and GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT then
        SharedTooltip_SetBackdropStyle(drawerFrame, GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT)
    elseif drawerFrame.SetBackdrop then
        drawerFrame:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            tile     = false,
            edgeSize = 1,
            insets   = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        drawerFrame:SetBackdropBorderColor(0.55, 0.55, 0.58, 0.95)
    end
    addon:UpdateDrawerBackdropAlpha()

    drawerFrame:SetScript("OnReceiveDrag", function()
        TryAcceptCursorToy()
    end)
    drawerFrame:SetScript("OnMouseUp", function()
        TryAcceptCursorToy()
    end)

    drawerFrame:SetScript("OnShow", function(self)
        self:RegisterEvent("GLOBAL_MOUSE_DOWN")
    end)
    drawerFrame:SetScript("OnHide", function(self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        StopDrawerDrag()
    end)
    drawerFrame:SetScript("OnEvent", function(self, event)
        if event == "GLOBAL_MOUSE_DOWN" then
            if self:IsMouseOver() then return end
            if anchorButton and anchorButton:IsMouseOver() then return end
            if not InCombatLockdown() then
                self:Hide()
            end
        end
    end)

    return drawerFrame
end

function addon:RefreshDrawer()
    addon:UpdateDrawerAnchorIcon()
    addon:UpdateDrawerBackdropAlpha()
    if not drawerFrame or not drawerFrame:IsShown() then return end
    if InCombatLockdown() then return end

    if emptyPlusButton then
        emptyPlusButton:Hide()
    end

    local db = AnglerBigginsDB or addon.defaults
    local toys = EnsureDrawerToys()
    local count = #toys

    for i = count + 1, #drawerButtons do
        drawerButtons[i]:Hide()
    end

    if count == 0 then
        local totalW = (PAD_X * 2) + BTN_SIZE
        local totalH = (PAD_Y * 2) + BTN_SIZE
        drawerFrame:SetSize(totalW, totalH)
        local plusBtn = EnsureEmptyPlusButton(drawerFrame)
        plusBtn:ClearAllPoints()
        plusBtn:SetPoint("CENTER", drawerFrame, "CENTER", 0, 0)
        plusBtn:Show()
    else
        local isVertical = (db.drawerOrientation == "VERTICAL")
        local totalW, totalH
        if isVertical then
            totalW = (PAD_X * 2) + BTN_SIZE
            totalH = (PAD_Y * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
        else
            totalW = (PAD_X * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
            totalH = (PAD_Y * 2) + BTN_SIZE
        end
        drawerFrame:SetSize(totalW, totalH)

        for i, entry in ipairs(toys) do
            local btn = GetOrCreateDrawerToyButton(i)
            local _, icon = GetToyDisplayInfo(entry)
            btn.toyEntry = entry
            btn.toyIndex = i
            btn.Icon:SetTexture(icon)
            btn:SetAttribute("type1", "toy")
            btn:SetAttribute("toy1", entry.itemID)
            btn:SetAttribute("type2", nil)
            UpdateToyCooldown(btn, entry.itemID)
            btn:ClearAllPoints()
            if isVertical then
                btn:SetPoint("TOP", drawerFrame, "TOP", 0, -PAD_Y - ((i - 1) * (BTN_SIZE + BTN_GAP)))
            else
                btn:SetPoint("LEFT", drawerFrame, "LEFT", PAD_X + ((i - 1) * (BTN_SIZE + BTN_GAP)), 0)
            end
            btn:Show()
        end
    end

    if anchorButton then
        drawerFrame:SetScale(anchorButton:GetScale() or 1.0)
        drawerFrame:ClearAllPoints()
        local top = anchorButton:GetTop() or 0
        local uiTop = UIParent:GetTop() or 800
        local totalH = drawerFrame:GetHeight() or (BTN_SIZE + PAD_Y * 2)
        if (top + totalH + 16) > uiTop then
            drawerFrame:SetPoint("TOP", anchorButton, "BOTTOM", 0, -6)
        else
            drawerFrame:SetPoint("BOTTOM", anchorButton, "TOP", 0, 6)
        end
    end
end

function addon:HideDrawer()
    if drawerFrame and drawerFrame:IsShown() and not InCombatLockdown() then
        drawerFrame:Hide()
    end
end

function addon:ToggleDrawer()
    if not AnglerBigginsDB or not AnglerBigginsDB.drawerEnabled then
        return
    end
    if InCombatLockdown() then
        addon:PrintMsg("|cFFFF5555Cannot open Favorite Toys Drawer during combat.|r")
        return
    end

    local frame = EnsureDrawerFrame()
    if frame:IsShown() then
        frame:Hide()
        if PlaySound and SOUNDKIT then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        end
        return
    end

    if GameTooltip and GameTooltip.Hide then
        GameTooltip:Hide()
    end
    frame:Show()
    addon:RefreshDrawer()
    if PlaySound and SOUNDKIT then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
end

local function EnsureAnchorButton()
    if anchorButton then return anchorButton end

    local btn = CreateFrame("Button", "AnglerBigginsDrawerButton", UIParent)
    btn:SetSize(ANCHOR_SIZE, ANCHOR_SIZE)
    btn:SetFrameStrata("HIGH")
    btn:SetFrameLevel(20)
    btn:SetToplevel(true)
    btn:SetClampedToScreen(true)
    btn:SetMovable(true)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    ApplyActionBarFrameStyle(btn)

    btn:SetScript("OnClick", function(_, mouseButton)
        if TryAcceptCursorToy() then return end
        if mouseButton == "RightButton" then
            if addon.TogglePoles then
                addon:TogglePoles()
            end
            return
        end
        addon:ToggleDrawer()
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorToy()
    end)

    btn:SetScript("OnDragStart", function(self)
        if not IsShiftKeyDown() then return end
        if AnglerBigginsDB and AnglerBigginsDB.drawerLocked then return end
        local cursorType = GetCursorInfo and GetCursorInfo()
        if cursorType == "item" or cursorType == "toy" then return end
        addon:HideDrawer()
        self.isSnapDragging = true
        self:SetFrameStrata("DIALOG")
        local suite = _G["LibBigginsSuite"]
        if suite and suite.StartSnapDrag and suite:StartSnapDrag(self) then
            return
        end
        self:StartMoving()
    end)

    btn:SetScript("OnDragStop", function(self)
        if not self.isSnapDragging then return end
        self.isSnapDragging = false
        local suite = _G["LibBigginsSuite"]
        if suite and suite.StopSnapDrag then
            suite:StopSnapDrag(self)
        end
        self:StopMovingOrSizing()
        self:SetFrameStrata("HIGH")
        SaveButtonPosition(self)
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Angler Biggins", 1, 0.82, 0)
        local cursorType, itemID = GetCursorInfo and GetCursorInfo()
        if (cursorType == "item" or cursorType == "toy") and itemID and IsValidToyItem(itemID) then
            GameTooltip:AddLine("|cFF00FF00Drop:|r Add toy to drawer", 0.2, 1.0, 0.2)
        else
            local db = AnglerBigginsDB or addon.defaults
            local isSlotted = addon.IsUnderlightSlotted and addon:IsUnderlightSlotted()
            local nextRodName
            if isSlotted then
                nextRodName = db.pinnedPoleName or "|cFF00FF00Pinned Pole|r"
            else
                local _, link = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(addon.UNDERLIGHT_ANGLER_ID)
                nextRodName = link or "|cFFE6CC80[Underlight Angler]|r"
            end
            GameTooltip:AddLine("|cFF00FF00Left-Click:|r Open Favorite Toys Drawer", 1, 1, 1)
            GameTooltip:AddLine("|cFF00FF00Right-Click:|r Swap to " .. nextRodName, 0.85, 0.85, 0.85)
            GameTooltip:AddLine("|cFF00FF00Drag Toy Here:|r Add to Drawer", 0.85, 0.85, 0.85)
            if not (db and db.drawerLocked) then
                GameTooltip:AddLine("|cFF00FF00Shift + Drag:|r Move", 0.85, 0.85, 0.85)
            end
        end
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    anchorButton = btn
    return btn
end

function addon:UpdateDrawerButton()
    local db = AnglerBigginsDB or addon.defaults
    if not db.drawerEnabled then
        addon:HideDrawer()
        if anchorButton then
            anchorButton:Hide()
        end
        return
    end

    local btn = EnsureAnchorButton()
    btn:SetScale(1.0)
    btn:ClearAllPoints()
    btn:SetPoint(
        db.drawerPoint or "CENTER",
        UIParent,
        db.drawerRelPoint or "CENTER",
        db.drawerX or 120,
        db.drawerY or -120
    )
    ApplyUIBigginsSkin(btn)
    addon:UpdateDrawerAnchorIcon()
    btn:Show()
end
