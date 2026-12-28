--[[ ==============================================================================
    LibBigginsSuite-1.0 - Embedded Shared Suite Controller for Biggins AddOns
    ------------------------------------------------------------------------------
    Author: Biggins (US-Whisperwind)
    Compatibility: World of Warcraft: Midnight / The War Within (Patch 11.x - 12.x)
============================================================================== ]]--

local MAJOR, MINOR = "LibBigginsSuite-1.0", 21
local Suite = _G["LibBigginsSuite"]
if Suite and Suite.minor and Suite.minor >= MINOR then return end

Suite = Suite or {}
Suite.minor = MINOR
Suite.LOGO_SIZE = 126
_G["LibBigginsSuite"] = Suite

-- Cache upvalues
local CreateFrame     = CreateFrame
local Settings        = Settings
local UIParent        = UIParent
local Minimap         = Minimap
local GameTooltip     = GameTooltip
local InCombatLockdown = InCombatLockdown
local GetCursorPosition = GetCursorPosition
local IsAltKeyDown    = IsAltKeyDown
local C_AddOns        = C_AddOns
local C_Texture       = C_Texture
local C_Timer         = C_Timer
local type            = type
local math_abs        = math.abs
local math_atan2      = math.atan2
local math_cos        = math.cos
local math_floor      = math.floor
local math_max        = math.max
local math_min        = math.min
local math_sin        = math.sin
local math_deg        = math.deg
local math_rad        = math.rad
local wipe            = wipe

local function IsAddOnLoadedSafe(addonName)
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        if C_AddOns.IsAddOnLoaded(addonName) then return true end
    elseif IsAddOnLoaded then
        if IsAddOnLoaded(addonName) then return true end
    end
    return _G[addonName] ~= nil or _G[addonName .. "Frame"] ~= nil or _G[addonName .. "DB"] ~= nil
end

local function GetAddOnVersion(addonName)
    local ver
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        ver = C_AddOns.GetAddOnMetadata(addonName, "Version")
    elseif GetAddOnMetadata then
        ver = GetAddOnMetadata(addonName, "Version")
    end
    if ver and ver ~= "" then
        return ver
    end
    local tbl = _G[addonName]
    if type(tbl) == "table" and tbl.version then
        return tbl.version
    end
    return _G[addonName .. "_Version"] or ""
end

local function GetAddOnCategoryID(addonName)
    local tbl = _G[addonName]
    if type(tbl) == "table" and tbl.categoryID then
        return tbl.categoryID
    end
    return _G[addonName .. "_CategoryID"]
end

local SUITE_DB_NAMES = {
    "AnglerBigginsDB",
    "AutoJoinBigginsDB",
    "ChatLinkBigginsDB",
    "KnowledgeBigginsDB",
    "LazySpeedBigginsDB",
    "PerfBigginsDB",
    "SafeReleaseBigginsDB",
    "SummonPetBigginsDB",
    "UIBigginsDB",
}

local SUITE_MODULE_LIST = {
    { addon = "AnglerBiggins",      title = "Angler Biggins" },
    { addon = "AutoJoinBiggins",    title = "AutoJoin Biggins" },
    { addon = "ChatLinkBiggins",    title = "ChatLink Biggins" },
    { addon = "KnowledgeBiggins",   title = "Knowledge Biggins" },
    { addon = "PerfBiggins",        title = "Perf Biggins" },
    { addon = "SafeReleaseBiggins", title = "SafeRelease Biggins" },
    { addon = "LazySpeedBiggins",   title = "Speed Biggins" },
    { addon = "SummonPetBiggins",   title = "SummonPet Biggins" },
    { addon = "UIBiggins",          title = "UI Biggins" },
}

local function GetSuiteMinimapConfig()
    for i = 1, #SUITE_DB_NAMES do
        local db = _G[SUITE_DB_NAMES[i]]
        if type(db) == "table" and type(db.suiteMinimap) == "table" then
            local show = (db.suiteMinimap.show ~= false)
            local angle = type(db.suiteMinimap.angle) == "number" and db.suiteMinimap.angle or 225
            return show, angle
        end
    end
    return true, 225
end

local function SaveSuiteMinimapConfig(show, angle)
    for i = 1, #SUITE_DB_NAMES do
        local db = _G[SUITE_DB_NAMES[i]]
        if type(db) == "table" then
            if type(db.suiteMinimap) ~= "table" then
                db.suiteMinimap = {}
            end
            if show ~= nil then
                db.suiteMinimap.show = show
            end
            if angle ~= nil then
                db.suiteMinimap.angle = angle
            end
        end
    end
end

local function GetSuiteSnapEnabled()
    for i = 1, #SUITE_DB_NAMES do
        local db = _G[SUITE_DB_NAMES[i]]
        if type(db) == "table" and type(db.suiteSettings) == "table" and db.suiteSettings.snap ~= nil then
            return db.suiteSettings.snap ~= false
        end
    end
    return true
end

