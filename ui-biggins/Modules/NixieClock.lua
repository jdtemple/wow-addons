--[[ ==============================================================================
    UI Biggins - Nixie Tube Clock & /played Odometer Module
    ------------------------------------------------------------------------------
    1. 4-tube Nixie clock (Time) with real glowing wire-filament digit textures,
       hiding only TimeManagerClockButton while preserving the zone label.
    2. Optional Clock Base Overlay (/played counter inside the Nixie iron plate).
    3. Optional Standalone Mechanical Odometer (/played counter in its own
       freely draggable, independently scalable brass-and-iron drum housing).
============================================================================== ]]--

local addonName, addon = ...
addon.NixieClock = {}
local NixieClock = addon.NixieClock

-- Cache upvalues
local _G = _G
local math = math
local date = date
local pcall = pcall
local string = string
local CreateFrame = CreateFrame
local GetGameTime = GetGameTime
local GetCVarBool = GetCVarBool
local GetTime = GetTime
local RequestTimePlayed = RequestTimePlayed
local GameTooltip = GameTooltip
local UIParent = UIParent
local C_Timer = C_Timer

local CHASSIS_TEX = "Interface\\AddOns\\UIBiggins\\Media\\nixie_chassis.tga"
local DIGITS_TEX  = "Interface\\AddOns\\UIBiggins\\Media\\nixie_digits.tga"
local ODO_TEX     = "Interface\\AddOns\\UIBiggins\\Media\\nixie_odometer_base.tga"
local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"

local function GetMeterFont()
    if _G.GameFontHighlight and _G.GameFontHighlight.GetFont then
        local fontPath = _G.GameFontHighlight:GetFont()
        if fontPath and fontPath ~= "" then
            return fontPath
        end
    end
    return _G.STANDARD_TEXT_FONT or FALLBACK_FONT
end

local BASE_W = 180
local BASE_H = 77

local STANDALONE_BASE_W = 240
local STANDALONE_BASE_H = 60

local BLIZZ_ODO_W = 224
local BLIZZ_ODO_H = 44
local BLIZZ_WHEEL_X = { 0.085, 0.165, 0.245, 0.325, 0.445, 0.525, 0.635, 0.715, 0.825, 0.905 }
local BLIZZ_WHEEL_W = 0.068
local BLIZZ_WHEEL_H = 0.580
local BLIZZ_SEP_X   = { 0.385, 0.580, 0.770 }

-- Normalized tube centers from shortened 512x218 visible chassis
local TUBE_POS = {
    { x = 0.1904, y = 0.3394 },
    { x = 0.3701, y = 0.3394 },
    { x = 0.6270, y = 0.3394 },
    { x = 0.8057, y = 0.3394 },
}
local DIGIT_W_RATIO = 46 / 512
local DIGIT_H_RATIO = 92 / 218

local COLON_X_RATIO = 255 / 512
local COLON_Y_RATIO = 95 / 218
local COLON_W_RATIO = 26 / 512
local COLON_H_RATIO = 52 / 218

-- Overlay wheel X positions inside the Nixie base dark-iron front panel (y = 0.8670)
local OVERLAY_WHEEL_X = { 0.205, 0.255, 0.305, 0.355, 0.455, 0.505, 0.595, 0.645, 0.735, 0.785 }
local OVERLAY_WHEEL_Y = 0.8670
local OVERLAY_WHEEL_W = 0.044
local OVERLAY_WHEEL_H = 0.1330

-- Standalone odometer wheel centers detected from 512x128 nixie_odometer_base.tga
local STANDALONE_WHEEL_X = { 0.2324, 0.2793, 0.3262, 0.3730, 0.4512, 0.4980, 0.5811, 0.6270, 0.7148, 0.7617 }
local STANDALONE_WHEEL_Y = 0.5000
local STANDALONE_WHEEL_W = 0.0410
local STANDALONE_WHEEL_H = 0.4200

local ROLL_DURATION = 0.22

