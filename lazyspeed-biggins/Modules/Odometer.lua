--[[ ==============================================================================
    LazySpeed Biggins - Character Distance Odometer & Trip Meter
    ------------------------------------------------------------------------------
    Independent, freely draggable, lockable, and scalable 6-drum distance
    odometer (Cumulative ODO + Resettable TRIP) in Miles, Kilometers, or Yards.
    Supports two selectable themes:
      - "biggins": Weathered brass & riveted dark-iron mechanical drum housing
                   with inverted tenths wheel and textured red reset button.
      - "blizzard": Native Blizzard gold tooltip border & dark slate styling.
============================================================================== ]]--

local addonName, addon = ...
addon.Odometer = {}
local Odometer = addon.Odometer

-- Cache upvalues
local _G = _G
local math = math
local pcall = pcall
local string = string
local CreateFrame = CreateFrame
local GetUnitSpeed = GetUnitSpeed
local GetGlidingInfo = C_PlayerInfo and C_PlayerInfo.GetGlidingInfo
local GameTooltip = GameTooltip
local UIParent = UIParent
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME

local ODO_TEX_6 = "Interface\\AddOns\\LazySpeedBiggins\\Media\\odometer_biggins.tga"
local ODO_TEX_7 = "Interface\\AddOns\\LazySpeedBiggins\\Media\\odometer_biggins_7.tga"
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

local BASE_W_6 = 180
local BASE_W_7 = 201
local BASE_H   = 80

-- Cropped regions inside 512x128 TGAs
local TEX6_U0 = 112 / 512
local TEX6_U1 = 400 / 512
local TEX7_U0 = 95 / 512
local TEX7_U1 = 417 / 512

-- 6-drum normalized centers (mi / km)
local BIGGINS_WHEEL_X6 = { 0.1719, 0.2917, 0.4115, 0.5295, 0.6476, 0.7743 }
local BIGGINS_WHEEL_W6 = 0.0903
local BIGGINS_BTN_X6   = 0.8958
local BIGGINS_BTN_W6   = 0.1050

-- 7-drum normalized centers (yd)
local BIGGINS_WHEEL_X7 = { 0.1537, 0.2609, 0.3665, 0.4736, 0.5792, 0.6848, 0.7981 }
local BIGGINS_WHEEL_W7 = 0.0807
local BIGGINS_BTN_X7   = 0.9068
local BIGGINS_BTN_W7   = 0.0950

local BIGGINS_WHEEL_Y  = 0.5000
local BIGGINS_WHEEL_H  = 0.4375
local BIGGINS_BTN_Y    = 0.4922
local BIGGINS_BTN_H    = 0.2400

-- Blizzard theme drum centers (tightened spacing)
local BLIZZ_BASE_W6  = 160
local BLIZZ_BASE_W7  = 182
local BLIZZ_BASE_H   = 54
local BLIZZ_WHEEL_X6 = { 0.125, 0.245, 0.365, 0.485, 0.605, 0.738 }
local BLIZZ_WHEEL_W6 = 0.105
local BLIZZ_WHEEL_X7 = { 0.110, 0.215, 0.320, 0.425, 0.530, 0.635, 0.752 }
local BLIZZ_WHEEL_W7 = 0.093
local BLIZZ_WHEEL_Y  = 0.440
local BLIZZ_WHEEL_H  = 0.500

local ROLL_DURATION = 0.18

local odoFrame
local bgBiggins
local bgBlizzard
local blizzSlotBgs = {}
local wheels = {}
local resetBtn
local resetBlizzFrame
local resetBlizzText
local modeLabel
local pollTimer = 0
local lastDisplayedStr = nil

local function GetDB()
    return LazySpeedBigginsDB or addon.DB_DEFAULTS
end

local function GetCharDB()
    LazySpeedBigginsCharDB = LazySpeedBigginsCharDB or { totalYards = 0, tripYards = 0 }
    if LazySpeedBigginsCharDB.totalYards == nil then LazySpeedBigginsCharDB.totalYards = 0 end
    if LazySpeedBigginsCharDB.tripYards == nil then LazySpeedBigginsCharDB.tripYards = 0 end
    return LazySpeedBigginsCharDB
