local addonName, addon = ...

-- Cache upvalues
local _G = _G
local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local string_format = string.format
local tonumber = tonumber
local pcall = pcall
local select = select
local CreateFrame = CreateFrame
local GetCVar = GetCVar
local SetCVar = SetCVar
local UIParent = UIParent

local VolumeSlider = {}
addon.VolumeSlider = VolumeSlider

local ROLL_DURATION = 0.16
local DRUM_STEP_Y = 14

local TEX_CHASSIS_EXP  = "Interface\\AddOns\\UIBiggins\\Media\\volume_chassis.tga"
local TEX_CHASSIS_COMP = "Interface\\AddOns\\UIBiggins\\Media\\volume_chassis_compact.tga"
local TEX_SPEAKER      = "Interface\\AddOns\\UIBiggins\\Media\\volume_speaker.tga"
local TEX_KNOB         = "Interface\\AddOns\\UIBiggins\\Media\\volume_knob.tga"

-- Normalized drum & % X positions inside steampunk chassis artwork
local EXP_WHEEL_X  = { 0.684, 0.748, 0.811 }
local EXP_PCT_X    = 0.904
local COMP_WHEEL_X = { 0.420, 0.538, 0.653 }
local COMP_PCT_X   = 0.824

local mainFrame
local popupFrame
local wheels = {}
local activeAnimCount = 0
local lastSavedVolume = 100
local lastDisplayedPct = nil
local hoverHideTimer = 0
local isHovering = false

local function GetMeterFont()
    local db = UIBigginsDB or addon.DB_DEFAULTS
    local choice = db and db.fontChoice
    if choice and choice ~= "default" and addon.FontRegistry then
        for i = 1, #addon.FontRegistry do
            local entry = addon.FontRegistry[i]
            if entry.id == choice and entry.path then
                return entry.path
            end
        end
    end
    return _G.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

local function GetCurrentVolumePct()
    local raw = tonumber(GetCVar("Sound_MasterVolume")) or 1
    local pct = math_floor(raw * 100 + 0.5)
    return math_max(0, math_min(100, pct))
end

local function IsAudioEnabled()
    return GetCVar("Sound_EnableAllSound") ~= "0"
end

local function CreateWheel(parent)
    local wheel = CreateFrame("Frame", nil, parent)
    wheel:SetSize(12, 18)
    wheel:SetClipsChildren(true)

    local curText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pcall(curText.SetFont, curText, GetMeterFont(), 12, "")
    curText:SetPoint("CENTER", wheel, "CENTER", 0, 0)
    curText:SetShadowOffset(1, -1)
    curText:SetShadowColor(0, 0, 0, 0.95)
    curText:SetText("0")

    local nextText = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pcall(nextText.SetFont, nextText, GetMeterFont(), 12, "")
    nextText:SetPoint("CENTER", wheel, "CENTER", 0, -DRUM_STEP_Y)
    nextText:SetShadowOffset(1, -1)
    nextText:SetShadowColor(0, 0, 0, 0.95)
    nextText:Hide()

    wheel.curText = curText
    wheel.nextText = nextText
    return wheel
end

local function EnsureOnUpdate()
    if not mainFrame then return end
    if activeAnimCount > 0 or (popupFrame and popupFrame:IsShown()) then
        mainFrame:SetScript("OnUpdate", VolumeSlider.OnUpdate)
    else
        mainFrame:SetScript("OnUpdate", nil)
    end
end

local function SetWheelDigit(wheel, newChar, animate, dir)
    if not wheel then return end
    if wheel.animating and wheel.pendingValue == newChar then return end
    if not wheel.animating and wheel.value == newChar then return end

    if not animate or not wheel.value then
        wheel.value = newChar
        wheel.pendingValue = nil
        if wheel.animating then
            wheel.animating = false
            activeAnimCount = math_max(0, activeAnimCount - 1)
        end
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
    wheel.animDir = dir or 1
    if not wheel.animating then
        wheel.animating = true
        activeAnimCount = activeAnimCount + 1
    end
    wheel.nextText:SetText(newChar)
    wheel.nextText:Show()
    EnsureOnUpdate()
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
                activeAnimCount = math_max(0, activeAnimCount - 1)
                w.curText:SetText(w.value)
                w.curText:ClearAllPoints()
                w.curText:SetPoint("CENTER", w, "CENTER", 0, 0)
                w.nextText:Hide()
            else
                local dir = w.animDir or 1
                local step = DRUM_STEP_Y * dir
                local offset = t * step
                w.curText:ClearAllPoints()
                w.curText:SetPoint("CENTER", w, "CENTER", 0, offset)
                w.nextText:ClearAllPoints()
                w.nextText:SetPoint("CENTER", w, "CENTER", 0, offset - step)
            end
        end
    end