local clockFrame
local digitTextures = {}
local colonTexture
local overlayBackdrop
local overlayGroup = {}
local overlaySepLabels = {}

local standaloneFrame
local standaloneBgBiggins
local standaloneBgBlizz
local standaloneSlotBgs = {}
local standaloneSepLabels = {}
local standaloneGroup = {}

local stockClockHooked = false
local isSuppressed = false
local elapsedAccum = 0
local colonBright = true

-- /played sync state
local baseTotalPlayed = nil
local syncTime = nil
local suppressNextTimePlayed = false
local chatPlayedHooked = false
local playedEventFrame
local tickerFrame

local function EnsureChatPlayedHook()
    if chatPlayedHooked or not _G.ChatFrame_DisplayTimePlayed then
        return
    end
    chatPlayedHooked = true
    local origDisplay = _G.ChatFrame_DisplayTimePlayed
    _G.ChatFrame_DisplayTimePlayed = function(self, totalTime, levelTime, ...)
        if suppressNextTimePlayed then
            return
        end
        return origDisplay(self, totalTime, levelTime, ...)
    end
end

local function RequestSilentTimePlayed()
    if not RequestTimePlayed then return end
    EnsureChatPlayedHook()
    suppressNextTimePlayed = true
    RequestTimePlayed()
end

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

local function GetCurrentTotalPlayed()
    if not baseTotalPlayed or not syncTime then
        return nil
    end
    return math.floor(baseTotalPlayed + (GetTime() - syncTime))
end

local function GetPlayedDigitsString()
    local total = GetCurrentTotalPlayed()
    if not total then return nil end

    local days = math.floor(total / 86400)
    local rem = total % 86400
    local hours = math.floor(rem / 3600)
    rem = rem % 3600
    local mins = math.floor(rem / 60)
    local secs = rem % 60

    return string.format("%04d%02d%02d%02d", days % 10000, hours, mins, secs)
end

local function CreateWheel(parent, r, g, b)
    local wheel = CreateFrame("Frame", nil, parent)
    wheel:SetClipsChildren(true)

    local curText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pcall(curText.SetFont, curText, GetMeterFont(), 12, "")
    curText:SetPoint("CENTER", wheel, "CENTER", 0, 0)
    curText:SetTextColor(r, g, b, 1)
    curText:SetShadowOffset(1, -1)
    curText:SetShadowColor(0, 0, 0, 0.9)
    curText:SetText("0")

    local nextText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pcall(nextText.SetFont, nextText, GetMeterFont(), 12, "")
    nextText:SetPoint("CENTER", wheel, "CENTER", 0, -14)
    nextText:SetTextColor(r, g, b, 1)
    nextText:SetShadowOffset(1, -1)
    nextText:SetShadowColor(0, 0, 0, 0.9)
    nextText:Hide()

    wheel.curText = curText
    wheel.nextText = nextText
    return wheel
end

local function SetWheelDigit(wheel, newChar, animate)
    if not wheel or wheel.value == newChar then
        return
    end

    if not animate or not wheel.value then
        wheel.value = newChar
        wheel.pendingValue = nil
        wheel.animating = false
        wheel.curText:SetText(newChar)
        wheel.curText:ClearAllPoints()
        wheel.curText:SetPoint("CENTER", wheel, "CENTER", 0, 0)
        wheel.nextText:Hide()
        return
    end

    if wheel.animating and wheel.pendingValue then
        wheel.value = wheel.pendingValue
        wheel.curText:SetText(wheel.value)
    end

    wheel.pendingValue = newChar
    wheel.animElapsed = 0
    wheel.animating = true
    wheel.nextText:SetText(newChar)
    wheel.nextText:Show()
end

