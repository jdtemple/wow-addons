local addonName, addon = ...

-- Cache upvalues
local _G = _G
local pairs = pairs
local ipairs = ipairs
local type = type
local hooksecurefunc = hooksecurefunc
local GetCursorInfo = GetCursorInfo
local CreateFrame = CreateFrame
local UIParent = UIParent
local C_Spell = C_Spell

local ActionBars = {}
addon.ActionBars = ActionBars

local isDragging = false
local isEditMode = false
local isQuickKeybind = false
local quickKeybindHooked = false
local flyoutHooked = false
local trackedButtons = {}
local flyoutLabels = {}

local function ShouldRevealText()
    return isDragging or isEditMode or isQuickKeybind
end

local BUTTON_PREFIXES = {
    "ActionButton",
    "MultiBarBottomLeftButton",
    "MultiBarBottomRightButton",
    "MultiBarRightButton",
    "MultiBarLeftButton",
    "MultiBar5Button",
    "MultiBar6Button",
    "MultiBar7Button",
    "PetActionButton",
    "StanceButton",
    "PossessButton",
}

local STANDALONE_BUTTONS = {
    "ExtraActionButton1",
    "KnowledgeBigginsButton",
    "SummonPetBigginsDrawerButton",
    "UIBigginsOutfitDrawerButton",
}

function ActionBars:FlattenButton(btn)
    if not btn then return end
    addon.Skinning:HideMetallicFrame(btn)

    local btnName = btn.GetName and btn:GetName()
    local icon = btn.icon or btn.Icon or (btnName and _G[btnName .. "Icon"])
    if icon then
        if btn.NormalBorder then
            icon:ClearAllPoints()
            icon:SetAllPoints(btn)
            icon:SetTexCoord(0, 1, 0, 1)
        end
        addon.Skinning:ApplySquircleMask(icon, btn)
    end

    addon.Skinning:ApplyDropShadow(btn)
    trackedButtons[btn] = true
end

function ActionBars:SkinKnowledgeBiggins()
    local btn = _G["KnowledgeBigginsButton"]
    if btn then
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if db.flattenActionBars then
            self:FlattenButton(btn)
        end
    end
end

function ActionBars:UpdateButtonText(btn)
    if not btn then return end
    local db = UIBigginsDB or addon.DB_DEFAULTS

    local reveal = ShouldRevealText()

    local btnName = btn.GetName and btn:GetName()

    -- Macro Name Text
    local nameText = btn.Name or (btnName and _G[btnName .. "Name"])
    if nameText then
        if db.hideMacroText then
            nameText:SetAlpha(reveal and 1 or 0)
        else
            nameText:SetAlpha(1)
        end
    end

    -- Hotkey / Keybind Text
    local hotKey = btn.HotKey or (btnName and _G[btnName .. "HotKey"])
    if hotKey then
        if db.hideKeybindText then
            hotKey:SetAlpha(reveal and 1 or 0)
        else
            hotKey:SetAlpha(1)
        end
    end
end

function ActionBars:UpdateAllText()
    for btn in pairs(trackedButtons) do
        self:UpdateButtonText(btn)
    end
end

local function RefreshRevealState()
    local newEditMode = (EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and EditModeManagerFrame:IsEditModeActive())
        or (EditModeManagerFrame and EditModeManagerFrame:IsShown()) or false
    local newQuickKeybind = (QuickKeybindFrame and QuickKeybindFrame:IsShown()) or false
    if isEditMode ~= newEditMode or isQuickKeybind ~= newQuickKeybind then
        isEditMode = newEditMode
        isQuickKeybind = newQuickKeybind
        ActionBars:UpdateAllText()
    end
end

local function HookQuickKeybindFrame()
    if quickKeybindHooked or not QuickKeybindFrame then return end
    quickKeybindHooked = true
    QuickKeybindFrame:HookScript("OnShow", RefreshRevealState)
    QuickKeybindFrame:HookScript("OnHide", RefreshRevealState)
end

local function GetFlyoutButtonLabel(btn)
    local spellID = btn and btn.spellID
    if not spellID then return nil end

    local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID))
        or (GetSpellInfo and GetSpellInfo(spellID))
    if not name or name == "" then return nil end

    local subtext = (C_Spell and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(spellID))
        or (GetSpellSubtext and GetSpellSubtext(spellID))

    if name:find("^Path of ") then
        if subtext and subtext ~= "" then
            return subtext
        end
        if C_Spell and C_Spell.GetSpellDescription then
            local desc = C_Spell.GetSpellDescription(spellID)
            local dest = desc and (desc:match("Teleport to the entrance of ([^%.]+)") or desc:match("Teleport to ([^%.]+)"))
            if dest and dest ~= "" then
                return dest
            end
        end
    end

    return name
