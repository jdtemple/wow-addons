--[[ ==============================================================================
    Angler Biggins - Options & Settings Panel (Canvas Layout)
    ------------------------------------------------------------------------------
    Integrated Blizzard Settings panel featuring master toggle, zone filters,
    dual-rod pinning controls, and live telemetry diagnostics.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame         = CreateFrame
local GameTooltip         = GameTooltip
local UIParent            = UIParent
local ipairs              = ipairs
local table_insert        = table.insert
local CopyTable           = CopyTable
local GetInventoryItemID  = GetInventoryItemID

local C_Item              = C_Item
local LibBigginsSuite     = LibBigginsSuite
local Settings            = Settings

-- UI Widget References for Dynamic Control Attenuation
local uiWidgets = {
    subControls = {},
}
addon.uiWidgets = uiWidgets

function addon:UpdateOptionsUI()
    local db = AnglerBigginsDB or addon.defaults
    local isEnabled = db.enabled == true

    if uiWidgets.cbMaster then
        uiWidgets.cbMaster:SetChecked(isEnabled)
    end

    for _, widget in ipairs(uiWidgets.subControls) do
        if widget.SetEnabled then
            widget:SetEnabled(isEnabled)
        end
        if widget.EnableMouse then
            widget:EnableMouse(isEnabled)
        end
        if widget.SetAlpha then
            widget:SetAlpha(isEnabled and 1.0 or 0.4)
        end
    end

    if uiWidgets.cbInstances  then uiWidgets.cbInstances:SetChecked(db.enableInstances) end
    if uiWidgets.cbDelves     then uiWidgets.cbDelves:SetChecked(db.enableDelves) end
    if uiWidgets.cbPvP        then uiWidgets.cbPvP:SetChecked(db.enablePvP) end
    if uiWidgets.cbQuiet      then uiWidgets.cbQuiet:SetChecked(db.quiet) end

    if uiWidgets.statusText then
        local equippedPoleID = addon:GetEquippedFishingPoleID()

        local equippedStr
        if equippedPoleID then
            local itemName, itemLink = C_Item.GetItemInfo(equippedPoleID)
            equippedStr = "|cFF00FF00" .. (itemLink or itemName or ("Item ID: " .. equippedPoleID)) .. "|r"
        else
            equippedStr = "|cFFFF5555None|r"
        end

        local inWaterStr = addon:IsPlayerInWater() and "|cFF00FF00Submerged / In Water|r" or "|cFF888888On Dry Land|r"
        local tensionStr = addon:HasSurfaceTensionBuff() and "|cFF00FF00Active|r" or "|cFF888888Inactive|r"
        local pinnedStr = db.pinnedPoleName and ("|cFF00FF00" .. db.pinnedPoleName .. "|r") or "|cFFFF5555None|r"

        uiWidgets.statusText:SetText(
            "|cFFFFD100Equipped Fishing Pole:|r " .. equippedStr .. "\n" ..
            "|cFFFFD100Pinned Main Pole:|r " .. pinnedStr .. "\n" ..
            "|cFFFFD100Current Environment:|r " .. inWaterStr .. "\n" ..
            "|cFFFFD100Surface Tension Buff:|r " .. tensionStr
        )
    end

    if uiWidgets.pinLabel then
        local poleName = db.pinnedPoleName or "None"
        local colorStr = (db.pinnedPoleID and "|cFF00FF00" or "|cFFFF5555")
        uiWidgets.pinLabel:SetText("Currently Pinned Pole: " .. colorStr .. poleName .. "|r")
    end

    if uiWidgets.btnClearPin then
        uiWidgets.btnClearPin:SetEnabled(db.pinnedPoleID ~= nil)
    end

    local drawerOn = db.drawerEnabled == true
    if uiWidgets.cbDrawerEnable then
        uiWidgets.cbDrawerEnable:SetChecked(drawerOn)
    end
    if uiWidgets.cbDrawerLock then
        uiWidgets.cbDrawerLock:SetChecked(db.drawerLocked == true)
        uiWidgets.cbDrawerLock:SetEnabled(drawerOn)
        uiWidgets.cbDrawerLock:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    local orient = db.drawerOrientation or "HORIZONTAL"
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
        local aVal = (db.drawerBgAlpha ~= nil) and db.drawerBgAlpha or (addon.defaults.drawerBgAlpha or 0.45)
        uiWidgets.drawerAlphaSlider:SetValue(aVal)
        uiWidgets.drawerAlphaSlider:SetEnabled(drawerOn)
        uiWidgets.drawerAlphaSlider:SetAlpha(drawerOn and 1.0 or 0.5)
        if uiWidgets.drawerAlphaValue then
            uiWidgets.drawerAlphaValue:SetText(string.format("%d%%", math.floor(aVal * 100 + 0.5)))
        end
    end
    if uiWidgets.alphaLabel then
        uiWidgets.alphaLabel:SetAlpha(drawerOn and 1.0 or 0.5)
    end
    if uiWidgets.RefreshToyList then
        uiWidgets.RefreshToyList()
    end
end

function addon:CreateSettingsUI()
    if self.optionsPanel then return end

    local outerPanel = CreateFrame("Frame", "AnglerBigginsOptionsPanel", UIParent)
    outerPanel.name = "Angler"
    local panel = (LibBigginsSuite and LibBigginsSuite.CreateScrollContainer)
        and LibBigginsSuite:CreateScrollContainer(outerPanel, "AnglerBigginsScrollFrame", 620, 880, 0, "AnglerBigginsScrollChild")
        or outerPanel
    self.optionsPanel = outerPanel

    -- Title
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100Angler Biggins|r")

    -- Subtitle
    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    subtitle:SetWidth(480)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetWordWrap(true)
    subtitle:SetText("Dual-rod fishing suite with one-click action bar swapping, Underlight Angler water walking, and fish form automation.")

    -- Suite Logo Texture (Top Right)
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    local logoSize = (LibBigginsSuite and LibBigginsSuite.LOGO_SIZE) or 64
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture("Interface\\AddOns\\AnglerBiggins\\logo.jpg")

    -- Master Enable Checkbox
    local cbMaster = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbMaster:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", 0, -18)
    cbMaster.Text:SetText("Enable Angler Biggins")
    cbMaster.Text:SetFontObject("GameFontNormal")
    cbMaster.tooltipText = "Master toggle for automatic Underlight Angler water walking, fish form, and breathing."
    cbMaster:SetScript("OnClick", function(btn)
        AnglerBigginsDB.enabled = btn:GetChecked()
        addon:UpdateOptionsUI()
        if AnglerBigginsDB.enabled then
            addon:EvaluateWaterState()
        end
    end)
    cbMaster:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    cbMaster:SetScript("OnLeave", function() GameTooltip:Hide() end)
    uiWidgets.cbMaster = cbMaster

    -- Defaults Button (Top Right next to logo)
    local btnDefaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnDefaults:SetPoint("TOPRIGHT", logo, "BOTTOMRIGHT", 0, -8)
    btnDefaults:SetSize(math.max(logoSize, 110), 22)
    btnDefaults:SetText("Defaults")
    btnDefaults:SetScript("OnClick", function()
        AnglerBigginsDB = CopyTable(addon.defaults)
        addon:UpdateOptionsUI()
        addon:UpdateMacro()
        if addon.UpdateDrawerButton then addon:UpdateDrawerButton() end
        addon:PrintMsg("Configuration reset to defaults.")
    end)

    -- Checkbox: Instances (Indented 20px under master)
    local cbInstances = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbInstances:SetPoint("TOPLEFT", cbMaster, "BOTTOMLEFT", 20, -6)
    cbInstances.Text:SetText("Enable in Dungeons & Raids (Mythic+ Excluded)")
    cbInstances.Text:SetFontObject("GameFontHighlight")
    cbInstances.tooltipText = "Activates Underlight Angler water buffs during standard dungeon and raid instances.\n\n|cFFFF5555Note:|r Active Mythic+ keystones enforce Blizzard equipment lockdown, so automation is permanently suppressed during timed Challenge Mode runs to prevent gear errors."
    cbInstances:SetScript("OnClick", function(btn)
        AnglerBigginsDB.enableInstances = btn:GetChecked()
    end)
    cbInstances:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    cbInstances:SetScript("OnLeave", function() GameTooltip:Hide() end)
    table_insert(uiWidgets.subControls, cbInstances)
    uiWidgets.cbInstances = cbInstances

    -- Checkbox: Delves
    local cbDelves = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbDelves:SetPoint("TOPLEFT", cbInstances, "BOTTOMLEFT", 0, -6)
    cbDelves.Text:SetText("Enable in Underwater Delves (Breath Meter Detection)")
    cbDelves.Text:SetFontObject("GameFontHighlight")
    cbDelves.tooltipText = "Maintains fish form and permanent underwater breathing throughout submerged Delves (e.g. The Sinkhole), even while walking on the sea floor."
    cbDelves:SetScript("OnClick", function(btn)
        AnglerBigginsDB.enableDelves = btn:GetChecked()
    end)
    cbDelves:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    cbDelves:SetScript("OnLeave", function() GameTooltip:Hide() end)
    table_insert(uiWidgets.subControls, cbDelves)
    uiWidgets.cbDelves = cbDelves

    -- Checkbox: PvP
    local cbPvP = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbPvP:SetPoint("TOPLEFT", cbDelves, "BOTTOMLEFT", 0, -6)
    cbPvP.Text:SetText("Enable in Battlegrounds & Arenas")
    cbPvP.Text:SetFontObject("GameFontHighlight")
    cbPvP.tooltipText = "Allows activation during rated or unrated PvP combat areas."
    cbPvP:SetScript("OnClick", function(btn)
        AnglerBigginsDB.enablePvP = btn:GetChecked()
    end)
    cbPvP:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    cbPvP:SetScript("OnLeave", function() GameTooltip:Hide() end)
    table_insert(uiWidgets.subControls, cbPvP)
    uiWidgets.cbPvP = cbPvP

    -- Checkbox: Quiet Mode
    local cbQuiet = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbQuiet:SetPoint("TOPLEFT", cbPvP, "BOTTOMLEFT", 0, -6)
    cbQuiet.Text:SetText("Quiet Mode (Suppress Chat Messages)")
    cbQuiet.Text:SetFontObject("GameFontHighlight")
    cbQuiet.tooltipText = "Prevents activation and status echoes from printing to the chat window."
    cbQuiet:SetScript("OnClick", function(btn)
        AnglerBigginsDB.quiet = btn:GetChecked()
    end)
    cbQuiet:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    cbQuiet:SetScript("OnLeave", function() GameTooltip:Hide() end)
    table_insert(uiWidgets.subControls, cbQuiet)
    uiWidgets.cbQuiet = cbQuiet

    -- Dual-Pole Swapping Section Header
    local dualHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    dualHeader:SetPoint("TOPLEFT", cbQuiet, "BOTTOMLEFT", -20, -18)
    dualHeader:SetText("Dual-Pole Swapping (Underlight / Main Pole)")

    -- Pinned Pole Status Label
    local pinLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    pinLabel:SetPoint("TOPLEFT", dualHeader, "BOTTOMLEFT", 0, -6)
    pinLabel:SetText("Currently Pinned Pole: None")
    uiWidgets.pinLabel = pinLabel

    -- Button: Pin Currently Equipped Pole
    local btnPin = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnPin:SetPoint("TOPLEFT", pinLabel, "BOTTOMLEFT", 0, -8)
    btnPin:SetSize(210, 22)
    btnPin:SetText("Pin Currently Equipped Pole")
    btnPin:SetScript("OnClick", function()
        addon:PinCurrentPole()
    end)
    uiWidgets.btnPin = btnPin

    -- Button: Clear Pinned Pole
    local btnClearPin = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnClearPin:SetPoint("LEFT", btnPin, "RIGHT", 8, 0)
    btnClearPin:SetSize(140, 22)
    btnClearPin:SetText("Clear Pinned Pole")
    btnClearPin:SetScript("OnClick", function()
        addon:ClearPinnedPole()
    end)
    uiWidgets.btnClearPin = btnClearPin

    -- Button: Put Swap Button on Cursor (Option 2)
    local btnPickup = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnPickup:SetPoint("TOPLEFT", btnPin, "BOTTOMLEFT", 0, -8)
    btnPickup:SetSize(210, 24)
    btnPickup:SetText("Put Swap Button on Cursor")
    btnPickup:SetScript("OnClick", function()
        addon:PickupActionButton()
    end)
    uiWidgets.btnPickup = btnPickup

    -- Subtext Note for Action Button
    local pickupNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    pickupNote:SetPoint("TOPLEFT", btnPickup, "BOTTOMLEFT", 0, -4)
    pickupNote:SetText("Picks up a one-click rod toggle button onto your cursor. Click any action bar slot to place it.")

    -- Status Box Frame (Inset display, anchored below pickupNote)
    local statusBox = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    statusBox:SetPoint("TOPLEFT", pickupNote, "BOTTOMLEFT", 0, -14)
    statusBox:SetSize(580, 95)
    statusBox:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true, tileSize = 16, edgeSize = 12,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    statusBox:SetBackdropColor(0, 0, 0, 0.5)
    statusBox:SetBackdropBorderColor(0.6, 0.5, 0.2, 0.8)

    local statusTitle = statusBox:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    statusTitle:SetPoint("TOPLEFT", 10, -8)
    statusTitle:SetText("Live Telemetry & Diagnostics:")

    local statusText = statusBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    statusText:SetPoint("TOPLEFT", statusTitle, "BOTTOMLEFT", 0, -4)
    statusText:SetJustifyH("LEFT")
    uiWidgets.statusText = statusText

    -- Floating Button & Favorite Toys Drawer Section
    local drawerHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    drawerHeader:SetPoint("TOPLEFT", statusBox, "BOTTOMLEFT", 0, -18)
    drawerHeader:SetText("Floating Button & Favorite Fishing Toys Drawer")

    local cbDrawerEnable = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbDrawerEnable:SetPoint("TOPLEFT", drawerHeader, "BOTTOMLEFT", 0, -6)
    cbDrawerEnable.Text:SetText("Enable Floating Button & Favorite Toys Drawer")
    cbDrawerEnable.Text:SetFontObject("GameFontHighlight")
    cbDrawerEnable:SetScript("OnClick", function(self)
        if not AnglerBigginsDB then AnglerBigginsDB = {} end
        AnglerBigginsDB.drawerEnabled = self:GetChecked()
        addon:UpdateOptionsUI()
        if addon.UpdateDrawerButton then addon:UpdateDrawerButton() end
    end)
    uiWidgets.cbDrawerEnable = cbDrawerEnable

    local cbDrawerLock = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cbDrawerLock:SetPoint("TOPLEFT", cbDrawerEnable, "BOTTOMLEFT", 20, -4)
    cbDrawerLock.Text:SetText("Lock Floating Button Position")
    cbDrawerLock.Text:SetFontObject("GameFontHighlight")
    cbDrawerLock:SetScript("OnClick", function(self)
        if not AnglerBigginsDB then AnglerBigginsDB = {} end
        AnglerBigginsDB.drawerLocked = self:GetChecked()
        addon:UpdateOptionsUI()
    end)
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
            if not AnglerBigginsDB then AnglerBigginsDB = {} end
            AnglerBigginsDB.drawerOrientation = orientKey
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

    local drawerAlphaSlider = CreateFrame("Slider", "AnglerBigginsDrawerAlphaSlider", panel, "OptionsSliderTemplate")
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
        if not AnglerBigginsDB then AnglerBigginsDB = {} end
        AnglerBigginsDB.drawerBgAlpha = rounded
        drawerAlphaValue:SetText(string.format("%d%%", math.floor(rounded * 100 + 0.5)))
        if addon.UpdateDrawerBackdropAlpha then addon:UpdateDrawerBackdropAlpha() end
    end)
    uiWidgets.drawerAlphaSlider = drawerAlphaSlider

    local toyHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    toyHint:SetPoint("TOPLEFT", drawerAlphaSlider, "BOTTOMLEFT", 0, -14)
    toyHint:SetWidth(480)
    toyHint:SetJustifyH("LEFT")
    toyHint:SetWordWrap(true)
    toyHint:SetText("Drag fishing toys from your Toy Box onto the floating button. Shift+Drag in drawer to reorder, Shift+Right-Click to remove.")

    local toyListBox = CreateFrame("Frame", nil, panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    toyListBox:SetPoint("TOPLEFT", toyHint, "BOTTOMLEFT", 0, -8)
    toyListBox:SetSize(480, 56)
    if toyListBox.SetBackdrop then
        toyListBox:SetBackdrop({
            bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile     = true,
            tileSize = 16,
            edgeSize = 12,
            insets   = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        toyListBox:SetBackdropColor(0.05, 0.05, 0.07, 0.7)
        toyListBox:SetBackdropBorderColor(0.35, 0.35, 0.38, 0.8)
    end

    local emptyToyText = toyListBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyToyText:SetPoint("CENTER", toyListBox, "CENTER", 0, 0)
    emptyToyText:SetText("No favorite toys yet. Drag a toy from the Toy Box onto the floating button.")

    local toyRows = {}
    local function GetOrCreateToyRow(idx)
        if toyRows[idx] then return toyRows[idx] end
        local row = CreateFrame("Frame", nil, toyListBox)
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

        toyRows[idx] = row
        return row
    end

    uiWidgets.RefreshToyList = function()
        for i = 1, #toyRows do
            toyRows[i]:Hide()
        end
        local toys = (AnglerBigginsDB and AnglerBigginsDB.drawerToys) or {}
        local count = #toys
        emptyToyText:SetShown(count == 0)
        toyListBox:SetHeight(math.max(56, (count * 26) + 12))

        for i = 1, count do
            local entry = toys[i]
            local row = GetOrCreateToyRow(i)
            local displayName = entry.name or ("Toy #" .. tostring(entry.itemID))
            local displayIcon = entry.icon or "Interface\\AddOns\\AnglerBiggins\\logo.jpg"
            if C_ToyBox and C_ToyBox.GetToyInfo and entry.itemID then
                local _, tName, tIcon = C_ToyBox.GetToyInfo(entry.itemID)
                displayName = tName or displayName
                displayIcon = tIcon or displayIcon
            end
            row.Icon:SetTexture(displayIcon)
            row.Name:SetText(displayName)
            row.BtnUp:SetEnabled(i > 1)
            row.BtnDown:SetEnabled(i < count)
            row.BtnUp:SetScript("OnClick", function()
                if addon.MoveDrawerToyTo then addon:MoveDrawerToyTo(i, i - 1) end
            end)
            row.BtnDown:SetScript("OnClick", function()
                if addon.MoveDrawerToyTo then addon:MoveDrawerToyTo(i, i + 1) end
            end)
            row.BtnRemove:SetScript("OnClick", function()
                if addon.RemoveToyFromDrawer then addon:RemoveToyFromDrawer(i) end
            end)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", toyListBox, "TOPLEFT", 8, -6 - ((i - 1) * 26))
            row:Show()
        end
    end

    -- Slash Command Help Note
    local helpNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    helpNote:SetPoint("TOPLEFT", toyListBox, "BOTTOMLEFT", -24, -14)
    helpNote:SetText("Type |cFFFFD100/anglerb ?|r for available commands")

    outerPanel:SetScript("OnShow", function()
        addon:UpdateOptionsUI()
    end)

    -- Register subcategory with LibBigginsSuite
    if LibBigginsSuite and LibBigginsSuite.RegisterSubcategory then
        self.categoryID = LibBigginsSuite:RegisterSubcategory("AnglerBiggins", outerPanel, "Angler")
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(outerPanel, "Angler")
        Settings.RegisterAddOnCategory(category)
        self.categoryID = category:GetID()
    end

    self:UpdateOptionsUI()
end