local function UpdateGroupAnimations(group, elapsed)
    for i = 1, #group do
        local w = group[i]
        if w.animating then
            w.animElapsed = w.animElapsed + elapsed
            local t = w.animElapsed / ROLL_DURATION
            if t >= 1 then
                w.value = w.pendingValue
                w.pendingValue = nil
                w.animating = false
                w.curText:SetText(w.value)
                w.curText:ClearAllPoints()
                w.curText:SetPoint("CENTER", w, "CENTER", 0, 0)
                w.nextText:Hide()
            else
                local ease = 1 - (1 - t) * (1 - t) * (1 - t)
                local h = w.wheelH or 14
                local offset = h * ease
                w.curText:ClearAllPoints()
                w.curText:SetPoint("CENTER", w, "CENTER", 0, offset)
                w.nextText:ClearAllPoints()
                w.nextText:SetPoint("CENTER", w, "CENTER", 0, offset - h)
            end
        end
    end
end

local function ApplyStringToGroup(group, str, animate)
    if not str then return end
    for i = 1, 10 do
        SetWheelDigit(group[i], string.sub(str, i, i), animate)
    end
end

function NixieClock:UpdateOdometers(animate)
    local str = GetPlayedDigitsString()
    if not str then return end

    if clockFrame and clockFrame:IsShown() and UIBigginsDB and UIBigginsDB.enableNixieOverlay then
        ApplyStringToGroup(overlayGroup, str, animate)
    end
    if standaloneFrame and standaloneFrame:IsShown() and UIBigginsDB and UIBigginsDB.enableStandaloneOdometer then
        ApplyStringToGroup(standaloneGroup, str, animate)
    end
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
    if clockFrame then
        local scalePct = (UIBigginsDB and UIBigginsDB.nixieClockScale) or addon.DB_DEFAULTS.nixieClockScale or 100
        local mult = scalePct / 100
        local w = BASE_W * mult
        local h = BASE_H * mult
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

        -- Overlay wheels on the Nixie base dark-iron plate
        if overlayBackdrop then
            overlayBackdrop:SetSize(w * 0.7188, h * 0.1468)
            overlayBackdrop:ClearAllPoints()
            overlayBackdrop:SetPoint("CENTER", clockFrame, "TOPLEFT", w * 0.5, -h * OVERLAY_WHEEL_Y)
        end
        local ow = w * OVERLAY_WHEEL_W
        local oh = h * OVERLAY_WHEEL_H
        local oFont = math.max(7, math.floor(oh * 0.90 + 0.5))
        local fontPath = GetMeterFont()
        for i = 1, #overlayGroup do
            local wheel = overlayGroup[i]
            wheel.wheelH = oh
            wheel:SetSize(ow, oh)
            wheel:ClearAllPoints()
            wheel:SetPoint("CENTER", clockFrame, "TOPLEFT", w * OVERLAY_WHEEL_X[i], -h * OVERLAY_WHEEL_Y)
            pcall(wheel.curText.SetFont, wheel.curText, fontPath, oFont, "")
            pcall(wheel.nextText.SetFont, wheel.nextText, fontPath, oFont, "")
        end
        local sepCoords = { 0.405, 0.550, 0.690 }
        for idx, lbl in ipairs(overlaySepLabels) do
            lbl:ClearAllPoints()
            lbl:SetPoint("CENTER", clockFrame, "TOPLEFT", w * sepCoords[idx], -h * OVERLAY_WHEEL_Y)
            pcall(lbl.SetFont, lbl, fontPath, math.max(6, math.floor(oFont * 0.85 + 0.5)), "")
        end
    end

    if standaloneFrame then
        local fontPath = GetMeterFont()
        local attached = UIBigginsDB and UIBigginsDB.enableNixieClock and UIBigginsDB.enableStandaloneOdometer and UIBigginsDB.attachOdometerToClock
        local theme = (UIBigginsDB and UIBigginsDB.odometerTheme) or addon.DB_DEFAULTS.odometerTheme
        local isBiggins = (theme ~= "blizzard")
        local clockPct = (UIBigginsDB and UIBigginsDB.nixieClockScale) or addon.DB_DEFAULTS.nixieClockScale or 100
        local sw, sh
        if attached and clockFrame then
            local w = BASE_W * (clockPct / 100)
            if isBiggins then
                sw = w * 1.255
                sh = sw * 0.25
            else
                sw = w * 0.90
                sh = sw * (BLIZZ_ODO_H / BLIZZ_ODO_W)
            end
        else
            local odoPct = (UIBigginsDB and UIBigginsDB.odometerScale) or addon.DB_DEFAULTS.odometerScale or 100
            local omult = odoPct / 100
            sw = (isBiggins and STANDALONE_BASE_W or BLIZZ_ODO_W) * omult
            sh = (isBiggins and STANDALONE_BASE_H or BLIZZ_ODO_H) * omult
        end
        standaloneFrame:SetSize(sw, sh)

        if standaloneBgBiggins then
            if isBiggins then standaloneBgBiggins:Show() else standaloneBgBiggins:Hide() end
        end
        if standaloneBgBlizz then
            if isBiggins then standaloneBgBlizz:Hide() else standaloneBgBlizz:Show() end
        end

        local xs = isBiggins and STANDALONE_WHEEL_X or BLIZZ_WHEEL_X
        local wy = isBiggins and STANDALONE_WHEEL_Y or 0.5000
        local ww = sw * (isBiggins and STANDALONE_WHEEL_W or BLIZZ_WHEEL_W)
        local wh = sh * (isBiggins and STANDALONE_WHEEL_H or BLIZZ_WHEEL_H)
        local fontSize = math.max(8, math.floor(wh * 0.82 + 0.5))
        for i = 1, #standaloneGroup do
            local wheel = standaloneGroup[i]
            wheel.wheelH = wh
            wheel:SetSize(ww, wh)
            wheel:ClearAllPoints()
            wheel:SetPoint("CENTER", standaloneFrame, "TOPLEFT", sw * xs[i], -sh * wy)
            pcall(wheel.curText.SetFont, wheel.curText, fontPath, fontSize, "")
            pcall(wheel.nextText.SetFont, wheel.nextText, fontPath, fontSize, "")

            if standaloneSlotBgs[i] then
                if isBiggins then
                    standaloneSlotBgs[i]:Hide()
                else
                    standaloneSlotBgs[i]:Show()
                    standaloneSlotBgs[i]:SetSize(ww, wh)
                    standaloneSlotBgs[i]:ClearAllPoints()
                    standaloneSlotBgs[i]:SetPoint("CENTER", standaloneFrame, "TOPLEFT", sw * xs[i], -sh * wy)
                end
            end
        end

        for idx, lbl in ipairs(standaloneSepLabels) do
            if isBiggins then
                lbl:Hide()
            else
                lbl:Show()
                lbl:ClearAllPoints()
                lbl:SetPoint("CENTER", standaloneFrame, "TOPLEFT", sw * BLIZZ_SEP_X[idx], -sh * 0.5000)
                pcall(lbl.SetFont, lbl, fontPath, math.max(7, math.floor(fontSize * 0.85 + 0.5)), "")
            end
        end

        if attached then
            local ch = BASE_H * (clockPct / 100)
            local extraBottom = math.max(0, (ch * 0.734 + sh) - ch)
            clockFrame:SetClampRectInsets(0, 0, 0, -extraBottom)
            self:RestorePosition()
        elseif clockFrame then
            clockFrame:SetClampRectInsets(0, 0, 0, 0)
        end
    elseif clockFrame then
        clockFrame:SetClampRectInsets(0, 0, 0, 0)
    end