end

local function GetOrCreateFlyoutLabel(btn)
    local pill = flyoutLabels[btn]
    if pill then return pill end

    local template = (TooltipBackdropTemplateMixin and "TooltipBackdropTemplate")
        or (BackdropTemplateMixin and "BackdropTemplate")
        or nil
    pill = CreateFrame("Frame", nil, SpellFlyout, template)
    pill:EnableMouse(false)
    pill:SetFrameStrata("DIALOG")
    pill:SetHeight(24)

    if TooltipBackdropTemplateMixin and SharedTooltip_SetBackdropStyle and GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT then
        SharedTooltip_SetBackdropStyle(pill, GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT)
    elseif pill.SetBackdrop then
        pill:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        pill:SetBackdropColor(0.09, 0.09, 0.11, 0.95)
        pill:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
    end

    local text = pill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER", pill, "CENTER", 0, 0)
    text:SetTextColor(1, 1, 1)
    pill.text = text

    flyoutLabels[btn] = pill
    return pill
end

function ActionBars:HideFlyoutLabels()
    for _, pill in pairs(flyoutLabels) do
        pill:Hide()
    end
end

function ActionBars:UpdateFlyoutLabels()
    local db = UIBigginsDB or addon.DB_DEFAULTS
    if db.showFlyoutLabels == false or not SpellFlyout or not SpellFlyout:IsShown() then
        self:HideFlyoutLabels()
        return
    end

    self:HideFlyoutLabels()

    local cx = SpellFlyout:GetCenter() or 0
    local halfW = (UIParent and UIParent:GetWidth() or 1920) * 0.5
    local placeOnLeft = (cx > halfW)

    -- Iterate all shown children with a spellID (supports Retail pooled flyout buttons as well as legacy globals)
    local children = { SpellFlyout:GetChildren() }
    for i = 1, #children do
        local btn = children[i]
        if btn and not btn.isBigginsFlyoutLabel and btn:IsShown() and btn.spellID then
            local label = GetFlyoutButtonLabel(btn)
            if label and label ~= "" then
                local pill = GetOrCreateFlyoutLabel(btn)
                pill.isBigginsFlyoutLabel = true
                pill.text:SetText(label)
                local w = (pill.text:GetStringWidth() or 40) + 18
                pill:SetWidth(w)
                pill:ClearAllPoints()
                if placeOnLeft then
                    pill:SetPoint("RIGHT", btn, "LEFT", -6, 0)
                else
                    pill:SetPoint("LEFT", btn, "RIGHT", 6, 0)
                end
                pill:Show()
            end
        end
    end
end

local function HookSpellFlyout()
    if flyoutHooked or not SpellFlyout then return end
    flyoutHooked = true
    local function ScheduleUpdate()
        ActionBars:UpdateFlyoutLabels()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                ActionBars:UpdateFlyoutLabels()
            end)
        end
    end
    if SpellFlyout.Toggle then
        hooksecurefunc(SpellFlyout, "Toggle", ScheduleUpdate)
    end
    SpellFlyout:HookScript("OnShow", ScheduleUpdate)
    SpellFlyout:HookScript("OnHide", function()
        ActionBars:HideFlyoutLabels()
    end)
end

function ActionBars:SetDragging(dragging)
    if isDragging ~= dragging then
        isDragging = dragging
        self:UpdateAllText()
    end
end

local function OnButtonArtUpdate(btn)
    addon.Skinning:HideMetallicFrame(btn)
end

