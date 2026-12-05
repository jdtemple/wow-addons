--[[ ==============================================================================
    UI Biggins - Nixie Tube Clock Module
    ------------------------------------------------------------------------------
    Replaces the stock minimap clock with a freely draggable brass and dark-iron
    4-tube Nixie clock using real glowing wire-filament digit textures.
    Hides only TimeManagerClockButton while preserving the zone label.
============================================================================== ]]--

local addonName, addon = ...
addon.NixieClock = {}
local NixieClock = addon.NixieClock

-- Cache upvalues
local _G = _G
local math = math
local date = date
local pcall = pcall
local CreateFrame = CreateFrame
local GetGameTime = GetGameTime
local GetCVarBool = GetCVarBool
local GameTooltip = GameTooltip
local UIParent = UIParent

local CHASSIS_TEX = "Interface\\AddOns\\UIBiggins\\Media\\nixie_chassis.tga"
local DIGITS_TEX  = "Interface\\AddOns\\UIBiggins\\Media\\nixie_digits.tga"

local BASE_W = 180
local BASE_H = 90

-- Normalized tube centers from 512x256 chassis
local TUBE_POS = {
    { x = 0.1904, y = 0.4375 },
    { x = 0.3701, y = 0.4375 },
    { x = 0.6270, y = 0.4375 },
    { x = 0.8057, y = 0.4375 },
}
local DIGIT_W_RATIO = 46 / 512
local DIGIT_H_RATIO = 92 / 256

local COLON_X_RATIO = 255 / 512
local COLON_Y_RATIO = 157 / 256
local COLON_W_RATIO = 12 / 512
local COLON_H_RATIO = 20 / 256

local clockFrame
local digitTextures = {}
local colonTexture
local stockClockHooked = false
local isSuppressed = false
local elapsedAccum = 0
local colonBright = true

local function SetDigitTexCoord(tex, index)
    local u0 = index / 16
    local u1 = (index + 1) / 16
    tex:SetTexCoord(u0, u1, 0, 1)
end

local function ApplyStockClockVisibility(hideStock)
    isSuppressed = hideStock and true or false
    local btn = _G.TimeManagerClockButton
    if not btn then return end

    if not stockClockHooked then
        stockClockHooked = true
        btn:HookScript("OnShow", function(self)
            if isSuppressed then
                self:Hide()
            end
        end)
    end

    if isSuppressed then
        btn:Hide()
    else
        btn:Show()
    end
end

local function GetDisplayTime()
    local useLocal = GetCVarBool and GetCVarBool("timeMgrUseLocalTime")
    local use24h   = GetCVarBool and GetCVarBool("timeMgrUseMilitaryTime")

    local hour, minute
    if useLocal then
        local t = date("*t")
        hour, minute = t.hour, t.min
    else
        hour, minute = GetGameTime()
    end

    if not use24h then
        hour = hour % 12
        if hour == 0 then
            hour = 12
        end
    end

    return hour, minute, use24h
end

function NixieClock:UpdateTime()
    if not clockFrame or not clockFrame:IsShown() then return end

    local hour, minute, use24h = GetDisplayTime()
    local h1 = math.floor(hour / 10)
    local h2 = hour % 10
    local m1 = math.floor(minute / 10)
    local m2 = minute % 10

    if not use24h and h1 == 0 then
        digitTextures[1]:SetAlpha(0)
    else
        digitTextures[1]:SetAlpha(1)
        SetDigitTexCoord(digitTextures[1], h1)
    end
    SetDigitTexCoord(digitTextures[2], h2)
    SetDigitTexCoord(digitTextures[3], m1)
    SetDigitTexCoord(digitTextures[4], m2)
end

function NixieClock:UpdateScale()
    if not clockFrame then return end
    local scalePct = (UIBigginsDB and UIBigginsDB.nixieClockScale) or addon.DB_DEFAULTS.nixieClockScale or 100
    local w = BASE_W * (scalePct / 100)
    local h = BASE_H * (scalePct / 100)
    clockFrame:SetSize(w, h)

    local dw = w * DIGIT_W_RATIO
    local dh = h * DIGIT_H_RATIO
    for i = 1, 4 do
        local tex = digitTextures[i]
        tex:SetSize(dw, dh)
        tex:ClearAllPoints()
        tex:SetPoint("CENTER", clockFrame, "TOPLEFT", w * TUBE_POS[i].x, -h * TUBE_POS[i].y)
    end

    if colonTexture then
        colonTexture:SetSize(w * COLON_W_RATIO, h * COLON_H_RATIO)
        colonTexture:ClearAllPoints()
        colonTexture:SetPoint("CENTER", clockFrame, "TOPLEFT", w * COLON_X_RATIO, -h * COLON_Y_RATIO)
    end
