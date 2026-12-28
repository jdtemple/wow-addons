--[[ ==============================================================================
    Knowledge Biggins - Block List Manager Floating Window
    ------------------------------------------------------------------------------
    Dedicated floating window for inspecting, managing, and unblocking items.
    Features authentic Blizzard BasicFrameTemplate styling, scroll frame with
    row pooling, item link resolution, drag & drop, and ESC key dismissal.
============================================================================== ]]--

local addonName, addon = ...

-- Cache global functions
local CreateFrame              = CreateFrame
local UIParent                 = UIParent
local GameTooltip              = GameTooltip
local PlaySound                = PlaySound
local SOUNDKIT                 = SOUNDKIT
local table_insert             = table.insert
local table_sort               = table.sort
local pairs                    = pairs
local ipairs                   = ipairs
local math_max                 = math.max
local math_floor               = math.floor
local string_format            = string.format
local C_Item                   = C_Item
local C_Texture                = C_Texture
local GetCursorInfo            = GetCursorInfo
local ClearCursor              = ClearCursor
local UISpecialFrames          = UISpecialFrames

local blockListFrame = nil
local rowPool = {}

function addon:CreateBlockListWindow()
    if blockListFrame then return blockListFrame end

    local f = CreateFrame("Frame", "KnowledgeBigginsBlockListFrame", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(460, 420)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:Hide()

    -- Default position center screen or restored from DB
    local db = KnowledgeBigginsDB or addon.defaults
    f:SetPoint(db.blWindowPoint or "CENTER", UIParent, db.blWindowPoint or "CENTER", db.blWindowX or 0, db.blWindowY or 40)

    -- ESC Key Handling
    table_insert(UISpecialFrames, "KnowledgeBigginsBlockListFrame")

    -- Window Title
    if f.TitleText then
        f.TitleText:SetText("Knowledge Biggins - Blocked Items")
    end

    -- Drag Handlers with persistent coordinates
    f:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        local db = KnowledgeBigginsDB or addon.defaults
        db.blWindowPoint = point or "CENTER"
        db.blWindowX = math_floor((x or 0) + 0.5)
        db.blWindowY = math_floor((y or 40) + 0.5)
    end)

    -- Universal Drag & Drop target: Drop items anywhere on the window to block
    local function TryDropItem()
        local cursorType, itemID, itemLink = GetCursorInfo()
        if cursorType == "item" and itemID then
            ClearCursor()
            addon:AddItemToBlacklist(itemID, itemLink)
            return true
        end
        return false
    end

    f:SetScript("OnReceiveDrag", TryDropItem)
    f:SetScript("OnMouseDown", function()
        TryDropItem()
    end)

    -- ScrollFrame inside Inset
    local scrollFrame = CreateFrame("ScrollFrame", "KnowledgeBigginsBlockListScrollFrame", f, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -30)
    scrollFrame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -28, 42)
    scrollFrame:SetScript("OnReceiveDrag", TryDropItem)
    scrollFrame:SetScript("OnMouseDown", function()
        TryDropItem()
    end)

    local scrollChild = CreateFrame("Frame", "KnowledgeBigginsBlockListScrollChild", scrollFrame)
    scrollFrame:SetScrollChild(scrollChild)
    scrollChild:SetSize(420, 1)
    scrollChild:SetScript("OnReceiveDrag", TryDropItem)
    scrollChild:SetScript("OnMouseDown", function()
        TryDropItem()
    end)

    scrollFrame:SetScript("OnSizeChanged", function(self, w, h)
        if w and w > 0 then
            scrollChild:SetWidth(w)
        end
    end)

    -- Empty State Notice
    local emptyText = scrollChild:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    emptyText:SetPoint("CENTER", scrollFrame, "CENTER", 0, 0)
    emptyText:SetJustifyH("CENTER")
    emptyText:SetText("No items currently blocked.\n\n|cFF888888Drag & drop items here to block them, or hold\nAlt + Right-Click on the floating button.|r")

    -- Footer Controls
    local countText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    countText:SetPoint("BOTTOMLEFT", 16, 14)
    countText:SetText("Blocked: 0 item(s)")

    local btnClearAll = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnClearAll:SetPoint("BOTTOMRIGHT", -16, 10)
    btnClearAll:SetSize(110, 22)
    btnClearAll:SetText("Clear All")
    btnClearAll:SetScript("OnClick", function()
        local db = KnowledgeBigginsDB or addon.defaults
        db.blacklist = {}
        addon.knowledgeItemCache = {}
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        addon:PrintMsg("Cleared all blocked items.")
        addon:UpdateKnowledgeButton()
        if f.Refresh then f:Refresh() end
        if addon.optionsPanel and addon.optionsPanel.RefreshTrays then
            addon.optionsPanel.RefreshTrays()
        end
    end)
    btnClearAll:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Remove all items from the block list.", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    btnClearAll:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Row Creation Helper (Pooled)
    local function GetRow(index)
        if rowPool[index] then
            return rowPool[index]
        end

        local row = CreateFrame("Button", nil, scrollChild)
        row:SetHeight(32)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

        -- Background striping
        local bg = row:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, (index % 2 == 0) and 0.03 or 0.07)
        row.bg = bg

        -- Hover highlight
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.08)

        -- Icon button
        local iconBtn = CreateFrame("Button", nil, row)
        iconBtn:SetSize(24, 24)
        iconBtn:SetPoint("LEFT", 6, 0)

        local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
        iconTex:SetPoint("TOPLEFT", 1, -1)
        iconTex:SetPoint("BOTTOMRIGHT", -1, 1)
        row.iconTex = iconTex

        local iconBorder = iconBtn:CreateTexture(nil, "OVERLAY")
        iconBorder:SetAllPoints(iconBtn)
        if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame") then
            iconBorder:SetAtlas("UI-HUD-ActionBar-IconFrame")
        else
            iconBorder:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        end

        iconBtn:SetScript("OnEnter", function(self)
            if row.itemID then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(row.itemID)
                GameTooltip:Show()
            end
        end)
        iconBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        -- Name / Link string
        local nameText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        nameText:SetPoint("LEFT", iconBtn, "RIGHT", 8, 0)
        nameText:SetPoint("RIGHT", row, "RIGHT", -78, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetWordWrap(false)
        row.nameText = nameText

        -- Unblock button
        local unblockBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        unblockBtn:SetPoint("RIGHT", -6, 0)
        unblockBtn:SetSize(68, 20)
        unblockBtn:SetText("Unblock")
        unblockBtn:SetScript("OnClick", function()
            if row.itemID then
                GameTooltip:Hide()
                addon:RemoveItemFromBlacklist(row.itemID)
            end
        end)
        unblockBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Remove this item from the block list.", 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        unblockBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        row:SetScript("OnReceiveDrag", TryDropItem)
        row:SetScript("OnClick", function()
            TryDropItem()
        end)

        rowPool[index] = row
        return row
    end

    -- Refresh display
    function f:Refresh()
        local db = KnowledgeBigginsDB or addon.defaults
        local blItems = {}
        if db.blacklist then
            for id, enabled in pairs(db.blacklist) do
                if enabled then
                    table_insert(blItems, tonumber(id) or id)
                end
            end
        end
        table_sort(blItems)

        if #blItems == 0 then
            emptyText:Show()
            for _, r in ipairs(rowPool) do
                r:Hide()
            end
            scrollChild:SetHeight(1)
            countText:SetText("Blocked: 0 item(s)")
            return
        end

        emptyText:Hide()
        local rowHeight = 32
        local childWidth = scrollChild:GetWidth() or 420
        if childWidth < 100 then childWidth = 420 end

        for i, itemID in ipairs(blItems) do
            local row = GetRow(i)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -((i - 1) * rowHeight))
            row:SetPoint("RIGHT", scrollChild, "RIGHT", 0, 0)
            row:SetWidth(childWidth)
            row.itemID = itemID

            if C_Item and C_Item.RequestLoadItemDataByID then
                C_Item.RequestLoadItemDataByID(itemID)
            end

            local _, itemLink = C_Item.GetItemInfo(itemID)
            local icon = C_Item.GetItemIconByID(itemID) or 134400
            row.iconTex:SetTexture(icon)

            local displayName = itemLink or (C_Item.GetItemLinkByItemID and C_Item.GetItemLinkByItemID(itemID))
            if displayName then
                row.nameText:SetText(string_format("%s |cFF888888(%d)|r", displayName, itemID))
            else
                row.nameText:SetText(string_format("|cFF888888Item %d (loading...)|r", itemID))
            end

            row:Show()
        end

        for i = #blItems + 1, #rowPool do
            rowPool[i]:Hide()
        end

        scrollChild:SetHeight(math_max(#blItems * rowHeight, 1))
        countText:SetText(string_format("Blocked: %d item(s)", #blItems))
    end

    -- Event listener for asynchronous item loads
    f:SetScript("OnEvent", function(self, event, itemID)
        if event == "GET_ITEM_INFO_RECEIVED" and self:IsShown() then
            self:Refresh()
        end
    end)

    f:SetScript("OnShow", function(self)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
        self:RegisterEvent("GET_ITEM_INFO_RECEIVED")
        self:Refresh()
    end)

    f:SetScript("OnHide", function(self)
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
        self:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
    end)

    blockListFrame = f
    return blockListFrame
end

function addon:OpenBlockListWindow()
    local win = addon:CreateBlockListWindow()
    win:Show()
    win:Raise()
end

function addon:ToggleBlockListWindow()
    local win = addon:CreateBlockListWindow()
    if win:IsShown() then
        win:Hide()
    else
        win:Show()
        win:Raise()
    end
end

function addon:RefreshBlockListWindow()
    if blockListFrame and blockListFrame:IsShown() then
        blockListFrame:Refresh()
    end
end