end

local function ConvertYards(yards, unit)
    if unit == "km" then
        return yards / (addon.YARDS_PER_KM or 1093.613)
    elseif unit == "yd" then
        return yards
    end
    return yards / (addon.YARDS_PER_MILE or 1760.0)
end

local function GetDrumCount(unit)
    return (unit == "yd") and 7 or 6
end

local function FormatDistanceDigits(yards, unit)
    local val = ConvertYards(yards or 0, unit)
    if GetDrumCount(unit) == 7 then
        local tenths = math.floor(val * 10 + 0.5) % 10000000
        return string.format("%07d", tenths)
    else
        local tenths = math.floor(val * 10 + 0.5) % 1000000
        return string.format("%06d", tenths)
    end
end

local function FormatDistanceText(yards, unit)
    local val = ConvertYards(yards or 0, unit)
    local tenths = math.floor(val * 10 + 0.5) / 10
    local s = string.format("%.1f", tenths)
    local intPart, decPart = s:match("^(%d+)(%.%d)$")
    if intPart then
        while true do
            local nextInt, k = intPart:gsub("^(%d+)(%d%d%d)", "%1,%2")
            intPart = nextInt
            if k == 0 then break end
        end
        s = intPart .. decPart
    end
    local suffix = (unit == "yd" and "yd") or (unit == "km" and "km") or "mi"
    return s .. " " .. suffix
end

function Odometer:GetFormattedTotals()
    local db = GetDB()
    local cdb = GetCharDB()
    local unit = db.odometerUnit or addon.DB_DEFAULTS.odometerUnit or "yd"
    return FormatDistanceText(cdb.totalYards, unit), FormatDistanceText(cdb.tripYards, unit), unit
end

local function SetWheelDigit(wheel, newChar, animate)
    if not wheel or wheel.value == newChar then return end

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

local function UpdateWheelAnimations(elapsed)
    for i = 1, #wheels do
        local w = wheels[i]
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
                local h = w.wheelH or 22
                local offset = h * ease
                w.curText:ClearAllPoints()
                w.curText:SetPoint("CENTER", w, "CENTER", 0, offset)
                w.nextText:ClearAllPoints()
                w.nextText:SetPoint("CENTER", w, "CENTER", 0, offset - h)
            end
        end
    end
end

function Odometer:IsTracking()
    local db = GetDB()
    return db.enableOdometer ~= false
end

function Odometer:AddDistance(speedYdsPerSec, dt)
    if not self:IsTracking() then return end
    if not speedYdsPerSec or speedYdsPerSec <= 0 or not dt or dt <= 0 or dt > 1.0 then
        return
    end
    local cdb = GetCharDB()
    local delta = speedYdsPerSec * dt
    cdb.totalYards = cdb.totalYards + delta
    cdb.tripYards  = cdb.tripYards + delta
    self:UpdateDisplay(true)
end

function Odometer:UpdateDisplay(animate)
    if not odoFrame or not odoFrame:IsShown() then return end
    local db  = GetDB()
    local cdb = GetCharDB()
    local mode = db.odometerMode or addon.DB_DEFAULTS.odometerMode
    local unit = db.odometerUnit or addon.DB_DEFAULTS.odometerUnit
    local yards = (mode == "trip") and cdb.tripYards or cdb.totalYards

    local str = FormatDistanceDigits(yards, unit)
    local numDrums = GetDrumCount(unit)
    if str ~= lastDisplayedStr then
        lastDisplayedStr = str
        for i = 1, numDrums do
            SetWheelDigit(wheels[i], string.sub(str, i, i), animate)
        end
    end

    if modeLabel then
        local modeText = (mode == "trip") and "TRIP" or "ODO"
        modeLabel:SetText(modeText .. " " .. unit)
    end
end

