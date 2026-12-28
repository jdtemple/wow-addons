--[[ ==============================================================================
    UI Biggins - Options & Settings Panel (Canvas Layout)
    ------------------------------------------------------------------------------
    Integrated Blizzard Settings panel featuring action bar controls, macro/keybind
    text visibility toggles, TellMeWhen bar skinning and opacity slider.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local _G              = _G
local pairs           = pairs
local math            = math
local tostring        = tostring
local CreateFrame     = CreateFrame
local GameTooltip     = GameTooltip
local UIParent        = UIParent
local Settings        = Settings
local LibBigginsSuite = LibBigginsSuite
local ReloadUI        = ReloadUI
local C_UI            = C_UI

function addon:CreateSettingsPanel()
    if self.settingsPanel then
        return self.settingsPanel
    end

    local outerPanel = CreateFrame("Frame", "UIBigginsSettingsPanel", UIParent)
    outerPanel.name = "UI Biggins"

    local panel = LibBigginsSuite:CreateScrollContainer(outerPanel, "UIBigginsOptionsScrollFrame", 640, 1560, 42, "UIBigginsOptionsScrollChild")

    local function AddSectionDivider(header)
        local line = panel:CreateTexture(nil, "ARTWORK")
        line:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
        line:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
        line:SetHeight(1)
        line:SetColorTexture(0.8, 0.7, 0.2, 0.3)
        return line
    end

    -- Title
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100UI Biggins|r")

    -- Suite Logo Texture (Top Right)
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    local logoSize = (LibBigginsSuite and LibBigginsSuite.LOGO_SIZE) or 64
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture("Interface\\AddOns\\UIBiggins\\logo.jpg")

    -- State tracking for bulk updates and reload detection
    local checkboxes = {}
    local sliders = {}
    local sliderTMWOpacity
    local UpdateReloadState

    -- Top-Right Defaults Button
    local btnDefaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnDefaults:SetPoint("TOPRIGHT", logo, "BOTTOMRIGHT", 0, -8)
    btnDefaults:SetSize(math.max(logoSize, 110), 22)
    btnDefaults:SetText("Defaults")
    btnDefaults:SetScript("OnClick", function()
        if not UIBigginsDB then UIBigginsDB = {} end
        for k, v in pairs(addon.DB_DEFAULTS) do
            UIBigginsDB[k] = (type(v) == "table") and CopyTable(v) or v
        end
        for key, cb in pairs(checkboxes) do
            cb:SetChecked(UIBigginsDB[key])
        end
        for key, slider in pairs(sliders) do
            slider:SetValue(UIBigginsDB[key])
            if slider.valueText then
                slider.valueText:SetText(tostring(UIBigginsDB[key]) .. "%")
            end
        end
        if panel.UpdateDropdownVisual then
            panel.UpdateDropdownVisual("default")
        end
        if panel.UpdateTMWControlsState then
            panel.UpdateTMWControlsState()
        end
        if panel.UpdateNixieControlsState then
            panel.UpdateNixieControlsState()
        end
        if panel.UpdateVolumeControlsState then
            panel.UpdateVolumeControlsState()
        end
        if panel.UpdateOutfitControlsState then
            panel.UpdateOutfitControlsState()
        end
        if addon.OutfitDrawer then
            addon.OutfitDrawer:UpdateButton()
            addon.OutfitDrawer:RefreshAll()
        end
        if addon.TellMeWhen and addon.TellMeWhen.UpdateBarOpacity then
            addon.TellMeWhen:UpdateBarOpacity()
        end
        if addon.ActionBars then
            addon.ActionBars:UpdateAllText()
        end
        if addon.NixieClock then
            addon.NixieClock:ApplyState()
        end
        if addon.VolumeSlider then
            addon.VolumeSlider:ApplyLayout()
        end
        if UpdateReloadState then
            UpdateReloadState()
        end
        print("|cFFFFD100UI Biggins:|r Settings reset to defaults.")
    end)
    btnDefaults:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Restore all UI Biggins settings back to default.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnDefaults:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Description
    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetPoint("RIGHT", logo, "LEFT", -20)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText("Clean action bar and TellMeWhen customization matching modern Cooldown buttons and Biggins status bars.")

    -- Helper to create styled checkboxes
    local function CreateSettingCheckbox(key, label, tooltip, anchorPoint, relativeTo, relPoint, x, y, callback)
        local cb = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        cb.Text:SetText(label)
        cb.Text:SetFontObject("GameFontHighlight")
        cb.tooltipText = tooltip
        cb:SetChecked(UIBigginsDB and UIBigginsDB[key])
        cb:SetScript("OnClick", function(self)
            UIBigginsDB[key] = self:GetChecked()
            if callback then callback(self:GetChecked()) end
        end)
        cb:SetScript("OnEnter", function(self)
            if self.tooltipText then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        checkboxes[key] = cb
        return cb
    end

    -- Helper to create and bind sliders
    local function CreateSettingSlider(key, label, tooltip, minVal, maxVal, step, anchorPoint, relativeTo, relPoint, x, y, unitSuffix)
        local slider = CreateFrame("Slider", nil, panel, "OptionsSliderTemplate")
        slider:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        slider:SetSize(220, 16)
        slider:SetMinMaxValues(minVal, maxVal)
        slider:SetValueStep(step)
        slider:SetObeyStepOnDrag(true)

        local suffix = unitSuffix or " px"
        local val = (UIBigginsDB and UIBigginsDB[key]) or addon.DB_DEFAULTS[key]
        slider:SetValue(val)

        local titleText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        titleText:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 4)
        titleText:SetText(label)

        local valueText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        valueText:SetPoint("BOTTOMRIGHT", slider, "TOPRIGHT", 0, 4)
        valueText:SetText(tostring(val) .. suffix)

        if slider.Low then slider.Low:SetText(tostring(minVal)) end
        if slider.High then slider.High:SetText(tostring(maxVal)) end

        slider:SetScript("OnValueChanged", function(self, newVal)
            newVal = math.floor(newVal + 0.5)
            if not UIBigginsDB then UIBigginsDB = {} end
            UIBigginsDB[key] = newVal
            valueText:SetText(tostring(newVal) .. suffix)
            if key == "tmwBarOpacity" and addon.TellMeWhen and addon.TellMeWhen.UpdateBarOpacity then
                addon.TellMeWhen:UpdateBarOpacity()
            elseif (key == "nixieClockScale" or key == "odometerScale") and addon.NixieClock and addon.NixieClock.UpdateScale then
                addon.NixieClock:UpdateScale()
            elseif key == "volumeScale" and addon.VolumeSlider and addon.VolumeSlider.ApplyLayout then
                addon.VolumeSlider:ApplyLayout()
            end
        end)
        slider:SetScript("OnEnter", function(self)
            if tooltip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(tooltip, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        slider:SetScript("OnLeave", function() GameTooltip:Hide() end)

        slider.titleText = titleText
        slider.valueText = valueText
        sliders[key] = slider
        return slider
    end

    -- Reload UI elements (pinned to outerPanel footer so they stay visible while scrolling)
    local reloadBtn = CreateFrame("Button", nil, outerPanel, "UIPanelButtonTemplate")
    local reloadNotice = outerPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")

    UpdateReloadState = function()
        local initialBars = addon.initialFlattenBars
        local initialTMW  = addon.initialSkinTMW
        local initialFont = addon.initialFontChoice
        local changedBars = (initialBars ~= nil and UIBigginsDB.flattenActionBars ~= initialBars)
        local changedTMW  = (initialTMW ~= nil and UIBigginsDB.skinTellMeWhen ~= initialTMW)
        local changedFont = (initialFont ~= nil and UIBigginsDB.fontChoice ~= initialFont)
        if changedFont then
            reloadNotice:SetText("|cFFFF8000Requires UI Reload for interface text (or Relog for 3D world names).|r")
            reloadNotice:Show()
        elseif changedBars or changedTMW then
            reloadNotice:SetText("|cFFFF8000Requires UI Reload to take full effect.|r")
            reloadNotice:Show()
        else
            reloadNotice:Hide()
        end
    end

    -- Action Bar Controls
    local cbFlatten = CreateSettingCheckbox(
        "flattenActionBars",
        "Flatten Action Bar Buttons",
        "Strips bulky metallic frames on action bars and standalone buttons (including Knowledge Biggins), preserving flat chamfered icons with a subtle drop shadow. Requires a UI reload to apply.",
        "TOPLEFT", desc, "BOTTOMLEFT", 0, -18,
        function()
            UpdateReloadState()
        end
    )

    local cbMacro = CreateSettingCheckbox(
        "hideMacroText",
        "Hide Macro Names (Reveals while dragging/editing)",
        "Hides macro names on action buttons during normal play for an uncluttered look, but automatically reveals them while dragging, in Edit Mode, or in Quick Keybind Mode.",
        "TOPLEFT", cbFlatten, "BOTTOMLEFT", 0, -8,
        function()
            if addon.ActionBars then addon.ActionBars:UpdateAllText() end
        end
    )

    local cbKeybind = CreateSettingCheckbox(
        "hideKeybindText",
        "Hide Keybind Labels (Reveals while dragging/editing)",
        "Hides hotkey labels on action buttons during normal play, but automatically reveals them while dragging, in Edit Mode, or in Quick Keybind Mode.",
        "TOPLEFT", cbMacro, "BOTTOMLEFT", 0, -8,
        function()
            if addon.ActionBars then addon.ActionBars:UpdateAllText() end
        end
    )

    local cbFlyout = CreateSettingCheckbox(
        "showFlyoutLabels",
        "Show Spell Flyout Labels",
        "Displays clean side labels next to open Spell Flyout buttons (such as Hero's Path dungeon teleports, Poisons, and Skyriding) so you can identify them at a glance without hovering.",
        "TOPLEFT", cbKeybind, "BOTTOMLEFT", 0, -8,
        function()
            if addon.ActionBars then addon.ActionBars:UpdateFlyoutLabels() end
        end
    )

    -- Typography & Font Replacement Section
    local fontHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fontHeader:SetPoint("TOPLEFT", cbFlyout, "BOTTOMLEFT", 0, -18)
    fontHeader:SetText("Typography & Fonts")
    local fontLine = AddSectionDivider(fontHeader)

    local fontDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    fontDesc:SetPoint("TOPLEFT", fontLine, "BOTTOMLEFT", 0, -8)
    fontDesc:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    fontDesc:SetJustifyH("LEFT")
    fontDesc:SetWordWrap(true)
    fontDesc:SetText("Select an in-game typeface or choose Blizzard Default. 2D interface updates with /reload; 3D world overhead names require a relog.")

    -- Dedicated, immutable font objects for the dropdown menu & button preview
    local menuFontObjects = {}
    local function GetMenuFontObject(item)
        if not item then return nil end
        local id = item.id
        if not menuFontObjects[id] then
            local fontObj = CreateFont("UIBigginsMenuFont_" .. id)
            local fontPath = item.path or "Fonts\\FRIZQT__.TTF"
            local ok = pcall(fontObj.SetFont, fontObj, fontPath, 12, "")
            if not ok then
                pcall(fontObj.SetFont, fontObj, "Fonts\\FRIZQT__.TTF", 12, "")
            end
            fontObj:SetTextColor(1, 1, 1, 1)
            fontObj:SetShadowOffset(1, -1)
            fontObj:SetShadowColor(0, 0, 0, 1)
            menuFontObjects[id] = fontObj
        end
        return menuFontObjects[id]
    end

    local fontDropdown = CreateFrame("DropdownButton", "UIBigginsFontDropdown", panel, "WowStyle1DropdownTemplate")
    fontDropdown:SetPoint("TOPLEFT", fontDesc, "BOTTOMLEFT", 0, -8)
    fontDropdown:SetSize(180, 24)

    -- Configure dropdown button text geometry so custom font metrics aren't clipped by the default 10px height
    if fontDropdown.Text then
        fontDropdown.Text:SetHeight(20)
        fontDropdown.Text:ClearAllPoints()
        fontDropdown.Text:SetPoint("LEFT", fontDropdown, "LEFT", 10, 0)
        if fontDropdown.Arrow then
            fontDropdown.Text:SetPoint("RIGHT", fontDropdown.Arrow, "LEFT", -4, 0)
        else
            fontDropdown.Text:SetPoint("RIGHT", fontDropdown, "RIGHT", -24, 0)
        end
        fontDropdown.Text:SetJustifyH("LEFT")
        fontDropdown.Text:SetJustifyV("MIDDLE")
    end

    local function UpdateDropdownVisual(choiceId)
        local info
        if addon.FontRegistry then
            for _, item in ipairs(addon.FontRegistry) do
                if item.id == choiceId then
                    info = item
                    break
                end
            end
        end
        info = info or (addon.FontRegistry and addon.FontRegistry[1])
        local displayName = info and info.name or "Blizzard Default"

        if fontDropdown.SetDefaultText then
            fontDropdown:SetDefaultText(displayName)
        end
        if fontDropdown.SetText then
            fontDropdown:SetText(displayName)
        end

        local fontObj = GetMenuFontObject(info)
        if fontObj and fontDropdown.Text and fontDropdown.Text.SetFontObject then
            fontDropdown.Text:SetFontObject(fontObj)
            fontDropdown.Text:SetText(displayName)
            fontDropdown.Text:SetHeight(20)
        end
    end
    panel.UpdateDropdownVisual = UpdateDropdownVisual

    if fontDropdown.SetupMenu then
        fontDropdown:SetupMenu(function(btn, rootDescription)
            rootDescription:SetTag("UIBIGGINS_FONT_DROPDOWN")
            if addon.FontRegistry then
                for _, item in ipairs(addon.FontRegistry) do
                    local isSelected = function()
                        local cur = (UIBigginsDB and UIBigginsDB.fontChoice) or "default"
                        return cur == item.id
                    end
                    local setSelected = function()
                        if not UIBigginsDB then UIBigginsDB = {} end
                        UIBigginsDB.fontChoice = item.id
                        UpdateDropdownVisual(item.id)
                        if item.id ~= "default" and addon.Fonts and addon.Fonts.ApplyFont then
                            addon.Fonts:ApplyFont(item.id)
                        end
                        if UpdateReloadState then
                            UpdateReloadState()
                        end
                    end
                    local radio = rootDescription:CreateRadio(item.name, isSelected, setSelected, item.id)
                    if radio and radio.AddInitializer then
                        local thisItem = item
                        radio:AddInitializer(function(button)
                            local fontObj = GetMenuFontObject(thisItem)
                            local fs = button.fontString or button.Text
                            if fs and fs.SetFontObject and fontObj then
                                fs:SetFontObject(fontObj)
                                if fs.SetTextToFit then
                                    fs:SetTextToFit(thisItem.name)
                                else
                                    fs:SetText(thisItem.name)
                                end
                            end
                        end)
                    end
                end
            end
        end)
    end
    panel.fontDropdown = fontDropdown

    -- TellMeWhen Section
    local tmwHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    tmwHeader:SetPoint("TOPLEFT", fontDropdown, "BOTTOMLEFT", 0, -18)
    tmwHeader:SetText("TellMeWhen")
    local tmwLine = AddSectionDivider(tmwHeader)

    local tmwStatusNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    tmwStatusNote:SetPoint("LEFT", tmwHeader, "RIGHT", 8, 0)

    local function GetTMWStatus()
        local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("TellMeWhen"))
                         or (IsAddOnLoaded and IsAddOnLoaded("TellMeWhen"))
        if isLoaded then
            return "LOADED", nil
        end

        local exists = (C_AddOns and C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist("TellMeWhen"))
        if not exists and GetAddOnInfo then
            local name = GetAddOnInfo("TellMeWhen")
            exists = (name ~= nil)
        end

        if exists then
            return "DISABLED", "Installed, but disabled in your AddOns list"
        else
            return "NOT_INSTALLED", "Not installed"
        end
    end

    local cbTMW
    local UpdateTMWControlsState = function()
        local status, message = GetTMWStatus()
        if status ~= "LOADED" then
            tmwStatusNote:SetText("|cFFFF8000(" .. message .. ")|r")
            tmwStatusNote:Show()
            if cbTMW then
                cbTMW:SetEnabled(false)
                cbTMW:SetAlpha(0.4)
            end
            if sliderTMWOpacity then
                sliderTMWOpacity:SetEnabled(false)
                sliderTMWOpacity:SetAlpha(0.4)
            end
        else
            tmwStatusNote:Hide()
            if cbTMW then
                cbTMW:SetEnabled(true)
                cbTMW:SetAlpha(1.0)
            end
            local currentTMWEnabled = (UIBigginsDB and UIBigginsDB.skinTellMeWhen)
            if sliderTMWOpacity then
                sliderTMWOpacity:SetEnabled(currentTMWEnabled)
                sliderTMWOpacity:SetAlpha(currentTMWEnabled and 1.0 or 0.4)
            end
        end
    end
    panel.UpdateTMWControlsState = UpdateTMWControlsState

    cbTMW = CreateSettingCheckbox(
        "skinTellMeWhen",
        "Skin Icons & Bars",
        "Skins TellMeWhen icons (with 45-degree chamfers and drop shadows) and status bars (matching LazySpeed and Perf gold-bordered styling). Requires a UI reload to apply.",
        "TOPLEFT", tmwLine, "BOTTOMLEFT", 16, -8,
        function(checked)
            UpdateReloadState()
            UpdateTMWControlsState()
        end
    )

    sliderTMWOpacity = CreateSettingSlider(
        "tmwBarOpacity",
        "Bar Background Opacity",
        "Adjust the background opacity of TellMeWhen status bars (0% - 100%). Default is 25%.",
        0, 100, 1,
        "TOPLEFT", cbTMW, "BOTTOMLEFT", 4, -22,
        "%"
    )
    panel.sliderTMWOpacity = sliderTMWOpacity
    UpdateTMWControlsState()

    -- Master Volume Control Section
    local volHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    volHeader:SetPoint("TOPLEFT", sliderTMWOpacity, "BOTTOMLEFT", -20, -24)
    volHeader:SetText("Master Volume Control")
    local volLine = AddSectionDivider(volHeader)

    local cbVolEnable, cbVolLock
    local volModeHeader, rbVolCompact, rbVolExpanded
    local volThemeHeader, rbVolBiggins, rbVolBlizzard
    local sliderVolScale, btnVolReset

    local function UpdateVolumeControlsState()
        local volOn = UIBigginsDB and UIBigginsDB.enableVolumeControl
        local mode = (UIBigginsDB and UIBigginsDB.volumeDisplayMode) or addon.DB_DEFAULTS.volumeDisplayMode or "compact"
        local theme = (UIBigginsDB and UIBigginsDB.volumeTheme) or addon.DB_DEFAULTS.volumeTheme or "biggins"

        if cbVolLock then
            cbVolLock:SetEnabled(volOn)
            cbVolLock:SetAlpha(volOn and 1.0 or 0.4)
        end
        if volModeHeader then volModeHeader:SetAlpha(volOn and 1.0 or 0.4) end
        if rbVolCompact then
            rbVolCompact:SetEnabled(volOn)
            rbVolCompact:SetAlpha(volOn and 1.0 or 0.4)
            rbVolCompact:SetChecked(mode ~= "expanded")
        end
        if rbVolExpanded then
            rbVolExpanded:SetEnabled(volOn)
            rbVolExpanded:SetAlpha(volOn and 1.0 or 0.4)
            rbVolExpanded:SetChecked(mode == "expanded")
        end
        if volThemeHeader then volThemeHeader:SetAlpha(volOn and 1.0 or 0.4) end
        if rbVolBiggins then
            rbVolBiggins:SetEnabled(volOn)
            rbVolBiggins:SetAlpha(volOn and 1.0 or 0.4)
            rbVolBiggins:SetChecked(theme ~= "blizzard")
        end
        if rbVolBlizzard then
            rbVolBlizzard:SetEnabled(volOn)
            rbVolBlizzard:SetAlpha(volOn and 1.0 or 0.4)
            rbVolBlizzard:SetChecked(theme == "blizzard")
        end
        if sliderVolScale then
            sliderVolScale:SetEnabled(volOn)
            sliderVolScale:SetAlpha(volOn and 1.0 or 0.4)
        end
        if btnVolReset then
            btnVolReset:SetEnabled(volOn)
            btnVolReset:SetAlpha(volOn and 1.0 or 0.4)
        end
    end
    panel.UpdateVolumeControlsState = UpdateVolumeControlsState

    cbVolEnable = CreateSettingCheckbox(
        "enableVolumeControl",
        "Enable Master Volume Control",
        "Shows a floating Master Volume widget with 3-digit rolling mechanical drums, mute click, and mouse-wheel adjustment.",
        "TOPLEFT", volLine, "BOTTOMLEFT", 0, -8,
        function()
            if addon.VolumeSlider then addon.VolumeSlider:ApplyLayout() end
            UpdateVolumeControlsState()
        end
    )

    cbVolLock = CreateSettingCheckbox(
        "lockVolumeControl",
        "Lock Volume Position",
        "Prevents dragging the Master Volume widget out of place (hold Shift + Drag to move while locked).",
        "TOPLEFT", cbVolEnable, "BOTTOMLEFT", 16, -4
    )

    volModeHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    volModeHeader:SetPoint("TOPLEFT", cbVolLock, "BOTTOMLEFT", 0, -8)
    volModeHeader:SetText("Display Mode:")

    local function CreateVolRadio(field, val, label, anchorPoint, relativeTo, relPoint, x, y)
        local rb = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        rb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        rb.Text = rb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        rb.Text:SetPoint("LEFT", rb, "RIGHT", 4, 0)
        rb.Text:SetText(label)
        rb:SetScript("OnClick", function()
            if not UIBigginsDB then UIBigginsDB = {} end
            UIBigginsDB[field] = val
            UpdateVolumeControlsState()
            if addon.VolumeSlider then addon.VolumeSlider:ApplyLayout() end
        end)
        return rb
    end

    rbVolCompact = CreateVolRadio("volumeDisplayMode", "compact", "Compact (Hover Slider)", "TOPLEFT", volModeHeader, "BOTTOMLEFT", 4, -4)
    rbVolExpanded = CreateVolRadio("volumeDisplayMode", "expanded", "Expanded Slider", "LEFT", rbVolCompact.Text, "RIGHT", 12, 0)

    volThemeHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    volThemeHeader:SetPoint("TOPLEFT", rbVolCompact, "BOTTOMLEFT", -4, -8)
    volThemeHeader:SetText("Theme:")

    rbVolBiggins = CreateVolRadio("volumeTheme", "biggins", "Biggins", "TOPLEFT", volThemeHeader, "BOTTOMLEFT", 4, -4)
    rbVolBlizzard = CreateVolRadio("volumeTheme", "blizzard", "Blizzard", "LEFT", rbVolBiggins.Text, "RIGHT", 20, 0)

    sliderVolScale = CreateSettingSlider(
        "volumeScale",
        "Volume Control Scale",
        "Adjust the size of the floating Master Volume widget (60% - 160%). Default is 100%.",
        60, 160, 5,
        "TOPLEFT", rbVolBiggins, "BOTTOMLEFT", 0, -18,
        "%"
    )

    btnVolReset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnVolReset:SetSize(165, 22)
    btnVolReset:SetPoint("TOPLEFT", sliderVolScale, "BOTTOMLEFT", -4, -12)
    btnVolReset:SetText("Reset Volume Position")
    btnVolReset:SetScript("OnClick", function()
        if addon.VolumeSlider then addon.VolumeSlider:ResetPosition() end
    end)

    UpdateVolumeControlsState()

    -- Nixie Tube Clock & Playtime Counter Controls (Single Column)
    local nixieHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    nixieHeader:SetPoint("TOP", btnVolReset, "BOTTOM", 0, -20)
    nixieHeader:SetPoint("LEFT", title, "LEFT", 0, 0)
    nixieHeader:SetText("Nixie Tube Clock")
    local nixieLine = AddSectionDivider(nixieHeader)

    local cbNixie
    local cbLockClock
    local cbNixieOverlay
    local sliderNixieScale
    local btnNixieReset
    local cbStandaloneOdo
    local cbAttachOdo
    local cbLockOdo
    local odoStyleHeader
    local rbOdoBiggins
    local rbOdoBlizzard
    local sliderOdoScale
    local btnOdoReset

    local function UpdateNixieControlsState()
        local clockOn  = UIBigginsDB and UIBigginsDB.enableNixieClock
        local odoOn    = UIBigginsDB and UIBigginsDB.enableStandaloneOdometer
        local attached = clockOn and odoOn and (UIBigginsDB and UIBigginsDB.attachOdometerToClock)

        if cbLockClock then
            cbLockClock:SetEnabled(clockOn)
            cbLockClock:SetAlpha(clockOn and 1.0 or 0.4)
        end
        if cbNixieOverlay then
            local overlayAvail = clockOn and (not attached)
            cbNixieOverlay:SetEnabled(overlayAvail)
            cbNixieOverlay:SetAlpha(overlayAvail and 1.0 or 0.4)
        end
        if sliderNixieScale then
            sliderNixieScale:SetEnabled(clockOn)
            sliderNixieScale:SetAlpha(clockOn and 1.0 or 0.4)
        end
        if btnNixieReset then
            btnNixieReset:SetEnabled(clockOn)
            btnNixieReset:SetAlpha(clockOn and 1.0 or 0.4)
        end
        if cbAttachOdo then
            local attachAvail = clockOn and odoOn
            cbAttachOdo:SetEnabled(attachAvail)
            cbAttachOdo:SetAlpha(attachAvail and 1.0 or 0.4)
        end
        if cbLockOdo then
            local lockOdoAvail = odoOn and (not attached)
            cbLockOdo:SetEnabled(lockOdoAvail)
            cbLockOdo:SetAlpha(lockOdoAvail and 1.0 or 0.4)
        end
        local styleAvail = odoOn
        if odoStyleHeader then odoStyleHeader:SetAlpha(styleAvail and 1.0 or 0.4) end
        if rbOdoBiggins then
            rbOdoBiggins:SetEnabled(styleAvail)
            rbOdoBiggins:SetAlpha(styleAvail and 1.0 or 0.4)
            rbOdoBiggins:SetChecked((UIBigginsDB and UIBigginsDB.odometerTheme) ~= "blizzard")
        end
        if rbOdoBlizzard then
            rbOdoBlizzard:SetEnabled(styleAvail)
            rbOdoBlizzard:SetAlpha(styleAvail and 1.0 or 0.4)
            rbOdoBlizzard:SetChecked((UIBigginsDB and UIBigginsDB.odometerTheme) == "blizzard")
        end
        if sliderOdoScale then
            local scaleAvail = odoOn and (not attached)
            sliderOdoScale:SetEnabled(scaleAvail)
            sliderOdoScale:SetAlpha(scaleAvail and 1.0 or 0.4)
        end
        if btnOdoReset then
            local resetAvail = odoOn and (not attached)
            btnOdoReset:SetEnabled(resetAvail)
            btnOdoReset:SetAlpha(resetAvail and 1.0 or 0.4)
        end
    end

    cbNixie = CreateSettingCheckbox(
        "enableNixieClock",
        "Enable Nixie Tube Clock",
        "Displays a freely draggable 4-tube Nixie clock and hides the stock minimap clock (while keeping the zone label).",
        "TOPLEFT", nixieLine, "BOTTOMLEFT", 0, -8,
        function()
            if addon.NixieClock then addon.NixieClock:ApplyState() end
            UpdateNixieControlsState()
        end
    )
    cbNixie.Text:SetFontObject("GameFontNormal")

    cbLockClock = CreateSettingCheckbox(
        "lockNixieClock",
        "Lock Clock Position",
        "Prevents dragging the Nixie clock so clicking it won't nudge it out of place.",
        "TOPLEFT", cbNixie, "BOTTOMLEFT", 16, -2
    )

    cbNixieOverlay = CreateSettingCheckbox(
        "enableNixieOverlay",
        "Integrate Playtime Counter into Clock Base",
        "Overlays an animated Playtime Counter directly inside the dark-iron front panel of the Nixie clock base.",
        "TOPLEFT", cbLockClock, "BOTTOMLEFT", 0, -2,
        function()
            if addon.NixieClock then addon.NixieClock:ApplyState() end
        end
    )

    sliderNixieScale = CreateSettingSlider(
        "nixieClockScale",
        "Nixie Clock Scale",
        "Adjust the size of the Nixie Tube Clock (60% - 160%). Default is 100%.",
        60, 160, 5,
        "TOPLEFT", cbNixieOverlay, "BOTTOMLEFT", -12, -18,
        "%"
    )

    btnNixieReset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnNixieReset:SetSize(175, 22)
    btnNixieReset:SetPoint("TOPLEFT", sliderNixieScale, "BOTTOMLEFT", -4, -12)
    btnNixieReset:SetText("Reset Clock Position")
    btnNixieReset:SetScript("OnClick", function()
        if addon.NixieClock then
            addon.NixieClock:ResetPosition()
        end
    end)

    local odoHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    odoHeader:SetPoint("TOP", btnNixieReset, "BOTTOM", 0, -20)
    odoHeader:SetPoint("LEFT", title, "LEFT", 0, 0)
    odoHeader:SetText("Playtime Counter")
    local odoLine = AddSectionDivider(odoHeader)

    cbStandaloneOdo = CreateSettingCheckbox(
        "enableStandaloneOdometer",
        "Standalone Playtime Counter",
        "Displays a separate, freely draggable brass-and-iron mechanical counter showing total Time Played (DDDD:HH:MM:SS).",
        "TOPLEFT", odoLine, "BOTTOMLEFT", 0, -8,
        function()
            if addon.NixieClock then addon.NixieClock:ApplyState() end
            UpdateNixieControlsState()
        end
    )
    cbStandaloneOdo.Text:SetFontObject("GameFontNormal")

    cbAttachOdo = CreateSettingCheckbox(
        "attachOdometerToClock",
        "Attach Counter to Clock Base",
        "Docks the 10-drum playtime counter directly onto the Nixie clock baseplate so they move and scale together as one unified unit.",
        "TOPLEFT", cbStandaloneOdo, "BOTTOMLEFT", 16, -2,
        function()
            if addon.NixieClock then addon.NixieClock:ApplyState() end
            UpdateNixieControlsState()
        end
    )

    cbLockOdo = CreateSettingCheckbox(
        "lockStandaloneOdometer",
        "Lock Counter Position",
        "Prevents dragging the Standalone Playtime Counter out of place.",
        "TOPLEFT", cbAttachOdo, "BOTTOMLEFT", 0, -2
    )

    odoStyleHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    odoStyleHeader:SetPoint("TOPLEFT", cbLockOdo, "BOTTOMLEFT", 0, -6)
    odoStyleHeader:SetText("Counter Style:")

    local function CreateOdoStyleRadio(themeVal, label, anchorPoint, relativeTo, relPoint, x, y)
        local rb = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        rb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        rb.Text = rb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        rb.Text:SetPoint("LEFT", rb, "RIGHT", 4, 0)
        rb.Text:SetText(label)
        rb:SetScript("OnClick", function()
            if not UIBigginsDB then UIBigginsDB = {} end
            UIBigginsDB.odometerTheme = themeVal
            UpdateNixieControlsState()
            if addon.NixieClock and addon.NixieClock.UpdateScale then
                addon.NixieClock:UpdateScale()
            end
        end)
        return rb
    end

    rbOdoBiggins = CreateOdoStyleRadio("biggins", "Biggins", "TOPLEFT", odoStyleHeader, "BOTTOMLEFT", 4, -4)
    rbOdoBlizzard = CreateOdoStyleRadio("blizzard", "Blizzard", "LEFT", rbOdoBiggins.Text, "RIGHT", 16, 0)

    sliderOdoScale = CreateSettingSlider(
        "odometerScale",
        "Playtime Counter Scale",
        "Adjust the size of the Standalone Playtime Counter (60% - 160%). Default is 100%.",
        60, 160, 5,
        "TOPLEFT", rbOdoBiggins, "BOTTOMLEFT", -16, -18,
        "%"
    )

    btnOdoReset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnOdoReset:SetSize(175, 22)
    btnOdoReset:SetPoint("TOPLEFT", sliderOdoScale, "BOTTOMLEFT", -4, -12)
    btnOdoReset:SetText("Reset Counter Position")
    btnOdoReset:SetScript("OnClick", function()
        if addon.NixieClock then
            addon.NixieClock:ResetOdometerPosition()
        end
    end)

    UpdateNixieControlsState()
    panel.UpdateNixieControlsState = UpdateNixieControlsState

    -- Reload UI Button (pinned to bottom of outerPanel outside ScrollFrame)
    reloadBtn:SetSize(120, 24)
    reloadBtn:SetPoint("BOTTOMLEFT", outerPanel, "BOTTOMLEFT", 16, 10)
    reloadBtn:SetText("Reload UI")
    reloadBtn:SetScript("OnClick", function()
        if C_UI and C_UI.Reload then
            C_UI.Reload()
        else
            ReloadUI()
        end
    end)

    reloadNotice:SetPoint("LEFT", reloadBtn, "RIGHT", 12, 0)
    UpdateReloadState()

    -- ==========================================================================
    -- FAVORITE OUTFITS DRAWER SECTION
    -- ==========================================================================
    local outfitHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    outfitHeader:SetPoint("TOPLEFT", btnOdoReset, "BOTTOMLEFT", -16, -24)
    outfitHeader:SetText("Favorite Outfits Drawer")

    local outfitDivider = panel:CreateTexture(nil, "ARTWORK")
    outfitDivider:SetPoint("TOPLEFT", outfitHeader, "BOTTOMLEFT", 0, -4)
    outfitDivider:SetSize(420, 1)
    outfitDivider:SetColorTexture(1, 0.82, 0, 0.35)

    local cbOutfitEnable, cbOutfitLock, orientLabel, radioOrientH, radioOrientV, alphaLabel, outfitAlphaSlider, outfitAlphaValue, btnAddOutfit

    local function UpdateOutfitControlsState()
        local db = UIBigginsDB or addon.DB_DEFAULTS
        local on = db.enableOutfitDrawer == true
        if cbOutfitEnable then cbOutfitEnable:SetChecked(on) end
        if cbOutfitLock then
            cbOutfitLock:SetChecked(db.lockOutfitDrawer == true)
            cbOutfitLock:SetEnabled(on)
            cbOutfitLock:SetAlpha(on and 1.0 or 0.5)
        end
        local orient = db.outfitDrawerOrient or "HORIZONTAL"
        if radioOrientH then
            radioOrientH:SetChecked(orient ~= "VERTICAL")
            radioOrientH:SetEnabled(on)
            radioOrientH:SetAlpha(on and 1.0 or 0.5)
        end
        if radioOrientV then
            radioOrientV:SetChecked(orient == "VERTICAL")
            radioOrientV:SetEnabled(on)
            radioOrientV:SetAlpha(on and 1.0 or 0.5)
        end
        if orientLabel then orientLabel:SetAlpha(on and 1.0 or 0.5) end
        if outfitAlphaSlider then
            local aVal = (db.outfitDrawerBgAlpha ~= nil) and db.outfitDrawerBgAlpha or 0.45
            outfitAlphaSlider:SetValue(aVal)
            outfitAlphaSlider:SetEnabled(on)
            outfitAlphaSlider:SetAlpha(on and 1.0 or 0.5)
            if outfitAlphaValue then
                outfitAlphaValue:SetText(string.format("%d%%", math.floor(aVal * 100 + 0.5)))
            end
        end
        if alphaLabel then alphaLabel:SetAlpha(on and 1.0 or 0.5) end
        if btnAddOutfit then
            btnAddOutfit:SetEnabled(on)
            btnAddOutfit:SetAlpha(on and 1.0 or 0.5)
        end
        if panel.RefreshOutfitList then
            panel.RefreshOutfitList()
        end
    end
    panel.UpdateOutfitControlsState = UpdateOutfitControlsState

    cbOutfitEnable = CreateSettingCheckbox(
        "enableOutfitDrawer",
        "Enable Favorite Outfits Drawer Button",
        "Show an independent floating button that opens a compact drawer of your favorite transmog outfits.",
        "TOPLEFT", outfitDivider, "BOTTOMLEFT", 0, -10,
        function()
            UpdateOutfitControlsState()
            if addon.OutfitDrawer then addon.OutfitDrawer:UpdateButton() end
        end
    )

    cbOutfitLock = CreateSettingCheckbox(
        "lockOutfitDrawer",
        "Lock Drawer Button Position",
        "Lock the floating Favorite Outfits Drawer button so it cannot be dragged accidentally.",
        "TOPLEFT", cbOutfitEnable, "BOTTOMLEFT", 20, -4
    )

    orientLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    orientLabel:SetPoint("TOPLEFT", cbOutfitLock, "BOTTOMLEFT", 4, -8)
    orientLabel:SetText("Drawer Orientation:")

    local function CreateOutfitOrientRadio(orientKey, label, anchorPoint, relativeTo, relPoint, x, y)
        local rb = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        rb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        rb.Text = rb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        rb.Text:SetPoint("LEFT", rb, "RIGHT", 4, 0)
        rb.Text:SetText(label)
        rb:SetScript("OnClick", function()
            if not UIBigginsDB then UIBigginsDB = {} end
            UIBigginsDB.outfitDrawerOrient = orientKey
            UpdateOutfitControlsState()
            if addon.OutfitDrawer then addon.OutfitDrawer:RefreshDrawer() end
        end)
        return rb
    end

    radioOrientH = CreateOutfitOrientRadio("HORIZONTAL", "Horizontal", "LEFT", orientLabel, "RIGHT", 10, 0)
    radioOrientV = CreateOutfitOrientRadio("VERTICAL", "Vertical", "LEFT", radioOrientH.Text, "RIGHT", 14, 0)

    alphaLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    alphaLabel:SetPoint("TOPLEFT", orientLabel, "BOTTOMLEFT", 0, -12)
    alphaLabel:SetText("Drawer Background Opacity:")

    outfitAlphaValue = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    outfitAlphaValue:SetPoint("LEFT", alphaLabel, "RIGHT", 6, 0)

    outfitAlphaSlider = CreateFrame("Slider", "UIBigginsOutfitDrawerAlphaSlider", panel, "OptionsSliderTemplate")
    outfitAlphaSlider:SetPoint("TOPLEFT", alphaLabel, "BOTTOMLEFT", 0, -8)
    outfitAlphaSlider:SetWidth(200)
    outfitAlphaSlider:SetMinMaxValues(0.0, 1.0)
    outfitAlphaSlider:SetValueStep(0.05)
    outfitAlphaSlider:SetObeyStepOnDrag(true)
    if outfitAlphaSlider.Low then outfitAlphaSlider.Low:SetText("0%") end
    if outfitAlphaSlider.High then outfitAlphaSlider.High:SetText("100%") end
    if outfitAlphaSlider.Text then outfitAlphaSlider.Text:SetText("") end
    outfitAlphaSlider:SetScript("OnValueChanged", function(_, value)
        local rounded = math.floor(value * 20 + 0.5) / 20
        if not UIBigginsDB then UIBigginsDB = {} end
        UIBigginsDB.outfitDrawerBgAlpha = rounded
        outfitAlphaValue:SetText(string.format("%d%%", math.floor(rounded * 100 + 0.5)))
        if addon.OutfitDrawer then addon.OutfitDrawer:UpdateBackdropAlpha() end
    end)

    btnAddOutfit = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnAddOutfit:SetSize(160, 22)
    btnAddOutfit:SetPoint("TOPLEFT", outfitAlphaSlider, "BOTTOMLEFT", 0, -14)
    btnAddOutfit:SetText("Add Active Outfit")
    btnAddOutfit:SetScript("OnClick", function()
        if addon.OutfitDrawer then addon.OutfitDrawer:AddActiveOutfit() end
    end)

    local outfitHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    outfitHint:SetPoint("LEFT", btnAddOutfit, "RIGHT", 10, 0)
    outfitHint:SetText("Or drag outfits from Transmog UI onto the floating button.")

    local outfitListBox = CreateFrame("Frame", nil, panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    outfitListBox:SetPoint("TOPLEFT", btnAddOutfit, "BOTTOMLEFT", 0, -8)
    outfitListBox:SetSize(480, 56)
    if outfitListBox.SetBackdrop then
        outfitListBox:SetBackdrop({
            bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile     = true,
            tileSize = 16,
            edgeSize = 12,
            insets   = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        outfitListBox:SetBackdropColor(0.05, 0.05, 0.07, 0.7)
        outfitListBox:SetBackdropBorderColor(0.35, 0.35, 0.38, 0.8)
    end

    local emptyOutfitText = outfitListBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyOutfitText:SetPoint("CENTER", outfitListBox, "CENTER", 0, 0)
    emptyOutfitText:SetText("No favorite outfits yet. Click 'Add Active Outfit' or drop one onto the button.")

    local outfitRows = {}
    local function GetOrCreateOutfitRow(idx)
        if outfitRows[idx] then return outfitRows[idx] end
        local row = CreateFrame("Frame", nil, outfitListBox)
        row:SetSize(460, 24)

        row.Icon = row:CreateTexture(nil, "ARTWORK")
        row.Icon:SetSize(18, 18)
        row.Icon:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.Name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.Name:SetPoint("LEFT", row.Icon, "RIGHT", 8, 0)
        row.Name:SetPoint("RIGHT", row, "RIGHT", -120, 0)
        row.Name:SetJustifyH("LEFT")

        row.BtnRemove = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        row.BtnRemove:SetSize(26, 20)
        row.BtnRemove:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        row.BtnRemove:SetText("X")

        row.BtnDown = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        row.BtnDown:SetSize(40, 20)
        row.BtnDown:SetPoint("RIGHT", row.BtnRemove, "LEFT", -4, 0)
        row.BtnDown:SetText("Down")

        row.BtnUp = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        row.BtnUp:SetSize(34, 20)
        row.BtnUp:SetPoint("RIGHT", row.BtnDown, "LEFT", -4, 0)
        row.BtnUp:SetText("Up")

        outfitRows[idx] = row
        return row
    end

    panel.RefreshOutfitList = function()
        for i = 1, #outfitRows do
            outfitRows[i]:Hide()
        end
        local outfits = addon.OutfitDrawer and addon.OutfitDrawer:GetOutfits() or {}
        local count = #outfits
        emptyOutfitText:SetShown(count == 0)
        outfitListBox:SetHeight(math.max(56, (count * 26) + 12))

        for i = 1, count do
            local entry = outfits[i]
            local row = GetOrCreateOutfitRow(i)
            local displayName = entry.name or ("Outfit #" .. tostring(entry.outfitID))
            local displayIcon = entry.icon or "Interface\\Icons\\INV_Misc_Gear_01"
            if C_TransmogOutfitInfo and C_TransmogOutfitInfo.GetOutfitInfo and entry.outfitID then
                local ok, info = pcall(C_TransmogOutfitInfo.GetOutfitInfo, entry.outfitID)
                if ok and type(info) == "table" then
                    displayName = info.name or displayName
                    displayIcon = info.icon or displayIcon
                end
            end
            row.Icon:SetTexture(displayIcon)
            row.Name:SetText(displayName)
            row.BtnUp:SetEnabled(i > 1)
            row.BtnDown:SetEnabled(i < count)
            row.BtnUp:SetScript("OnClick", function()
                if addon.OutfitDrawer then addon.OutfitDrawer:MoveOutfitTo(i, i - 1) end
            end)
            row.BtnDown:SetScript("OnClick", function()
                if addon.OutfitDrawer then addon.OutfitDrawer:MoveOutfitTo(i, i + 1) end
            end)
            row.BtnRemove:SetScript("OnClick", function()
                if addon.OutfitDrawer then addon.OutfitDrawer:RemoveOutfit(i) end
            end)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", outfitListBox, "TOPLEFT", 8, -6 - ((i - 1) * 26))
            row:Show()
        end
    end

    UpdateOutfitControlsState()

    -- Slash Command Help Note
    local helpNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    helpNote:SetPoint("TOPLEFT", outfitListBox, "BOTTOMLEFT", -20, -18)
    helpNote:SetPoint("LEFT", title, "LEFT", 0, 0)
    helpNote:SetJustifyH("LEFT")
    helpNote:SetText("Type |cFFFFD100/uibiggins ?|r for available commands")

    addon.settingsPanel = panel

    outerPanel:SetScript("OnShow", function()
        for key, cb in pairs(checkboxes) do
            cb:SetChecked(UIBigginsDB and UIBigginsDB[key])
        end
        for key, slider in pairs(sliders) do
            local val = (UIBigginsDB and UIBigginsDB[key]) or addon.DB_DEFAULTS[key]
            slider:SetValue(val)
            if slider.valueText then
                slider.valueText:SetText(tostring(val) .. "%")
            end
        end
        if panel.UpdateTMWControlsState then
            panel.UpdateTMWControlsState()
        end
        if panel.UpdateNixieControlsState then
            panel.UpdateNixieControlsState()
        end
        if panel.UpdateVolumeControlsState then
            panel.UpdateVolumeControlsState()
        end
        if panel.UpdateOutfitControlsState then
            panel.UpdateOutfitControlsState()
        end
        local curChoice = (UIBigginsDB and UIBigginsDB.fontChoice) or "default"
        UpdateDropdownVisual(curChoice)
        UpdateReloadState()
    end)

    -- Register with LibBigginsSuite or Settings API
    local categoryID
    if LibBigginsSuite then
        categoryID = LibBigginsSuite:RegisterSubcategory("UIBiggins", outerPanel, "UI")
        _G["UIBiggins_CategoryID"] = categoryID
        addon.categoryID = categoryID
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(outerPanel, "UI Biggins")
        Settings.RegisterAddOnCategory(category)
        categoryID = category:GetID()
        _G["UIBiggins_CategoryID"] = categoryID
        addon.categoryID = categoryID
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(outerPanel)
    end
end