end

function NixieClock:RestorePosition()
    if clockFrame then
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

    if standaloneFrame then
        standaloneFrame:ClearAllPoints()
        local attached = UIBigginsDB and UIBigginsDB.enableNixieClock and UIBigginsDB.enableStandaloneOdometer and UIBigginsDB.attachOdometerToClock
        standaloneFrame:SetClampedToScreen(not attached)
        if attached and clockFrame then
            local clockPct = (UIBigginsDB and UIBigginsDB.nixieClockScale) or addon.DB_DEFAULTS.nixieClockScale or 100
            local ch = BASE_H * (clockPct / 100)
            standaloneFrame:SetFrameLevel(clockFrame:GetFrameLevel() + 2)
            standaloneFrame:SetPoint("TOP", clockFrame, "TOP", 0, -ch * 0.734)
        else
            standaloneFrame:SetFrameLevel(10)
            local opos = UIBigginsDB and UIBigginsDB.odometerPos
            if opos and opos.point and opos.x and opos.y then
                standaloneFrame:SetPoint(opos.point, UIParent, opos.relativePoint or opos.point, opos.x, opos.y)
            elseif clockFrame then
                standaloneFrame:SetPoint("TOP", clockFrame, "BOTTOM", 0, -6)
            else
                standaloneFrame:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
            end
        end
    end