function Odometer:ResetTrip(resetTotal)
    local cdb = GetCharDB()
    cdb.tripYards = 0
    if LazySpeedBigginsDB then
        LazySpeedBigginsDB.odometerMode = "trip"
    end
    if resetTotal then
        cdb.totalYards = 0
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins:|r Cumulative Total & Trip Meter reset to 0.")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100Speed Biggins:|r Trip Meter reset to 0.")
    end
    lastDisplayedStr = nil
    self:UpdateDisplay(false)
end

function Odometer:ApplyThemeAndScale()
    if not odoFrame then return end
    local db = GetDB()
    local theme = db.odometerTheme or addon.DB_DEFAULTS.odometerTheme
    local unit = db.odometerUnit or addon.DB_DEFAULTS.odometerUnit
    local numDrums = GetDrumCount(unit)
    local isSeven = (numDrums == 7)
    local scalePct = db.odometerScale or addon.DB_DEFAULTS.odometerScale
    local mult = scalePct / 100
    local isBiggins = (theme ~= "blizzard")

    local baseW = isBiggins and (isSeven and BASE_W_7 or BASE_W_6) or (isSeven and BLIZZ_BASE_W7 or BLIZZ_BASE_W6)
    local baseH = isBiggins and BASE_H or BLIZZ_BASE_H
    local w = baseW * mult
    local h = baseH * mult
    odoFrame:SetSize(w, h)

    if isBiggins then
        bgBiggins:SetTexture(isSeven and ODO_TEX_7 or ODO_TEX_6)
        if isSeven then
            bgBiggins:SetTexCoord(TEX7_U0, TEX7_U1, 0, 1)
        else
            bgBiggins:SetTexCoord(TEX6_U0, TEX6_U1, 0, 1)
        end
        bgBiggins:Show()
        bgBlizzard:Hide()
        for i = 1, #blizzSlotBgs do blizzSlotBgs[i]:Hide() end
        if resetBlizzFrame then resetBlizzFrame:Hide() end
    else
        bgBiggins:Hide()
        bgBlizzard:Show()
        local fontPath = GetMeterFont()
    for i = 1, 7 do
            if blizzSlotBgs[i] then
                if i <= numDrums then blizzSlotBgs[i]:Show() else blizzSlotBgs[i]:Hide() end
            end
        end
        if resetBlizzFrame then resetBlizzFrame:Show() end
    end

    local xs = isBiggins and (isSeven and BIGGINS_WHEEL_X7 or BIGGINS_WHEEL_X6) or (isSeven and BLIZZ_WHEEL_X7 or BLIZZ_WHEEL_X6)
    local wy = isBiggins and BIGGINS_WHEEL_Y or BLIZZ_WHEEL_Y
    local ww = w * (isBiggins and (isSeven and BIGGINS_WHEEL_W7 or BIGGINS_WHEEL_W6) or (isSeven and BLIZZ_WHEEL_W7 or BLIZZ_WHEEL_W6))
    local wh = h * (isBiggins and BIGGINS_WHEEL_H or BLIZZ_WHEEL_H)
    local fontSize = math.max(9, math.floor(wh * 0.72 + 0.5))

    local fontPath = GetMeterFont()
    for i = 1, 7 do
        local wheel = wheels[i]
        if i <= numDrums then
            wheel:Show()
            wheel.wheelH = wh
            wheel:SetSize(ww, wh)
            wheel:ClearAllPoints()
            wheel:SetPoint("CENTER", odoFrame, "TOPLEFT", w * xs[i], -h * wy)

            if i == numDrums then
                wheel.curText:SetTextColor(0.12, 0.10, 0.08, 1)
                wheel.nextText:SetTextColor(0.12, 0.10, 0.08, 1)
                wheel.curText:SetShadowOffset(0, 0)
                wheel.nextText:SetShadowOffset(0, 0)
            else
                wheel.curText:SetTextColor(0.92, 0.88, 0.76, 1)
                wheel.nextText:SetTextColor(0.92, 0.88, 0.76, 1)
                wheel.curText:SetShadowOffset(1, -1)
                wheel.nextText:SetShadowOffset(1, -1)
            end

            pcall(wheel.curText.SetFont, wheel.curText, fontPath, fontSize, "")
            pcall(wheel.nextText.SetFont, wheel.nextText, fontPath, fontSize, "")

            if blizzSlotBgs[i] then
                if i == numDrums then
                    blizzSlotBgs[i]:SetColorTexture(0.90, 0.87, 0.78, 0.95)
                else
                    blizzSlotBgs[i]:SetColorTexture(0.04, 0.045, 0.055, 0.95)
                end
                blizzSlotBgs[i]:SetSize(ww, wh)
                blizzSlotBgs[i]:ClearAllPoints()
                blizzSlotBgs[i]:SetPoint("CENTER", odoFrame, "TOPLEFT", w * xs[i], -h * wy)
            end
        else
            wheel:Hide()
        end
    end

    if resetBtn then
        resetBtn:ClearAllPoints()
        if isBiggins then
            local bx = isSeven and BIGGINS_BTN_X7 or BIGGINS_BTN_X6
            local bw = isSeven and BIGGINS_BTN_W7 or BIGGINS_BTN_W6
            resetBtn:SetSize(w * bw, h * BIGGINS_BTN_H)
            resetBtn:SetPoint("CENTER", odoFrame, "TOPLEFT", w * bx, -h * BIGGINS_BTN_Y)
        else
            local bsz = h * 0.40
            resetBtn:SetSize(bsz, bsz)
            resetBtn:SetPoint("CENTER", odoFrame, "TOPLEFT", w * (isSeven and 0.890 or 0.880), -h * 0.44)
            if resetBlizzText then
                pcall(resetBlizzText.SetFont, resetBlizzText, fontPath, math.max(8, math.floor(bsz * 0.55 + 0.5)), "")
            end
        end
    end

    if modeLabel then
        if isBiggins then
            modeLabel:Hide()
        else
            modeLabel:Show()
            modeLabel:ClearAllPoints()
            local lblSize = math.max(7, math.floor(h * 0.165 + 0.5))
            pcall(modeLabel.SetFont, modeLabel, fontPath, lblSize, "")
            modeLabel:SetPoint("BOTTOMLEFT", odoFrame, "BOTTOMLEFT", 10, 5)
        end
    end
