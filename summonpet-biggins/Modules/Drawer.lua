--[[ ==============================================================================
    SummonPet Biggins - Pinned Pets Floating Button & Drawer
    ------------------------------------------------------------------------------
    Independent, draggable, lockable floating button (Knowledge Biggins style)
    that opens a compact drawer of your pinned pets:
      - Drag & drop a pet from the Pet Journal onto the button (or empty '+') to add
      - Left-Click a pet in the drawer to summon and pin it for auto-resummon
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
local InCombatLockdown    = InCombatLockdown
local C_PetJournal        = C_PetJournal
local C_Texture           = C_Texture
local ipairs              = ipairs
local math_floor          = math.floor
local math_max            = math.max
local math_min            = math.min

local ANCHOR_SIZE = 45
local BTN_SIZE    = 38
local BTN_GAP     = 4
local PAD_X       = 6
local PAD_Y       = 6
local DEFAULT_ICON = "Interface\\AddOns\\SummonPetBiggins\\logo.jpg"

local anchorButton = nil
local drawerFrame = nil
local drawerButtons = {}
local emptyPlusButton = nil
local draggingIndex = nil
local dragGhost = nil

local function GetPetDisplayInfo(entry)
    if not entry or not entry.guid then
        return "Unknown Pet", DEFAULT_ICON
    end
    if C_PetJournal and C_PetJournal.GetPetInfoByPetID then
        local _, customName, _, _, _, _, _, speciesName, icon = C_PetJournal.GetPetInfoByPetID(entry.guid)
        if speciesName or customName or icon then
            return customName or speciesName or entry.name or "Unknown Pet", icon or entry.icon or DEFAULT_ICON
        end
    end
    return entry.name or "Unknown Pet", entry.icon or DEFAULT_ICON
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

local function TryAcceptCursorPet()
    if not GetCursorInfo then return false end
    local cursorType, petGUID = GetCursorInfo()
    if cursorType == "battlepet" and petGUID then
        if ClearCursor then ClearCursor() end
        if addon.AddPetToDrawer then
            addon:AddPetToDrawer(petGUID)
        end
        return true
    end
    return false
end

local function SaveButtonPosition(btn)
    if not SummonPetBigginsDB then return end
    local point, _, relPoint, xOfs, yOfs = btn:GetPoint()
    SummonPetBigginsDB.drawerPoint = point or "CENTER"
    SummonPetBigginsDB.drawerRelPoint = relPoint or "CENTER"
    SummonPetBigginsDB.drawerX = math_floor((xOfs or 0) + 0.5)
    SummonPetBigginsDB.drawerY = math_floor((yOfs or 0) + 0.5)
end

function addon:UpdateDrawerAnchorIcon()
    if not anchorButton or not anchorButton.Icon then return end
    local db = SummonPetBigginsDB
    local pets = db and db.drawerPets
    if db and db.pinnedPetGUID then
        if C_PetJournal and C_PetJournal.GetPetInfoByPetID then
            local _, _, _, _, _, _, _, _, icon = C_PetJournal.GetPetInfoByPetID(db.pinnedPetGUID)
            if icon then
                anchorButton.Icon:SetTexture(icon)
                return
            end
        end
        if pets then
            for i = 1, #pets do
                local entry = pets[i]
                if entry and entry.guid == db.pinnedPetGUID then
                    local _, icon = GetPetDisplayInfo(entry)
                    if icon then
                        anchorButton.Icon:SetTexture(icon)
                        return
                    end
                end
            end
        end
    end
    if pets and pets[1] then
        local _, icon = GetPetDisplayInfo(pets[1])
        anchorButton.Icon:SetTexture(icon or DEFAULT_ICON)
        return
    end
    anchorButton.Icon:SetTexture(DEFAULT_ICON)
end

local function EnsureEmptyPlusButton(parent)
    if emptyPlusButton then return emptyPlusButton end

    local btn = CreateFrame("Button", "SummonPetBigginsDrawerPlusButton", parent)
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp")
    ApplyActionBarFrameStyle(btn)
    btn.Icon:SetTexture("Interface\\PaperDollInfoFrame\\Character-Plus")
    btn.Icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

    btn:SetScript("OnClick", function()
        if TryAcceptCursorPet() then return end
        if addon.AddCurrentPetToDrawer then
            addon:AddCurrentPetToDrawer()
        end
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorPet()
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("No Pinned Pets Yet", 1, 0.82, 0)
        GameTooltip:AddLine("|cFF00FF00Click:|r Add currently summoned pet", 1, 1, 1)
        GameTooltip:AddLine("|cFF00FF00Drag & Drop:|r Drop any pet from Pet Journal", 1, 1, 1)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    emptyPlusButton = btn
    return btn
end

local function GetDropTargetIndex(frame, count)
    if not frame or count <= 1 then return 1 end
    local scale = frame:GetEffectiveScale() or 1.0
    local cx, cy = GetCursorPosition()
    local step = BTN_SIZE + BTN_GAP
    local isVertical = SummonPetBigginsDB and SummonPetBigginsDB.drawerOrientation == "VERTICAL"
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
    local ghost = CreateFrame("Frame", "SummonPetBigginsDrawerDragGhost", UIParent)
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
    if not draggingIndex or not drawerFrame or not drawerFrame:IsShown() or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then
        StopDrawerDrag()
        return
    end

    if dragGhost and dragGhost:IsShown() then
        local ghostScale = dragGhost:GetEffectiveScale() or 1.0
        local cx, cy = GetCursorPosition()
        dragGhost:ClearAllPoints()
        dragGhost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx / ghostScale, cy / ghostScale)
    end

    local pets = SummonPetBigginsDB and SummonPetBigginsDB.drawerPets
    local count = pets and #pets or 0
    if count <= 1 then return end

    local hoverIdx = GetDropTargetIndex(drawerFrame, count)
    if hoverIdx ~= draggingIndex and addon.MoveDrawerPetTo then
        local oldIdx = draggingIndex
        draggingIndex = hoverIdx
        addon:MoveDrawerPetTo(oldIdx, hoverIdx)
        for i = 1, #drawerButtons do
            drawerButtons[i]:SetAlpha((i == draggingIndex) and 0.25 or 1.0)
        end
    end
end

local function GetOrCreateDrawerPetButton(index)
    if drawerButtons[index] then
        return drawerButtons[index]
    end

    local btn = CreateFrame("Button", "SummonPetBigginsDrawerPetButton" .. index, drawerFrame)
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    ApplyActionBarFrameStyle(btn)

    btn.ActiveGlow = btn:CreateTexture(nil, "OVERLAY", nil, 2)
    btn.ActiveGlow:SetAllPoints(btn)
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Mouseover") then
        btn.ActiveGlow:SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
    else
        btn.ActiveGlow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    end
    btn.ActiveGlow:SetBlendMode("ADD")
    btn.ActiveGlow:SetVertexColor(0.2, 1.0, 0.2, 0.95)
    btn.ActiveGlow:Hide()

    btn:SetScript("OnClick", function(self, mouseButton)
        if TryAcceptCursorPet() then return end
        local entry = self.petEntry
        if not entry then return end

        if mouseButton == "RightButton" then
            if IsShiftKeyDown() and addon.RemovePetFromDrawer then
                addon:RemovePetFromDrawer(self.petIndex)
            end
            return
        end

        if addon.SummonAndPinByGUID then
            addon:SummonAndPinByGUID(entry.guid)
        end
        addon:HideDrawer()
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorPet()
    end)

    btn:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() and self.petIndex and self.petEntry then
            draggingIndex = self.petIndex
            self:SetAlpha(0.25)
            local _, icon = GetPetDisplayInfo(self.petEntry)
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
        local entry = self.petEntry
        if not entry then return end
        local name = GetPetDisplayInfo(entry)
        local isPinned = SummonPetBigginsDB and SummonPetBigginsDB.mode == "PINNED" and SummonPetBigginsDB.pinnedPetGUID == entry.guid
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(name, 1, 0.82, 0)
        if isPinned then
            GameTooltip:AddLine("Currently Pinned", 0.2, 1.0, 0.2)
        end
        GameTooltip:AddLine("|cFF00FF00Left-Click:|r Summon & Pin", 0.85, 0.85, 0.85)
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
    local alpha = (SummonPetBigginsDB and SummonPetBigginsDB.drawerBgAlpha ~= nil)
        and SummonPetBigginsDB.drawerBgAlpha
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
    drawerFrame = CreateFrame("Frame", "SummonPetBigginsDrawerFrame", UIParent, template)
    drawerFrame:SetFrameStrata("DIALOG")
    drawerFrame:SetClampedToScreen(true)
    drawerFrame:Hide()

    if TooltipBackdropTemplateMixin and SharedTooltip_SetBackdropStyle and GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT then
        SharedTooltip_SetBackdropStyle(drawerFrame, GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT)
        if drawerFrame.NineSlice and drawerFrame.NineSlice.SetBorderColor then
            drawerFrame.NineSlice:SetBorderColor(0.78, 0.74, 0.72, 0.95)
        end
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
        TryAcceptCursorPet()
    end)
    drawerFrame:SetScript("OnMouseUp", function()
        TryAcceptCursorPet()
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
            self:Hide()
        end
    end)

    return drawerFrame
end

function addon:RefreshDrawer()
    addon:UpdateDrawerAnchorIcon()
    addon:UpdateDrawerBackdropAlpha()
    if not drawerFrame or not drawerFrame:IsShown() then return end

    if emptyPlusButton then
        emptyPlusButton:Hide()
    end

    local db = SummonPetBigginsDB or addon.defaults
    local pets = db.drawerPets or {}
    local count = #pets

    -- Only hide unused trailing buttons (never Hide() an active button mid-drag, or WoW cancels OnDragStart)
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

        for i, entry in ipairs(pets) do
            local btn = GetOrCreateDrawerPetButton(i)
            local _, icon = GetPetDisplayInfo(entry)
            btn.petEntry = entry
            btn.petIndex = i
            btn.Icon:SetTexture(icon)
            local isPinned = (db.mode == "PINNED" and db.pinnedPetGUID == entry.guid)
            btn.ActiveGlow:SetShown(isPinned)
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
    if drawerFrame and drawerFrame:IsShown() then
        drawerFrame:Hide()
    end
end

function addon:ToggleDrawer()
    if not SummonPetBigginsDB or not SummonPetBigginsDB.drawerEnabled then
        addon:PrintMsg("Pinned Pets Drawer is disabled. Enable it in Options.")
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

    local btn = CreateFrame("Button", "SummonPetBigginsDrawerButton", UIParent)
    btn:SetSize(ANCHOR_SIZE, ANCHOR_SIZE)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(10)
    btn:SetToplevel(true)
    btn:SetClampedToScreen(true)
    btn:SetMovable(true)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    ApplyActionBarFrameStyle(btn)

    btn:SetScript("OnClick", function(_, mouseButton)
        if TryAcceptCursorPet() then return end
        if mouseButton == "RightButton" then
            if addon.OpenSettings then addon:OpenSettings() end
            return
        end
        addon:ToggleDrawer()
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorPet()
    end)

    btn:SetScript("OnDragStart", function(self)
        if not IsShiftKeyDown() then return end
        if SummonPetBigginsDB and SummonPetBigginsDB.drawerLocked then return end
        if GetCursorInfo and GetCursorInfo() == "battlepet" then return end
        addon:HideDrawer()
        self.isSnapDragging = true
        self:SetFrameStrata("HIGH")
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
        self:SetFrameStrata("MEDIUM")
        SaveButtonPosition(self)
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("SummonPet Biggins - Pinned Pets", 1, 0.82, 0)
        local cursorType = GetCursorInfo and GetCursorInfo()
        if cursorType == "battlepet" then
            GameTooltip:AddLine("|cFF00FF00Drop:|r Add pet to drawer", 0.2, 1.0, 0.2)
        else
            local db = SummonPetBigginsDB
            local pinned = (db and db.mode == "PINNED" and db.pinnedPetName) or "None"
            GameTooltip:AddLine("Active Pinned: |cFF00FF00" .. pinned .. "|r", 1, 1, 1)
            GameTooltip:AddLine("|cFF00FF00Left-Click:|r Open Pinned Pets Drawer", 0.85, 0.85, 0.85)
            GameTooltip:AddLine("|cFF00FF00Drag Pet Here:|r Add to Drawer", 0.85, 0.85, 0.85)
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
    local db = SummonPetBigginsDB or addon.defaults
    if not db.drawerEnabled then
        addon:HideDrawer()
        if anchorButton then
            anchorButton:Hide()
        end
        return
    end

    local btn = EnsureAnchorButton()
    btn:SetScale(1.0)
    ApplyUIBigginsSkin(btn)
    btn:ClearAllPoints()
    btn:SetPoint(
        db.drawerPoint or "CENTER",
        UIParent,
        db.drawerRelPoint or "CENTER",
        db.drawerX or 0,
        db.drawerY or -120
    )
    addon:UpdateDrawerAnchorIcon()
    btn:Show()
end