end

function NixieClock:ResetPosition()
    if UIBigginsDB then
        UIBigginsDB.nixieClockPos = nil
    end
    self:RestorePosition()
end

function NixieClock:ResetOdometerPosition()
    if UIBigginsDB then
        UIBigginsDB.odometerPos = nil
    end
    self:RestorePosition()
end

local function ShowTooltip(anchor, titleText, isClock)
    GameTooltip:SetOwner(anchor, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(titleText, 1, 0.82, 0)
    local sh, sm = GetGameTime()
    local lt = date("*t")
    GameTooltip:AddDoubleLine("Server Time:", string.format("%02d:%02d", sh, sm), 1, 1, 1, 1, 0.65, 0.25)
    GameTooltip:AddDoubleLine("Local Time:", string.format("%02d:%02d", lt.hour, lt.min), 1, 1, 1, 0.8, 0.8, 0.8)

    local total = GetCurrentTotalPlayed()
    if total then
        local days = math.floor(total / 86400)
        local rem = total % 86400
        local hours = math.floor(rem / 3600)
        rem = rem % 3600
        local mins = math.floor(rem / 60)
        local secs = rem % 60
        GameTooltip:AddDoubleLine("Time Played:", string.format("%dd %02dh %02dm %02ds", days, hours, mins, secs), 1, 1, 1, 0.92, 0.88, 0.76)
    end

    GameTooltip:AddLine(" ")
    if isClock then
        GameTooltip:AddLine("Left-Click: Open Time Manager", 0.7, 0.7, 0.7)
    end
    GameTooltip:AddLine("Drag: Move anywhere", 0.7, 0.7, 0.7)
    GameTooltip:Show()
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
    chassis:SetTexCoord(0, 1, 0.1484, 1)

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

    -- Recessed dark-charcoal backing strip for Clock Base Overlay readability
    overlayBackdrop = clockFrame:CreateTexture(nil, "ARTWORK", nil, 2)
    overlayBackdrop:SetColorTexture(0.07, 0.075, 0.085, 0.92)

    -- Create Overlay /played wheels inside the dark-iron front plate
    for i = 1, 10 do
        overlayGroup[i] = CreateWheel(clockFrame, 0.96, 0.86, 0.66)
    end
    local seps = { "d", ":", ":" }
    for idx, ch in ipairs(seps) do
        local lbl = clockFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        pcall(lbl.SetFont, lbl, GetMeterFont(), 10, "")
        lbl:SetTextColor(0.82, 0.68, 0.42, 1)
        lbl:SetText(ch)
        overlaySepLabels[idx] = lbl
    end

    clockFrame:SetScript("OnDragStart", function(self)
        if UIBigginsDB and UIBigginsDB.lockNixieClock then return end
        self:StartMoving()
    end)

    clockFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if UIBigginsDB and UIBigginsDB.lockNixieClock then return end
        local point, _, relativePoint, x, y = self:GetPoint()
        if not UIBigginsDB then UIBigginsDB = {} end
        UIBigginsDB.nixieClockPos = {
            point = point,
            relativePoint = relativePoint,
            x = math.floor(x + 0.5),
            y = math.floor(y + 0.5),
        }
    end)

    clockFrame:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then
            if _G.TimeManager_Toggle then
                pcall(_G.TimeManager_Toggle)
            elseif _G.TimeManagerClockButton and _G.TimeManagerClockButton.Click then
                pcall(_G.TimeManagerClockButton.Click, _G.TimeManagerClockButton)
            end
        end
    end)

    clockFrame:SetScript("OnEnter", function(self)
        ShowTooltip(self, "UI Biggins - Nixie Clock", true)
    end)

    clockFrame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return clockFrame