end

local function ApplyBlizzardBackdrop(frame, show)
    if not frame or not frame.SetBackdrop then return end
    if show then
        frame:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        frame:SetBackdropColor(0.05, 0.05, 0.07, 0.90)
        frame:SetBackdropBorderColor(0.85, 0.72, 0.25, 0.95)
    else
        frame:SetBackdrop(nil)
    end
end

local function ApplyPopupTheme(frame, isBiggins)
    if not frame or not frame.SetBackdrop then return end
    if isBiggins then
        frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        frame:SetBackdropColor(0.07, 0.06, 0.05, 0.96)
        frame:SetBackdropBorderColor(0.76, 0.56, 0.24, 1.0)
    else
        ApplyBlizzardBackdrop(frame, true)
    end
end

local function CreateSliderControl(parent, width)
    local track = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    track:SetSize(width, 10)
    track:EnableMouse(true)

    if track.SetBackdrop then
        track:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        track:SetBackdropColor(0.03, 0.03, 0.04, 0.92)
        track:SetBackdropBorderColor(0.35, 0.28, 0.16, 0.9)
    end

    -- Sight-glass highlight line along top edge of tube
    local glass = track:CreateTexture(nil, "OVERLAY")
    glass:SetPoint("TOPLEFT", track, "TOPLEFT", 2, -2)
    glass:SetPoint("TOPRIGHT", track, "TOPRIGHT", -2, -2)
    glass:SetHeight(1)
    glass:SetColorTexture(1, 1, 1, 0.16)
    track.glass = glass

    local fill = track:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", track, "TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", 1, 1)
    fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    fill:SetWidth(1)
    track.fill = fill

    local thumb = track:CreateTexture(nil, "OVERLAY", nil, 2)
    thumb:SetSize(16, 16)
    thumb:SetTexture(TEX_KNOB)
    track.thumb = thumb

    local function ApplyFromCursor()
        local left = track:GetLeft()
        local w = track:GetWidth()
        if not left or not w or w <= 0 then return end
        local scale = track:GetEffectiveScale() or 1
        local cursorX = (GetCursorPosition() or 0) / scale
        local ratio = math_max(0, math_min(1, (cursorX - left) / w))
        local pct = math_floor(ratio * 100 + 0.5)
        VolumeSlider:SetVolumePct(pct)
    end

    track:SetScript("OnMouseDown", function(self, btn)
        if btn == "LeftButton" then
            self.isSliding = true
            ApplyFromCursor()
        end
    end)

    track:SetScript("OnMouseUp", function(self)
        self.isSliding = false
    end)

    track:SetScript("OnUpdate", function(self)
        if self.isSliding then
            if IsMouseButtonDown("LeftButton") then
                ApplyFromCursor()
            else
                self.isSliding = false
            end
        end
    end)

    track:SetScript("OnEnter", function()
        isHovering = true
    end)
    track:SetScript("OnLeave", function()
        isHovering = false
        hoverHideTimer = 0.25
    end)

    return track
end

function VolumeSlider:SetVolumePct(pct)
    pct = math_max(0, math_min(100, math_floor(pct + 0.5)))
    if pct > 0 then
        lastSavedVolume = pct
        if not IsAudioEnabled() then
            SetCVar("Sound_EnableAllSound", "1")
        end
    end
    SetCVar("Sound_MasterVolume", string_format("%.2f", pct / 100))
    self:RefreshDisplay(true)
end

function VolumeSlider:StepVolume(delta)
    local step = (IsShiftKeyDown() or IsControlKeyDown()) and 1 or 5
    local cur = IsAudioEnabled() and GetCurrentVolumePct() or 0
    self:SetVolumePct(cur + (delta * step))
end

function VolumeSlider:ToggleMute()
    if IsAudioEnabled() then
        local cur = GetCurrentVolumePct()
        if cur > 0 then
            lastSavedVolume = cur
        end
        SetCVar("Sound_EnableAllSound", "0")
    else
        SetCVar("Sound_EnableAllSound", "1")
        if GetCurrentVolumePct() == 0 then
            SetCVar("Sound_MasterVolume", string_format("%.2f", math_max(10, lastSavedVolume) / 100))
        end
    end
    self:RefreshDisplay(true)
