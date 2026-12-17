--[[ ==============================================================================
    LibBigginsSuite-1.0 - Embedded Shared Suite Controller for Biggins AddOns
    ------------------------------------------------------------------------------
    Author: Biggins (US-Whisperwind)
    Compatibility: World of Warcraft: Midnight / The War Within (Patch 11.x - 12.x)
============================================================================== ]]--

local MAJOR, MINOR = "LibBigginsSuite-1.0", 18
local Suite = _G["LibBigginsSuite"]
if Suite and Suite.minor and Suite.minor >= MINOR then return end

Suite = Suite or {}
Suite.minor = MINOR
Suite.LOGO_SIZE = 126
_G["LibBigginsSuite"] = Suite

-- Cache upvalues
local CreateFrame = CreateFrame
local Settings    = Settings
local UIParent    = UIParent
local C_AddOns    = C_AddOns
local type        = type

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

function Suite:GetOrCreateParentCategory(addonDir)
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

    -- Installed AddOns Header
    local addonsHeader = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    addonsHeader:SetPoint("TOPLEFT", line, "BOTTOMLEFT", 0, -14)
    addonsHeader:SetJustifyH("LEFT")
    addonsHeader:SetText("Installed Suite Modules:")

    -- Dynamic rows for each addon (alphabetical, zero hardcoded versions)
    local modules = {
        {
            name  = "AnglerBiggins",
            title = "Angler Biggins",
            desc  = "Automates Underlight Angler water walking, fish form, swim speed, and underwater breathing.",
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
            desc  = "Lightweight companion pet summoner with native keybind & smart auto-dismiss.",
        },
        {
            name  = "UIBiggins",
            title = "UI Biggins",
            desc  = "Flat action bars, drop shadows, TellMeWhen skinning, and smart macro/keybind hiding.",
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
