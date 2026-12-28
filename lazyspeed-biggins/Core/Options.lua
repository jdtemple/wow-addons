--[[ ==============================================================================
    LazySpeed Biggins - Blizzard Modern Settings API Integration (Canvas Layout)
    ------------------------------------------------------------------------------
    Clean two-column options panel providing live checkboxes, stacking radios,
    speed unit toggles, and dimensions/spacing/opacity sliders.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame     = CreateFrame
local GameTooltip     = GameTooltip
local UIParent        = UIParent
local pairs           = pairs
local ipairs          = ipairs
local tostring        = tostring
local floor           = math.floor

local LibBigginsSuite = LibBigginsSuite
local Settings        = Settings

local uiWidgets = {}
addon.uiWidgets = uiWidgets
local categoryID = nil

function addon:UpdateOptionsUI()
    if not uiWidgets.panel or not LazySpeedBigginsDB then return end
    local isEnabled = LazySpeedBigginsDB.enabled ~= false

    if uiWidgets.cbEnable   then uiWidgets.cbEnable:SetChecked(isEnabled) end
    if uiWidgets.cbFlying   then uiWidgets.cbFlying:SetChecked(LazySpeedBigginsDB.showFlying) end
    if uiWidgets.cbSwimming then uiWidgets.cbSwimming:SetChecked(LazySpeedBigginsDB.showSwimming) end
    if uiWidgets.cbGround   then uiWidgets.cbGround:SetChecked(LazySpeedBigginsDB.showGround) end
    if uiWidgets.cbVigor    then uiWidgets.cbVigor:SetChecked(LazySpeedBigginsDB.showVigor ~= false) end

    local isVigorActive = isEnabled and (LazySpeedBigginsDB.showVigor ~= false)
    if uiWidgets.cbHideVigorFull then
        uiWidgets.cbHideVigorFull:SetChecked(LazySpeedBigginsDB.hideVigorWhenFull or false)
        if uiWidgets.cbHideVigorFull.SetEnabled then uiWidgets.cbHideVigorFull:SetEnabled(isVigorActive) end
        uiWidgets.cbHideVigorFull:SetAlpha(isVigorActive and 1.0 or 0.5)
    end
    if uiWidgets.cbVigorGlow then
        uiWidgets.cbVigorGlow:SetChecked(LazySpeedBigginsDB.showVigorGlow ~= false)
        if uiWidgets.cbVigorGlow.SetEnabled then uiWidgets.cbVigorGlow:SetEnabled(isVigorActive) end
        uiWidgets.cbVigorGlow:SetAlpha(isVigorActive and 1.0 or 0.5)
    end

    if uiWidgets.cbCombat   then uiWidgets.cbCombat:SetChecked(LazySpeedBigginsDB.hideInCombat) end
    if uiWidgets.cbLocked   then uiWidgets.cbLocked:SetChecked(LazySpeedBigginsDB.locked or false) end

    local isVertical = (LazySpeedBigginsDB.stackingMode or "VERTICAL") == "VERTICAL"
    if uiWidgets.rbVertical   then uiWidgets.rbVertical:SetChecked(isVertical) end
    if uiWidgets.rbHorizontal then uiWidgets.rbHorizontal:SetChecked(not isVertical) end

    local currentUnit = LazySpeedBigginsDB.unitMode or 4
    if uiWidgets.radioMPH then uiWidgets.radioMPH:SetChecked(currentUnit == 2) end
    if uiWidgets.radioYS  then uiWidgets.radioYS:SetChecked(currentUnit == 1) end
    if uiWidgets.radioKMH then uiWidgets.radioKMH:SetChecked(currentUnit == 3) end
    if uiWidgets.radioPCT then uiWidgets.radioPCT:SetChecked(currentUnit == 4) end

    if uiWidgets.sliderWidth then
        uiWidgets.sliderWidth:SetValue(LazySpeedBigginsDB.barWidth or 180)
        if uiWidgets.sliderWidth.valueText then
            uiWidgets.sliderWidth.valueText:SetText(tostring(LazySpeedBigginsDB.barWidth or 180) .. " px")
        end
    end
    if uiWidgets.sliderHeight then
        uiWidgets.sliderHeight:SetValue(LazySpeedBigginsDB.barHeight or 22)
        if uiWidgets.sliderHeight.valueText then
            uiWidgets.sliderHeight.valueText:SetText(tostring(LazySpeedBigginsDB.barHeight or 22) .. " px")
        end
    end
    if uiWidgets.sliderSpacing then
        uiWidgets.sliderSpacing:SetValue(LazySpeedBigginsDB.barSpacing or 4)
        if uiWidgets.sliderSpacing.valueText then
            uiWidgets.sliderSpacing.valueText:SetText(tostring(LazySpeedBigginsDB.barSpacing or 4) .. " px")
        end
    end
    if uiWidgets.sliderBgAlpha then
        local bgVal = LazySpeedBigginsDB.bgAlpha ~= nil and LazySpeedBigginsDB.bgAlpha or 25
        uiWidgets.sliderBgAlpha:SetValue(bgVal)
        if uiWidgets.sliderBgAlpha.valueText then
            uiWidgets.sliderBgAlpha.valueText:SetText(tostring(bgVal) .. "%")
        end
    end

    -- Gray out child controls when disabled
    local childWidgets = {
        uiWidgets.cbFlying, uiWidgets.cbSwimming, uiWidgets.cbGround, uiWidgets.cbVigor, uiWidgets.cbHideVigorFull, uiWidgets.cbVigorGlow, uiWidgets.cbCombat, uiWidgets.cbLocked,
        uiWidgets.stackHeader, uiWidgets.rbVertical, uiWidgets.rbHorizontal,
        uiWidgets.unitHeader, uiWidgets.radioMPH, uiWidgets.radioYS, uiWidgets.radioKMH, uiWidgets.radioPCT,
        uiWidgets.sliderWidth, uiWidgets.sliderHeight, uiWidgets.sliderSpacing, uiWidgets.sliderBgAlpha, uiWidgets.btnResetPos
    }
    for _, w in ipairs(childWidgets) do
        if w then
            if w.SetEnabled then w:SetEnabled(isEnabled) end
            w:SetAlpha(isEnabled and 1.0 or 0.5)
        end
    end

    -- Independent Distance Odometer Controls
    local odoOn = LazySpeedBigginsDB.enableOdometer ~= false
    if uiWidgets.cbOdometer      then uiWidgets.cbOdometer:SetChecked(odoOn) end
    if uiWidgets.cbOdometerLock  then uiWidgets.cbOdometerLock:SetChecked(LazySpeedBigginsDB.odometerLock or false) end

    local odoTheme = LazySpeedBigginsDB.odometerTheme or addon.DB_DEFAULTS.odometerTheme
    if uiWidgets.rbOdoBiggins  then uiWidgets.rbOdoBiggins:SetChecked(odoTheme ~= "blizzard") end
    if uiWidgets.rbOdoBlizzard then uiWidgets.rbOdoBlizzard:SetChecked(odoTheme == "blizzard") end

    local odoUnit = LazySpeedBigginsDB.odometerUnit or addon.DB_DEFAULTS.odometerUnit
    if uiWidgets.rbOdoMI then uiWidgets.rbOdoMI:SetChecked(odoUnit == "mi") end
    if uiWidgets.rbOdoYD then uiWidgets.rbOdoYD:SetChecked(odoUnit == "yd") end
    if uiWidgets.rbOdoKM then uiWidgets.rbOdoKM:SetChecked(odoUnit == "km") end

    if uiWidgets.sliderOdoScale then
        local sVal = LazySpeedBigginsDB.odometerScale or addon.DB_DEFAULTS.odometerScale
        uiWidgets.sliderOdoScale:SetValue(sVal)
        if uiWidgets.sliderOdoScale.valueText then
            uiWidgets.sliderOdoScale.valueText:SetText(tostring(sVal) .. "%")
        end
    end

    if uiWidgets.odoTotalsText and addon.Odometer and addon.Odometer.GetFormattedTotals then
        local totalStr, tripStr = addon.Odometer:GetFormattedTotals()
        uiWidgets.odoTotalsText:SetText(string.format("|cFFFFD100Cumulative Total:|r %s   |cFF888888(|r|cFFFFD100Trip:|r %s|cFF888888)|r", totalStr, tripStr))
    end

    local odoChildren = {
        uiWidgets.cbOdometerLock, uiWidgets.odoStyleHeader, uiWidgets.rbOdoBiggins, uiWidgets.rbOdoBlizzard,
        uiWidgets.odoUnitHeader, uiWidgets.rbOdoMI, uiWidgets.rbOdoKM, uiWidgets.rbOdoYD,
        uiWidgets.sliderOdoScale, uiWidgets.btnResetOdoPos
    }
    for _, w in ipairs(odoChildren) do
        if w then
            if w.SetEnabled then w:SetEnabled(odoOn) end
            w:SetAlpha(odoOn and 1.0 or 0.5)
        end
    end
end

function addon:ResetAllToDefaults()
    if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
    for varName, defVal in pairs(addon.DB_DEFAULTS) do
        LazySpeedBigginsDB[varName] = defVal
    end
    addon:RestorePosition()
    addon:UpdateLayout()
    if addon.Odometer and addon.Odometer.ApplyState then
        addon.Odometer:ApplyState()
    end
    addon:UpdateOptionsUI()
    addon.lastSpeed = -1
    addon:ResetDisplay()
    DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins|r: All options have been reset to default.")
end

function addon:InitializeBlizzardSettings()
    local outerPanel = CreateFrame("Frame", "LazySpeedBigginsOptionsPanel", UIParent)
    outerPanel.name = "Speed Biggins"
    uiWidgets.panel = outerPanel
    addon.optionsPanel = outerPanel

    local panel = LibBigginsSuite:CreateScrollContainer(outerPanel, "LazySpeedBigginsOptionsScrollFrame", 610, 1290, 4)

    -- Title (Blizzard Gold)
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100Speed Biggins|r")

    -- Suite Logo Texture (Top Right)
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    local logoSize = (LibBigginsSuite and LibBigginsSuite.LOGO_SIZE) or 64
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture("Interface\\AddOns\\LazySpeedBiggins\\logo.jpg")

    -- Subtitle / Description
    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    desc:SetPoint("RIGHT", logo, "LEFT", -20)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText("High-precision dynamic speedometer & Skyriding Vigor HUD.")

    -- Top-Right "Defaults" Button
    local btnDefaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnDefaults:SetPoint("TOPRIGHT", logo, "BOTTOMRIGHT", 0, -8)
    btnDefaults:SetSize(math.max(logoSize, 110), 22)
    btnDefaults:SetText("Defaults")
    btnDefaults:SetScript("OnClick", function()
        addon:ResetAllToDefaults()
    end)
    btnDefaults:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Restore all Speed Biggins settings back to default.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnDefaults:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Helper to create and bind checkboxes
    local function CreateSettingCheckbox(key, label, tooltip, anchorPoint, relativeTo, relPoint, x, y, onClickCallback)
        local cb = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        cb.Text:SetText(label)
        cb.Text:SetFontObject("GameFontHighlight")
        cb.tooltipText = tooltip
        local currentVal = (LazySpeedBigginsDB and LazySpeedBigginsDB[key] ~= nil) and LazySpeedBigginsDB[key] or addon.DB_DEFAULTS[key]
        cb:SetChecked(currentVal)
        cb:SetScript("OnClick", function(self)
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB[key] = self:GetChecked()
            if onClickCallback then onClickCallback(self:GetChecked()) end
            addon:UpdateLayout()
            addon:UpdateOptionsUI()
        end)
        cb:SetScript("OnEnter", function(self)
            if self.tooltipText then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return cb
    end

    local function CreateSectionHeader(anchorTo, yOffset, text, rightTarget, rightPoint, rightOffset)
        local header = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        header:SetPoint("TOP", anchorTo, "BOTTOM", 0, yOffset)
        header:SetPoint("LEFT", title, "LEFT", 0, 0)
        header:SetText("|cFFFFD100" .. text .. "|r")

        local line = panel:CreateTexture(nil, "ARTWORK")
        line:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
        line:SetPoint("RIGHT", rightTarget or panel, rightPoint or "RIGHT", rightOffset or -24, 0)
        line:SetHeight(1)
        line:SetColorTexture(0.8, 0.7, 0.2, 0.3)
        return line
    end

    -- Section: Speedometer & Vigor HUD
    local hudSectionLine = CreateSectionHeader(desc, -18, "Speedometer & Vigor HUD", logo, "LEFT", -20)

    -- Master Enable Checkbox
    local cbEnable = CreateSettingCheckbox("enabled", "Enable Speedometer & Vigor HUD", "Show or hide the dynamic speedometer and Vigor HUD overlay.", "TOPLEFT", hudSectionLine, "BOTTOMLEFT", 0, -10, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins|r: HUD is now " .. status .. ".")
    end)
    uiWidgets.cbEnable = cbEnable
    cbEnable.Text:SetFontObject("GameFontNormal")

    -- Child Checkboxes (Indented 20px)
    local cbFlying = CreateSettingCheckbox("showFlying", "Show Speedometer While Flying / Skyriding", "Displays speedometer while airborne (Skyriding or Steady Flight).", "TOPLEFT", cbEnable, "BOTTOMLEFT", 20, -6)
    uiWidgets.cbFlying = cbFlying

    local cbSwimming = CreateSettingCheckbox("showSwimming", "Show Speedometer While Swimming", "Displays speedometer while submerged in water, tracking swim and aquatic mount speeds.", "TOPLEFT", cbFlying, "BOTTOMLEFT", 0, -6)
    uiWidgets.cbSwimming = cbSwimming

    local cbGround = CreateSettingCheckbox("showGround", "Show Speedometer While on Ground", "Displays speedometer while running on foot or riding ground mounts.", "TOPLEFT", cbSwimming, "BOTTOMLEFT", 0, -6)
    uiWidgets.cbGround = cbGround

    local cbVigor = CreateSettingCheckbox("showVigor", "Show Skyriding Vigor Bar", "Displays a 1-6 recharge bar for Surge Forward / Vigor while mounted in Skyriding mode.", "TOPLEFT", cbGround, "BOTTOMLEFT", 0, -6, function()
        addon:UpdateOptionsUI()
    end)
    uiWidgets.cbVigor = cbVigor

    local cbHideVigorFull = CreateSettingCheckbox("hideVigorWhenFull", "Hide Vigor Bar When Full", "Automatically hides the Vigor bar while at maximum charges (e.g. 6/6), reappearing whenever Vigor is spent and recharging.", "TOPLEFT", cbVigor, "BOTTOMLEFT", 20, -6)
    uiWidgets.cbHideVigorFull = cbHideVigorFull

    local cbVigorGlow = CreateSettingCheckbox("showVigorGlow", "Glow on Accelerated Recharge Buffs", "Illuminates a Blue glow for Thrill of the Skies, a Red glow for Ground Skimming, and a Violet glow when both are active. When disabled, only the status bar fill changes color.", "TOPLEFT", cbHideVigorFull, "BOTTOMLEFT", 0, -6, function(val)
        if not val then
            addon:HideFlameAura()
        end
    end)
    uiWidgets.cbVigorGlow = cbVigorGlow

    local cbCombat = CreateSettingCheckbox("hideInCombat", "Hide During Combat", "Instantly hides and detaches the HUD during combat to keep your screen clear.", "TOPLEFT", cbVigorGlow, "BOTTOMLEFT", -20, -6)
    uiWidgets.cbCombat = cbCombat

    local cbLocked = CreateSettingCheckbox("locked", "Lock Frame Position", "Prevents dragging the HUD frame with the mouse.", "TOPLEFT", cbCombat, "BOTTOMLEFT", 0, -6, function(val)
        addon:UpdateMouseInteractivity()
        local status = val and "|cFFFF0000Locked|r" or "|cFF00FF00Unlocked|r"
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins|r: Frame position is now " .. status .. ".")
    end)
    uiWidgets.cbLocked = cbLocked

    -- Helper to create and bind sliders
    local function CreateSettingSlider(key, label, tooltip, minVal, maxVal, step, anchorPoint, relativeTo, relPoint, x, y, unitSuffix)
        local slider = CreateFrame("Slider", nil, panel, "OptionsSliderTemplate")
        slider:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        slider:SetSize(260, 16)
        slider:SetMinMaxValues(minVal, maxVal)
        slider:SetValueStep(step)
        slider:SetObeyStepOnDrag(true)

        local suffix = unitSuffix or " px"
        local val = (LazySpeedBigginsDB and LazySpeedBigginsDB[key]) or addon.DB_DEFAULTS[key]
        slider:SetValue(val)

        local titleText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        titleText:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 4)
        titleText:SetText(label)

        local valueText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        valueText:SetPoint("BOTTOMRIGHT", slider, "TOPRIGHT", 0, 4)
        valueText:SetText(tostring(val) .. suffix)

        if slider.Low then slider.Low:SetText(tostring(minVal) .. suffix) end
        if slider.High then slider.High:SetText(tostring(maxVal) .. suffix) end

        slider:SetScript("OnValueChanged", function(self, newVal)
            newVal = floor(newVal + 0.5)
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB[key] = newVal
            valueText:SetText(tostring(newVal) .. suffix)
            if key == "odometerScale" and addon.Odometer and addon.Odometer.ApplyThemeAndScale then
                addon.Odometer:ApplyThemeAndScale()
            else
                addon:UpdateLayout()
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
        return slider
    end



    -- =========================================================================
    -- Stacking Mode, Units, Dimensions & Position Reset (Single Column)
    -- =========================================================================
    local stackHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    stackHeader:SetPoint("TOPLEFT", cbLocked, "BOTTOMLEFT", 0, -16)
    stackHeader:SetText("Stacking Mode:")
    uiWidgets.stackHeader = stackHeader

    local function CreateStackingRadio(modeVal, label, tooltip, anchorPoint, relativeTo, relPoint, x, y)
        local radio = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        radio:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        radio.text = radio:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        radio.text:SetPoint("LEFT", radio, "RIGHT", 4, 0)
        radio.text:SetText(label)
        radio.tooltipText = tooltip
        radio:SetScript("OnClick", function()
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB.stackingMode = modeVal
            addon:UpdateLayout()
            addon:UpdateOptionsUI()
        end)
        radio:SetScript("OnEnter", function(self)
            if self.tooltipText then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        radio:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return radio
    end

    local rbVertical = CreateStackingRadio("VERTICAL", "Vertical (Default)", "Stacks speedometer directly above the Surge Forward / Vigor bar.", "TOPLEFT", stackHeader, "BOTTOMLEFT", 4, -4)
    uiWidgets.rbVertical = rbVertical

    local rbHorizontal = CreateStackingRadio("HORIZONTAL", "Horizontal", "Stacks speedometer and Vigor bar side-by-side in a compact horizontal ribbon.", "LEFT", rbVertical.text, "RIGHT", 16, 0)
    uiWidgets.rbHorizontal = rbHorizontal

    -- Unit Selection Header
    local unitHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    unitHeader:SetPoint("TOPLEFT", rbVertical, "BOTTOMLEFT", -4, -12)
    unitHeader:SetText("Speed Measurement Unit:")
    uiWidgets.unitHeader = unitHeader

    -- Radio Helper for Speed Unit
    local function CreateUnitRadio(unitVal, label, anchorPoint, relativeTo, relPoint, x, y)
        local radio = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        radio:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        radio.text = radio:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        radio.text:SetPoint("LEFT", radio, "RIGHT", 4, 0)
        radio.text:SetText(label)
        radio:SetScript("OnClick", function()
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB.unitMode = unitVal
            addon.lastSpeed = -1
            addon:ResetDisplay()
            addon:UpdateOptionsUI()
        end)
        return radio
    end

    local radioMPH = CreateUnitRadio(2, "Miles per Hour (mph)", "TOPLEFT", unitHeader, "BOTTOMLEFT", 4, -6)
    uiWidgets.radioMPH = radioMPH

    local radioYS = CreateUnitRadio(1, "Yards per Second (y/s)", "TOPLEFT", radioMPH, "BOTTOMLEFT", 0, -6)
    uiWidgets.radioYS = radioYS

    local radioKMH = CreateUnitRadio(3, "Kilometers per Hour (km/h)", "TOPLEFT", radioYS, "BOTTOMLEFT", 0, -6)
    uiWidgets.radioKMH = radioKMH

    local radioPCT = CreateUnitRadio(4, "Percentage (%)", "TOPLEFT", radioKMH, "BOTTOMLEFT", 0, -6)
    uiWidgets.radioPCT = radioPCT

    -- Sliders (Anchored below unit radios)
    local sliderWidth = CreateSettingSlider("barWidth", "Bar Width", "Adjust horizontal width of HUD bars in pixels.", 100, 300, 1, "TOPLEFT", radioPCT, "BOTTOMLEFT", -4, -20)
    uiWidgets.sliderWidth = sliderWidth

    local sliderHeight = CreateSettingSlider("barHeight", "Bar Height", "Adjust vertical height of HUD bars in pixels.", 14, 36, 1, "TOPLEFT", sliderWidth, "BOTTOMLEFT", 0, -24)
    uiWidgets.sliderHeight = sliderHeight

    local sliderSpacing = CreateSettingSlider("barSpacing", "Bar Spacing", "Adjust spacing between adjacent HUD bars in pixels (0 - 50 px).", 0, 50, 1, "TOPLEFT", sliderHeight, "BOTTOMLEFT", 0, -24)
    uiWidgets.sliderSpacing = sliderSpacing

    local sliderBgAlpha = CreateSettingSlider("bgAlpha", "Background Opacity", "Adjust the opacity of the dark background and depleted bar tracks (0% - 100%).", 0, 100, 1, "TOPLEFT", sliderSpacing, "BOTTOMLEFT", 0, -24, "%")
    uiWidgets.sliderBgAlpha = sliderBgAlpha

    -- Reset Position Button
    local btnResetPos = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnResetPos:SetPoint("TOPLEFT", sliderBgAlpha, "BOTTOMLEFT", 0, -20)
    btnResetPos:SetSize(160, 24)
    btnResetPos:SetText("Reset Position")
    btnResetPos:SetScript("OnClick", function()
        if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
        LazySpeedBigginsDB.point = "CENTER"
        LazySpeedBigginsDB.relativePoint = "CENTER"
        LazySpeedBigginsDB.xOfs = 0
        LazySpeedBigginsDB.yOfs = -200
        addon:RestorePosition()
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins|r: Frame position reset to center.")
    end)
    btnResetPos:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Resets HUD frame back to center screen.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnResetPos:SetScript("OnLeave", function() GameTooltip:Hide() end)
    uiWidgets.btnResetPos = btnResetPos

    -- =========================================================================
    -- Section: Trip Meter (Anchored below HUD Reset)
    -- =========================================================================
    local tripSectionLine = CreateSectionHeader(btnResetPos, -22, "Trip Meter")

    local cbOdometer = CreateSettingCheckbox("enableOdometer", "Enable Trip Meter", "Displays an independent, draggable 6-drum Trip Meter tracking distance traveled.", "TOPLEFT", tripSectionLine, "BOTTOMLEFT", 0, -10, function()
        if addon.Odometer and addon.Odometer.ApplyState then addon.Odometer:ApplyState() end
        addon:UpdateOptionsUI()
    end)
    uiWidgets.cbOdometer = cbOdometer
    cbOdometer.Text:SetFontObject("GameFontNormal")

    local cbOdometerLock = CreateSettingCheckbox("odometerLock", "Lock Trip Meter Position", "Prevents dragging the Trip Meter frame.", "TOPLEFT", cbOdometer, "BOTTOMLEFT", 20, -4)
    uiWidgets.cbOdometerLock = cbOdometerLock

    local odoStyleHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    odoStyleHeader:SetPoint("TOPLEFT", cbOdometerLock, "BOTTOMLEFT", 0, -8)
    odoStyleHeader:SetText("Trip Meter Style:")
    uiWidgets.odoStyleHeader = odoStyleHeader

    local function CreateOdoStyleRadio(themeVal, label, anchorPoint, relativeTo, relPoint, x, y)
        local rb = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        rb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        rb.Text = rb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        rb.Text:SetPoint("LEFT", rb, "RIGHT", 4, 0)
        rb.Text:SetText(label)
        rb:SetScript("OnClick", function()
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB.odometerTheme = themeVal
            addon:UpdateOptionsUI()
            if addon.Odometer and addon.Odometer.ApplyThemeAndScale then
                addon.Odometer:ApplyThemeAndScale()
            end
        end)
        return rb
    end

    local rbOdoBiggins = CreateOdoStyleRadio("biggins", "Biggins", "TOPLEFT", odoStyleHeader, "BOTTOMLEFT", 4, -4)
    uiWidgets.rbOdoBiggins = rbOdoBiggins
    local rbOdoBlizzard = CreateOdoStyleRadio("blizzard", "Blizzard", "LEFT", rbOdoBiggins.Text, "RIGHT", 16, 0)
    uiWidgets.rbOdoBlizzard = rbOdoBlizzard

    local odoUnitHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    odoUnitHeader:SetPoint("TOPLEFT", rbOdoBiggins, "BOTTOMLEFT", -4, -8)
    odoUnitHeader:SetText("Distance Unit:")
    uiWidgets.odoUnitHeader = odoUnitHeader

    local function CreateOdoUnitRadio(unitVal, label, anchorPoint, relativeTo, relPoint, x, y)
        local rb = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        rb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        rb.Text = rb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        rb.Text:SetPoint("LEFT", rb, "RIGHT", 4, 0)
        rb.Text:SetText(label)
        rb:SetScript("OnClick", function()
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            LazySpeedBigginsDB.odometerUnit = unitVal
            addon:UpdateOptionsUI()
            if addon.Odometer then
                if addon.Odometer.ApplyThemeAndScale then addon.Odometer:ApplyThemeAndScale() end
                if addon.Odometer.UpdateDisplay then addon.Odometer:UpdateDisplay(false) end
            end
        end)
        return rb
    end

    local rbOdoMI = CreateOdoUnitRadio("mi", "Miles (mi)", "TOPLEFT", odoUnitHeader, "BOTTOMLEFT", 4, -6)
    uiWidgets.rbOdoMI = rbOdoMI
    local rbOdoYD = CreateOdoUnitRadio("yd", "Yards (yd)", "TOPLEFT", rbOdoMI, "BOTTOMLEFT", 0, -6)
    uiWidgets.rbOdoYD = rbOdoYD
    local rbOdoKM = CreateOdoUnitRadio("km", "Kilometers (km)", "TOPLEFT", rbOdoYD, "BOTTOMLEFT", 0, -6)
    uiWidgets.rbOdoKM = rbOdoKM

    local sliderOdoScale = CreateSettingSlider("odometerScale", "Trip Meter Scale", "Adjust the size of the Trip Meter (60% - 160%).", 60, 160, 5, "TOPLEFT", rbOdoKM, "BOTTOMLEFT", -4, -20, "%")
    uiWidgets.sliderOdoScale = sliderOdoScale

    local btnResetOdoPos = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnResetOdoPos:SetPoint("TOPLEFT", sliderOdoScale, "BOTTOMLEFT", 0, -14)
    btnResetOdoPos:SetSize(175, 22)
    btnResetOdoPos:SetText("Reset Trip Meter Position")
    btnResetOdoPos:SetScript("OnClick", function()
        if addon.Odometer and addon.Odometer.ResetPosition then
            addon.Odometer:ResetPosition()
        end
    end)
    uiWidgets.btnResetOdoPos = btnResetOdoPos

    local odoTotalsText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    odoTotalsText:SetPoint("TOPLEFT", btnResetOdoPos, "BOTTOMLEFT", 0, -12)
    odoTotalsText:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    odoTotalsText:SetJustifyH("LEFT")
    odoTotalsText:SetWordWrap(true)
    uiWidgets.odoTotalsText = odoTotalsText

    -- Slash Command Help Note (anchored below Trip Meter controls)
    local helpNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    helpNote:SetPoint("TOP", odoTotalsText, "BOTTOM", 0, -14)
    helpNote:SetPoint("LEFT", title, "LEFT", 0, 0)
    helpNote:SetJustifyH("LEFT")
    helpNote:SetText("Type |cFFFFD100/speedb ?|r for available commands")

    outerPanel:SetScript("OnShow", function()
        addon:UpdateOptionsUI()
    end)

    -- Register with modern Settings UI as a subcategory under Biggins AddOns
    if LibBigginsSuite then
        categoryID = LibBigginsSuite:RegisterSubcategory("LazySpeedBiggins", outerPanel, "Speed")
        _G["LazySpeedBiggins_CategoryID"] = categoryID
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(outerPanel, "Speed Biggins")
        Settings.RegisterAddOnCategory(category)
        categoryID = category:GetID()
        _G["LazySpeedBiggins_CategoryID"] = categoryID
    else
        InterfaceOptions_AddCategory(outerPanel)
    end

    addon:UpdateOptionsUI()
end
