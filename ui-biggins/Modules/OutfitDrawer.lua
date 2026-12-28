--[[ ==============================================================================
    UI Biggins - Favorite Outfits Floating Button & Drawer
    ------------------------------------------------------------------------------
    Independent, draggable, lockable floating button (Knowledge / SummonPet style)
    that opens a compact drawer of your pinned favorite transmog outfits:
      - Drag & drop an outfit from the Transmog UI onto the button (or empty '+')
      - Left-Click an outfit in the drawer to equip/toggle it (SecureActionButton)
      - Shift + Drag in the drawer to reorder
      - Shift + Right-Click in the drawer to remove
============================================================================== ]]--

local addonName, addon = ...

local OutfitDrawer = {}
addon.OutfitDrawer = OutfitDrawer

local CreateFrame            = CreateFrame
local UIParent               = UIParent
local GameTooltip            = GameTooltip
local PlaySound              = PlaySound
local SOUNDKIT               = SOUNDKIT
local GetCursorInfo          = GetCursorInfo
local ClearCursor            = ClearCursor
local GetCursorPosition      = GetCursorPosition
local IsShiftKeyDown         = IsShiftKeyDown
local IsMouseButtonDown      = IsMouseButtonDown
local InCombatLockdown       = InCombatLockdown
local UnitGUID               = UnitGUID
local UnitName               = UnitName
local GetRealmName           = GetRealmName
local GetTime                = GetTime
local C_TransmogOutfitInfo   = C_TransmogOutfitInfo
local C_Texture              = C_Texture
local ipairs                 = ipairs
local math_floor             = math.floor
local math_max               = math.max
local math_min               = math.min
local table_remove           = table.remove
local table_insert           = table.insert

local ANCHOR_SIZE  = 45
local BTN_SIZE     = 38
local BTN_GAP      = 4
local PAD_X        = 6
local PAD_Y        = 6
local SWAP_COOLDOWN = 3.0
local DEFAULT_ICON = "Interface\\Icons\\INV_Misc_Gear_01"

local anchorButton = nil
local drawerFrame = nil
local drawerButtons = {}
local emptyPlusButton = nil
local draggingIndex = nil
local dragGhost = nil
local lastSwapStart = 0

local function GetCharKey()
    local guid = UnitGUID and UnitGUID("player")
    if guid and guid ~= "" then return guid end
    local name = UnitName and UnitName("player") or "Player"
    local realm = GetRealmName and GetRealmName() or "Realm"
    return name .. "-" .. realm
end

local function EnsureCharOutfits()
    if not UIBigginsDB then UIBigginsDB = {} end
    if type(UIBigginsDB.favoriteOutfitsByChar) ~= "table" then
        UIBigginsDB.favoriteOutfitsByChar = {}
    end
    local key = GetCharKey()
    if type(UIBigginsDB.favoriteOutfitsByChar[key]) ~= "table" then
        UIBigginsDB.favoriteOutfitsByChar[key] = {}
    end
    return UIBigginsDB.favoriteOutfitsByChar[key]
end

local function ResolveOutfitInfo(outfitID)
    if not outfitID or not C_TransmogOutfitInfo then return nil end
    if C_TransmogOutfitInfo.GetOutfitInfo then
        local ok, info = pcall(C_TransmogOutfitInfo.GetOutfitInfo, outfitID)
        if ok and type(info) == "table" then
            return info
        end
    end
    if C_TransmogOutfitInfo.GetOutfitsInfo then
        local ok, list = pcall(C_TransmogOutfitInfo.GetOutfitsInfo)
        if ok and type(list) == "table" then
            for _, info in ipairs(list) do
                if info and info.outfitID == outfitID then
                    return info
                end
            end
        end
    end
    return nil
end

local function GetOutfitDisplayInfo(entry)
    if not entry or not entry.outfitID then
        return "Unknown Outfit", DEFAULT_ICON, nil
    end
    local info = ResolveOutfitInfo(entry.outfitID)
    if info then
        local name = info.name or entry.name or ("Outfit #" .. tostring(entry.outfitID))
        local icon = info.icon or entry.icon or DEFAULT_ICON
        local idx = info.playerFacingOutfitIndex or entry.outfitID
        return name, icon, idx
    end
    return entry.name or ("Outfit #" .. tostring(entry.outfitID)), entry.icon or DEFAULT_ICON, entry.outfitID