end

function Odometer:RestorePosition()
    if not odoFrame then return end
    odoFrame:ClearAllPoints()
    local db = GetDB()
    local pos = db.odometerPos
    if pos and pos.point and pos.x and pos.y then
        odoFrame:SetPoint(pos.point, UIParent, pos.relativePoint or pos.point, pos.x, pos.y)
    else
        odoFrame:SetPoint("CENTER", UIParent, "CENTER", 0, -260)
    end
end

function Odometer:ResetPosition()
    if LazySpeedBigginsDB then
        LazySpeedBigginsDB.odometerPos = nil
    end
    self:RestorePosition()
end

function Odometer:CreateFrame()
    if odoFrame then return odoFrame end

    odoFrame = CreateFrame("Button", "LazySpeedBigginsOdometerFrame", UIParent)
    odoFrame:SetFrameStrata("MEDIUM")
    odoFrame:SetFrameLevel(30)
    odoFrame:SetToplevel(true)
    odoFrame:SetClampedToScreen(true)
    odoFrame:SetMovable(true)
    odoFrame:EnableMouse(true)
    odoFrame:RegisterForClicks("AnyUp")
    odoFrame:RegisterForDrag("LeftButton")

    -- Biggins brass & iron texture
    bgBiggins = odoFrame:CreateTexture(nil, "ARTWORK")
    bgBiggins:SetAllPoints(odoFrame)
    bgBiggins:SetTexture(ODO_TEX_7)
    bgBiggins:SetTexCoord(TEX7_U0, TEX7_U1, 0, 1)

    -- Blizzard theme container (gold tooltip border + dark slate)
    bgBlizzard = CreateFrame("Frame", nil, odoFrame, "BackdropTemplate")
    bgBlizzard:SetAllPoints(odoFrame)
    bgBlizzard:SetFrameLevel(odoFrame:GetFrameLevel())
    bgBlizzard:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 16,
        edgeSize = 12,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    bgBlizzard:SetBackdropColor(0.08, 0.08, 0.10, 0.88)
    bgBlizzard:SetBackdropBorderColor(0.85, 0.68, 0.25, 1.0)

    local fontPath = GetMeterFont()
    for i = 1, 7 do
        local slotBg = bgBlizzard:CreateTexture(nil, "ARTWORK")
        slotBg:SetColorTexture(0.04, 0.045, 0.055, 0.95)
        blizzSlotBgs[i] = slotBg

        local wheel = CreateFrame("Frame", nil, odoFrame)
        wheel:SetFrameLevel(odoFrame:GetFrameLevel() + 2)
        wheel:SetClipsChildren(true)

        local initFont = GetMeterFont()
        local curText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        pcall(curText.SetFont, curText, initFont, 16, "")
        curText:SetPoint("CENTER", wheel, "CENTER", 0, 0)
        curText:SetShadowColor(0, 0, 0, 0.85)
        curText:SetText("0")

        local nextText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        pcall(nextText.SetFont, nextText, initFont, 16, "")
        nextText:SetPoint("CENTER", wheel, "CENTER", 0, -20)
        nextText:SetShadowColor(0, 0, 0, 0.85)
        nextText:Hide()

        wheel.curText = curText
        wheel.nextText = nextText
        wheels[i] = wheel
    end

    modeLabel = odoFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pcall(modeLabel.SetFont, modeLabel, GetMeterFont(), 9, "")
    modeLabel:SetTextColor(0.85, 0.72, 0.45, 0.95)
    modeLabel:SetText("ODO yd")

    -- Textured round red Trip Reset button (Biggins) / Crimson + Gold button (Blizzard)
    resetBtn = CreateFrame("Button", nil, odoFrame)
    resetBtn:SetFrameLevel(odoFrame:GetFrameLevel() + 5)
    resetBtn:EnableMouse(true)
    resetBtn:RegisterForClicks("AnyUp")

    resetBlizzFrame = CreateFrame("Frame", nil, resetBtn, "BackdropTemplate")
    resetBlizzFrame:SetAllPoints(resetBtn)
    resetBlizzFrame:SetFrameLevel(resetBtn:GetFrameLevel())
    resetBlizzFrame:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 8,
        edgeSize = 8,
        insets   = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    resetBlizzFrame:SetBackdropColor(0.58, 0.06, 0.06, 0.96)
    resetBlizzFrame:SetBackdropBorderColor(0.85, 0.68, 0.25, 1.0)

    resetBlizzText = resetBlizzFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    resetBlizzText:SetPoint("CENTER", resetBlizzFrame, "CENTER", 0, 0)
    resetBlizzText:SetTextColor(1.0, 0.84, 0.25, 1.0)
    resetBlizzText:SetText("R")

    local resetHL = resetBtn:CreateTexture(nil, "HIGHLIGHT")
    resetHL:SetAllPoints(resetBtn)
    resetHL:SetColorTexture(1, 0.45, 0.25, 0.28)

    resetBtn:SetScript("OnClick", function()
        local shiftDown = _G.IsShiftKeyDown and _G.IsShiftKeyDown()
        Odometer:ResetTrip(shiftDown)
    end)

    resetBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Trip Meter Reset", 1, 0.3, 0.3)
        GameTooltip:AddLine("Click: Reset Trip Meter to 0", 1, 1, 1)
        GameTooltip:AddLine("Shift-Click: Reset both ODO & Trip", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    resetBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    odoFrame:SetScript("OnDragStart", function(self)
        local db = GetDB()
        if db.odometerLock then return end
        self:StartMoving()
    end)

    odoFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local db = GetDB()
        if db.odometerLock then return end
        local point, _, relativePoint, x, y = self:GetPoint()
        if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
        LazySpeedBigginsDB.odometerPos = {
            point = point,
            relativePoint = relativePoint,
            x = math.floor(x + 0.5),
            y = math.floor(y + 0.5),
        }
    end)

    odoFrame:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            local cur = LazySpeedBigginsDB.odometerMode or addon.DB_DEFAULTS.odometerMode
            LazySpeedBigginsDB.odometerMode = (cur == "odo") and "trip" or "odo"
            lastDisplayedStr = nil
            Odometer:UpdateDisplay(false)
            if GameTooltip:IsOwned(odoFrame) then
                odoFrame:GetScript("OnEnter")(odoFrame)
            end
        elseif button == "RightButton" then
            if not LazySpeedBigginsDB then LazySpeedBigginsDB = {} end
            local cur = LazySpeedBigginsDB.odometerUnit or addon.DB_DEFAULTS.odometerUnit
            if cur == "mi" then
                LazySpeedBigginsDB.odometerUnit = "yd"
            elseif cur == "yd" then
                LazySpeedBigginsDB.odometerUnit = "km"
            else
                LazySpeedBigginsDB.odometerUnit = "mi"
            end
            lastDisplayedStr = nil
            Odometer:ApplyThemeAndScale()
            Odometer:UpdateDisplay(false)
            if addon.UpdateOptionsUI then
                addon:UpdateOptionsUI()
            end
            if GameTooltip:IsOwned(odoFrame) then
                odoFrame:GetScript("OnEnter")(odoFrame)
            end
        end
    end)

    odoFrame:SetScript("OnEnter", function(self)
        local db  = GetDB()
        local cdb = GetCharDB()
        local unit = db.odometerUnit or addon.DB_DEFAULTS.odometerUnit
        local mode = db.odometerMode or addon.DB_DEFAULTS.odometerMode
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Speed Biggins - Trip Meter", 1, 0.82, 0)
        GameTooltip:AddDoubleLine("Trip Distance:", FormatDistanceText(cdb.tripYards, unit), 1, 1, 1, 0.92, 0.88, 0.76)
        GameTooltip:AddDoubleLine("Cumulative Total:", FormatDistanceText(cdb.totalYards, unit), 0.8, 0.8, 0.8, 0.75, 0.75, 0.75)
        GameTooltip:AddDoubleLine("Active Display:", (mode == "odo") and "Cumulative" or "Trip", 0.8, 0.8, 0.8, 1, 0.82, 0)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-Click: Toggle Trip / Cumulative", 0.7, 0.7, 0.7)
        GameTooltip:AddLine("Right-Click: Cycle Unit (mi / yd / km)", 0.7, 0.7, 0.7)
        GameTooltip:AddLine("Red Button: Reset Trip Meter", 0.7, 0.7, 0.7)
        GameTooltip:AddLine("Drag: Move anywhere", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    odoFrame:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- 20 FPS fallback distance tracker when Engine.lua's barSpeed is hidden
    odoFrame:SetScript("OnUpdate", function(_, elapsed)
        UpdateWheelAnimations(elapsed)

        if addon.isEngineActive and addon.barSpeed and addon.barSpeed.container and addon.barSpeed.container:IsShown() then
            pollTimer = 0
            return
        end

        pollTimer = pollTimer + elapsed
        if pollTimer < 0.05 then return end
        local dt = pollTimer
        pollTimer = 0

        if addon:IsRestrictedEnvironment() then return end
        local db = GetDB()
        if db.hideInCombat and addon:IsPlayerInCombat() then return end

        local isGliding, _, forwardSpeed = false, nil, 0
        if GetGlidingInfo then
            isGliding, _, forwardSpeed = GetGlidingInfo()
        end
        local rawSpeed = GetUnitSpeed("player")
        if addon:IsSecret(isGliding) or addon:IsSecret(forwardSpeed) or addon:IsSecret(rawSpeed) then
            return
        end

        local speed = isGliding and (forwardSpeed or 0) or (rawSpeed or 0)
        if speed > 0 then
            Odometer:AddDistance(speed, dt)
        end
    end)

    return odoFrame
end

function Odometer:ApplyState()
    local enabled = self:IsTracking()
    if enabled then
        self:CreateFrame()
        self:ApplyThemeAndScale()
        self:RestorePosition()
        odoFrame:Show()
        lastDisplayedStr = nil
        self:UpdateDisplay(false)
    elseif odoFrame then
        odoFrame:Hide()
    end
end

function Odometer:Initialize()
    self:ApplyState()
end
