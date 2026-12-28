--[[ ==============================================================================
    Knowledge Biggins - Profession Drawer Module
    ------------------------------------------------------------------------------
    Ctrl + Left-Click drawer anchored to KnowledgeBigginsButton that scans learned
    professions (Primary 1 & 2, Cooking, Fishing Journal, Archaeology) and opens
    their profession windows via SecureActionButtonTemplate (taint-free).
============================================================================== ]]--

local addonName, addon = ...

local CreateFrame         = CreateFrame
local UIParent            = UIParent
local GameTooltip         = GameTooltip
local PlaySound           = PlaySound
local SOUNDKIT            = SOUNDKIT
local InCombatLockdown    = InCombatLockdown
local GetProfessions      = GetProfessions
local GetProfessionInfo   = GetProfessionInfo
local C_SpellBook         = C_SpellBook
local C_Spell             = C_Spell
local C_AddOns            = C_AddOns
local C_Texture           = C_Texture
local ipairs              = ipairs
local string_format       = string.format
local table_insert        = table.insert

local BTN_SIZE    = 38
local BTN_GAP     = 4
local PAD_X       = 6
local PAD_Y       = 6

local drawerFrame = nil
local profButtons = {}

local function GetSpellAtBookSlot(slotIndex)
    if not slotIndex then return nil, nil, nil end
    if C_SpellBook and C_SpellBook.GetSpellBookItemInfo then
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
        local info = C_SpellBook.GetSpellBookItemInfo(slotIndex, bank)
        if info then
            local sid = info.spellID or info.actionID
            local icon = info.iconID or (sid and C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(sid))
            return sid, info.name, icon
        end
    elseif GetSpellBookItemInfo and GetSpellBookItemName then
        local _, spellID = GetSpellBookItemInfo(slotIndex, "spell")
        local spellName = GetSpellBookItemName(slotIndex, "spell")
        local icon = GetSpellBookItemTexture and GetSpellBookItemTexture(slotIndex, "spell")
        return spellID, spellName, icon
    end
    return nil, nil, nil
end

local function ResolveProfessionSpell(slotIndex, numAbilities, spelloffset, isFishing)
    if not spelloffset then return nil, nil, nil end
    if isFishing then
        -- Fishing slot 1 casts the fishing pole; slot 2 (or spell 271990) opens Fishing Journal
        local count = numAbilities or 2
        for i = 1, count do
            local sid, sname, sicon = GetSpellAtBookSlot(spelloffset + i)
            if sid == 271990 or (sname and sname:find("Journal")) then
                return sid, sname, sicon
            end
        end
        if count >= 2 then
            return GetSpellAtBookSlot(spelloffset + 2)
        end
        local fallbackIcon = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(271990)
        return 271990, "Fishing Journal", fallbackIcon
    end
    -- Primary professions & Cooking: first ability is the profession window (not Cooking Fire)
    return GetSpellAtBookSlot(spelloffset + 1)
end

local function OpenArchaeology()
    if C_AddOns and C_AddOns.LoadAddOn then
        pcall(C_AddOns.LoadAddOn, "Blizzard_ArchaeologyUI")
    end
    if ToggleArchaeologyFrame then
        ToggleArchaeologyFrame()
    elseif ArchaeologyFrame and ShowUIPanel then
        ShowUIPanel(ArchaeologyFrame)
    end
end

local function ScanLearnedProfessions()
    local list = {}
    if not GetProfessions or not GetProfessionInfo then
        return list
    end
    local prof1, prof2, archaeology, fishing, cooking = GetProfessions()
    local slots = {
        { index = prof1,       isArch = false, isFish = false },
        { index = prof2,       isArch = false, isFish = false },
        { index = cooking,     isArch = false, isFish = false },
        { index = fishing,     isArch = false, isFish = true  },
        { index = archaeology, isArch = true,  isFish = false },
    }
    for _, slot in ipairs(slots) do
        if slot.index then
            local name, icon, skillLevel, maxSkillLevel, numAbilities, spelloffset, skillLine = GetProfessionInfo(slot.index)
            if name then
                local spellID, spellName, spellIcon
                if not slot.isArch then
                    spellID, spellName, spellIcon = ResolveProfessionSpell(slot.index, numAbilities, spelloffset, slot.isFish)
                end
                if slot.isArch or spellID or spellName then
                    table_insert(list, {
                        name          = slot.isFish and (spellName or "Fishing Journal") or name,
                        icon          = (slot.isFish and spellIcon) or icon or 134400,
                        skillLevel    = skillLevel or 0,
                        maxSkillLevel = maxSkillLevel or 0,
                        skillLine     = skillLine,
                        spellID       = spellID,
                        spellName     = spellName,
                        isArchaeology = slot.isArch,
                    })
                end
            end
        end
    end
    return list
end