end

local function GetActiveOutfitIDSafe()
    if not C_TransmogOutfitInfo or not C_TransmogOutfitInfo.GetActiveOutfitID then
        return nil
    end
    local ok, id = pcall(C_TransmogOutfitInfo.GetActiveOutfitID)
    if ok and id and id > 0 then
        return id
    end
    return nil
end

local function ApplyUIBigginsSkin(btn)
    if addon.ActionBars and addon.ActionBars.FlattenButton then
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if db and db.flattenActionBars then
            addon.ActionBars:FlattenButton(btn)
        end
    end
end

local function ApplyActionBarFrameStyle(btn)
    local suite = _G["LibBigginsSuite"]
    if suite and suite.StyleActionButton then
        suite:StyleActionButton(btn)
    else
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

    btn.Cooldown = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
    btn.Cooldown:SetAllPoints(btn)
    btn.Cooldown:SetDrawEdge(false)
end

local function ApplyButtonCooldown(btn)
    if not btn or not btn.Cooldown then return end
    if lastSwapStart > 0 and GetTime then
        local elapsed = GetTime() - lastSwapStart
        if elapsed >= 0 and elapsed < SWAP_COOLDOWN then
            btn.Cooldown:SetCooldown(lastSwapStart, SWAP_COOLDOWN)
            return
        end
    end
    btn.Cooldown:Clear()
end

local function UpdateAllCooldowns()
    ApplyButtonCooldown(anchorButton)
    for i = 1, #drawerButtons do
        if drawerButtons[i]:IsShown() then
            ApplyButtonCooldown(drawerButtons[i])
        end
    end
end

local function TryAcceptCursorOutfit()
    if not GetCursorInfo then return false end
    local cursorType, outfitID = GetCursorInfo()
    if cursorType == "outfit" and outfitID then
        if ClearCursor then ClearCursor() end
        OutfitDrawer:AddOutfit(outfitID)
        return true
    end
    return false
end

local function SaveButtonPosition(btn)
    if not UIBigginsDB then return end
    local point, _, relPoint, xOfs, yOfs = btn:GetPoint()
    UIBigginsDB.outfitDrawerPos = {
        point    = point or "CENTER",
        relPoint = relPoint or "CENTER",
        x        = math_floor((xOfs or 0) + 0.5),
        y        = math_floor((yOfs or 0) + 0.5),
    }
end

function OutfitDrawer:GetOutfits()
    return EnsureCharOutfits()
end

function OutfitDrawer:AddOutfit(outfitID)
    if not outfitID or outfitID <= 0 then return false end
    local outfits = EnsureCharOutfits()
    for i = 1, #outfits do
        if outfits[i].outfitID == outfitID then
            print("|cFFFFD100UI Biggins:|r " .. (outfits[i].name or "Outfit") .. " is already in your Favorite Outfits Drawer.")
            return false
        end
    end

    local info = ResolveOutfitInfo(outfitID)
    local name = (info and info.name) or ("Outfit #" .. tostring(outfitID))
    local icon = (info and info.icon) or DEFAULT_ICON

    outfits[#outfits + 1] = {
        outfitID = outfitID,
        name     = name,
        icon     = icon,
    }

    print("|cFFFFD100UI Biggins:|r Added |cFF00FF00" .. name .. "|r to Favorite Outfits Drawer.")
    OutfitDrawer:RefreshAll()
    return true
end

function OutfitDrawer:AddActiveOutfit()
    local activeID = GetActiveOutfitIDSafe()
    if not activeID then
        print("|cFFFFD100UI Biggins:|r No active transmog outfit found.")
        return false
    end
    return OutfitDrawer:AddOutfit(activeID)
end

function OutfitDrawer:RemoveOutfit(index)
    if InCombatLockdown() then
        print("|cFFFFD100UI Biggins:|r Cannot modify outfit drawer during combat.")
        return false
    end
    local outfits = EnsureCharOutfits()
    local entry = outfits[index]
    if not entry then return false end
    local name = entry.name or "Outfit"
    table_remove(outfits, index)
    print("|cFFFFD100UI Biggins:|r Removed |cFFFFD100" .. name .. "|r from Favorite Outfits Drawer.")
    OutfitDrawer:RefreshAll()
    return true
