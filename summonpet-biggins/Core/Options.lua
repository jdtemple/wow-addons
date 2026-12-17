--[[ ==============================================================================
    SummonPet Biggins - Options & Settings Panel (Canvas Layout)
    ------------------------------------------------------------------------------
    Integrated Blizzard Settings panel providing master enable, auto-dismiss
    filters (stealth, instances, delves, m+), ground mounting, and mode selection.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame     = CreateFrame
local GameTooltip     = GameTooltip
local UIParent        = UIParent
local Settings        = Settings
local LibBigginsSuite = LibBigginsSuite
local InterfaceOptions_AddCategory = InterfaceOptions_AddCategory
local CopyTable       = CopyTable
local ipairs          = ipairs
local pairs           = pairs
local string_gmatch   = string.gmatch
local IsMounted       = IsMounted

local uiWidgets = {}
addon.uiWidgets = uiWidgets

function addon:UpdateOptionsUI()
    if not uiWidgets.panel or not SummonPetBigginsDB then return end

    local isEnabled = SummonPetBigginsDB.enabled ~= false
    local isInstActive = isEnabled and (SummonPetBigginsDB.autoDismissInstances ~= false)

    if uiWidgets.cbEnable then
        uiWidgets.cbEnable:SetChecked(isEnabled)
    end
    if uiWidgets.cbStealth then
        uiWidgets.cbStealth:SetChecked(SummonPetBigginsDB.autoDismissInStealth)
        uiWidgets.cbStealth:SetEnabled(isEnabled)
        uiWidgets.cbStealth:SetAlpha(isEnabled and 1.0 or 0.5)
    end
    if uiWidgets.cbInstances then
        uiWidgets.cbInstances:SetChecked(SummonPetBigginsDB.autoDismissInstances)
        uiWidgets.cbInstances:SetEnabled(isEnabled)
        uiWidgets.cbInstances:SetAlpha(isEnabled and 1.0 or 0.5)
    end

    local instSubs = {
        { widget = uiWidgets.cbRaid, key = "dismissRaids" },
        { widget = uiWidgets.cbMPlus, key = "dismissMPlus" },
        { widget = uiWidgets.cbDungeon, key = "dismissDungeons" },
        { widget = uiWidgets.cbDelve, key = "dismissDelves" },
    }
    for _, item in ipairs(instSubs) do
        if item.widget then
            item.widget:SetChecked(SummonPetBigginsDB[item.key])
            item.widget:SetEnabled(isInstActive)
            item.widget:SetAlpha(isInstActive and 1.0 or 0.5)
        end
    end

    if uiWidgets.cbMount then
        uiWidgets.cbMount:SetChecked(SummonPetBigginsDB.summonWhileMounted)
        uiWidgets.cbMount:SetEnabled(isEnabled)
        uiWidgets.cbMount:SetAlpha(isEnabled and 1.0 or 0.5)
    end
    if uiWidgets.cbPrint then
        uiWidgets.cbPrint:SetChecked(SummonPetBigginsDB.printStatus)
        uiWidgets.cbPrint:SetEnabled(isEnabled)
        uiWidgets.cbPrint:SetAlpha(isEnabled and 1.0 or 0.5)
    end

    local modeWidgets = { uiWidgets.modeHeader, uiWidgets.radioFav, uiWidgets.radioRand, uiWidgets.radioPin, uiWidgets.pinLabel, uiWidgets.btnPin }
    for _, w in ipairs(modeWidgets) do
        if w then
            if w.SetEnabled then w:SetEnabled(isEnabled) end
            w:SetAlpha(isEnabled and 1.0 or 0.5)
        end
    end

    if uiWidgets.radioFav then
        uiWidgets.radioFav:SetChecked(SummonPetBigginsDB.mode == "FAVORITES")
    end
    if uiWidgets.radioRand then
        uiWidgets.radioRand:SetChecked(SummonPetBigginsDB.mode == "RANDOM")
    end
    if uiWidgets.radioPin then
        uiWidgets.radioPin:SetChecked(SummonPetBigginsDB.mode == "PINNED")
    end
    if uiWidgets.pinLabel then
        local petName = SummonPetBigginsDB.pinnedPetName or "None"
        uiWidgets.pinLabel:SetText("Currently Pinned Pet: |cFF00FF00" .. petName .. "|r")
    end

    local drawerOn = SummonPetBigginsDB.drawerEnabled == true
    if uiWidgets.cbDrawerEnable then
        uiWidgets.cbDrawerEnable:SetChecked(drawerOn)
    end
    if uiWidgets.cbDrawerLock then
        uiWidgets.cbDrawerLock:SetChecked(SummonPetBigginsDB.drawerLocked == true)
        uiWidgets.cbDrawerLock:SetEnabled(drawerOn)
        uiWidgets.cbDrawerLock:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    local orient = SummonPetBigginsDB.drawerOrientation or "HORIZONTAL"
    if uiWidgets.radioOrientH then
        uiWidgets.radioOrientH:SetChecked(orient ~= "VERTICAL")
        uiWidgets.radioOrientH:SetEnabled(drawerOn)
        uiWidgets.radioOrientH:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.radioOrientV then
        uiWidgets.radioOrientV:SetChecked(orient == "VERTICAL")
        uiWidgets.radioOrientV:SetEnabled(drawerOn)
        uiWidgets.radioOrientV:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.orientLabel then
        uiWidgets.orientLabel:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.drawerAlphaSlider then
        local alphaVal = (SummonPetBigginsDB.drawerBgAlpha ~= nil) and SummonPetBigginsDB.drawerBgAlpha or (addon.defaults.drawerBgAlpha or 0.45)
        uiWidgets.drawerAlphaSlider:SetValue(alphaVal)
        uiWidgets.drawerAlphaSlider:SetEnabled(drawerOn)
        uiWidgets.drawerAlphaSlider:SetAlpha(drawerOn and 1.0 or 0.5)
        if uiWidgets.drawerAlphaValue then
            uiWidgets.drawerAlphaValue:SetText(string.format("%d%%", math.floor(alphaVal * 100 + 0.5)))
        end
    end
    if uiWidgets.alphaLabel then
        uiWidgets.alphaLabel:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.btnAddCurrent then
        uiWidgets.btnAddCurrent:SetEnabled(drawerOn)
        uiWidgets.btnAddCurrent:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.RefreshDrawerList then
        uiWidgets.RefreshDrawerList()
    end
    if addon.RefreshDrawer then
        addon:RefreshDrawer()
    end
end

local function ResetAllToDefaults()
    if not SummonPetBigginsDB then SummonPetBigginsDB = {} end
    for varName, defVal in pairs(addon.defaults) do
        SummonPetBigginsDB[varName] = (type(defVal) == "table") and CopyTable(defVal) or defVal
    end
    addon:UpdateOptionsUI()
    if addon.UpdateDrawerButton then
        addon:UpdateDrawerButton()
    end
    if SummonPetBigginsDB.enabled then
        addon:Summon()
    else
        addon:Dismiss()
    end
    addon:PrintMsg("All options have been reset to default.")
end

-- Register Modern Blizzard Settings Panel (Canvas Layout)
function addon:RegisterOptions()
    local outerPanel = CreateFrame("Frame", "SummonPetBigginsOptionsPanel", UIParent)
    outerPanel.name = "SummonPet Biggins"
    local panel = (LibBigginsSuite and LibBigginsSuite.CreateScrollContainer)
        and LibBigginsSuite:CreateScrollContainer(outerPanel, "SummonPetBigginsScrollFrame", 600, 860, 0, "SummonPetBigginsScrollChild")
        or outerPanel
    uiWidgets.panel = panel
    uiWidgets.outerPanel = outerPanel

    -- Title (Blizzard Gold)
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100SummonPet Biggins|r")

    -- Suite Logo Texture (Top Right)
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    local logoSize = (LibBigginsSuite and LibBigginsSuite.LOGO_SIZE) or 64
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture("Interface\\AddOns\\SummonPetBiggins\\logo.jpg")

    -- Subtitle / Description
    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    desc:SetPoint("RIGHT", logo, "LEFT", -20)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText("Ultra-lightweight, event-driven companion pet summoner.")

    -- Top-Right "Defaults" Button
    local btnDefaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnDefaults:SetPoint("TOPRIGHT", logo, "BOTTOMRIGHT", 0, -8)
    btnDefaults:SetSize(math.max(logoSize, 110), 22)
    btnDefaults:SetText("Defaults")
    btnDefaults:SetScript("OnClick", function()
        ResetAllToDefaults()
    end)
    btnDefaults:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Restore default settings for SummonPet Biggins.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnDefaults:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Helper to create and bind checkboxes
    local function CreateSettingCheckbox(key, label, tooltip, anchorPoint, relativeTo, relPoint, x, y, onClickCallback)
        local cb = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        cb.Text:SetText(label)
        cb.Text:SetFontObject("GameFontHighlight")
        cb.tooltipText = tooltip
        local currentVal = (SummonPetBigginsDB and SummonPetBigginsDB[key] ~= nil) and SummonPetBigginsDB[key] or addon.defaults[key]
        cb:SetChecked(currentVal)
        cb:SetHitRectInsets(0, -320, 0, 0)
        cb:SetScript("OnClick", function(self)
            if not SummonPetBigginsDB then SummonPetBigginsDB = {} end
            SummonPetBigginsDB[key] = self:GetChecked()
            if onClickCallback then onClickCallback(self:GetChecked()) end
            addon:UpdateOptionsUI()
        end)
        cb:SetScript("OnEnter", function(self)
            if self.tooltipText then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                for line in string_gmatch(self.tooltipText, "[^\r\n]+") do
                    GameTooltip:AddLine(line, 1, 1, 1, true)
                end
                GameTooltip:Show()
            end
        end)
        cb:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        return cb
    end

    -- Master Enable Checkbox
    local cbEnable = CreateSettingCheckbox("enabled", "Enable Companion Auto-Summoning", "Enable or disable automatic companion pet summoning.", "TOPLEFT", desc, "BOTTOMLEFT", 0, -18, function(val)
        if val then addon:Summon() else addon:Dismiss() end
    end)
    uiWidgets.cbEnable = cbEnable
    cbEnable.Text:SetFontObject("GameFontNormal")

    -- Child Checkboxes (Level 1: Indented 20px)
    local cbStealth = CreateSettingCheckbox("autoDismissInStealth", "Auto-Dismiss in Stealth", "Automatically dismiss companion pet when entering stealth.", "TOPLEFT", cbEnable, "BOTTOMLEFT", 20, -6, function(val)
        if val then
            if addon:IsStealthedActive() then addon:Dismiss(1) end
        elseif not addon:IsStealthedActive() then
            addon:Summon()
        end
    end)
    uiWidgets.cbStealth = cbStealth

    local function OnInstanceSettingChange()
        if addon:ShouldDismissInCurrentInstance() then
            addon:Dismiss(1)
        else
            addon:Summon()
        end
    end

    local cbInstances = CreateSettingCheckbox("autoDismissInstances", "Auto-Dismiss in Instances", "Master toggle: Automatically dismiss pets inside instances.", "TOPLEFT", cbStealth, "BOTTOMLEFT", 0, -6, OnInstanceSettingChange)
    uiWidgets.cbInstances = cbInstances

    -- Nested Instance Checkboxes (Level 2: Indented another 20px, total 40px)
    local cbRaid = CreateSettingCheckbox("dismissRaids", "Raids", "Dismiss companion pets in Raid instances.", "TOPLEFT", cbInstances, "BOTTOMLEFT", 20, -4, OnInstanceSettingChange)
    uiWidgets.cbRaid = cbRaid

    local cbMPlus = CreateSettingCheckbox("dismissMPlus", "Mythic+ Dungeons", "Dismiss companion pets in Mythic+ dungeons.", "TOPLEFT", cbRaid, "BOTTOMLEFT", 0, -4, OnInstanceSettingChange)
    uiWidgets.cbMPlus = cbMPlus

    local cbDungeon = CreateSettingCheckbox("dismissDungeons", "Regular Dungeons", "Dismiss companion pets in Regular, Heroic, and Timewalking dungeons.", "TOPLEFT", cbMPlus, "BOTTOMLEFT", 0, -4, OnInstanceSettingChange)
    uiWidgets.cbDungeon = cbDungeon

    local cbDelve = CreateSettingCheckbox("dismissDelves", "Delves & Labyrinths", "Dismiss companion pets in Delves and Delve Labyrinths.", "TOPLEFT", cbDungeon, "BOTTOMLEFT", 0, -4, OnInstanceSettingChange)
    uiWidgets.cbDelve = cbDelve

    -- Mount Checkbox (Level 1 Indent: back to 20px)
    local cbMount = CreateSettingCheckbox("summonWhileMounted", "Summon Companion While Mounted (Ground Only)", "When enabled, companion pets will summon while mounted on the ground and run alongside you.\n|cFFFF8000Warning:|r Can sometimes disrupt stealth abilities when stealth is used immediately upon landing.", "TOPLEFT", cbDelve, "BOTTOMLEFT", -20, -8, function(val)
        if val then
            if IsMounted() then
                addon:StartMountWatcher()
                if not addon:IsMountedBlocked() then addon:Summon() end
            end
        else
            addon:StopMountWatcher()
            if IsMounted() then addon:Dismiss(1) end
        end
    end)
    uiWidgets.cbMount = cbMount

    -- Visible warning subtext directly beneath the checkbox
    local mountWarn = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    mountWarn:SetPoint("TOPLEFT", cbMount.Text, "BOTTOMLEFT", 0, -3)
    mountWarn:SetPoint("RIGHT", panel, "RIGHT", -24)
    mountWarn:SetJustifyH("LEFT")
    mountWarn:SetWordWrap(true)
    mountWarn:SetText("|cFFFF8000Warning:|r Can sometimes disrupt stealth abilities when stealth is used immediately upon landing.")
    uiWidgets.mountWarn = mountWarn

    local cbPrint = CreateSettingCheckbox("printStatus", "Show Chat Status on Toggle", "Print a chat notification whenever companion auto-summoning is toggled.", "TOPLEFT", cbMount, "BOTTOMLEFT", 0, -28)
    uiWidgets.cbPrint = cbPrint

    -- Mode Section
    local modeHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    modeHeader:SetPoint("TOPLEFT", cbPrint, "BOTTOMLEFT", 0, -16)
    modeHeader:SetText("Summon Mode:")
    uiWidgets.modeHeader = modeHeader

    -- Radio Helper
    local function CreateModeRadio(modeKey, label, anchorPoint, relativeTo, relPoint, x, y)
        local radio = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        radio:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        radio.text = radio:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        radio.text:SetPoint("LEFT", radio, "RIGHT", 4, 0)
        radio.text:SetText(label)
        radio:SetScript("OnClick", function()
            addon:SetMode(modeKey)
        end)
        return radio
    end

    local radioFav = CreateModeRadio("FAVORITES", "Random Favorite Pet (starred in Pet Journal)", "TOPLEFT", modeHeader, "BOTTOMLEFT", 6, -8)
    uiWidgets.radioFav = radioFav

    local radioRand = CreateModeRadio("RANDOM", "Completely Random Pet (any pet in collection)", "TOPLEFT", radioFav, "BOTTOMLEFT", 0, -8)
    uiWidgets.radioRand = radioRand

    local radioPin = CreateModeRadio("PINNED", "Specific Pinned Pet", "TOPLEFT", radioRand, "BOTTOMLEFT", 0, -8)
    uiWidgets.radioPin = radioPin

    -- Pinned Pet Display Label
    local pinLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    pinLabel:SetPoint("TOPLEFT", radioPin, "BOTTOMLEFT", 24, -8)
    uiWidgets.pinLabel = pinLabel

    -- Button: Use Currently Summoned Pet
    local btnPin = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnPin:SetPoint("TOPLEFT", pinLabel, "BOTTOMLEFT", 0, -8)
    btnPin:SetSize(220, 24)
    btnPin:SetText("Use Currently Summoned Pet")
    btnPin:SetScript("OnClick", function()
        addon:PinCurrentPet()
    end)
    btnPin:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Pins your currently summoned companion pet as your permanent choice.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnPin:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    uiWidgets.btnPin = btnPin

    -- Pinned Pets Drawer Section
    local drawerHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    drawerHeader:SetPoint("TOPLEFT", btnPin, "BOTTOMLEFT", -26, -18)
    drawerHeader:SetText("Pinned Pets Drawer:")

    local cbDrawerEnable = CreateSettingCheckbox("drawerEnabled", "Enable Pinned Pets Drawer Button", "Show a floating button that opens a compact drawer of your favorite pinned pets.", "TOPLEFT", drawerHeader, "BOTTOMLEFT", 0, -6, function()
        if addon.UpdateDrawerButton then addon:UpdateDrawerButton() end
    end)
    uiWidgets.cbDrawerEnable = cbDrawerEnable

    local cbDrawerLock = CreateSettingCheckbox("drawerLocked", "Lock Drawer Button Position", "Lock the floating Pinned Pets Drawer button so it cannot be dragged accidentally.", "TOPLEFT", cbDrawerEnable, "BOTTOMLEFT", 20, -4)
    uiWidgets.cbDrawerLock = cbDrawerLock

    local orientLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    orientLabel:SetPoint("TOPLEFT", cbDrawerLock, "BOTTOMLEFT", 4, -8)
    orientLabel:SetText("Drawer Orientation:")
    uiWidgets.orientLabel = orientLabel

    local function CreateOrientRadio(orientKey, label, anchorPoint, relativeTo, relPoint, x, y)
        local radio = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        radio:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        radio.text = radio:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        radio.text:SetPoint("LEFT", radio, "RIGHT", 4, 0)
        radio.text:SetText(label)
        radio:SetScript("OnClick", function()
            if SummonPetBigginsDB then
                SummonPetBigginsDB.drawerOrientation = orientKey
            end
            addon:UpdateOptionsUI()
            if addon.RefreshDrawer then addon:RefreshDrawer() end
        end)
        return radio
    end

    local radioOrientH = CreateOrientRadio("HORIZONTAL", "Horizontal", "LEFT", orientLabel, "RIGHT", 10, 0)
    uiWidgets.radioOrientH = radioOrientH

    local radioOrientV = CreateOrientRadio("VERTICAL", "Vertical", "LEFT", radioOrientH.text, "RIGHT", 14, 0)
    uiWidgets.radioOrientV = radioOrientV

    local alphaLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    alphaLabel:SetPoint("TOPLEFT", orientLabel, "BOTTOMLEFT", 0, -12)
    alphaLabel:SetText("Drawer Background Opacity:")
    uiWidgets.alphaLabel = alphaLabel

    local drawerAlphaValue = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    drawerAlphaValue:SetPoint("LEFT", alphaLabel, "RIGHT", 6, 0)
    uiWidgets.drawerAlphaValue = drawerAlphaValue

    local drawerAlphaSlider = CreateFrame("Slider", "SummonPetBigginsDrawerAlphaSlider", panel, "OptionsSliderTemplate")
    drawerAlphaSlider:SetPoint("TOPLEFT", alphaLabel, "BOTTOMLEFT", 0, -8)
    drawerAlphaSlider:SetWidth(200)
    drawerAlphaSlider:SetMinMaxValues(0.0, 1.0)
    drawerAlphaSlider:SetValueStep(0.05)
    drawerAlphaSlider:SetObeyStepOnDrag(true)
    if drawerAlphaSlider.Low then drawerAlphaSlider.Low:SetText("0%") end
    if drawerAlphaSlider.High then drawerAlphaSlider.High:SetText("100%") end
    if drawerAlphaSlider.Text then drawerAlphaSlider.Text:SetText("") end
    drawerAlphaSlider:SetScript("OnValueChanged", function(_, value)
        local rounded = math.floor(value * 20 + 0.5) / 20
        if SummonPetBigginsDB then
            SummonPetBigginsDB.drawerBgAlpha = rounded
        end
        drawerAlphaValue:SetText(string.format("%d%%", math.floor(rounded * 100 + 0.5)))
        if addon.UpdateDrawerBackdropAlpha then addon:UpdateDrawerBackdropAlpha() end
    end)
    uiWidgets.drawerAlphaSlider = drawerAlphaSlider

    local btnAddCurrent = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnAddCurrent:SetPoint("TOPLEFT", drawerAlphaSlider, "BOTTOMLEFT", 0, -16)
    btnAddCurrent:SetSize(160, 22)
    btnAddCurrent:SetText("Add Current Pet")
    btnAddCurrent:SetScript("OnClick", function()
        if addon.AddCurrentPetToDrawer then
            addon:AddCurrentPetToDrawer()
        end
    end)
    uiWidgets.btnAddCurrent = btnAddCurrent

    local drawerHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    drawerHint:SetPoint("LEFT", btnAddCurrent, "RIGHT", 10, 0)
    drawerHint:SetText("Or drag pets from Pet Journal onto the floating button.")

    local listContainer = CreateFrame("Frame", nil, panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    listContainer:SetPoint("TOPLEFT", btnAddCurrent, "BOTTOMLEFT", 0, -8)
    listContainer:SetSize(480, 120)
    if listContainer.SetBackdrop then
        listContainer:SetBackdrop({
            bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile     = true,
            tileSize = 16,
            edgeSize = 12,
            insets   = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        listContainer:SetBackdropColor(0.05, 0.05, 0.07, 0.7)
        listContainer:SetBackdropBorderColor(0.35, 0.35, 0.38, 0.8)
    end

    local emptyListText = listContainer:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyListText:SetPoint("CENTER", listContainer, "CENTER", 0, 0)
    emptyListText:SetText("No pets in drawer yet. Click 'Add Current Pet' or drop a pet onto the button.")

    local listRows = {}
    local function GetOrCreateListRow(idx)
        if listRows[idx] then return listRows[idx] end
        local row = CreateFrame("Frame", nil, listContainer)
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

        listRows[idx] = row
        return row
    end

    uiWidgets.RefreshDrawerList = function()
        for i = 1, #listRows do
            listRows[i]:Hide()
        end
        local pets = (SummonPetBigginsDB and SummonPetBigginsDB.drawerPets) or {}
        local count = #pets
        emptyListText:SetShown(count == 0)

        local containerH = math.max(56, (count * 26) + 12)
        listContainer:SetHeight(containerH)

        for i = 1, count do
            local entry = pets[i]
            local row = GetOrCreateListRow(i)
            local displayName = entry.name or "Unknown Pet"
            local displayIcon = entry.icon or "Interface\\AddOns\\SummonPetBiggins\\logo.jpg"
            if C_PetJournal and C_PetJournal.GetPetInfoByPetID and entry.guid then
                local _, customName, _, _, _, _, _, speciesName, icon = C_PetJournal.GetPetInfoByPetID(entry.guid)
                displayName = customName or speciesName or displayName
                displayIcon = icon or displayIcon
            end

            row.Icon:SetTexture(displayIcon)
            row.Name:SetText(displayName)
            row.BtnUp:SetEnabled(i > 1)
            row.BtnDown:SetEnabled(i < count)
            row.BtnUp:SetScript("OnClick", function()
                if addon.MoveDrawerPetTo then addon:MoveDrawerPetTo(i, i - 1) end
            end)
            row.BtnDown:SetScript("OnClick", function()
                if addon.MoveDrawerPetTo then addon:MoveDrawerPetTo(i, i + 1) end
            end)
            row.BtnRemove:SetScript("OnClick", function()
                if addon.RemovePetFromDrawer then addon:RemovePetFromDrawer(i) end
            end)

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listContainer, "TOPLEFT", 8, -6 - ((i - 1) * 26))
            row:Show()
        end
    end

    -- Keybinding Hint
    local keybindNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    keybindNote:SetPoint("TOPLEFT", listContainer, "BOTTOMLEFT", 0, -14)
    keybindNote:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    keybindNote:SetJustifyH("LEFT")
    keybindNote:SetWordWrap(true)
    keybindNote:SetText("Keybinds: Game Menu -> Options -> Keybindings -> AddOns -> SummonPet Biggins\nType |cFFFFD100/summonpetb ?|r for available commands")

    outerPanel:SetScript("OnShow", function()
        addon:UpdateOptionsUI()
    end)

    -- Register with modern Settings UI as a subcategory under Biggins AddOns
    if LibBigginsSuite then
        addon.categoryID = LibBigginsSuite:RegisterSubcategory("SummonPetBiggins", outerPanel, "SummonPet")
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(outerPanel, "SummonPet Biggins")
        Settings.RegisterAddOnCategory(category)
        addon.categoryID = category:GetID()
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(outerPanel)
    end

    addon:UpdateOptionsUI()
end

-- Open Settings Panel
function addon:OpenSettings()
    addon:UpdateOptionsUI()
    addon:PrintMsg("Options available in Esc -> Options -> AddOns -> Biggins AddOns -> SummonPet.")
end
