--[[ ==============================================================================
    UI Biggins - Chat Frame & Edit Box Styling Module
    ------------------------------------------------------------------------------
    Author: Biggins (US-Whisperwind)
    Compatibility: World of Warcraft: Midnight & The War Within

    Strips the default bulky metallic frame from Blizzard's chat input edit box
    and wraps it in the signature Biggins Suite metallic gold border and dark
    slate backdrop, harmonizing with LazySpeed, Perf Biggins, and TellMeWhen.
============================================================================== ]]--

local addonName, addon = ...
local Chat = {}
addon.Chat = Chat

-- Cache globals
local _G               = _G
local pairs            = pairs
local select           = select
local type             = type
local math_max         = math.max
local string_find      = string.find
local CreateFrame      = CreateFrame
local hooksecurefunc   = hooksecurefunc
local NUM_CHAT_WINDOWS = NUM_CHAT_WINDOWS or 10

Chat.skinnedBoxes = {}

function Chat:SkinEditBox(editBox)
    if not editBox or editBox.__bigginsSkinned then return end
    editBox.__bigginsSkinned = true

    local name = editBox:GetName()
    local left   = _G[name and (name .. "Left")] or editBox.Left
    local right  = _G[name and (name .. "Right")] or editBox.Right
    local mid    = _G[name and (name .. "Mid")] or editBox.Mid
    local fLeft  = editBox.focusLeft or _G[name and (name .. "FocusLeft")]
    local fRight = editBox.focusRight or _G[name and (name .. "FocusRight")]
    local fMid   = editBox.focusMid or _G[name and (name .. "FocusMid")]

    -- Suppress stock metallic textures
    if left then left:SetAlpha(0) left:Hide() end
    if right then right:SetAlpha(0) right:Hide() end
    if mid then mid:SetAlpha(0) mid:Hide() end
    if fLeft then fLeft:SetAlpha(0) fLeft:Hide() end
    if fRight then fRight:SetAlpha(0) fRight:Hide() end
    if fMid then fMid:SetAlpha(0) fMid:Hide() end

    -- Scan any additional background or border regions matching chat textures
    for i = 1, editBox:GetNumRegions() do
        local reg = select(i, editBox:GetRegions())
        if reg and reg:IsObjectType("Texture") then
            local tex = reg:GetTexture()
            if type(tex) == "string" and (string_find(tex, "UI%-ChatInputBorder") or string_find(tex, "ChatInputBorder")) then
                reg:SetAlpha(0)
                reg:Hide()
            end
        end
    end

    -- Create signature Biggins Suite gold backdrop container
    local backdrop = CreateFrame("Frame", nil, editBox, "BackdropTemplate")
    backdrop:EnableMouse(false)
    backdrop:SetFrameLevel(math_max(0, editBox:GetFrameLevel() - 1))
    backdrop:SetPoint("TOPLEFT", editBox, "TOPLEFT", 0, -4)
    backdrop:SetPoint("BOTTOMRIGHT", editBox, "BOTTOMRIGHT", 0, 4)
    backdrop:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 12,
        edgeSize = 12,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    backdrop:SetBackdropColor(0.05, 0.05, 0.05, 0.85)
    backdrop:SetBackdropBorderColor(0.80, 0.70, 0.20, 1.00)
    editBox.__bigginsBackdrop = backdrop

    -- Hook focus toggle to prevent metallic glow overlays from appearing
    hooksecurefunc(editBox, "SetFocusRegionsShown", function(self, shown)
        if fLeft then fLeft:Hide() fLeft:SetAlpha(0) end
        if fRight then fRight:Hide() fRight:SetAlpha(0) end
        if fMid then fMid:Hide() fMid:SetAlpha(0) end
    end)

    self.skinnedBoxes[editBox] = true
end

function Chat:Initialize()
    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame" .. i .. "EditBox"]
        if editBox then
            self:SkinEditBox(editBox)
        end
    end

    if not self.hooksInstalled then
        self.hooksInstalled = true

        hooksecurefunc("ChatEdit_ActivateChat", function(editBox)
            if editBox then
                Chat:SkinEditBox(editBox)
            end
        end)

        if FCF_OpenTemporaryWindow then
            hooksecurefunc("FCF_OpenTemporaryWindow", function()
                for i = 11, 50 do
                    local eb = _G["ChatFrame" .. i .. "EditBox"]
                    if eb then
                        Chat:SkinEditBox(eb)
                    end
                end
            end)
        end
    end
end