end

function OutfitDrawer:MoveOutfitTo(fromIdx, toIdx)
    if InCombatLockdown() then return false end
    local outfits = EnsureCharOutfits()
    local count = #outfits
    if fromIdx < 1 or fromIdx > count or toIdx < 1 or toIdx > count or fromIdx == toIdx then
        return false
    end
    local entry = table_remove(outfits, fromIdx)
    table_insert(outfits, toIdx, entry)
    OutfitDrawer:RefreshAll()
    return true
end

function OutfitDrawer:UpdateAnchorIcon()
    if not anchorButton or not anchorButton.Icon then return end
    local activeID = GetActiveOutfitIDSafe()
    if activeID then
        local info = ResolveOutfitInfo(activeID)
        if info and info.icon then
            anchorButton.Icon:SetTexture(info.icon)
            return
        end
    end
    local outfits = EnsureCharOutfits()
    if outfits[1] then
        local _, icon = GetOutfitDisplayInfo(outfits[1])
        anchorButton.Icon:SetTexture(icon or DEFAULT_ICON)
        return
    end
    anchorButton.Icon:SetTexture(DEFAULT_ICON)
end

local function GetDropTargetIndex(frame, count)
    if not frame or count <= 1 then return 1 end
    local scale = frame:GetEffectiveScale() or 1.0
    local cx, cy = GetCursorPosition()
    local step = BTN_SIZE + BTN_GAP
    local isVertical = UIBigginsDB and UIBigginsDB.outfitDrawerOrient == "VERTICAL"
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
    local ghost = CreateFrame("Frame", "UIBigginsOutfitDrawerDragGhost", UIParent)
    ghost:SetSize(BTN_SIZE, BTN_SIZE)
    ghost:SetFrameStrata("TOOLTIP")
    ghost:Hide()

    ghost.Icon = ghost:CreateTexture(nil, "ARTWORK")
    ghost.Icon:SetAllPoints(ghost)
    ghost.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    ghost:SetAlpha(0.85)
    if addon.Skinning and addon.Skinning.ApplySquircleMask then
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if db and db.flattenActionBars then
            addon.Skinning:ApplySquircleMask(ghost.Icon, ghost)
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

    local outfits = EnsureCharOutfits()
    local count = #outfits
    if count <= 1 then return end

    local hoverIdx = GetDropTargetIndex(drawerFrame, count)
    if hoverIdx ~= draggingIndex then
        local oldIdx = draggingIndex
        draggingIndex = hoverIdx
        OutfitDrawer:MoveOutfitTo(oldIdx, hoverIdx)
        for i = 1, #drawerButtons do
            drawerButtons[i]:SetAlpha((i == draggingIndex) and 0.25 or 1.0)
        end
    end
end

