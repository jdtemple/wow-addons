local addonName, addon = ...

local ipairs = ipairs
local pairs = pairs
local math_max = math.max
local string_format = string.format

local WEEKLY_PROFESSIONS = {
    {
        skillLine = 171,
        midnightSkillLine = 2906,
        name = "Alchemy",
        checks = {
            { label = "Lightbloomed Spore", questID = 93528 },
            { label = "Aged Cruor", questID = 93529 },
            { label = "Crafting Order", questID = 93690 },
            { label = "Treatise", questID = 95127 },
        },
        catchupCurrencyID = 3189,
    },
    {
        skillLine = 164,
        midnightSkillLine = 2907,
        name = "Blacksmithing",
        checks = {
            { label = "Thalassian Whetstone", questID = 93530 },
            { label = "Infused Quenching Oil", questID = 93531 },
            { label = "Crafting Order", questID = 93691 },
            { label = "Treatise", questID = 95128 },
        },
        catchupCurrencyID = 3199,
    },
    {
        skillLine = 333,
        midnightSkillLine = 2909,
        name = "Enchanting",
        checks = {
            { label = "Voidstorm Ashes", questID = 93532 },
            { label = "Lost Vellum", questID = 93533 },
            { label = "Disenchanting", questIDs = { 95048, 95049, 95050, 95051, 95052, 95053 }, mode = "count" },
            { label = "Weekly Quest", questIDs = { 93697, 93698, 93699 }, mode = "any" },
            { label = "Treatise", questID = 95129 },
        },
        catchupCurrencyID = 3198,
    },
    {
        skillLine = 202,
        midnightSkillLine = 2910,
        name = "Engineering",
        checks = {
            { label = "Dawn Capacitor", questID = 93535 },
            { label = "Dance Gear", questID = 93534 },
            { label = "Crafting Order", questID = 93692 },
            { label = "Treatise", questID = 95138 },
        },
        catchupCurrencyID = 3197,
    },
    {
        skillLine = 182,
        midnightSkillLine = 2912,
        name = "Herbalism",
        checks = {
            { label = "Weekly Herbs", questIDs = { 81425, 81426, 81427, 81428, 81429, 81430 }, mode = "count" },
            { label = "Weekly Quest", questIDs = { 93700, 93701, 93702, 93703, 93704 }, mode = "any" },
            { label = "Treatise", questID = 95130 },
        },
        catchupCurrencyID = 3196,
    },
    {
        skillLine = 773,
        midnightSkillLine = 2913,
        name = "Inscription",
        checks = {
            { label = "Brilliant Phoenix Ink", questID = 93536 },
            { label = "Loa-Blessed Rune", questID = 93537 },
            { label = "Crafting Order", questID = 93693 },
            { label = "Treatise", questID = 95131 },
        },
        catchupCurrencyID = 3195,
    },
    {
        skillLine = 755,
        midnightSkillLine = 2914,
        name = "Jewelcrafting",
        checks = {
            { label = "Diamond Fragments", questID = 93538 },
            { label = "Harandar Stone", questID = 93539 },
            { label = "Crafting Order", questID = 93694 },
            { label = "Treatise", questID = 95133 },
        },
        catchupCurrencyID = 3194,
    },
    {
        skillLine = 165,
        midnightSkillLine = 2915,
        name = "Leatherworking",
        checks = {
            { label = "Amani Tanning Oil", questID = 93540 },
            { label = "Thalassian Mana Oil", questID = 93541 },
            { label = "Crafting Order", questID = 93695 },
            { label = "Treatise", questID = 95134 },
        },
        catchupCurrencyID = 3193,
    },
    {
        skillLine = 186,
        midnightSkillLine = 2916,
        name = "Mining",
        checks = {
            { label = "Weekly Nodes", questIDs = { 88673, 88674, 88675, 88676, 88677, 88678 }, mode = "count" },
            { label = "Weekly Quest", questIDs = { 93705, 93706, 93707, 93708, 93709 }, mode = "any" },
            { label = "Treatise", questID = 95135 },
        },
        catchupCurrencyID = 3192,
    },
    {
        skillLine = 393,
        midnightSkillLine = 2917,
        name = "Skinning",
        checks = {
            { label = "Weekly Hides", questIDs = { 88534, 88549, 88537, 88536, 88530, 88529 }, mode = "count" },
            { label = "Weekly Quest", questIDs = { 93710, 93711, 93712, 93713, 93714 }, mode = "any" },
            { label = "Treatise", questID = 95136 },
        },
        catchupCurrencyID = 3191,
    },
    {
        skillLine = 197,
        midnightSkillLine = 2918,
        name = "Tailoring",
        checks = {
            { label = "Embroidered Memento", questID = 93542 },
            { label = "Lynx Collar", questID = 93543 },
            { label = "Crafting Order", questID = 93696 },
            { label = "Treatise", questID = 95137 },
        },
        catchupCurrencyID = 3190,
    },
}