end

local function UpdateSliderVisual(track, pct, isBiggins, muted)
    if not track then return end
    local w = math_max(1, (track:GetWidth() or 80) - 2)
    local ratio = muted and 0 or (pct / 100)
    local fillW = math_max(1, math_floor(w * ratio + 0.5))
    track.fill:SetWidth(fillW)

    if isBiggins then
        if track.SetBackdropBorderColor then
            track:SetBackdropBorderColor(0.58, 0.40, 0.20, 0.95)
        end
        track.thumb:SetSize(16, 16)
        track.thumb:SetTexture(TEX_KNOB)
        track.thumb:SetVertexColor(muted and 0.65 or 1, muted and 0.35 or 1, muted and 0.35 or 1, 1)
        if muted then
            track.fill:SetVertexColor(0.55, 0.18, 0.18, 0.9)
        else
            track.fill:SetVertexColor(0.95, 0.52, 0.14, 0.95)
        end
    else
        if track.SetBackdropBorderColor then
            track:SetBackdropBorderColor(0.28, 0.24, 0.16, 0.85)
        end
        track.thumb:SetSize(8, 14)
        track.thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
        if muted then
            track.fill:SetVertexColor(0.55, 0.2, 0.2, 0.85)
            track.thumb:SetVertexColor(0.65, 0.25, 0.25, 1)
        else
            track.fill:SetVertexColor(0.25, 0.65, 0.95, 0.95)
            track.thumb:SetVertexColor(1, 0.85, 0.25, 1)
        end
    end

    track.thumb:ClearAllPoints()
    track.thumb:SetPoint("CENTER", track, "LEFT", 1 + math_floor(w * ratio + 0.5), 0)
end

function VolumeSlider:RefreshDisplay(animate)
    if not mainFrame then return end

    local db = UIBigginsDB or addon.DB_DEFAULTS
    local theme = db.volumeTheme or addon.DB_DEFAULTS.volumeTheme or "biggins"
    local isBiggins = (theme ~= "blizzard")
    local muted = not IsAudioEnabled()
    local pct = muted and 0 or GetCurrentVolumePct()
    local dir = 1
    if lastDisplayedPct and pct < lastDisplayedPct then
        dir = -1
    end
    lastDisplayedPct = pct

    local str = string_format("%3d", pct)
    local fontPath = GetMeterFont()

    for i = 1, 3 do
        local ch = str:sub(i, i)
        local w = wheels[i]
        pcall(w.curText.SetFont, w.curText, fontPath, isBiggins and 13 or 12, "")
        pcall(w.nextText.SetFont, w.nextText, fontPath, isBiggins and 13 or 12, "")
        if muted then
            w.curText:SetTextColor(0.95, 0.35, 0.35, 1)
            w.nextText:SetTextColor(0.95, 0.35, 0.35, 1)
        elseif isBiggins then
            w.curText:SetTextColor(1.0, 0.72, 0.24, 1)
            w.nextText:SetTextColor(1.0, 0.72, 0.24, 1)
        else
            w.curText:SetTextColor(1.0, 0.88, 0.45, 1)
            w.nextText:SetTextColor(1.0, 0.88, 0.45, 1)
        end
        SetWheelDigit(w, ch, animate, dir)
    end

    pcall(mainFrame.pctLabel.SetFont, mainFrame.pctLabel, fontPath, isBiggins and 12 or 11, "")
    if muted then
        mainFrame.pctLabel:SetTextColor(0.95, 0.35, 0.35, 1)
        mainFrame.speakerTex:SetDesaturated(true)
        mainFrame.speakerTex:SetVertexColor(0.85, 0.32, 0.32, 1)
    elseif isBiggins then
        mainFrame.pctLabel:SetTextColor(1.0, 0.72, 0.24, 0.95)
        mainFrame.speakerTex:SetDesaturated(false)
        mainFrame.speakerTex:SetVertexColor(1, 1, 1, 1)
    else
        mainFrame.pctLabel:SetTextColor(1.0, 0.88, 0.45, 0.95)
        mainFrame.speakerTex:SetDesaturated(false)
        mainFrame.speakerTex:SetVertexColor(1, 1, 1, 1)
    end

    UpdateSliderVisual(mainFrame.inlineSlider, pct, isBiggins, muted)
    if popupFrame then
        UpdateSliderVisual(popupFrame.slider, pct, isBiggins, muted)
    end