local function SaveSuiteSnapEnabled(enabled)
    for i = 1, #SUITE_DB_NAMES do
        local db = _G[SUITE_DB_NAMES[i]]
        if type(db) == "table" then
            if type(db.suiteSettings) ~= "table" then
                db.suiteSettings = {}
            end
            db.suiteSettings.snap = enabled and true or false
        end
    end
end

function Suite:SetSnapEnabled(enabled)
    local val = enabled and true or false
    SaveSuiteSnapEnabled(val)
    if self.snapCheckButton then
        self.snapCheckButton:SetChecked(val)
    end
end

local SNAP_GAP = 4
local SNAP_THRESHOLD = 9
local ALIGN_THRESHOLD = 9

local registeredSnapButtons = {}
local activeSnapTargets = {}
local snapDragFrame = nil
local snapDragBtn = nil
local snapDragOffsetX = 0
local snapDragOffsetY = 0

local KNOWN_BIGGINS_BUTTONS = {
    "AnglerBigginsDrawerButton",
    "KnowledgeBigginsButton",
    "SummonPetBigginsDrawerButton",
    "UIBigginsOutfitDrawerButton",
}

local BLIZZ_BAR_PREFIXES = {
    "ActionButton",
    "MultiBarBottomLeftButton",
    "MultiBarBottomRightButton",
    "MultiBarRightButton",
    "MultiBarLeftButton",
    "MultiBar5Button",
    "MultiBar6Button",
    "MultiBar7Button",
}