local function FindProfessionConfig(skillLine, name)
    for _, cfg in ipairs(WEEKLY_PROFESSIONS) do
        if skillLine and cfg.skillLine == skillLine then
            return cfg
        end
    end
    if name then
        for _, cfg in ipairs(WEEKLY_PROFESSIONS) do
            if cfg.name == name then
                return cfg
            end
        end
    end
    return nil
end

local function IsQuestDone(questID)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        return C_QuestLog.IsQuestFlaggedCompleted(questID) == true
    end
    return false
end

local TREATISE_QUEST_BY_ITEM = {
    [245755] = 95127, -- Thalassian Treatise on Alchemy
    [245763] = 95128, -- Thalassian Treatise on Blacksmithing
    [245759] = 95129, -- Thalassian Treatise on Enchanting
    [245809] = 95138, -- Thalassian Treatise on Engineering
    [245761] = 95130, -- Thalassian Treatise on Herbalism
    [245757] = 95131, -- Thalassian Treatise on Inscription
    [245760] = 95133, -- Thalassian Treatise on Jewelcrafting
    [245758] = 95134, -- Thalassian Treatise on Leatherworking
    [245762] = 95135, -- Thalassian Treatise on Mining
    [245828] = 95136, -- Thalassian Treatise on Skinning
    [245756] = 95137, -- Thalassian Treatise on Tailoring
}

function addon:IsItemOnWeeklyCooldown(itemID)
    local questID = itemID and TREATISE_QUEST_BY_ITEM[itemID]
    if questID then
        return IsQuestDone(questID)
    end
    return false
end

local function EvaluateCheck(check)
    if check.questIDs then
        if check.mode == "count" then
            local completed = 0
            local total = #check.questIDs
            for _, qID in ipairs(check.questIDs) do
                if IsQuestDone(qID) then
                    completed = completed + 1
                end
            end
            return completed >= total, completed, total
        else
            for _, qID in ipairs(check.questIDs) do
                if IsQuestDone(qID) then
                    return true, 1, 1
                end
            end
            return false, 0, 1
        end
    end
    local done = IsQuestDone(check.questID)
    return done, done and 1 or 0, 1
end

local function FormatCheckStatus(check)
    if check.done then
        return "|cFF00FF00Done|r"
    end
    if check.total and check.total > 1 then
        local color = (check.completed > 0) and "|cFFFFD100" or "|cFFFF5555"
        return string_format("%s%d/%d|r", color, check.completed, check.total)
    end
    return "|cFFFF5555Missing|r"
end

local function GetAvailableKnowledge(midnightSkillLine)
    if not midnightSkillLine or not C_ProfSpecs or not C_ProfSpecs.GetCurrencyInfoForSkillLine then
        return nil
    end
    local info = C_ProfSpecs.GetCurrencyInfoForSkillLine(midnightSkillLine)
    if info and type(info.numAvailable) == "number" then
        return info.numAvailable
    end
    return nil
end

local function CollectChildPaths(visited, pathID)
    if not pathID or visited[pathID] then return end
    visited[pathID] = true
    local children = C_ProfSpecs.GetChildrenForPath and C_ProfSpecs.GetChildrenForPath(pathID)
    if children then
        for i = 1, #children do
            CollectChildPaths(visited, children[i])
        end
    end
end