end

function VolumeSlider:ApplyLayout()
    if not mainFrame then return end
    local db = UIBigginsDB or addon.DB_DEFAULTS

    if not db.enableVolumeControl then
        mainFrame:Hide()
        if popupFrame then popupFrame:Hide() end
        return
    end

    local theme = db.volumeTheme or addon.DB_DEFAULTS.volumeTheme or "biggins"
    local isBiggins = (theme ~= "blizzard")
    local mode = db.volumeDisplayMode or addon.DB_DEFAULTS.volumeDisplayMode or "compact"
    local isExpanded = (mode == "expanded")
    local scale = (db.volumeScale or addon.DB_DEFAULTS.volumeScale or 100) / 100

    mainFrame:SetScale(scale)
    if popupFrame then
        popupFrame:SetScale(scale)
        ApplyPopupTheme(popupFrame, isBiggins)
    end

    if isBiggins then
        ApplyBlizzardBackdrop(mainFrame, false)
        mainFrame.blizzDrumBox:Hide()
        mainFrame.chassisTex:Show()
        mainFrame.speakerBtn:ClearAllPoints()
        mainFrame.speakerTex:SetTexture(TEX_SPEAKER)

        if isExpanded then
            local fw, fh = 224, 54
            mainFrame:SetSize(fw, fh)
            mainFrame.chassisTex:SetTexture(TEX_CHASSIS_EXP)
            mainFrame.speakerBtn:SetSize(24, 24)
            mainFrame.speakerBtn:SetPoint("CENTER", mainFrame, "LEFT", fw * 0.115, 0)

            for i = 1, 3 do
                wheels[i]:ClearAllPoints()
                wheels[i]:SetPoint("CENTER", mainFrame, "LEFT", fw * EXP_WHEEL_X[i], 0)
            end
            mainFrame.pctLabel:ClearAllPoints()
            mainFrame.pctLabel:SetPoint("CENTER", mainFrame, "LEFT", fw * EXP_PCT_X, 0)

            mainFrame.inlineSlider:ClearAllPoints()
            mainFrame.inlineSlider:SetSize(84, 10)
            mainFrame.inlineSlider:SetPoint("LEFT", mainFrame, "LEFT", fw * 0.21, 0)
            mainFrame.inlineSlider:Show()
            if popupFrame then popupFrame:Hide() end
        else
            local fw, fh = 108, 47
            mainFrame:SetSize(fw, fh)
            mainFrame.chassisTex:SetTexture(TEX_CHASSIS_COMP)
            mainFrame.speakerBtn:SetSize(23, 23)
            mainFrame.speakerBtn:SetPoint("CENTER", mainFrame, "LEFT", fw * 0.183, 0)

            for i = 1, 3 do
                wheels[i]:ClearAllPoints()
                wheels[i]:SetPoint("CENTER", mainFrame, "LEFT", fw * COMP_WHEEL_X[i], 0)
            end
            mainFrame.pctLabel:ClearAllPoints()
            mainFrame.pctLabel:SetPoint("CENTER", mainFrame, "LEFT", fw * COMP_PCT_X, 0)

            mainFrame.inlineSlider:Hide()
        end
    else
        mainFrame.chassisTex:Hide()
        mainFrame.blizzDrumBox:Show()
        ApplyBlizzardBackdrop(mainFrame, true)

        mainFrame.speakerBtn:ClearAllPoints()
        mainFrame.speakerBtn:SetSize(18, 18)
        mainFrame.speakerBtn:SetPoint("LEFT", mainFrame, "LEFT", 5, 0)
        if mainFrame.speakerTex.SetAtlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("voicechat-icon-speaker") then
            mainFrame.speakerTex:SetAtlas("voicechat-icon-speaker")
        else
            mainFrame.speakerTex:SetTexture("Interface\\Common\\VoiceChat-Speaker")
        end

        for i = 1, 3 do
            wheels[i]:ClearAllPoints()
            wheels[i]:SetPoint("LEFT", mainFrame.blizzDrumBox, "LEFT", 1 + ((i - 1) * 9), 0)
        end
        mainFrame.pctLabel:ClearAllPoints()
        mainFrame.pctLabel:SetPoint("LEFT", wheels[3], "RIGHT", 0, 0)

        if isExpanded then
            mainFrame:SetSize(186, 26)
            mainFrame.inlineSlider:ClearAllPoints()
            mainFrame.inlineSlider:SetSize(102, 10)
            mainFrame.inlineSlider:SetPoint("LEFT", mainFrame.speakerBtn, "RIGHT", 6, 0)
            mainFrame.inlineSlider:SetPoint("RIGHT", mainFrame.blizzDrumBox, "LEFT", -6, 0)
            mainFrame.inlineSlider:Show()
            if popupFrame then popupFrame:Hide() end
        else
            mainFrame:SetSize(70, 26)
            mainFrame.inlineSlider:Hide()
        end
    end

    mainFrame:ClearAllPoints()
    local pos = db.volumePos
    if pos and pos.screenX ~= nil and pos.screenY ~= nil then
        mainFrame:SetPoint("CENTER", UIParent, "CENTER", pos.screenX / scale, pos.screenY / scale)
    elseif pos and pos.point then
        mainFrame:SetPoint(pos.point, UIParent, pos.relativePoint or pos.point, pos.xOfs or 0, pos.yOfs or 0)
    else
        mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, -210 / scale)
    end

    mainFrame:Show()
    self:RefreshDisplay(false)