local function EnsureEmptyPlusButton(parent)
    if emptyPlusButton then return emptyPlusButton end

    local btn = CreateFrame("Button", "UIBigginsOutfitDrawerPlusButton", parent)
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp")
    ApplyActionBarFrameStyle(btn)
    btn.Icon:SetTexture("Interface\\PaperDollInfoFrame\\Character-Plus")
    btn.Icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

    btn:SetScript("OnClick", function()
        if TryAcceptCursorOutfit() then return end
        OutfitDrawer:AddActiveOutfit()
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorOutfit()
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("No Favorite Outfits Yet", 1, 0.82, 0)
        GameTooltip:AddLine("|cFF00FF00Click:|r Add active outfit", 1, 1, 1)
        GameTooltip:AddLine("|cFF00FF00Drag & Drop:|r Drop any outfit from Transmog UI", 1, 1, 1)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    emptyPlusButton = btn
    return btn
end

local function GetOrCreateDrawerOutfitButton(index)
    if drawerButtons[index] then
        return drawerButtons[index]
    end

    local btn = CreateFrame("Button", "UIBigginsOutfitDrawerButton" .. index, drawerFrame, "SecureActionButtonTemplate")
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp", "LeftButtonDown", "RightButtonUp")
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

    btn:SetScript("PostClick", function(self, mouseButton, down)
        if down then return end
        if TryAcceptCursorOutfit() then return end
        if mouseButton == "RightButton" then
            if IsShiftKeyDown() and self.outfitIndex then
                OutfitDrawer:RemoveOutfit(self.outfitIndex)
            end
            return
        end
        if not InCombatLockdown() then
            OutfitDrawer:Hide()
        end
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorOutfit()
    end)

    btn:SetScript("OnDragStart", function(self)
        if InCombatLockdown() then return end
        if IsShiftKeyDown() and self.outfitIndex and self.outfitEntry then
            draggingIndex = self.outfitIndex
            self:SetAlpha(0.25)
            local _, icon = GetOutfitDisplayInfo(self.outfitEntry)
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
        local entry = self.outfitEntry
        if not entry then return end
        local name = GetOutfitDisplayInfo(entry)
        local activeID = GetActiveOutfitIDSafe()
        local isActive = (activeID ~= nil and activeID == entry.outfitID)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(name, 1, 0.82, 0)
        if isActive then
            GameTooltip:AddLine("Currently Active", 0.2, 1.0, 0.2)
        end
        GameTooltip:AddLine("|cFF00FF00Left-Click:|r Equip / Toggle Outfit", 0.85, 0.85, 0.85)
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

function OutfitDrawer:UpdateBackdropAlpha()
    if not drawerFrame then return end
    local alpha = (UIBigginsDB and UIBigginsDB.outfitDrawerBgAlpha ~= nil)
        and UIBigginsDB.outfitDrawerBgAlpha
        or (addon.DB_DEFAULTS and addon.DB_DEFAULTS.outfitDrawerBgAlpha)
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
    drawerFrame = CreateFrame("Frame", "UIBigginsOutfitDrawerFrame", UIParent, template)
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
    OutfitDrawer:UpdateBackdropAlpha()

    drawerFrame:SetScript("OnReceiveDrag", function()
        TryAcceptCursorOutfit()
    end)
    drawerFrame:SetScript("OnMouseUp", function()
        TryAcceptCursorOutfit()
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

function OutfitDrawer:RefreshDrawer()
    OutfitDrawer:UpdateAnchorIcon()
    OutfitDrawer:UpdateBackdropAlpha()
    if not drawerFrame or not drawerFrame:IsShown() then return end
    if InCombatLockdown() then return end

    if emptyPlusButton then
        emptyPlusButton:Hide()
    end

    local db = UIBigginsDB or addon.DB_DEFAULTS
    local outfits = EnsureCharOutfits()
    local count = #outfits
    local activeID = GetActiveOutfitIDSafe()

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
        local isVertical = (db.outfitDrawerOrient == "VERTICAL")
        local totalW, totalH
        if isVertical then
            totalW = (PAD_X * 2) + BTN_SIZE
            totalH = (PAD_Y * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
        else
            totalW = (PAD_X * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
            totalH = (PAD_Y * 2) + BTN_SIZE
        end
        drawerFrame:SetSize(totalW, totalH)

        for i, entry in ipairs(outfits) do
            local btn = GetOrCreateDrawerOutfitButton(i)
            local _, icon, playerFacingIdx = GetOutfitDisplayInfo(entry)
            btn.outfitEntry = entry
            btn.outfitIndex = i
            btn.Icon:SetTexture(icon)
            btn:SetAttribute("type1", "outfit")
            btn:SetAttribute("action1", "toggle")
            btn:SetAttribute("outfit-index1", playerFacingIdx)
            btn:SetAttribute("type2", nil)
            btn.ActiveGlow:SetShown(activeID ~= nil and activeID == entry.outfitID)
            ApplyButtonCooldown(btn)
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

function OutfitDrawer:RefreshAll()
    OutfitDrawer:RefreshDrawer()
    if addon.settingsPanel and addon.settingsPanel.RefreshOutfitList then
        addon.settingsPanel.RefreshOutfitList()
    end
end

function OutfitDrawer:Hide()
    if drawerFrame and drawerFrame:IsShown() and not InCombatLockdown() then
        drawerFrame:Hide()
    end
end

function OutfitDrawer:Toggle()
    if not UIBigginsDB or not UIBigginsDB.enableOutfitDrawer then
        return
    end
    if InCombatLockdown() then
        print("|cFFFFD100UI Biggins:|r Cannot open Favorite Outfits Drawer during combat.")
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
    OutfitDrawer:RefreshDrawer()
    if PlaySound and SOUNDKIT then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
end

local function EnsureAnchorButton()
    if anchorButton then return anchorButton end

    local btn = CreateFrame("Button", "UIBigginsOutfitDrawerButton", UIParent)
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
        if TryAcceptCursorOutfit() then return end
        if mouseButton == "RightButton" then
            return
        end
        OutfitDrawer:Toggle()
    end)

    btn:SetScript("OnReceiveDrag", function()
        TryAcceptCursorOutfit()
    end)

    btn:SetScript("OnDragStart", function(self)
        if not IsShiftKeyDown() then return end
        if UIBigginsDB and UIBigginsDB.lockOutfitDrawer then return end
        if GetCursorInfo and GetCursorInfo() == "outfit" then return end
        OutfitDrawer:Hide()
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
        GameTooltip:AddLine("UI Biggins - Favorite Outfits", 1, 0.82, 0)
        local cursorType = GetCursorInfo and GetCursorInfo()
        if cursorType == "outfit" then
            GameTooltip:AddLine("|cFF00FF00Drop:|r Add outfit to drawer", 0.2, 1.0, 0.2)
        else
            local activeID = GetActiveOutfitIDSafe()
            local activeInfo = activeID and ResolveOutfitInfo(activeID)
            local activeName = (activeInfo and activeInfo.name) or "None"
            GameTooltip:AddLine("Active Outfit: |cFF00FF00" .. activeName .. "|r", 1, 1, 1)
            GameTooltip:AddLine("|cFF00FF00Left-Click:|r Open Favorite Outfits Drawer", 0.85, 0.85, 0.85)
            GameTooltip:AddLine("|cFF00FF00Drag Outfit Here:|r Add to Drawer", 0.85, 0.85, 0.85)
            if not (UIBigginsDB and UIBigginsDB.lockOutfitDrawer) then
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

function OutfitDrawer:UpdateButton()
    local db = UIBigginsDB or addon.DB_DEFAULTS
    if not db.enableOutfitDrawer then
        OutfitDrawer:Hide()
        if anchorButton then
            anchorButton:Hide()
        end
        return
    end

    local btn = EnsureAnchorButton()
    btn:SetScale(1.0)
    btn:ClearAllPoints()
    local pos = db.outfitDrawerPos
    if pos and pos.point then
        btn:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x or 0, pos.y or -120)
    else
        btn:SetPoint("CENTER", UIParent, "CENTER", 60, -120)
    end
    ApplyUIBigginsSkin(btn)
    OutfitDrawer:UpdateAnchorIcon()
    ApplyButtonCooldown(btn)
    btn:Show()
end

local combatWatcher = CreateFrame("Frame")
combatWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
if C_EventUtils and C_EventUtils.IsEventValid then
    if C_EventUtils.IsEventValid("TRANSMOG_DISPLAYED_OUTFIT_CHANGED") then
        combatWatcher:RegisterEvent("TRANSMOG_DISPLAYED_OUTFIT_CHANGED")
    end
    if C_EventUtils.IsEventValid("TRANSMOGRIFY_UPDATE") then
        combatWatcher:RegisterEvent("TRANSMOGRIFY_UPDATE")
    end
end
combatWatcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        StopDrawerDrag()
        if drawerFrame and drawerFrame:IsShown() then
            drawerFrame:Hide()
        end
    else
        if event == "TRANSMOG_DISPLAYED_OUTFIT_CHANGED" and GetTime then
            lastSwapStart = GetTime()
            UpdateAllCooldowns()
        end
        OutfitDrawer:UpdateAnchorIcon()
        if drawerFrame and drawerFrame:IsShown() and not InCombatLockdown() then
            OutfitDrawer:RefreshDrawer()
        end
    end
end)

function OutfitDrawer:Initialize()
    OutfitDrawer:UpdateButton()
end