local function GetRemainingTreeKnowledge(midnightSkillLine, availableKnowledge)
    if not midnightSkillLine or not C_ProfSpecs or not C_Traits or not C_Traits.GetNodeInfo then
        return nil
    end
    if not C_ProfSpecs.GetConfigIDForSkillLine or not C_ProfSpecs.GetSpecTabIDsForSkillLine or not C_ProfSpecs.GetRootPathForTab then
        return nil
    end
    local configID = C_ProfSpecs.GetConfigIDForSkillLine(midnightSkillLine)
    local tabIDs = C_ProfSpecs.GetSpecTabIDsForSkillLine(midnightSkillLine)
    if not configID or configID == 0 or not tabIDs or #tabIDs == 0 then
        return nil
    end

    local pathIDs = {}
    for i = 1, #tabIDs do
        local rootPathID = C_ProfSpecs.GetRootPathForTab(tabIDs[i])
        if rootPathID then
            CollectChildPaths(pathIDs, rootPathID)
        end
    end

    local spent = 0
    local maxTotal = 0
    for pathID in pairs(pathIDs) do
        local nodeInfo = C_Traits.GetNodeInfo(configID, pathID)
        if nodeInfo and nodeInfo.maxRanks and nodeInfo.maxRanks > 1 then
            spent = spent + math_max(0, (nodeInfo.activeRank or 0) - 1)
            maxTotal = maxTotal + (nodeInfo.maxRanks - 1)
        end
    end

    if maxTotal <= 0 then
        return nil
    end
    local unspent = availableKnowledge or 0
    return math_max(0, (maxTotal - spent) - unspent)
end

local function GetCatchupInfo(currencyID)
    if not currencyID or not C_CurrencyInfo or not C_CurrencyInfo.GetCurrencyInfo then
        return nil
    end
    local info = C_CurrencyInfo.GetCurrencyInfo(currencyID)
    if not info then
        return nil
    end
    local earned = info.totalEarned or 0
    local maxQty = info.maxQuantity or 0
    local remaining = math_max(0, maxQty - earned)
    return {
        earned = earned,
        maxQuantity = maxQty,
        remaining = remaining,
    }
end

function addon:RefreshWeeklyStatus()
    local summary = {}
    if not GetProfessions or not GetProfessionInfo then
        addon.weeklySummary = summary
        return summary
    end

    local prof1, prof2 = GetProfessions()
    local profIndices = { prof1, prof2 }
    local seenSkillLines = {}

    for _, profIndex in ipairs(profIndices) do
        if profIndex then
            local name, icon, _, _, _, _, skillLine = GetProfessionInfo(profIndex)
            local cfg = FindProfessionConfig(skillLine, name)
            if cfg and not seenSkillLines[cfg.skillLine] then
                seenSkillLines[cfg.skillLine] = true

                local checks = {}
                local doneCount = 0
                for _, check in ipairs(cfg.checks) do
                    local done, completed, total = EvaluateCheck(check)
                    if done then
                        doneCount = doneCount + 1
                    end
                    checks[#checks + 1] = {
                        label = check.label,
                        done = done,
                        completed = completed,
                        total = total,
                    }
                end

                local availKP = GetAvailableKnowledge(cfg.midnightSkillLine)
                local treeNeeded = GetRemainingTreeKnowledge(cfg.midnightSkillLine, availKP)
                local catchup = GetCatchupInfo(cfg.catchupCurrencyID)
                if catchup and catchup.maxQuantity > 0 then
                    if treeNeeded ~= nil and catchup.remaining > treeNeeded then
                        catchup.remaining = treeNeeded
                        catchup.maxQuantity = catchup.earned + treeNeeded
                    end
                end

                summary[#summary + 1] = {
                    name = name or cfg.name,
                    skillLine = cfg.skillLine,
                    icon = icon,
                    doneCount = doneCount,
                    totalCount = #cfg.checks,
                    checks = checks,
                    availableKnowledge = availKP,
                    treeMaxed = (treeNeeded == 0),
                    catchup = catchup,
                }
            end
        end
    end

    addon.weeklySummary = summary
    return summary
end

local function FormatMaxedText(catchup, mutedCounts)
    if catchup and catchup.maxQuantity > 0 then
        if mutedCounts then
            return string_format("|cFF00FF00Maxed|r |cFF888888(%d/%d)|r", catchup.earned, catchup.maxQuantity)
        end
        return string_format("|cFF00FF00Maxed|r (%d/%d)", catchup.earned, catchup.maxQuantity)
    end
    return "|cFF00FF00Maxed|r"
end

