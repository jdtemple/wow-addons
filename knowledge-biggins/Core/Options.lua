--[[ ==============================================================================
    Knowledge Biggins - Options Panel (Blizzard Settings Integration)
    ------------------------------------------------------------------------------
    Canvas settings panel providing checkboxes, position controls, and visual
    interactive tray for block-listed items.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame         = CreateFrame
local GameTooltip         = GameTooltip
local UIParent            = UIParent
local pairs               = pairs
local ipairs              = ipairs
local table_insert        = table.insert
local table_sort          = table.sort
local CopyTable           = CopyTable
local GetCursorInfo       = GetCursorInfo
local ClearCursor         = ClearCursor
local PlaySound           = PlaySound
local SOUNDKIT            = SOUNDKIT
local IsShiftKeyDown      = IsShiftKeyDown
local string_format       = string.format

local C_Item              = C_Item
local C_Texture           = C_Texture

function addon:RegisterSettingsUI()
    local outerPanel = CreateFrame("Frame", "KnowledgeBigginsOptionsPanel", UIParent)
    outerPanel.name = "Knowledge"
    outerPanel:Hide()
    addon.optionsPanel = outerPanel

    local panel = LibBigginsSuite:CreateScrollContainer(outerPanel, "KnowledgeBigginsOptionsScrollFrame", 610, 710, 4)

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cFFFFD100Knowledge Biggins|r")

    -- Suite Logo Texture (Top Right)
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPRIGHT", -24, -16)
    local logoSize = (LibBigginsSuite and LibBigginsSuite.LOGO_SIZE) or 64
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture("Interface\\AddOns\\KnowledgeBiggins\\logo.jpg")

    -- Top-Right Defaults Button
    local btnDefaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnDefaults:SetPoint("TOPRIGHT", logo, "BOTTOMRIGHT", 0, -8)
    btnDefaults:SetSize(math.max(logoSize, 110), 22)
    btnDefaults:SetText("Defaults")

    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetPoint("RIGHT", btnDefaults, "LEFT", -20)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText("Automatically detects and queues profession knowledge items, openable reward pouches, housing decor, mounts, and toys out of the box with zero setup.\n\nThe Block List below lets you hide any unwanted items: hold Alt + Right-Click on the floating popup button or drop items directly into the tray below.")
    btnDefaults:SetScript("OnClick", function()
        KnowledgeBigginsDB = CopyTable(addon.defaults)
        addon.knowledgeItemCache = {}
        addon:ResetPosition()
        if panel.RefreshControls then
            panel.RefreshControls()
        end
        if panel.RefreshTrays then
            panel.RefreshTrays()
        end
        if addon.UpdateProfessionDrawerBackdropAlpha then
            addon:UpdateProfessionDrawerBackdropAlpha()
        end
        if addon.RefreshProfessionDrawer then
            addon:RefreshProfessionDrawer()
        end
        addon:UpdateKnowledgeButton()
        addon:PrintMsg("Settings reset to defaults.")
    end)
    btnDefaults:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Restore default settings for Knowledge Biggins.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnDefaults:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Helper for Checkboxes
    local function CreateSettingCheckbox(key, label, tooltip, anchorPoint, relativeTo, relPoint, x, y, callback)
        local cb = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint(anchorPoint, relativeTo, relPoint, x, y)
        cb.Text:SetText(label)
        cb.Text:SetFontObject("GameFontHighlight")
        cb.tooltipText = tooltip
        local currentVal = (KnowledgeBigginsDB and KnowledgeBigginsDB[key] ~= nil) and KnowledgeBigginsDB[key] or addon.defaults[key]
        cb:SetChecked(currentVal)
        cb:SetScript("OnClick", function(self)
            if not KnowledgeBigginsDB then KnowledgeBigginsDB = {} end
            KnowledgeBigginsDB[key] = self:GetChecked()
            if callback then callback(self:GetChecked()) end
            addon:UpdateKnowledgeButton()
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

    -- Master Enable Checkbox
    local cbEnable = CreateSettingCheckbox("enabled", "Enable Knowledge Biggins", "Enable or disable automatic profession knowledge detection and the floating button.", "TOPLEFT", desc, "BOTTOMLEFT", 0, -16, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Knowledge Biggins is now " .. status .. ".")
        addon:UpdateKnowledgeButton()
        if panel.RefreshControls then
            panel.RefreshControls()
        end
    end)
    cbEnable.Text:SetFontObject("GameFontNormal")

    -- Child Controls (Indented 20px under Master Enable)
    local cbAlwaysShow = CreateSettingCheckbox("alwaysShow", "Always Show Button", "Keep the button visible on screen even when you have no knowledge items in your bags.", "TOPLEFT", cbEnable, "BOTTOMLEFT", 20, -8, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Always Show Button is now " .. status .. ".")
    end)

    -- Checkbox 2: Lock Frame Position (Indented 20px)
    local cbLocked = CreateSettingCheckbox("locked", "Lock Frame Position", "Prevents moving the button. When unchecked, you can hold Shift and drag the button with Left-Click.", "TOPLEFT", cbAlwaysShow, "BOTTOMLEFT", 0, -8, function(val)
        local status = val and "|cFFFF0000Locked|r" or "|cFF00FF00Unlocked|r"
        addon:PrintMsg("Button position is now " .. status .. ".")
    end)

    -- Checkbox 3: Auto-Detect Openable Pouches & Caches (Indented 20px)
    local cbDetectOpenable = CreateSettingCheckbox("detectOpenable", "Auto-Detect Openable Pouches & Caches", "Automatically queues click-to-open pouches, bags of gold, and reward containers (<Right Click to Open>) alongside profession knowledge.", "TOPLEFT", cbLocked, "BOTTOMLEFT", 0, -8, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Openable pouches detection is now " .. status .. ".")
        addon.knowledgeItemCache = {}
        addon:UpdateKnowledgeButton()
    end)

    -- Checkbox 4: Auto-Detect Decor, Mounts & Toys (Indented 20px)
    local cbDetectCollections = CreateSettingCheckbox("detectCollections", "Auto-Detect Decor, Mounts & Toys", "Automatically queues Midnight Housing Decor (House Chest deposit), learnable Mounts, and Toys.", "TOPLEFT", cbDetectOpenable, "BOTTOMLEFT", 0, -8, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Collections detection is now " .. status .. ".")
        addon.knowledgeItemCache = {}
        addon:UpdateKnowledgeButton()
    end)

    -- Checkbox 5: Glow When Items Queued (Indented 20px)
    local cbGlow = CreateSettingCheckbox("glowWhenQueued", "Glow When Items Queued", "Displays the native action bar glow around the button whenever unconsumed items are ready in the queue.", "TOPLEFT", cbDetectCollections, "BOTTOMLEFT", 0, -8, function()
        addon:UpdateKnowledgeButton()
    end)

    -- Checkbox 6: Show Skill-Up Progress in Chat (Indented 20px)
    local cbShowSkillProgress = CreateSettingCheckbox("showSkillProgress", "Show Skill-Up Progress in Chat", "Prints a chat line showing your current skill vs. expansion cap (e.g., 45/200) whenever a profession skills up.", "TOPLEFT", cbGlow, "BOTTOMLEFT", 0, -8, function(val)
        local status = val and "|cFF00FF00Enabled|r" or "|cFFFF0000Disabled|r"
        addon:PrintMsg("Skill-Up Progress in Chat is now " .. status .. ".")
    end)

    -- Professions Drawer Orientation (Indented 20px)
    local orientLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    orientLabel:SetPoint("TOPLEFT", cbShowSkillProgress, "BOTTOMLEFT", 2, -10)
    orientLabel:SetText("Professions Drawer Orientation:")

    local rbHoriz = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    rbHoriz:SetPoint("LEFT", orientLabel, "RIGHT", 12, 0)
    rbHoriz.text = rbHoriz:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    rbHoriz.text:SetPoint("LEFT", rbHoriz, "RIGHT", 4, 0)
    rbHoriz.text:SetText("Horizontal")

    local rbVert = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    rbVert:SetPoint("LEFT", rbHoriz.text, "RIGHT", 14, 0)
    rbVert.text = rbVert:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    rbVert.text:SetPoint("LEFT", rbVert, "RIGHT", 4, 0)
    rbVert.text:SetText("Vertical")

    local function UpdateOrientationRadios(val)
        local isVert = (val == "VERTICAL")
        rbHoriz:SetChecked(not isVert)
        rbVert:SetChecked(isVert)
    end

    rbHoriz:SetScript("OnClick", function()
        if not KnowledgeBigginsDB then KnowledgeBigginsDB = {} end
        KnowledgeBigginsDB.drawerOrientation = "HORIZONTAL"
        UpdateOrientationRadios("HORIZONTAL")
        if addon.RefreshProfessionDrawer then addon:RefreshProfessionDrawer() end
    end)

    rbVert:SetScript("OnClick", function()
        if not KnowledgeBigginsDB then KnowledgeBigginsDB = {} end
        KnowledgeBigginsDB.drawerOrientation = "VERTICAL"
        UpdateOrientationRadios("VERTICAL")
        if addon.RefreshProfessionDrawer then addon:RefreshProfessionDrawer() end
    end)

    -- Professions Drawer Background Opacity (Indented 20px)
    local alphaLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    alphaLabel:SetPoint("TOPLEFT", orientLabel, "BOTTOMLEFT", 0, -12)
    alphaLabel:SetText("Drawer Background Opacity:")

    local drawerAlphaValue = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    drawerAlphaValue:SetPoint("LEFT", alphaLabel, "RIGHT", 6, 0)

    local drawerAlphaSlider = CreateFrame("Slider", "KnowledgeBigginsDrawerAlphaSlider", panel, "OptionsSliderTemplate")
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
        if not KnowledgeBigginsDB then KnowledgeBigginsDB = {} end
        KnowledgeBigginsDB.drawerBgAlpha = rounded
        drawerAlphaValue:SetText(string_format("%d%%", math.floor(rounded * 100 + 0.5)))
        if addon.UpdateProfessionDrawerBackdropAlpha then
            addon:UpdateProfessionDrawerBackdropAlpha()
        end
    end)

    -- Sort Order Dropdown (Indented 20px)
    local sortHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    sortHeader:SetPoint("TOPLEFT", drawerAlphaSlider, "BOTTOMLEFT", -2, -16)
    sortHeader:SetText("Item Sort Order:")

    local sortChoices = {
        { id = "category", name = "Category" },
        { id = "loot",     name = "Loot Order" },
        { id = "name",     name = "Name" },
        { id = "quality",  name = "Quality" },
    }

    local sortDropdown = CreateFrame("DropdownButton", "KnowledgeBigginsSortDropdown", panel, "WowStyle1DropdownTemplate")
    sortDropdown:SetPoint("TOPLEFT", sortHeader, "BOTTOMLEFT", 0, -6)
    sortDropdown:SetSize(160, 24)

    local sortDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    sortDesc:SetPoint("LEFT", sortDropdown, "RIGHT", 10, 0)
    sortDesc:SetText("(Identical items stay grouped until fully consumed)")

    local function UpdateSortDropdownVisual(choiceId)
        local curId = choiceId or (KnowledgeBigginsDB and KnowledgeBigginsDB.sortOrder) or "name"
        local displayName = "Name"
        for _, c in ipairs(sortChoices) do
            if c.id == curId then
                displayName = c.name
                break
            end
        end
        if sortDropdown.SetDefaultText then
            sortDropdown:SetDefaultText(displayName)
        end
        if sortDropdown.SetText then
            sortDropdown:SetText(displayName)
        end
    end
    panel.UpdateSortDropdownVisual = UpdateSortDropdownVisual

    if sortDropdown.SetupMenu then
        sortDropdown:SetupMenu(function(btn, rootDescription)
            rootDescription:SetTag("KNOWLEDGEBIGGINS_SORT_DROPDOWN")
            for _, c in ipairs(sortChoices) do
                local isSelected = function()
                    local cur = (KnowledgeBigginsDB and KnowledgeBigginsDB.sortOrder) or "name"
                    return cur == c.id
                end
                local setSelected = function()
                    local db = KnowledgeBigginsDB or addon.defaults
                    db.sortOrder = c.id
                    UpdateSortDropdownVisual(c.id)
                    addon:UpdateKnowledgeButton()
                end
                rootDescription:CreateRadio(c.name, isSelected, setSelected)
            end
        end)
    end

    -- --------------------------------------------------------------------------
    -- Pickup Sound Settings (Indented 20px)
    -- --------------------------------------------------------------------------
    local soundHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    soundHeader:SetPoint("TOPLEFT", sortDropdown, "BOTTOMLEFT", 0, -14)
    soundHeader:SetText("Pickup Sound:")

    local soundChoices = addon.PICKUP_SOUNDS or {
        { id = "none", name = "None (Muted)" },
    }
    local channelChoices = {
        { id = "SFX",      name = "SFX" },
        { id = "Master",   name = "Master" },
        { id = "Dialog",   name = "Dialog" },
        { id = "Ambience", name = "Ambience" },
    }

    local soundDropdown = CreateFrame("DropdownButton", "KnowledgeBigginsSoundDropdown", panel, "WowStyle1DropdownTemplate")
    soundDropdown:SetPoint("TOPLEFT", soundHeader, "BOTTOMLEFT", 0, -6)
    soundDropdown:SetSize(180, 24)

    local function UpdateSoundDropdownVisual(choiceId)
        local curId = choiceId or (KnowledgeBigginsDB and KnowledgeBigginsDB.pickupSound) or addon.defaults.pickupSound or "wow_levelup"
        local displayName = "None (Muted)"
        for _, c in ipairs(soundChoices) do
            if c.id == curId then
                displayName = c.name
                break
            end
        end
        if soundDropdown.SetDefaultText then soundDropdown:SetDefaultText(displayName) end
        if soundDropdown.SetText then soundDropdown:SetText(displayName) end
    end
    panel.UpdateSoundDropdownVisual = UpdateSoundDropdownVisual

    if soundDropdown.SetupMenu then
        soundDropdown:SetupMenu(function(btn, rootDescription)
            rootDescription:SetTag("KNOWLEDGEBIGGINS_SOUND_DROPDOWN")
            for _, c in ipairs(soundChoices) do
                local isSelected = function()
                    local cur = (KnowledgeBigginsDB and KnowledgeBigginsDB.pickupSound) or addon.defaults.pickupSound or "wow_levelup"
                    return cur == c.id
                end
                local setSelected = function()
                    local db = KnowledgeBigginsDB or addon.defaults
                    db.pickupSound = c.id
                    UpdateSoundDropdownVisual(c.id)
                end
                rootDescription:CreateRadio(c.name, isSelected, setSelected)
            end
        end)
    end

    local btnTestSound = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnTestSound:SetPoint("LEFT", soundDropdown, "RIGHT", 8, 0)
    btnTestSound:SetSize(80, 24)
    btnTestSound:SetText("Play Test")
    btnTestSound:SetScript("OnClick", function()
        if addon.PlayPickupSound then
            addon:PlayPickupSound()
        end
    end)
    btnTestSound:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Preview the currently selected pickup sound.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnTestSound:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local channelDropdown = CreateFrame("DropdownButton", "KnowledgeBigginsChannelDropdown", panel, "WowStyle1DropdownTemplate")
    channelDropdown:SetPoint("LEFT", btnTestSound, "RIGHT", 8, 0)
    channelDropdown:SetSize(110, 24)

    local function UpdateChannelDropdownVisual(choiceId)
        local curId = choiceId or (KnowledgeBigginsDB and KnowledgeBigginsDB.pickupSoundChannel) or addon.defaults.pickupSoundChannel or "SFX"
        if channelDropdown.SetDefaultText then channelDropdown:SetDefaultText(curId) end
        if channelDropdown.SetText then channelDropdown:SetText(curId) end
    end
    panel.UpdateChannelDropdownVisual = UpdateChannelDropdownVisual

    if channelDropdown.SetupMenu then
        channelDropdown:SetupMenu(function(btn, rootDescription)
            rootDescription:SetTag("KNOWLEDGEBIGGINS_CHANNEL_DROPDOWN")
            for _, c in ipairs(channelChoices) do
                local isSelected = function()
                    local cur = (KnowledgeBigginsDB and KnowledgeBigginsDB.pickupSoundChannel) or addon.defaults.pickupSoundChannel or "SFX"
                    return cur == c.id
                end
                local setSelected = function()
                    local db = KnowledgeBigginsDB or addon.defaults
                    db.pickupSoundChannel = c.id
                    UpdateChannelDropdownVisual(c.id)
                end
                rootDescription:CreateRadio(c.name, isSelected, setSelected)
            end
        end)
    end

    -- --------------------------------------------------------------------------
    -- Block List Management (Indented 20px under Enable)
    -- --------------------------------------------------------------------------
    local blHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    blHeader:SetPoint("TOPLEFT", soundDropdown, "BOTTOMLEFT", 0, -16)
    blHeader:SetText("Block List:")

    local blCount = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    blCount:SetPoint("TOPLEFT", blHeader, "BOTTOMLEFT", 0, -4)
    blCount:SetText("Currently blocking 0 item(s).")

    local btnManageBl = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnManageBl:SetPoint("TOPLEFT", blCount, "BOTTOMLEFT", 0, -8)
    btnManageBl:SetSize(175, 24)
    btnManageBl:SetText("Manage Block List...")
    btnManageBl:SetScript("OnClick", function()
        addon:OpenBlockListWindow()
    end)
    btnManageBl:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Open the Block List Manager window to view, search, and unblock items.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnManageBl:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local btnResetBl = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnResetBl:SetPoint("LEFT", btnManageBl, "RIGHT", 10, 0)
    btnResetBl:SetSize(125, 24)
    btnResetBl:SetText("Reset Block List")
    btnResetBl:SetScript("OnClick", function()
        local db = KnowledgeBigginsDB or addon.defaults
        db.blacklist = {}
        addon.knowledgeItemCache = {}
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        addon:PrintMsg("Block list cleared.")
        addon:UpdateKnowledgeButton()
        if panel.RefreshTrays then panel.RefreshTrays() end
        if addon.RefreshBlockListWindow then addon:RefreshBlockListWindow() end
    end)
    btnResetBl:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Clear all items from the block list.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnResetBl:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local function TryDropItemOnBlacklist()
        local cursorType, itemID, itemLink = GetCursorInfo()
        if cursorType == "item" and itemID then
            ClearCursor()
            addon:AddItemToBlacklist(itemID, itemLink)
            return true
        end
        return false
    end

    -- Drop target zone box
    local dropBox = CreateFrame("Button", nil, panel, "BackdropTemplate")
    dropBox:SetPoint("TOPLEFT", btnManageBl, "BOTTOMLEFT", 0, -10)
    dropBox:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    dropBox:SetHeight(42)
    dropBox:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    dropBox:SetBackdropColor(0.08, 0.08, 0.1, 0.75)
    dropBox:SetBackdropBorderColor(0.65, 0.65, 0.7, 0.9)

    local dropLabel = dropBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    dropLabel:SetPoint("LEFT", dropBox, "LEFT", 12, 0)
    dropLabel:SetPoint("RIGHT", dropBox, "RIGHT", -12, 0)
    dropLabel:SetJustifyH("CENTER")
    dropLabel:SetWordWrap(true)
    dropLabel:SetTextColor(0.82, 0.82, 0.85)
    dropLabel:SetText("Drag & drop items here to block, or hold Alt + Right-Click on the button")

    dropBox:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    dropBox:SetScript("OnReceiveDrag", TryDropItemOnBlacklist)
    dropBox:SetScript("OnClick", TryDropItemOnBlacklist)

    -- Help Info
    local helpText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    helpText:SetPoint("TOPLEFT", dropBox, "BOTTOMLEFT", 0, -14)
    helpText:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    helpText:SetJustifyH("LEFT")
    helpText:SetWordWrap(true)
    helpText:SetText("|cFFFFD100Positioning:|r When unlocked, hold |cFF00FF00Shift|r and drag the button with Left-Click to place it anywhere. Regular Left-Click always consumes knowledge items directly from your bags.")

    -- Reset Position Button
    local resetBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    resetBtn:SetPoint("TOPLEFT", helpText, "BOTTOMLEFT", 0, -14)
    resetBtn:SetSize(130, 24)
    resetBtn:SetText("Reset Position")
    resetBtn:SetScript("OnClick", function()
        addon:ResetPosition()
    end)
    resetBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Reset the floating button back to default center screen coordinates.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    resetBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Slash Command Help Note (Footnote at the very bottom)
    local helpNote = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    helpNote:SetPoint("TOPLEFT", resetBtn, "BOTTOMLEFT", 0, -14)
    helpNote:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    helpNote:SetJustifyH("LEFT")
    helpNote:SetWordWrap(true)
    helpNote:SetText("Type |cFFFFD100/knowledgeb ?|r for available commands")

    function panel.RefreshControls()
        local db = KnowledgeBigginsDB or addon.defaults
        local isEnabled = db.enabled ~= false
        if cbEnable then cbEnable:SetChecked(isEnabled) end
        if cbAlwaysShow then
            cbAlwaysShow:SetChecked(db.alwaysShow or false)
            cbAlwaysShow:SetEnabled(isEnabled)
            cbAlwaysShow:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if cbLocked then
            cbLocked:SetChecked(db.locked or false)
            cbLocked:SetEnabled(isEnabled)
            cbLocked:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if cbDetectOpenable then
            cbDetectOpenable:SetChecked(db.detectOpenable ~= false)
            cbDetectOpenable:SetEnabled(isEnabled)
            cbDetectOpenable:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if cbDetectCollections then
            cbDetectCollections:SetChecked(db.detectCollections ~= false)
            cbDetectCollections:SetEnabled(isEnabled)
            cbDetectCollections:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if cbGlow then
            cbGlow:SetChecked(db.glowWhenQueued ~= false)
            cbGlow:SetEnabled(isEnabled)
            cbGlow:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if cbShowSkillProgress then
            cbShowSkillProgress:SetChecked(db.showSkillProgress ~= false)
            cbShowSkillProgress:SetEnabled(isEnabled)
            cbShowSkillProgress:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if UpdateOrientationRadios then
            UpdateOrientationRadios(db.drawerOrientation or "HORIZONTAL")
        end
        if orientLabel then orientLabel:SetAlpha(isEnabled and 1.0 or 0.5) end
        if rbHoriz then
            rbHoriz:SetEnabled(isEnabled)
            rbHoriz:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if rbVert then
            rbVert:SetEnabled(isEnabled)
            rbVert:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        local bgAlpha = (db.drawerBgAlpha ~= nil) and db.drawerBgAlpha or (addon.defaults and addon.defaults.drawerBgAlpha) or 0.45
        if alphaLabel then alphaLabel:SetAlpha(isEnabled and 1.0 or 0.5) end
        if drawerAlphaValue then
            drawerAlphaValue:SetText(string_format("%d%%", math.floor(bgAlpha * 100 + 0.5)))
            drawerAlphaValue:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if drawerAlphaSlider then
            drawerAlphaSlider:SetValue(bgAlpha)
            drawerAlphaSlider:SetEnabled(isEnabled)
            drawerAlphaSlider:SetAlpha(isEnabled and 1.0 or 0.5)
        end
        if UpdateSortDropdownVisual then
            UpdateSortDropdownVisual(db.sortOrder or "name")
        end
        if UpdateSoundDropdownVisual then
            UpdateSoundDropdownVisual(db.pickupSound or addon.defaults.pickupSound)
        end
        if UpdateChannelDropdownVisual then
            UpdateChannelDropdownVisual(db.pickupSoundChannel or addon.defaults.pickupSoundChannel)
        end
        local childAlpha = isEnabled and 1.0 or 0.5
        if sortHeader then sortHeader:SetAlpha(childAlpha) end
        if sortDesc then sortDesc:SetAlpha(childAlpha) end
        if sortDropdown then
            sortDropdown:SetEnabled(isEnabled)
            sortDropdown:SetAlpha(childAlpha)
        end
        if soundHeader then soundHeader:SetAlpha(childAlpha) end
        if soundDropdown then
            soundDropdown:SetEnabled(isEnabled)
            soundDropdown:SetAlpha(childAlpha)
        end
        if btnTestSound then
            btnTestSound:SetEnabled(isEnabled)
            btnTestSound:SetAlpha(childAlpha)
        end
        if channelDropdown then
            channelDropdown:SetEnabled(isEnabled)
            channelDropdown:SetAlpha(childAlpha)
        end
        if blHeader then blHeader:SetAlpha(childAlpha) end
        if blCount then blCount:SetAlpha(childAlpha) end
        if btnManageBl then
            btnManageBl:SetEnabled(isEnabled)
            btnManageBl:SetAlpha(childAlpha)
        end
        if btnResetBl then
            btnResetBl:SetEnabled(isEnabled)
            btnResetBl:SetAlpha(childAlpha)
        end
        if dropBox then
            dropBox:EnableMouse(isEnabled)
            dropBox:SetAlpha(childAlpha)
        end
        if dropLabel then dropLabel:SetAlpha(childAlpha) end
        if helpText then helpText:SetAlpha(childAlpha) end
        if helpNote then helpNote:SetAlpha(childAlpha) end
        if resetBtn then
            resetBtn:SetEnabled(isEnabled)
            resetBtn:SetAlpha(childAlpha)
        end
    end

    function panel.RefreshTrays()
        local db = KnowledgeBigginsDB or addon.defaults
        local count = 0
        if db.blacklist then
            for _, enabled in pairs(db.blacklist) do
                if enabled then count = count + 1 end
            end
        end
        if blCount then
            blCount:SetText(string_format("Currently blocking %d item(s).", count))
        end
        if addon.RefreshBlockListWindow then
            addon:RefreshBlockListWindow()
        end
    end

    outerPanel.RefreshControls = panel.RefreshControls
    outerPanel.RefreshTrays = panel.RefreshTrays

    outerPanel:SetScript("OnShow", function()
        panel.RefreshControls()
        panel.RefreshTrays()
    end)

    -- Register subcategory with LibBigginsSuite
    if LibBigginsSuite and LibBigginsSuite.RegisterSubcategory then
        KnowledgeBiggins.categoryID = LibBigginsSuite:RegisterSubcategory("KnowledgeBiggins", outerPanel, "Knowledge")
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(outerPanel, "Knowledge")
        Settings.RegisterAddOnCategory(category)
        KnowledgeBiggins.categoryID = category:GetID()
    end
end