end

function NixieClock:RestorePosition()
    if not clockFrame then return end
    clockFrame:ClearAllPoints()
    local pos = UIBigginsDB and UIBigginsDB.nixieClockPos
    if pos and pos.point and pos.x and pos.y then
        clockFrame:SetPoint(pos.point, UIParent, pos.relativePoint or pos.point, pos.x, pos.y)
    elseif _G.MinimapCluster then
        clockFrame:SetPoint("TOP", _G.MinimapCluster, "BOTTOM", 0, -4)
    else
        clockFrame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24, -220)
    end
end

function NixieClock:ResetPosition()
    if UIBigginsDB then
        UIBigginsDB.nixieClockPos = nil
    end
    self:RestorePosition()
end

function NixieClock:CreateClockFrame()
    if clockFrame then return clockFrame end

    clockFrame = CreateFrame("Button", "UIBigginsNixieClockFrame", UIParent)
    clockFrame:SetFrameStrata("MEDIUM")
    clockFrame:SetClampedToScreen(true)
    clockFrame:SetMovable(true)
    clockFrame:EnableMouse(true)
    clockFrame:RegisterForClicks("AnyUp")
    clockFrame:RegisterForDrag("LeftButton")

    local chassis = clockFrame:CreateTexture(nil, "ARTWORK")
    chassis:SetAllPoints(clockFrame)
    chassis:SetTexture(CHASSIS_TEX)

    for i = 1, 4 do
        local tex = clockFrame:CreateTexture(nil, "OVERLAY")
        tex:SetTexture(DIGITS_TEX)
        tex:SetBlendMode("ADD")
        digitTextures[i] = tex
    end

    colonTexture = clockFrame:CreateTexture(nil, "OVERLAY")
    colonTexture:SetTexture(DIGITS_TEX)
    colonTexture:SetBlendMode("ADD")
    SetDigitTexCoord(colonTexture, 10)

    clockFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    clockFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        if not UIBigginsDB then UIBigginsDB = {} end
        UIBigginsDB.nixieClockPos = {
            point = point,
            relativePoint = relativePoint,
            x = math.floor(x + 0.5),
            y = math.floor(y + 0.5),
        }
    end)

    clockFrame:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            if _G.TimeManager_Toggle then
                pcall(_G.TimeManager_Toggle)
            elseif _G.TimeManagerClockButton and _G.TimeManagerClockButton.Click then
                pcall(_G.TimeManagerClockButton.Click, _G.TimeManagerClockButton)
            end
        end
    end)

    clockFrame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("UI Biggins - Nixie Clock", 1, 0.82, 0)
        local sh, sm = GetGameTime()
        local lt = date("*t")
        GameTooltip:AddDoubleLine("Server Time:", string.format("%02d:%02d", sh, sm), 1, 1, 1, 1, 0.65, 0.25)
        GameTooltip:AddDoubleLine("Local Time:", string.format("%02d:%02d", lt.hour, lt.min), 1, 1, 1, 0.8, 0.8, 0.8)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-Click: Open Time Manager", 0.7, 0.7, 0.7)
        GameTooltip:AddLine("Drag: Move anywhere", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)

    clockFrame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    clockFrame:SetScript("OnUpdate", function(self, elapsed)
        elapsedAccum = elapsedAccum + elapsed
        if elapsedAccum >= 1.0 then
            elapsedAccum = elapsedAccum - 1.0
            colonBright = not colonBright
            if colonTexture then
                colonTexture:SetAlpha(colonBright and 1.0 or 0.28)
            end
            NixieClock:UpdateTime()
        end
    end)

    self:UpdateScale()
    self:RestorePosition()
    return clockFrame
end

function NixieClock:ApplyState()
    local enabled = UIBigginsDB and UIBigginsDB.enableNixieClock
    if enabled then
        self:CreateClockFrame()
        self:UpdateScale()
        self:RestorePosition()
        clockFrame:Show()
        self:UpdateTime()
        ApplyStockClockVisibility(true)
    else
        if clockFrame then
            clockFrame:Hide()
        end
        ApplyStockClockVisibility(false)
    end
end

function NixieClock:Initialize()
    self:ApplyState()
end
