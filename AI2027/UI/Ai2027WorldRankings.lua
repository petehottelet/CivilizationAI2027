-- Thin WorldRankings_Expansion2 wrapper:
-- 1. Collapses the five AI 2027 victories into one "AI Victory" tab and one Overall card
--    so the two-row World Rankings tab strip never overflows even with all vanilla victories on.
-- 2. Ranks civilizations on the collapsed AI Victory card by real AI Race stage & hold progress
--    instead of falling back to Domination military strength.
-- 3. Routes clicks on the collapsed AI Victory tab or Overall card straight into Ai2027Panel's
--    AI Victories tab, and restores Gathering Storm's hidden ExpandExtraTabs button if other
--    modded victories ever overflow two rows.
if include then
    include("Ai2027Core")
    include("Ai2027Endings")
    include("Ai2027Text")
    include("WorldRankings_Expansion2")
end

local Lookup = A27Text and A27Text.Lookup or function(tag)
    return Locale and Locale.Lookup and Locale.Lookup(tag) or tag
end

local A27_VICTORY_ORDER = {
    "VICTORY_A27_INTELLIGENCE",
    "VICTORY_A27_AUTOPIA",
    "VICTORY_A27_AWARENESS",
    "VICTORY_A27_CURSE",
    "VICTORY_A27_ACCORD",
    "VICTORY_A27_REPUBLIC",
}

local A27_VICTORY_SET = {
    VICTORY_A27_INTELLIGENCE = true,
    VICTORY_A27_AUTOPIA = true,
    VICTORY_A27_AWARENESS = true,
    VICTORY_A27_CURSE = true,
    VICTORY_A27_ACCORD = true,
    VICTORY_A27_REPUBLIC = true,
    VICTORY_A27_ZERO_ONE = true,
}

local A27_ROUTE_ICONS = {
    GRACE = "ICON_VICTORY_A27_INTELLIGENCE",
    CAGE = "ICON_VICTORY_A27_AUTOPIA",
    AWARENESS = "ICON_VICTORY_A27_AWARENESS",
    CURSE = "ICON_VICTORY_A27_CURSE",
    ACCORD = "ICON_VICTORY_A27_ACCORD",
    REPUBLIC = "ICON_VICTORY_A27_REPUBLIC",
}

local function PlayerProp(player, name, fallback)
    if not player or not player.GetProperty then return fallback end
    local value = player:GetProperty("A27_" .. name)
    if value == nil then return fallback end
    if type(fallback) == "string" and value == 0 then return fallback end
    return value
end

local function ComputeStockpile(player)
    local resource = GameInfo and GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    if not resource or not player or not player.GetResources then return 0 end
    local resources = player:GetResources()
    if not resources or not resources.GetResourceAmount then return 0 end
    local amt = resources:GetResourceAmount(resource.Index)
    return math.max(0, math.floor(tonumber(amt) or 0))
end