function addon:AppendWeeklyTooltipLines(tooltip)
    if not tooltip then return end
    local summary = addon:RefreshWeeklyStatus()
    if not summary or #summary == 0 then return end

    tooltip:AddLine(" ")
    tooltip:AddLine("|cFFFFD100Midnight Weekly Knowledge:|r")

    for _, prof in ipairs(summary) do
        local unspentStr = (prof.availableKnowledge and prof.availableKnowledge > 0)
            and string_format(" |cFF00FF00(%d to spend)|r", prof.availableKnowledge)
            or ""

        if prof.treeMaxed then
            tooltip:AddDoubleLine(
                string_format("|cFFFFFFFF%s|r%s", prof.name, unspentStr),
                FormatMaxedText(prof.catchup, true)
            )
        else
            local progressColor = (prof.doneCount >= prof.totalCount) and "|cFF00FF00" or "|cFFFFD100"
            tooltip:AddDoubleLine(
                string_format("|cFFFFFFFF%s|r%s", prof.name, unspentStr),
                string_format("%s%d/%d|r", progressColor, prof.doneCount, prof.totalCount)
            )

            for _, check in ipairs(prof.checks) do
                tooltip:AddDoubleLine("  " .. check.label, FormatCheckStatus(check), 0.8, 0.8, 0.8)
            end

            if prof.catchup then
                local catchup = prof.catchup
                local catchupText
                if catchup.maxQuantity <= 0 then
                    catchupText = "|cFF888888N/A|r"
                elseif catchup.remaining == 0 then
                    catchupText = FormatMaxedText(catchup, true)
                else
                    catchupText = string_format("|cFF00CCFF%d left|r |cFF888888(%d/%d)|r", catchup.remaining, catchup.earned, catchup.maxQuantity)
                end
                tooltip:AddDoubleLine("  Catch-Up", catchupText, 0.8, 0.8, 0.8)
            end
        end
    end
end

function addon:PrintWeeklySummary()
    local summary = addon:RefreshWeeklyStatus()
    if not summary or #summary == 0 then
        addon:PrintMsg("No tracked Midnight primary professions found on this character.")
        return
    end

    addon:PrintMsg("Midnight Weekly Knowledge:")
    for _, prof in ipairs(summary) do
        local unspentStr = (prof.availableKnowledge and prof.availableKnowledge > 0)
            and string_format(", |cFF00FF00%d to spend|r", prof.availableKnowledge)
            or ""

        if prof.treeMaxed then
            print(string_format("  |cFFFFD100%s%s:|r %s", prof.name, unspentStr, FormatMaxedText(prof.catchup, false)))
        else
            local parts = {}
            for _, check in ipairs(prof.checks) do
                parts[#parts + 1] = string_format("%s: %s", check.label, FormatCheckStatus(check))
            end
            if prof.catchup then
                local catchup = prof.catchup
                if catchup.maxQuantity <= 0 then
                    parts[#parts + 1] = "Catch-Up: |cFF888888N/A|r"
                elseif catchup.remaining == 0 then
                    parts[#parts + 1] = "Catch-Up: " .. FormatMaxedText(catchup, false)
                else
                    parts[#parts + 1] = string_format("Catch-Up: |cFF00CCFF%d left|r (%d/%d)", catchup.remaining, catchup.earned, catchup.maxQuantity)
                end
            end
            print(string_format("  |cFFFFD100%s (%d/%d%s):|r %s", prof.name, prof.doneCount, prof.totalCount, unspentStr, table.concat(parts, " | ")))
        end
    end
end

local pendingWeeklyRefresh = false

local function DoWeeklyRefresh()
    pendingWeeklyRefresh = false
    addon:RefreshWeeklyStatus()
    if addon.RefreshButtonTooltip then
        addon:RefreshButtonTooltip()
    end
end

local weeklyEventFrame = CreateFrame("Frame", "KnowledgeBigginsWeeklyEventFrame")
weeklyEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
weeklyEventFrame:RegisterEvent("QUEST_TURNED_IN")
weeklyEventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
weeklyEventFrame:RegisterEvent("SKILL_LINES_CHANGED")
weeklyEventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
weeklyEventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")

weeklyEventFrame:SetScript("OnEvent", function(_, event)
    addon:RefreshWeeklyStatus()
    if addon.RefreshButtonTooltip then
        addon:RefreshButtonTooltip()
    end
    if not pendingWeeklyRefresh and C_Timer and C_Timer.After and (event == "BAG_UPDATE_DELAYED" or event == "QUEST_TURNED_IN" or event == "CURRENCY_DISPLAY_UPDATE") then
        pendingWeeklyRefresh = true
        C_Timer.After(0.5, DoWeeklyRefresh)
    end
end)