function Suite:RegisterSnapButton(btn)
    if not btn then return end
    if btn.HookScript and not btn.__bigginsSnapDownHooked then
        btn.__bigginsSnapDownHooked = true
        btn:HookScript("OnMouseDown", function(self, mouseButton)
            if mouseButton ~= "LeftButton" then return end
            local uiScale = UIParent:GetEffectiveScale() or 1
            local bx, by = self:GetCenter()
            local curX, curY = GetCursorPosition()
            if bx and by then
                local bScale = (self.GetEffectiveScale and self:GetEffectiveScale()) or uiScale
                local ratio = bScale / uiScale
                self.__snapDownOffsetX = (bx * ratio) - (curX / uiScale)
                self.__snapDownOffsetY = (by * ratio) - (curY / uiScale)
            end
        end)
    end
    for i = 1, #registeredSnapButtons do
        if registeredSnapButtons[i] == btn then return end
    end
    registeredSnapButtons[#registeredSnapButtons + 1] = btn
end

local function AddSnapTargetIfValid(target, draggingBtn, uiScale, requireAction)
    if not target or target == draggingBtn then return end
    if not (target.IsVisible and target:IsVisible()) then return end
    if target.GetEffectiveAlpha and target:GetEffectiveAlpha() <= 0.05 then return end
    if requireAction then
        if not (target.action and HasAction and HasAction(target.action)) then
            return
        end
    end
    local left, right, top, bottom = target:GetLeft(), target:GetRight(), target:GetTop(), target:GetBottom()
    if not (left and right and top and bottom) then return end
    local tScale = (target.GetEffectiveScale and target:GetEffectiveScale()) or uiScale
    local ratio = tScale / uiScale
    left = left * ratio
    right = right * ratio
    top = top * ratio
    bottom = bottom * ratio
    activeSnapTargets[#activeSnapTargets + 1] = {
        left   = left,
        right  = right,
        top    = top,
        bottom = bottom,
        cx     = (left + right) * 0.5,
        cy     = (top + bottom) * 0.5,
    }
end

local function CollectSnapTargets(draggingBtn, uiScale)
    wipe(activeSnapTargets)
    local seen = {}
    for i = 1, #registeredSnapButtons do
        local b = registeredSnapButtons[i]
        if b and not seen[b] then
            seen[b] = true
            AddSnapTargetIfValid(b, draggingBtn, uiScale)
        end
    end
    for i = 1, #KNOWN_BIGGINS_BUTTONS do
        local b = _G[KNOWN_BIGGINS_BUTTONS[i]]
        if b and not seen[b] then
            seen[b] = true
            AddSnapTargetIfValid(b, draggingBtn, uiScale)
        end
    end
    for i = 1, #BLIZZ_BAR_PREFIXES do
        local prefix = BLIZZ_BAR_PREFIXES[i]
        for slot = 1, 12 do
            local b = _G[prefix .. slot]
            if b and not seen[b] then
                seen[b] = true
                AddSnapTargetIfValid(b, draggingBtn, uiScale, true)
            end
        end
    end
end

local function SnapDrag_OnUpdate()
    local btn = snapDragBtn
    if not btn then return end
    local uiScale = UIParent:GetEffectiveScale() or 1
    local curX, curY = GetCursorPosition()
    local cx = (curX / uiScale) + snapDragOffsetX
    local cy = (curY / uiScale) + snapDragOffsetY

    local halfW = (btn:GetWidth() or 45) * 0.5
    local halfH = (btn:GetHeight() or 45) * 0.5

    if GetSuiteSnapEnabled() and not (IsAltKeyDown and IsAltKeyDown()) then
        local bestDistX = SNAP_THRESHOLD + 1
        local bestDistY = SNAP_THRESHOLD + 1
        local snapX, snapY = nil, nil

        for i = 1, #activeSnapTargets do
            local t = activeSnapTargets[i]
            local dxCenter = math_abs(cx - t.cx)
            local dyCenter = math_abs(cy - t.cy)
            local tHalfW = (t.right - t.left) * 0.5
            local tHalfH = (t.top - t.bottom) * 0.5

            -- Horizontal neighbor snap (Left / Right of target, when vertically overlapping)
            if dyCenter <= (halfH + tHalfH) then
                local dRight = math_abs((cx - halfW) - (t.right + SNAP_GAP))
                if dRight < bestDistX then
                    bestDistX = dRight
                    snapX = t.right + SNAP_GAP + halfW
                    if dyCenter <= ALIGN_THRESHOLD then
                        snapY = t.cy
                        bestDistY = dyCenter
                    end
                end
                local dLeft = math_abs((cx + halfW) - (t.left - SNAP_GAP))
                if dLeft < bestDistX then
                    bestDistX = dLeft
                    snapX = t.left - SNAP_GAP - halfW
                    if dyCenter <= ALIGN_THRESHOLD then
                        snapY = t.cy
                        bestDistY = dyCenter
                    end
                end
            end

            -- Vertical neighbor snap (Above / Below target, when horizontally overlapping)
            if dxCenter <= (halfW + tHalfW) then
                local dTop = math_abs((cy - halfH) - (t.top + SNAP_GAP))
                if dTop < bestDistY then
                    bestDistY = dTop
                    snapY = t.top + SNAP_GAP + halfH
                    if dxCenter <= ALIGN_THRESHOLD then
                        snapX = t.cx
                        bestDistX = dxCenter
                    end
                end
                local dBottom = math_abs((cy + halfH) - (t.bottom - SNAP_GAP))
                if dBottom < bestDistY then
                    bestDistY = dBottom
                    snapY = t.bottom - SNAP_GAP - halfH
                    if dxCenter <= ALIGN_THRESHOLD then
                        snapX = t.cx
                        bestDistX = dxCenter
                    end
                end
            end
        end

        if snapX then cx = snapX end
        if snapY then cy = snapY end
    end

    local uiW = UIParent:GetWidth() or 1920
    local uiH = UIParent:GetHeight() or 1080
    cx = math_max(halfW, math_min(uiW - halfW, cx))
    cy = math_max(halfH, math_min(uiH - halfH, cy))

    local uiCx, uiCy = UIParent:GetCenter()
    uiCx = uiCx or (uiW * 0.5)
    uiCy = uiCy or (uiH * 0.5)
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", UIParent, "CENTER", cx - uiCx, cy - uiCy)
end

function Suite:StartSnapDrag(btn)
    if not btn or (InCombatLockdown and InCombatLockdown()) then return false end
    self:RegisterSnapButton(btn)
    local uiScale = UIParent:GetEffectiveScale() or 1
    local bx, by = btn:GetCenter()
    local curX, curY = GetCursorPosition()
    if not (bx and by) then return false end

    if btn.__snapDownOffsetX ~= nil and btn.__snapDownOffsetY ~= nil then
        snapDragOffsetX = btn.__snapDownOffsetX
        snapDragOffsetY = btn.__snapDownOffsetY
    else
        local bScale = (btn.GetEffectiveScale and btn:GetEffectiveScale()) or uiScale
        local ratio = bScale / uiScale
        snapDragOffsetX = (bx * ratio) - (curX / uiScale)
        snapDragOffsetY = (by * ratio) - (curY / uiScale)
    end
    snapDragBtn = btn
    CollectSnapTargets(btn, uiScale)

    if not snapDragFrame then
        snapDragFrame = CreateFrame("Frame")
    end
    snapDragFrame:SetScript("OnUpdate", SnapDrag_OnUpdate)
    return true
end

function Suite:StopSnapDrag(btn)
    if snapDragFrame then
        snapDragFrame:SetScript("OnUpdate", nil)
    end
    if btn then
        btn.__snapDownOffsetX = nil
        btn.__snapDownOffsetY = nil
    end
    if snapDragBtn == btn then
        snapDragBtn = nil
    end
    wipe(activeSnapTargets)
end

local function OpenSettingsCategory(catID)
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if Settings and Settings.OpenToCategory and catID then
        Settings.OpenToCategory(catID)
    end
end

local function UpdateMinimapButtonPosition(btn, angleDeg)
    if not btn or not Minimap then return end
    local rad = math_rad(angleDeg or 225)
    local radius = ((Minimap:GetWidth() or 140) / 2) + 8
    local x = math_cos(rad) * radius
    local y = math_sin(rad) * radius
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local minimapButton = nil

function Suite:SetMinimapButtonShown(shown)
    local _, angle = GetSuiteMinimapConfig()
    SaveSuiteMinimapConfig(shown and true or false, angle)
    if minimapButton then
        if shown then
            minimapButton:Show()
        else
            minimapButton:Hide()
        end
    end
    if self.minimapCheckButton then
        self.minimapCheckButton:SetChecked(shown and true or false)
    end
end

local function EnsureMinimapButton()
    if minimapButton or not Minimap then return minimapButton end

    local btn = CreateFrame("Button", "BigginsSuiteMinimapButton", Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetClampedToScreen(true)

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(25, 25)
    bg:SetPoint("CENTER", btn, "CENTER", 0, 0)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
    icon:SetTexture("Interface\\AddOns\\" .. (Suite.iconAddonDir or "AutoJoinBiggins") .. "\\suite-logo.jpg")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if icon.AddMaskTexture then
        local mask = btn:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    btn:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Biggins AddOns", 1, 0.82, 0)
        GameTooltip:AddLine("|cFF00FF00Left-Click:|r Open Suite Settings", 1, 1, 1)
        GameTooltip:AddLine("|cFF00FF00Right-Click:|r Quick Jump Menu", 0.85, 0.85, 0.85)
        GameTooltip:AddLine("|cFF00FF00Drag:|r Move Minimap Button", 0.85, 0.85, 0.85)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    btn:SetScript("OnDragStart", function(self)
        self:LockHighlight()
        self:SetScript("OnUpdate", function(frameSelf)
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale() or 1
            cx = cx / scale
            cy = cy / scale
            local angle = math_deg(math_atan2(cy - my, cx - mx))
            SaveSuiteMinimapConfig(nil, angle)
            UpdateMinimapButtonPosition(frameSelf, angle)
        end)
    end)

    btn:SetScript("OnDragStop", function(self)
        self:UnlockHighlight()
        self:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            if MenuUtil and MenuUtil.CreateContextMenu then
                MenuUtil.CreateContextMenu(self, function(_, rootDescription)
                    rootDescription:CreateTitle("Biggins AddOns")
                    rootDescription:CreateButton("Suite Overview", function()
                        OpenSettingsCategory(Suite.categoryID)
                    end)
                    rootDescription:CreateDivider()
                    for i = 1, #SUITE_MODULE_LIST do
                        local mod = SUITE_MODULE_LIST[i]
                        if IsAddOnLoadedSafe(mod.addon) then
                            local catID = GetAddOnCategoryID(mod.addon)
                            if catID then
                                rootDescription:CreateButton(mod.title, function()
                                    OpenSettingsCategory(catID)
                                end)
                            end
                        end
                    end
                    rootDescription:CreateDivider()
                    rootDescription:CreateButton("Hide Minimap Button", function()
                        Suite:SetMinimapButtonShown(false)
                    end)
                end)
            else
                OpenSettingsCategory(Suite.categoryID)
            end
            return
        end
        OpenSettingsCategory(Suite.categoryID)
    end)

    minimapButton = btn
    local show, angle = GetSuiteMinimapConfig()
    UpdateMinimapButtonPosition(btn, angle)
    if show then
        btn:Show()
    else
        btn:Hide()
    end
    return btn
end

function Suite:GetOrCreateParentCategory(addonDir)
    self.iconAddonDir = self.iconAddonDir or addonDir or "AutoJoinBiggins"
    if self.parentCategory then
        return self.parentCategory
    end

    local parentPanel = CreateFrame("Frame", "BigginsAddOnsParentPanel", UIParent)
    parentPanel.name = "Biggins AddOns"
    parentPanel:Hide() -- Force initial hidden state so the first presentation to the user triggers a clean OnShow

    local scrollChild, scrollFrame = self:CreateScrollContainer(parentPanel, "BigginsAddOnsScrollFrame", 600, 720, 0, "BigginsAddOnsScrollChild")

    -- Suite Logo Texture (Top Right)
    local logo = scrollChild:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    logo:SetSize(Suite.LOGO_SIZE, Suite.LOGO_SIZE)
    logo:SetTexture("Interface\\AddOns\\" .. (addonDir or "AutoJoinBiggins") .. "\\suite-logo.jpg")

    -- Title (Blizzard Gold)
    local title = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100Biggins AddOns|r")

    -- Subtitle / Description
    local desc = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    desc:SetPoint("RIGHT", logo, "LEFT", -20)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText("High-performance, lightweight World of Warcraft addons with zero Lua garbage generation.")

    -- Author & Architecture Header
    local authorHeader = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    authorHeader:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -18)
    authorHeader:SetJustifyH("LEFT")
    authorHeader:SetText("Engineering Philosophy & Standards:")

    local authorInfo = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    authorInfo:SetPoint("TOPLEFT", authorHeader, "BOTTOMLEFT", 0, -6)
    authorInfo:SetPoint("RIGHT", logo, "LEFT", -20)
    authorInfo:SetJustifyH("LEFT")
    authorInfo:SetJustifyV("TOP")
    authorInfo:SetWordWrap(true)
    authorInfo:SetText("Created by |cFFFFD100Biggins|r (US-Whisperwind).\nEvery addon in this suite is built from the ground up for maximum CPU efficiency:")

    local function CreatePhilosophyBullet(prevBody, alignMark, xOff, yOff, text)
        local mark = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        if alignMark then
            mark:SetPoint("TOP", prevBody, "BOTTOM", 0, yOff)
            mark:SetPoint("LEFT", alignMark, "LEFT", 0, 0)
        else
            mark:SetPoint("TOPLEFT", prevBody, "BOTTOMLEFT", xOff, yOff)
        end
        mark:SetText("-")

        local body = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        body:SetPoint("TOPLEFT", mark, "TOPRIGHT", 6, 0)
        body:SetPoint("RIGHT", logo, "LEFT", -20)
        body:SetJustifyH("LEFT")
        body:SetJustifyV("TOP")
        body:SetWordWrap(true)
        body:SetText(text)
        return mark, body
    end

    local pMark1, pBody1 = CreatePhilosophyBullet(authorInfo, nil, 8, -8, "Zero Lua memory allocation in update loops (no garbage collector churn)")
    local _, pBody2 = CreatePhilosophyBullet(pBody1, pMark1, 0, -3, "Purely event-driven lifecycle management and hard script detachment")
    local _, pBody3 = CreatePhilosophyBullet(pBody2, pMark1, 0, -3, "Modern Blizzard Canvas Settings integration")

    -- Divider line
    local line = scrollChild:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOP", pBody3, "BOTTOM", 0, -14)
    line:SetPoint("LEFT", authorInfo, "LEFT", 0, 0)
    line:SetSize(580, 1)
    line:SetColorTexture(0.8, 0.7, 0.2, 0.3)

    -- Installed AddOns Header + Suite Minimap Button Toggle
    local addonsHeader = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    addonsHeader:SetPoint("TOPLEFT", line, "BOTTOMLEFT", 0, -14)
    addonsHeader:SetJustifyH("LEFT")
    addonsHeader:SetText("Installed Suite Modules:")

    local minimapCheck = CreateFrame("CheckButton", nil, scrollChild, "InterfaceOptionsCheckButtonTemplate")
    minimapCheck:SetPoint("TOPRIGHT", line, "BOTTOMRIGHT", -130, -4)
    minimapCheck.Text:SetText("Show Minimap Button")
    minimapCheck.Text:SetFontObject("GameFontHighlightSmall")
    minimapCheck:SetScript("OnClick", function(cb)
        Suite:SetMinimapButtonShown(cb:GetChecked())
    end)
    self.minimapCheckButton = minimapCheck

    local snapCheck = CreateFrame("CheckButton", nil, scrollChild, "InterfaceOptionsCheckButtonTemplate")
    snapCheck:SetPoint("TOPLEFT", minimapCheck, "BOTTOMLEFT", 0, 2)
    snapCheck.Text:SetText("Magnetic Button Snapping")
    snapCheck.Text:SetFontObject("GameFontHighlightSmall")
    snapCheck:SetScript("OnClick", function(cb)
        Suite:SetSnapEnabled(cb:GetChecked())
    end)
    self.snapCheckButton = snapCheck

    -- Dynamic rows for each addon (alphabetical, zero hardcoded versions)
    local modules = {
        {
            name  = "AnglerBiggins",
            title = "Angler Biggins",
            desc  = "Dual-rod fishing suite with floating pole/toys drawer and Underlight Angler automation.",
        },
        {
            name  = "AutoJoinBiggins",
            title = "AutoJoin Biggins",
            desc  = "Configurable auto-accept for party invitations from Guild, Friends, and BNet.",
        },
        {
            name  = "ChatLinkBiggins",
            title = "ChatLink Biggins",
            desc  = "Converts web URLs into clickable links and displays player tooltips on name hover.",
        },
        {
            name  = "KnowledgeBiggins",
            title = "Knowledge Biggins",
            desc  = "Popup button to instantly study and consume profession knowledge from your bags.",
        },
        {
            name  = "PerfBiggins",
            title = "Perf Biggins",
            desc  = "High-performance FPS and dual-latency telemetry HUD in a nameplate stack.",
        },
        {
            name  = "SafeReleaseBiggins",
            title = "SafeRelease Biggins",
            desc  = "Guards the Release Spirit button during wipes in raids, M+, and delves.",
        },
        {
            name  = "LazySpeedBiggins",
            title = "Speed Biggins",
            desc  = "High-precision flight, swim, and movement speedometer with dynamic HUD.",
        },
        {
            name  = "SummonPetBiggins",
            title = "SummonPet Biggins",
            desc  = "Lightweight companion pet summoner with Pinned Pets drawer, native keybind & smart auto-dismiss.",
        },
        {
            name  = "UIBiggins",
            title = "UI Biggins",
            desc  = "Flat action bars, Favorite Outfits drawer, TellMeWhen skinning, and smart macro/keybind hiding.",
        },
    }

    local prevAnchor = addonsHeader
    parentPanel.moduleRows = {}

    for _, mod in ipairs(modules) do
        local row = CreateFrame("Frame", nil, scrollChild)
        row:SetPoint("TOPLEFT", prevAnchor, "BOTTOMLEFT", 0, -10)
        row:SetSize(580, 42)

        local rowTitle = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        rowTitle:SetPoint("TOPLEFT", 0, 0)
        rowTitle:SetPoint("RIGHT", 0, 0)
        rowTitle:SetJustifyH("LEFT")
        row.titleText = rowTitle

        local rowDesc = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        rowDesc:SetPoint("TOPLEFT", rowTitle, "BOTTOMLEFT", 0, -2)
        rowDesc:SetPoint("RIGHT", 0, 0)
        rowDesc:SetJustifyH("LEFT")
        rowDesc:SetWordWrap(true)
        rowDesc:SetText(mod.desc)
        row.descText = rowDesc

        row.mod = mod
        table.insert(parentPanel.moduleRows, row)
        prevAnchor = row
    end

    local function RefreshParentPanel()
        local showMinimap = GetSuiteMinimapConfig()
        if Suite.minimapCheckButton then
            Suite.minimapCheckButton:SetChecked(showMinimap)
        end
        if Suite.snapCheckButton then
            Suite.snapCheckButton:SetChecked(GetSuiteSnapEnabled())
        end

        local scrollW = scrollFrame:GetWidth()
        if scrollW and scrollW > 0 then
            scrollChild:SetWidth(scrollW)
        end
        local contentH = 180 + (#parentPanel.moduleRows * 52) + 30
        scrollChild:SetHeight(contentH)

        for _, row in ipairs(parentPanel.moduleRows) do
            local mod = row.mod
            local isLoaded = IsAddOnLoadedSafe(mod.name)
            if isLoaded then
                local ver = GetAddOnVersion(mod.name)
                local verStr = (ver and ver ~= "") and ("  |cFF00FF00v" .. ver .. "|r") or ""
                row.titleText:SetText("|cFFFFD100" .. mod.title .. "|r" .. verStr)
                row.descText:SetTextColor(0.8, 0.8, 0.8)
            else
                row.titleText:SetText("|cFF888888" .. mod.title .. "|r  |cFF888888(Available on CurseForge)|r")
                row.descText:SetTextColor(0.5, 0.5, 0.5)
            end
        end
    end

    parentPanel:SetScript("OnShow", RefreshParentPanel)
    self.Refresh = RefreshParentPanel
    parentPanel.Refresh = RefreshParentPanel

    -- Initial population so texts and buttons are ready immediately
    RefreshParentPanel()

    local parentCategory = Settings.RegisterCanvasLayoutCategory(parentPanel, "Biggins AddOns")
    Settings.RegisterAddOnCategory(parentCategory)

    self.parentCategory = parentCategory
    self.parentPanel = parentPanel
    self.categoryID = parentCategory:GetID()

    return parentCategory
end

local function ReflowPanelText(root)
    if not root then return end
    if root.GetRegions then
        local regions = { root:GetRegions() }
        for i = 1, #regions do
            local region = regions[i]
            if region and region.IsObjectType and region:IsObjectType("FontString") then
                if region.GetWordWrap and region:GetWordWrap() and region.GetNumPoints and region:GetNumPoints() >= 2 then
                    local text = region:GetText()
                    if text and text ~= "" then
                        region:SetWordWrap(false)
                        region:SetWordWrap(true)
                        region:SetHeight(0)
                        region:SetText("")
                        region:SetText(text)
                    end
                end
            end
        end
    end
    if root.GetChildren then
        local children = { root:GetChildren() }
        for i = 1, #children do
            local child = children[i]
            if child and not (child.IsObjectType and (child:IsObjectType("Button") or child:IsObjectType("CheckButton"))) then
                ReflowPanelText(child)
            end
        end
    end
end

local function FitPanelButtons(root)
    if not root or not root.GetChildren then return end
    local children = { root:GetChildren() }
    for i = 1, #children do
        local child = children[i]
        if child then
            if child.IsObjectType and child:IsObjectType("Button") and not child:IsObjectType("CheckButton") then
                local fs = child.GetFontString and child:GetFontString()
                local text = fs and fs:GetText()
                local curW = child.GetWidth and child:GetWidth() or 0
                if text and text ~= "" and fs.GetStringWidth and curW >= 50 then
                    if not child.__bigginsMinWidth then
                        child.__bigginsMinWidth = curW
                    end
                    local minW = child.__bigginsMinWidth
                    local needed = math.ceil(fs:GetStringWidth()) + 28
                    child:SetWidth(math.max(minW, needed))
                end
            end
            if child.GetChildren then
                FitPanelButtons(child)
            end
        end
    end
end

function Suite:CreateScrollContainer(parent, scrollName, childWidth, childHeight, bottomInset, childName)
    local scrollFrame = CreateFrame("ScrollFrame", scrollName, parent, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -22, bottomInset or 4)

    local scrollChild = CreateFrame("Frame", childName, scrollFrame)
    scrollFrame:SetScrollChild(scrollChild)
    scrollChild:SetSize(childWidth or 610, childHeight or 640)

    scrollFrame:SetScript("OnSizeChanged", function(_, w)
        if w and w > 0 then
            scrollChild:SetWidth(w)
        end
    end)

    return scrollChild, scrollFrame
end

function Suite:StyleActionButton(btn)
    if not btn then return end

    local w, h = btn:GetSize()
    if not w or w <= 0 then w = 45 end
    if not h or h <= 0 then h = 45 end

    local inset = math_max(2, math_floor(w * (3 / 45) + 0.5))
    local borderW = w * (46 / 45)
    local borderH = h
    local pushedW = w * (51 / 45)
    local pushedH = h * (51 / 45)
    local getAtlasInfo = C_Texture and C_Texture.GetAtlasInfo

    -- Native Action Bar Normal Bezel Frame (OVERLAY layer, TOPLEFT-aligned to match Blizzard ActionButton)
    local normalBorder = btn.NormalBorder or btn:CreateTexture(nil, "OVERLAY", nil, 1)
    if getAtlasInfo and getAtlasInfo("UI-HUD-ActionBar-IconFrame") then
        normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
    elseif getAtlasInfo and getAtlasInfo("UI-HUD-ActionBar-IconFrame-Border") then
        normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
    else
        normalBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
    end
    normalBorder:ClearAllPoints()
    normalBorder:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    normalBorder:SetSize(borderW, borderH)
    btn.NormalBorder = normalBorder

    -- Icon Texture (ARTWORK layer, inset inside the bezel; UIBiggins FlattenButton expands to full-bleed when enabled)
    local icon = btn.Icon or btn:CreateTexture(nil, "ARTWORK")
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", btn, "TOPLEFT", inset, -inset)
    icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -inset, inset)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:SetVertexColor(1, 1, 1, 1)
    btn.Icon = icon

    -- Native Action Bar Hover Glow (explicit OVERLAY texture, TOPLEFT-aligned, squircle-masked)
    if not btn.HoverGlow then
        if getAtlasInfo and getAtlasInfo("UI-HUD-ActionBar-IconFrame-Mouseover") then
            local hoverGlow = btn:CreateTexture(nil, "OVERLAY", nil, 1)
            hoverGlow:SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
            hoverGlow:SetBlendMode("ADD")
            hoverGlow:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            hoverGlow:SetSize(borderW, borderH)
            hoverGlow:Hide()
            if btn.CreateMaskTexture and getAtlasInfo("UI-HUD-CoolDownManager-Mask") then
                local hlMask = btn:CreateMaskTexture()
                hlMask:SetAtlas("UI-HUD-CoolDownManager-Mask")
                hlMask:SetAllPoints(btn)
                hoverGlow:AddMaskTexture(hlMask)
            end
            btn.HoverGlow = hoverGlow
        else
            btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        end
    end

    -- Native Action Bar Pushed Halo (explicit OVERLAY sublevel 2, 51x51 scaled TOPLEFT-aligned)
    if not btn.PushedGlow then
        if getAtlasInfo and getAtlasInfo("UI-HUD-ActionBar-IconFrame-AddRow-Down") then
            local pushedGlow = btn:CreateTexture(nil, "OVERLAY", nil, 2)
            pushedGlow:SetAtlas("UI-HUD-ActionBar-IconFrame-AddRow-Down")
            pushedGlow:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            pushedGlow:SetSize(pushedW, pushedH)
            pushedGlow:Hide()
            btn.PushedGlow = pushedGlow
        elseif getAtlasInfo and getAtlasInfo("UI-HUD-ActionBar-IconFrame-Pushed") then
            btn:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Pushed")
        else
            btn:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
        end
    end

    -- Apply UIBiggins flattening skin if loaded and enabled
    if _G.UIBiggins and _G.UIBiggins.ActionBars and _G.UIBiggins.ActionBars.FlattenButton then
        local udb = _G.UIBigginsDB or _G.UIBiggins.DB_DEFAULTS
        if udb and udb.flattenActionBars then
            _G.UIBiggins.ActionBars:FlattenButton(btn)
        end
    end

    -- Defer HookScript attachment by 0s so hooks attach after caller SetScript() calls
    local function AttachGlowHooks()
        if btn.__bigginsGlowHooksAttached then return end
        btn.__bigginsGlowHooksAttached = true

        if btn.HoverGlow then
            btn:HookScript("OnEnter", function(self)
                if self.HoverGlow then self.HoverGlow:Show() end
            end)
            btn:HookScript("OnLeave", function(self)
                if self.HoverGlow then self.HoverGlow:Hide() end
                if self.PushedGlow then self.PushedGlow:Hide() end
            end)
            btn:HookScript("OnHide", function(self)
                if self.HoverGlow then self.HoverGlow:Hide() end
                if self.PushedGlow then self.PushedGlow:Hide() end
            end)
            if btn:IsShown() and btn:IsMouseOver() then
                btn.HoverGlow:Show()
            end
        end

        if btn.PushedGlow then
            btn:HookScript("OnMouseDown", function(self, mb)
                if mb == "LeftButton" and self.PushedGlow then
                    self.PushedGlow:Show()
                end
            end)
            btn:HookScript("OnMouseUp", function(self)
                if self.PushedGlow then self.PushedGlow:Hide() end
            end)
            btn:HookScript("OnDragStart", function(self)
                if self.PushedGlow then self.PushedGlow:Hide() end
            end)
            if not btn.HoverGlow then
                btn:HookScript("OnLeave", function(self)
                    if self.PushedGlow then self.PushedGlow:Hide() end
                end)
                btn:HookScript("OnHide", function(self)
                    if self.PushedGlow then self.PushedGlow:Hide() end
                end)
            end
        end
    end

    if C_Timer and C_Timer.After then
        C_Timer.After(0, AttachGlowHooks)
    else
        AttachGlowHooks()
    end
end

local pendingSubcategories = {}
local subcategoriesFlushed = false

local function RegisterSingleSubcategory(addonDir, panel, shortName)
    local subcatID = nil
    if Settings and Settings.RegisterCanvasLayoutSubcategory then
        local parent = Suite:GetOrCreateParentCategory(addonDir)
        local subcategory = Settings.RegisterCanvasLayoutSubcategory(parent, panel, shortName)
        subcatID = subcategory:GetID()
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name or shortName)
        Settings.RegisterAddOnCategory(category)
        subcatID = category:GetID()
    else
        InterfaceOptions_AddCategory(panel)
        subcatID = nil
    end

    if addonDir and type(_G[addonDir]) == "table" and subcatID then
        _G[addonDir].categoryID = subcatID
    end
    return subcatID