end

function NixieClock:CreateStandaloneFrame()
    if standaloneFrame then return standaloneFrame end

    standaloneFrame = CreateFrame("Frame", "UIBigginsStandaloneOdometerFrame", UIParent)
    standaloneFrame:SetFrameStrata("MEDIUM")
    standaloneFrame:SetFrameLevel(10)
    standaloneFrame:SetToplevel(true)
    standaloneFrame:SetClampedToScreen(true)
    standaloneFrame:SetMovable(true)
    standaloneFrame:EnableMouse(true)
    standaloneFrame:RegisterForDrag("LeftButton")

    standaloneBgBiggins = standaloneFrame:CreateTexture(nil, "ARTWORK")
    standaloneBgBiggins:SetAllPoints(standaloneFrame)
    standaloneBgBiggins:SetTexture(ODO_TEX)

    standaloneBgBlizz = CreateFrame("Frame", nil, standaloneFrame, "BackdropTemplate")
    standaloneBgBlizz:SetAllPoints(standaloneFrame)
    standaloneBgBlizz:SetFrameLevel(standaloneFrame:GetFrameLevel())
    standaloneBgBlizz:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 16,
        edgeSize = 12,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    standaloneBgBlizz:SetBackdropColor(0.08, 0.08, 0.10, 0.88)
    standaloneBgBlizz:SetBackdropBorderColor(0.85, 0.68, 0.25, 1.0)

    for i = 1, 10 do
        local slotBg = standaloneBgBlizz:CreateTexture(nil, "ARTWORK")
        slotBg:SetColorTexture(0.04, 0.045, 0.055, 0.95)
        standaloneSlotBgs[i] = slotBg

        local wheel = CreateWheel(standaloneFrame, 0.92, 0.88, 0.76)
        wheel:SetFrameLevel(standaloneFrame:GetFrameLevel() + 2)
        standaloneGroup[i] = wheel
    end

    local bSeps = { "d", ":", ":" }
    for idx, ch in ipairs(bSeps) do
        local lbl = standaloneFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        pcall(lbl.SetFont, lbl, GetMeterFont(), 11, "")
        lbl:SetTextColor(0.85, 0.72, 0.45, 1)
        lbl:SetText(ch)
        standaloneSepLabels[idx] = lbl
    end

    standaloneFrame:SetScript("OnDragStart", function(self)
        local attached = UIBigginsDB and UIBigginsDB.enableNixieClock and UIBigginsDB.attachOdometerToClock
        if attached and clockFrame then
            if UIBigginsDB and UIBigginsDB.lockNixieClock then return end
            clockFrame:StartMoving()
            return
        end
        if UIBigginsDB and UIBigginsDB.lockStandaloneOdometer then return end
        self:StartMoving()
    end)

    standaloneFrame:SetScript("OnDragStop", function(self)
        local attached = UIBigginsDB and UIBigginsDB.enableNixieClock and UIBigginsDB.attachOdometerToClock
        if attached and clockFrame then
            clockFrame:StopMovingOrSizing()
            if UIBigginsDB and UIBigginsDB.lockNixieClock then return end
            local point, _, relativePoint, x, y = clockFrame:GetPoint()
            if not UIBigginsDB then UIBigginsDB = {} end
            UIBigginsDB.nixieClockPos = {
                point = point,
                relativePoint = relativePoint,
                x = math.floor(x + 0.5),
                y = math.floor(y + 0.5),
            }
            return
        end
        self:StopMovingOrSizing()
        if UIBigginsDB and UIBigginsDB.lockStandaloneOdometer then return end
        local point, _, relativePoint, x, y = self:GetPoint()
        if not UIBigginsDB then UIBigginsDB = {} end
        UIBigginsDB.odometerPos = {
            point = point,
            relativePoint = relativePoint,
            x = math.floor(x + 0.5),
            y = math.floor(y + 0.5),
        }
    end)

    standaloneFrame:SetScript("OnEnter", function(self)
        ShowTooltip(self, "UI Biggins - Playtime Counter", false)
    end)

    standaloneFrame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return standaloneFrame