function ActionBars:Initialize()
    local db = UIBigginsDB or addon.DB_DEFAULTS
    local shouldFlatten = db.flattenActionBars

    -- 1. Scan and register standard button matrices (1 to 12)
    for _, prefix in ipairs(BUTTON_PREFIXES) do
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn then
                if shouldFlatten then
                    self:FlattenButton(btn)
                else
                    trackedButtons[btn] = true
                end
                self:UpdateButtonText(btn)
            end
        end
    end

    -- 2. Standalone action buttons
    for _, name in ipairs(STANDALONE_BUTTONS) do
        local btn = _G[name]
        if btn then
            if shouldFlatten then
                self:FlattenButton(btn)
            else
                trackedButtons[btn] = true
            end
            self:UpdateButtonText(btn)
        end
    end

    -- Explicitly protect MainMenuBarVehicleLeaveButton so its arrow graphic is always visible
    if MainMenuBarVehicleLeaveButton then
        local nt = MainMenuBarVehicleLeaveButton.GetNormalTexture and MainMenuBarVehicleLeaveButton:GetNormalTexture()
        if nt then nt:SetAlpha(1) end
        if MainMenuBarVehicleLeaveButton.NormalTexture then
            MainMenuBarVehicleLeaveButton.NormalTexture:SetAlpha(1)
        end
        if MainMenuBarVehicleLeaveButton.__bigginsDropShadow then
            MainMenuBarVehicleLeaveButton.__bigginsDropShadow:Hide()
        end
    end

    -- 3. Spell Flyout popup buttons
    for i = 1, 10 do
        local btn = _G["SpellFlyoutPopupButton" .. i]
        if btn then
            if shouldFlatten then
                self:FlattenButton(btn)
            else
                trackedButtons[btn] = true
            end
            self:UpdateButtonText(btn)
        end
    end

    -- Install hooks if flattening is enabled for this session
    if shouldFlatten then
        if BaseActionButtonMixin and BaseActionButtonMixin.UpdateButtonArt then
            hooksecurefunc(BaseActionButtonMixin, "UpdateButtonArt", OnButtonArtUpdate)
        end
        if FlyoutButtonMixin and FlyoutButtonMixin.UpdateBorderShadow then
            hooksecurefunc(FlyoutButtonMixin, "UpdateBorderShadow", function(btn)
                if btn.BorderShadow then btn.BorderShadow:SetAlpha(0) end
            end)
        end
        if PetActionButtonMixin and PetActionButtonMixin.Update then
            hooksecurefunc(PetActionButtonMixin, "Update", OnButtonArtUpdate)
        end
        if type(ActionButton_Update) == "function" then
            hooksecurefunc("ActionButton_Update", OnButtonArtUpdate)
        end
        if SpellFlyout and SpellFlyout.Toggle then
            hooksecurefunc(SpellFlyout, "Toggle", function()
                for i = 1, 10 do
                    local btn = _G["SpellFlyoutPopupButton" .. i]
                    if btn then
                        ActionBars:FlattenButton(btn)
                        ActionBars:UpdateButtonText(btn)
                    end
                end
            end)
        end
    end

    -- Hotkey hooks for smart text updates
    if ActionButtonMixin and ActionButtonMixin.UpdateHotkeys then
        hooksecurefunc(ActionButtonMixin, "UpdateHotkeys", function(btn)
            ActionBars:UpdateButtonText(btn)
        end)
    end
    if type(ActionButton_UpdateHotkeys) == "function" then
        hooksecurefunc("ActionButton_UpdateHotkeys", function(btn)
            ActionBars:UpdateButtonText(btn)
        end)
    end

    -- Dragging cursor hooks for instant reveal
    hooksecurefunc("PickupAction", function()
        ActionBars:SetDragging(true)
    end)
    hooksecurefunc("PlaceAction", function()
        ActionBars:SetDragging(false)
    end)
    hooksecurefunc("ClearCursor", function()
        ActionBars:SetDragging(false)
    end)

    -- Edit Mode & Quick Keybind Mode hooks for instant reveal
    if EditModeManagerFrame then
        if EditModeManagerFrame.EnterEditMode then
            hooksecurefunc(EditModeManagerFrame, "EnterEditMode", RefreshRevealState)
        end
        if EditModeManagerFrame.ExitEditMode then
            hooksecurefunc(EditModeManagerFrame, "ExitEditMode", RefreshRevealState)
        end
        EditModeManagerFrame:HookScript("OnShow", RefreshRevealState)
        EditModeManagerFrame:HookScript("OnHide", RefreshRevealState)
    end

    HookQuickKeybindFrame()
    HookSpellFlyout()

    if EventRegistry and EventRegistry.RegisterCallback then
        EventRegistry:RegisterCallback("EditMode.Enter", RefreshRevealState, ActionBars)
        EventRegistry:RegisterCallback("EditMode.Exit", RefreshRevealState, ActionBars)
        EventRegistry:RegisterCallback("QuickKeybindMode.Activated", function()
            isQuickKeybind = true
            ActionBars:UpdateAllText()
        end, ActionBars)
        EventRegistry:RegisterCallback("QuickKeybindMode.Deactivated", function()
            isQuickKeybind = false
            ActionBars:UpdateAllText()
        end, ActionBars)
    end

    local qkWatcher = CreateFrame("Frame")
    qkWatcher:RegisterEvent("ADDON_LOADED")
    qkWatcher:SetScript("OnEvent", function(self, _, loadedName)
        if loadedName == "Blizzard_QuickKeybind" then
            HookQuickKeybindFrame()
    HookSpellFlyout()
            RefreshRevealState()
            self:UnregisterAllEvents()
        end
    end)

    RefreshRevealState()
end