local function GetOrCreateDrawerButton(index)
    if profButtons[index] then
        return profButtons[index]
    end

    local btn = CreateFrame("Button", "KnowledgeBigginsProfButton" .. index, drawerFrame, "SecureActionButtonTemplate")
    btn:SetSize(BTN_SIZE, BTN_SIZE)
    btn:RegisterForClicks("LeftButtonUp", "LeftButtonDown")

    local suite = _G["LibBigginsSuite"]
    if suite and suite.StyleActionButton then
        suite:StyleActionButton(btn)
    else
        btn.Icon = btn:CreateTexture(nil, "ARTWORK")
        btn.Icon:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
        btn.Icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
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
    end

    btn:SetScript("PostClick", function(self, _, down)
        if down then return end
        local entry = self.profEntry
        addon:HideProfessionDrawer()
        if entry and entry.isArchaeology then
            OpenArchaeology()
        end
    end)

    btn:SetScript("OnEnter", function(self)
        local entry = self.profEntry
        if not entry then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(entry.name, 1, 0.82, 0)
        if entry.maxSkillLevel and entry.maxSkillLevel > 0 then
            GameTooltip:AddLine(string_format("Skill: %d / %d", entry.skillLevel, entry.maxSkillLevel), 1, 1, 1)
        end
        GameTooltip:AddLine("|cFF00FF00Click:|r Open Profession", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    profButtons[index] = btn
    return btn
end

function addon:UpdateProfessionDrawerBackdropAlpha()
    if not drawerFrame then return end
    local alpha = (KnowledgeBigginsDB and KnowledgeBigginsDB.drawerBgAlpha ~= nil)
        and KnowledgeBigginsDB.drawerBgAlpha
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
    drawerFrame = CreateFrame("Frame", "KnowledgeBigginsProfessionDrawer", UIParent, template)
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
    addon:UpdateProfessionDrawerBackdropAlpha()

    -- Auto-close when clicking outside the drawer or main button
    drawerFrame:SetScript("OnShow", function(self)
        self:RegisterEvent("GLOBAL_MOUSE_DOWN")
    end)
    drawerFrame:SetScript("OnHide", function(self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    end)
    drawerFrame:SetScript("OnEvent", function(self, event)
        if event == "GLOBAL_MOUSE_DOWN" then
            if self:IsMouseOver() then return end
            if addon.button and addon.button:IsMouseOver() then return end
            self:Hide()
        end
    end)

    return drawerFrame
end

function addon:HideProfessionDrawer()
    if drawerFrame and drawerFrame:IsShown() then
        drawerFrame:Hide()
    end
end

function addon:RefreshProfessionDrawer()
    if not drawerFrame or not drawerFrame:IsShown() or InCombatLockdown() then return end

    local profs = ScanLearnedProfessions()
    if #profs == 0 then
        drawerFrame:Hide()
        return
    end

    for i = 1, #profButtons do
        profButtons[i]:Hide()
    end

    local db = KnowledgeBigginsDB or addon.defaults
    local isVertical = (db and db.drawerOrientation == "VERTICAL")
    local count = #profs
    local totalW, totalH
    if isVertical then
        totalW = (PAD_X * 2) + BTN_SIZE
        totalH = (PAD_Y * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
    else
        totalW = (PAD_X * 2) + (count * BTN_SIZE) + ((count - 1) * BTN_GAP)
        totalH = (PAD_Y * 2) + BTN_SIZE
    end
    drawerFrame:SetSize(totalW, totalH)
    addon:UpdateProfessionDrawerBackdropAlpha()

    for i, entry in ipairs(profs) do
        local btn = GetOrCreateDrawerButton(i)
        btn.profEntry = entry
        btn.Icon:SetTexture(entry.icon)
        if entry.isArchaeology then
            btn:SetAttribute("type", nil)
            btn:SetAttribute("spell", nil)
        else
            btn:SetAttribute("type", "spell")
            btn:SetAttribute("spell", entry.spellID or entry.spellName)
        end
        btn:ClearAllPoints()
        if isVertical then
            btn:SetPoint("TOP", drawerFrame, "TOP", 0, -PAD_Y - ((i - 1) * (BTN_SIZE + BTN_GAP)))
        else
            btn:SetPoint("LEFT", drawerFrame, "LEFT", PAD_X + ((i - 1) * (BTN_SIZE + BTN_GAP)), 0)
        end
        btn:Show()
    end

    local anchorBtn = addon.button
    if anchorBtn then
        drawerFrame:SetScale(anchorBtn:GetScale() or 1.0)
        drawerFrame:ClearAllPoints()
        local top = anchorBtn:GetTop() or 0
        local uiTop = UIParent:GetTop() or 800
        if (top + totalH + 16) > uiTop then
            drawerFrame:SetPoint("TOP", anchorBtn, "BOTTOM", 0, -6)
        else
            drawerFrame:SetPoint("BOTTOM", anchorBtn, "TOP", 0, 6)
        end
    else
        drawerFrame:SetScale(1.0)
        drawerFrame:ClearAllPoints()
        drawerFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

function addon:ToggleProfessionDrawer()
    if InCombatLockdown() then
        addon:PrintMsg("|cFFFF5555Cannot open profession drawer during combat.|r")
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

    local profs = ScanLearnedProfessions()
    if #profs == 0 then
        addon:PrintMsg("No learned professions found.")
        return
    end

    if GameTooltip and GameTooltip.Hide then
        GameTooltip:Hide()
    end
    frame:Show()
    addon:RefreshProfessionDrawer()
    if PlaySound and SOUNDKIT then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
end