end

local function EnsureTicker()
    if tickerFrame then return end
    tickerFrame = CreateFrame("Frame")
    tickerFrame:SetScript("OnUpdate", function(_, elapsed)
        if clockFrame and clockFrame:IsShown() and UIBigginsDB and UIBigginsDB.enableNixieOverlay then
            UpdateGroupAnimations(overlayGroup, elapsed)
        end
        if standaloneFrame and standaloneFrame:IsShown() and UIBigginsDB and UIBigginsDB.enableStandaloneOdometer then
            UpdateGroupAnimations(standaloneGroup, elapsed)
        end

        elapsedAccum = elapsedAccum + elapsed
        if elapsedAccum >= 1.0 then
            elapsedAccum = elapsedAccum - 1.0
            colonBright = not colonBright
            if colonTexture and clockFrame and clockFrame:IsShown() then
                colonTexture:SetAlpha(colonBright and 1.0 or 0.28)
            end
            NixieClock:UpdateTime()
            NixieClock:UpdateOdometers(true)
        end
    end)
end

function NixieClock:ApplyState()
    local showClock      = UIBigginsDB and UIBigginsDB.enableNixieClock
    local showStandalone = UIBigginsDB and UIBigginsDB.enableStandaloneOdometer
    local attached       = showClock and showStandalone and (UIBigginsDB and UIBigginsDB.attachOdometerToClock)
    local showOverlay    = showClock and (not attached) and (UIBigginsDB and UIBigginsDB.enableNixieOverlay)

    if showClock then
        self:CreateClockFrame()
        if overlayBackdrop then
            if showOverlay then overlayBackdrop:Show() else overlayBackdrop:Hide() end
        end
        for i = 1, #overlayGroup do
            if showOverlay then overlayGroup[i]:Show() else overlayGroup[i]:Hide() end
        end
        for i = 1, #overlaySepLabels do
            if showOverlay then overlaySepLabels[i]:Show() else overlaySepLabels[i]:Hide() end
        end
        clockFrame:Show()
        self:UpdateTime()
        ApplyStockClockVisibility(true)
    else
        if clockFrame then
            clockFrame:Hide()
        end
        ApplyStockClockVisibility(false)
    end

    if showStandalone then
        self:CreateStandaloneFrame()
        standaloneFrame:Show()
    elseif standaloneFrame then
        standaloneFrame:Hide()
    end

    self:UpdateScale()
    self:RestorePosition()

    if showOverlay or showStandalone then
        if not baseTotalPlayed then
            RequestSilentTimePlayed()
        else
            self:UpdateOdometers(false)
        end
    end

    EnsureTicker()
end

function NixieClock:Initialize()
    if not playedEventFrame then
        playedEventFrame = CreateFrame("Frame")
        playedEventFrame:RegisterEvent("TIME_PLAYED_MSG")
        playedEventFrame:SetScript("OnEvent", function(_, event, totalTime)
            if event == "TIME_PLAYED_MSG" then
                baseTotalPlayed = totalTime
                syncTime = GetTime()
                if C_Timer and C_Timer.After then
                    C_Timer.After(0, function()
                        suppressNextTimePlayed = false
                    end)
                else
                    suppressNextTimePlayed = false
                end
                NixieClock:UpdateOdometers(false)
            end
        end)
    end

    self:ApplyState()
end