end

local function FlushPendingSubcategories()
    if subcategoriesFlushed then return end
    subcategoriesFlushed = true

    if #pendingSubcategories > 1 then
        table.sort(pendingSubcategories, function(a, b)
            local nameA = a.shortName or (a.panel and a.panel.name) or a.addonDir or ""
            local nameB = b.shortName or (b.panel and b.panel.name) or b.addonDir or ""
            return nameA:lower() < nameB:lower()
        end)
    end

    for i = 1, #pendingSubcategories do
        local entry = pendingSubcategories[i]
        RegisterSingleSubcategory(entry.addonDir, entry.panel, entry.shortName)
    end
    pendingSubcategories = {}

    if Suite.Refresh then
        Suite:Refresh()
    end
    EnsureMinimapButton()
    for i = 1, #KNOWN_BIGGINS_BUTTONS do
        local b = _G[KNOWN_BIGGINS_BUTTONS[i]]
        if b then
            Suite:RegisterSnapButton(b)
        end
    end
end

function Suite:RegisterSubcategory(addonDir, panel, shortName)
    if panel and panel.HookScript and not panel.__bigginsButtonFitHooked then
        panel.__bigginsButtonFitHooked = true
        local function RefreshPanelLayout(self)
            FitPanelButtons(self)
            ReflowPanelText(self)
        end
        panel:HookScript("OnShow", function(self)
            RefreshPanelLayout(self)
            if C_Timer and C_Timer.After then
                C_Timer.After(0, function()
                    if self:IsShown() then
                        RefreshPanelLayout(self)
                    end
                end)
            end
        end)
        panel:HookScript("OnSizeChanged", function(self)
            if self:IsShown() then
                RefreshPanelLayout(self)
            end
        end)
    end

    if Settings and Settings.RegisterCanvasLayoutSubcategory and not subcategoriesFlushed then
        pendingSubcategories[#pendingSubcategories + 1] = {
            addonDir  = addonDir,
            panel     = panel,
            shortName = shortName,
        }
        return nil
    end

    local subcatID = RegisterSingleSubcategory(addonDir, panel, shortName)
    if self.Refresh then
        self:Refresh()
    end
    return subcatID
end

-- Flush sorted subcategories and refresh dashboard after all PLAYER_LOGIN handlers run
local suiteEventFrame = CreateFrame("Frame")
suiteEventFrame:RegisterEvent("PLAYER_LOGIN")
suiteEventFrame:SetScript("OnEvent", function(frameSelf)
    frameSelf:UnregisterEvent("PLAYER_LOGIN")
    if C_Timer and C_Timer.After then
        C_Timer.After(0, FlushPendingSubcategories)
    else
        FlushPendingSubcategories()
    end
end)