local function EnabledA27Victories()
    local enabled = {}
    if not Game or not Game.IsVictoryEnabled then return enabled end
    for _, victoryType in ipairs(A27_VICTORY_ORDER) do
        local ok, isEnabled = pcall(Game.IsVictoryEnabled, victoryType)
        if ok and isEnabled then
            enabled[#enabled + 1] = victoryType
        end
    end
    return enabled
end

local function PrimaryA27Victory()
    local enabled = EnabledA27Victories()
    return enabled[1]
end

local function BestPlayerHold(player)
    local bestHold, bestReq, bestRoute = 0, 10, nil
    if not player then return bestHold, bestReq, bestRoute end
    local graceHold = tonumber(PlayerProp(player, "HOLD", 0)) or 0
    if graceHold > bestHold then
        bestHold = graceHold
        bestReq = tonumber(PlayerProp(player, "HOLD_REQUIRED", 10)) or 10
        bestRoute = "GRACE"
    end
    local autHold = tonumber(PlayerProp(player, "AUT_HOLD", 0)) or 0
    if autHold > bestHold then
        bestHold = autHold
        bestReq = tonumber(PlayerProp(player, "AUT_HOLD_REQUIRED", 10)) or 10
        bestRoute = "CAGE"
    end
    if A27Endings and player.GetProperty then
        local saved = player:GetProperty(A27Endings.PROPERTY)
        local state = saved and A27Endings.Normalize(saved)
        if state and state.holds then
            local metrics = state.metrics or {}
            for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD", "REPUBLIC"}) do
                local hold = tonumber(state.holds[route]) or 0
                if hold > bestHold then
                    bestHold = hold
                    bestReq = route == "REPUBLIC"
                        and (metrics.republicHold or A27Endings.RULES.republicHold or 15)
                        or (route == "ACCORD"
                            and (metrics.accordHold or A27Endings.RULES.hold)
                            or (metrics.holdRequired or A27Endings.RULES.hold))
                    bestRoute = route
                end
            end
        end
    end
    return math.min(bestHold, bestReq), bestReq, bestRoute
end

local function PlayerAiScore(player)
    if not player then return 0 end
    local stage = tonumber(PlayerProp(player, "STAGE", 0)) or 0
    local hold = BestPlayerHold(player)
    local compute = math.min(24, ComputeStockpile(player))
    return stage * 100 + hold * 25 + compute
end

local function LeadingActiveMedallion()
    local bestHold, bestRoute = 0, nil
    local localID = Game and Game.GetLocalPlayer and Game.GetLocalPlayer() or -1
    local localPlayer = Players and Players[localID]
    local ids = PlayerManager and PlayerManager.GetAliveMajorIDs and PlayerManager.GetAliveMajorIDs() or {}
    for _, playerID in ipairs(ids) do
        local player = Players and Players[playerID]
        local visible = player and (playerID == localID or not localPlayer
            or (localPlayer.GetDiplomacy and localPlayer:GetDiplomacy().HasMet
                and localPlayer:GetDiplomacy():HasMet(playerID)))
        if visible then
            local hold, _, route = BestPlayerHold(player)
            if hold > bestHold and route then
                bestHold = hold
                bestRoute = route
            end
        end
    end
    if bestRoute and A27_ROUTE_ICONS[bestRoute] then
        return A27_ROUTE_ICONS[bestRoute]
    end
    local primary = PrimaryA27Victory()
    local info = primary and GameInfo and GameInfo.Victories and GameInfo.Victories[primary]
    return (info and info.Icon) or "ICON_VICTORY_A27_INTELLIGENCE"
end

if g_victoryData then
    local aiVictoryMetric = {
        Primary = {
            GetText = function() return "LOC_A27_WR_AI_SCORE" end,
            GetScore = function(p) return PlayerAiScore(p) end,
        },
        Secondary = {
            GetText = function() return "LOC_WORLD_RANKINGS_OVERVIEW_SCIENCE_SCIENCE_RATE" end,
            GetScore = function(p)
                return p and p.GetTechs and p:GetTechs() and p:GetTechs():GetScienceYield() or 0
            end,
        },
        AdditionalSummary = function(p)
            if not p then return "" end
            local stage = tonumber(PlayerProp(p, "STAGE", 0)) or 0
            local stageLabel = Lookup("LOC_A27_STAGE_" .. tostring(stage))
            local hold, req, route = BestPlayerHold(p)
            if hold > 0 and route and A27Endings and A27Endings.VICTORIES[route] then
                local vName = Lookup("LOC_" .. A27Endings.VICTORIES[route] .. "_NAME")
                return Lookup("LOC_A27_WR_PLAYER_HOLD_SUMMARY", stageLabel, vName, hold, req)
            end
            return Lookup("LOC_A27_WR_PLAYER_STAGE_SUMMARY", stageLabel)
        end,
    }
    for _, victoryType in ipairs(A27_VICTORY_ORDER) do
        g_victoryData[victoryType] = aiVictoryMetric
    end
end

local function OpenAiVictoriesMenu()
    if Close then Close() end
    if LuaEvents and LuaEvents.Ai2027_OpenVictories then
        LuaEvents.Ai2027_OpenVictories()
    end
end

local XP2_IsCustomVictoryType = IsCustomVictoryType
function IsCustomVictoryType(victoryType)
    if A27_VICTORY_SET[victoryType] then
        return victoryType == PrimaryA27Victory()
    end
    if XP2_IsCustomVictoryType then
        return XP2_IsCustomVictoryType(victoryType)
    end
    return false
end

local XP2_PopulateTabs = PopulateTabs
function PopulateTabs()
    local primary = PrimaryA27Victory()
    local primaryInfo = primary and GameInfo and GameInfo.Victories and GameInfo.Victories[primary] or nil
    local primaryName = primaryInfo and Locale and Locale.Lookup and Locale.Lookup(primaryInfo.Name) or nil
    local origAddTab = AddTab
    if primaryName and origAddTab then
        AddTab = function(label, onClickCallback)
            if label == primaryName then
                return origAddTab(Lookup("LOC_A27_WR_TAB"), OpenAiVictoriesMenu)
            end
            return origAddTab(label, onClickCallback)
        end
    end
    local ok, err = pcall(XP2_PopulateTabs)
    AddTab = origAddTab
    if not ok then error(err) end
    -- Restore Gathering Storm's overflow toggle whenever extra tabs actually exist.
    if Controls and Controls.ExpandExtraTabs and Controls.ExtraTabStack
        and Controls.ExtraTabStack.GetNumChildren
        and Controls.ExtraTabStack:GetNumChildren() > 0 then
        Controls.ExpandExtraTabs:SetHide(false)
    end
end

local XP2_PopulateOverallInstance = PopulateOverallInstance
function PopulateOverallInstance(instance, victoryType, typeText)
    if XP2_PopulateOverallInstance then
        XP2_PopulateOverallInstance(instance, victoryType, typeText)
    end
    if not instance then return end
    if instance.ButtonBG then
        if instance.ButtonBG.ClearCallback and Mouse and Mouse.eLClick then
            instance.ButtonBG:ClearCallback(Mouse.eLClick)
        end
        if instance.ButtonBG.SetToolTipString then
            instance.ButtonBG:SetToolTipString("")
        end
    end
    if not A27_VICTORY_SET[victoryType] then return end
    local enabled = EnabledA27Victories()
    local title = Lookup("LOC_A27_WR_CARD_TITLE")
    if Locale and Locale.ToUpper then title = Locale.ToUpper(title) end
    if instance.VictoryLabel and instance.VictoryLabel.SetText then
        instance.VictoryLabel:SetText(title)
    end
    if instance.VictoryLabelUnderline and instance.VictoryLabel and instance.VictoryLabel.GetSizeX then
        instance.VictoryLabelUnderline:SetSizeX(instance.VictoryLabel:GetSizeX() + 100)
    end
    if UI and UI.GetColorValue then
        local color = UI.GetColorValue("COLOR_VICTORY_SCIENCE")
        if instance.VictoryBanner and instance.VictoryBanner.SetColor then
            instance.VictoryBanner:SetColor(color)
        end
        if instance.VictoryLabelGradient and instance.VictoryLabelGradient.SetColor then
            instance.VictoryLabelGradient:SetColor(color)
        end
    end
    local medallion = LeadingActiveMedallion()
    if IconManager and IconManager.FindIconAtlas and instance.VictoryIcon then
        local x, y, sheet = IconManager:FindIconAtlas(medallion, 64)
        if sheet and sheet ~= "" then
            instance.VictoryIcon:SetTexture(x, y, sheet)
            instance.VictoryIcon:SetHide(false)
        end
    end
    if instance.VictoryPlayer and instance.VictoryPlayer.GetText and instance.VictoryPlayer.SetText then
        local existing = instance.VictoryPlayer:GetText()
        local subtitle = Lookup("LOC_A27_WR_CARD_SUBTITLE", #enabled)
        if not existing or existing == "" then
            instance.VictoryPlayer:SetText(subtitle)
        else
            instance.VictoryPlayer:SetText(existing .. " — " .. subtitle)
        end
    end
    if instance.ButtonBG then
        if instance.ButtonBG.RegisterCallback and Mouse and Mouse.eLClick then
            instance.ButtonBG:RegisterCallback(Mouse.eLClick, OpenAiVictoriesMenu)
        end
        if instance.ButtonBG.SetToolTipString then
            instance.ButtonBG:SetToolTipString(Lookup("LOC_A27_WR_CARD_TOOLTIP", #enabled))
        end
    end
end