end

function VolumeSlider:ResetPosition()
    if not UIBigginsDB then UIBigginsDB = {} end
    UIBigginsDB.volumePos = nil
    self:ApplyLayout()
end

function VolumeSlider.OnUpdate(_, elapsed)
    if activeAnimCount > 0 then
        UpdateWheelAnimations(elapsed)
    end

    if popupFrame and popupFrame:IsShown() then
        if isHovering or (popupFrame.slider and popupFrame.slider.isSliding) then
            hoverHideTimer = 0.25
        else
            hoverHideTimer = hoverHideTimer - elapsed
            if hoverHideTimer <= 0 then
                popupFrame:Hide()
            end
        end
    end

    EnsureOnUpdate()
end

local function PositionPopupSlider()
    if not mainFrame or not popupFrame then return end
    popupFrame:ClearAllPoints()
    local cy = mainFrame:GetCenter() and select(2, mainFrame:GetCenter()) or 300
    if cy < 100 then
        popupFrame:SetPoint("BOTTOM", mainFrame, "TOP", 0, 4)
    else
        popupFrame:SetPoint("TOP", mainFrame, "BOTTOM", 0, -4)
    end
end

function VolumeSlider:Initialize()
    if mainFrame then return end

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    mainFrame = CreateFrame("Frame", "UIBigginsVolumeFrame", UIParent, template)
    mainFrame:SetFrameStrata("MEDIUM")
    mainFrame:SetFrameLevel(20)
    mainFrame:SetToplevel(true)
    mainFrame:SetClampedToScreen(true)
    mainFrame:SetMovable(true)
    mainFrame:EnableMouse(true)
    mainFrame:EnableMouseWheel(true)
    mainFrame:RegisterForDrag("LeftButton")

    -- Steampunk Brass & Iron Chassis Artwork
    local chassisTex = mainFrame:CreateTexture(nil, "BACKGROUND")
    chassisTex:SetAllPoints()
    chassisTex:SetTexture(TEX_CHASSIS_COMP)
    mainFrame.chassisTex = chassisTex

    -- Speaker / Mute Button
    local speakerBtn = CreateFrame("Button", nil, mainFrame)
    speakerBtn:SetSize(24, 24)
    local speakerTex = speakerBtn:CreateTexture(nil, "ARTWORK")
    speakerTex:SetAllPoints()
    mainFrame.speakerBtn = speakerBtn
    mainFrame.speakerTex = speakerTex

    speakerBtn:SetScript("OnClick", function()
        VolumeSlider:ToggleMute()
    end)
    speakerBtn:SetScript("OnEnter", function(self)
        isHovering = true
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if (db.volumeDisplayMode or "compact") == "compact" and popupFrame then
            PositionPopupSlider()
            popupFrame:Show()
            EnsureOnUpdate()
        end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Master Volume", 1, 0.82, 0)
        GameTooltip:AddLine("Click: Mute / Unmute", 1, 1, 1)
        GameTooltip:AddLine("Scroll Wheel: Adjust (+/-5%, Shift/Ctrl +/-1%)", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    speakerBtn:SetScript("OnLeave", function()
        isHovering = false
        hoverHideTimer = 0.25
        GameTooltip:Hide()
    end)

    -- Blizzard-theme dark drum box (hidden in Biggins theme where chassis art provides the copper drum window)
    local blizzDrumBox = CreateFrame("Frame", nil, mainFrame, template)
    blizzDrumBox:SetSize(40, 18)
    blizzDrumBox:SetPoint("RIGHT", mainFrame, "RIGHT", -5, 0)
    blizzDrumBox:SetFrameLevel(mainFrame:GetFrameLevel() + 1)
    if blizzDrumBox.SetBackdrop then
        blizzDrumBox:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        blizzDrumBox:SetBackdropColor(0.02, 0.02, 0.03, 0.95)
        blizzDrumBox:SetBackdropBorderColor(0.25, 0.22, 0.16, 0.75)
    end
    mainFrame.blizzDrumBox = blizzDrumBox

    -- Dedicated overlay layer so rolling digits & '%' always render above blizzDrumBox and chassisTex
    local digitLayer = CreateFrame("Frame", nil, mainFrame)
    digitLayer:SetAllPoints()
    digitLayer:SetFrameLevel(mainFrame:GetFrameLevel() + 4)

    for i = 1, 3 do
        wheels[i] = CreateWheel(digitLayer)
    end

    local pctLabel = digitLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pctLabel:SetShadowOffset(1, -1)
    pctLabel:SetShadowColor(0, 0, 0, 0.95)
    pctLabel:SetText("%")
    mainFrame.pctLabel = pctLabel

    -- Inline Slider (shown in Expanded mode)
    local inlineSlider = CreateSliderControl(mainFrame, 84)
    mainFrame.inlineSlider = inlineSlider

    -- Pop-out Hover Slider (shown on hover in Compact mode)
    popupFrame = CreateFrame("Frame", nil, UIParent, template)
    popupFrame:SetSize(136, 26)
    popupFrame:SetFrameStrata("DIALOG")
    popupFrame:SetClampedToScreen(true)
    popupFrame:EnableMouse(true)
    popupFrame:EnableMouseWheel(true)
    popupFrame:Hide()

    local popSlider = CreateSliderControl(popupFrame, 114)
    popSlider:SetPoint("CENTER", popupFrame, "CENTER", 0, 0)
    popupFrame.slider = popSlider

    popupFrame:SetScript("OnEnter", function()
        isHovering = true
    end)
    popupFrame:SetScript("OnLeave", function()
        isHovering = false
        hoverHideTimer = 0.25
    end)
    popupFrame:SetScript("OnMouseWheel", function(_, delta)
        VolumeSlider:StepVolume(delta)
    end)

    mainFrame:SetScript("OnEnter", function()
        isHovering = true
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if (db.volumeDisplayMode or "compact") == "compact" then
            PositionPopupSlider()
            popupFrame:Show()
            EnsureOnUpdate()
        end
    end)
    mainFrame:SetScript("OnLeave", function()
        isHovering = false
        hoverHideTimer = 0.25
    end)
    mainFrame:SetScript("OnMouseWheel", function(_, delta)
        VolumeSlider:StepVolume(delta)
    end)

    mainFrame:SetScript("OnDragStart", function(self)
        local db = UIBigginsDB or addon.DB_DEFAULTS
        if not db.lockVolumeControl or IsShiftKeyDown() then
            self:StartMoving()
            self.isMoving = true
        end
    end)
    mainFrame:SetScript("OnDragStop", function(self)
        if not self.isMoving then return end
        self:StopMovingOrSizing()
        self.isMoving = false
        local cx, cy = self:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local s = self:GetScale() or 1
        if not UIBigginsDB then UIBigginsDB = {} end
        if cx and cy and ux and uy then
            UIBigginsDB.volumePos = {
                screenX = (cx * s) - ux,
                screenY = (cy * s) - uy,
            }
        else
            local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
            UIBigginsDB.volumePos = {
                point = point or "CENTER",
                relativePoint = relativePoint or point or "CENTER",
                xOfs = math_floor((xOfs or 0) + 0.5),
                yOfs = math_floor((yOfs or 0) + 0.5),
            }
        end
    end)

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("CVAR_UPDATE")
    ev:SetScript("OnEvent", function(_, _, cvarName)
        if cvarName == "Sound_MasterVolume" or cvarName == "Sound_EnableAllSound" then
            VolumeSlider:RefreshDisplay(true)
        end
    end)

    self:ApplyLayout()
end
