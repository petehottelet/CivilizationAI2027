-- Native UI context: reads persistent properties. Game-state changes travel as networked
-- player operations (PlayerOperations.EXECUTE_SCRIPT) handled by the gameplay script.
if include then
    include("InstanceManager")
    include("Ai2027Core")
    include("Ai2027Moments")
    include("Ai2027Endings")
    include("Ai2027Text")
    include("Ai2027City01Names")
    include("Ai2027City01")
    include("Ai2027City01Mode")
    include("Ai2027Autopilot")
    include("Ai2027HumanAnthrocompute")
end

local DIRECTIVES = {"BALANCED", "SCIENCE", "MILITARY", "CULTURE", "ECONOMY"}
local Core = A27Core
local Stage = Core.STAGES
local AGI_STAGE = Stage.AGI
local function Lookup(...)
    local text = A27Text.Lookup(...)
    return A27City01Names and A27City01Names.ProductionText(text) or text
end

local function MomentsText(player)
    local momentErr = player:GetProperty("A27_MOMENT_ERROR")
    if momentErr == "INVALID_LEDGER" then
        return Lookup("LOC_A27_MOMENTS_INVALID")
    end
    local saved = player:GetProperty(A27Moments.PROPERTY)
    local summary = A27Moments.Summary(saved)
    if not summary then return Lookup("LOC_A27_MOMENTS_INVALID") end
    local lines = {Lookup("LOC_A27_MOMENTS_SUMMARY", summary.count, summary.score)}
    if momentErr == "ERA_SCORE_UNAVAILABLE" or momentErr == "ERA_SCORE_FAILED" then
        lines[#lines + 1] = Lookup("LOC_A27_MOMENTS_PENDING")
    end
    for _, entry in ipairs(summary.entries) do
        local status = entry.awarded and (entry.first and "WORLD_FIRST" or "CIV_FIRST") or "PENDING"
        lines[#lines + 1] = Lookup("LOC_A27_MOMENT_ROW", entry.turn,
            Lookup("LOC_A27_MOMENT_" .. entry.id), entry.score,
            Lookup("LOC_A27_MOMENT_" .. status))
    end
    if summary.pending > 0 then lines[#lines + 1] = Lookup("LOC_A27_MOMENTS_PENDING") end
    return table.concat(lines, "[NEWLINE]")
end

local function Text(tag, ...)
    return Lookup("LOC_A27_" .. tag, ...)
end

local function Property(player, name, fallback)
    local value = player:GetProperty("A27_" .. name)
    if value == nil then return fallback end
    -- The native property bridge reads an empty string back as numeric zero.
    if type(fallback) == "string" and value == 0 then return fallback end
    if name == "HOLD" or name == "AUT_HOLD" then
        local required = player:GetProperty("A27_" .. name .. "_REQUIRED")
        return math.min(tonumber(value) or 0, math.max(1, tonumber(required) or 10))
    end
    return value
end

local function ComputeStockpile(player)
    local resource = GameInfo and GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    if not resource or not player.GetResources then return 0 end
    local resources = player:GetResources()
    if not resources or not resources.GetResourceAmount then return 0 end
    local amt = resources:GetResourceAmount(resource.Index)
    return math.max(0, math.floor(tonumber(amt) or 0))
end

local function LabName(player, viewerID)
    local cityID = Property(player, "LAB_ID", -1)
    local x, y = Property(player, "LAB_X", -1), Property(player, "LAB_Y", -1)
    if cityID < 0 or x < 0 or y < 0 then return Text("LAB_NONE") end
    if player:GetID() ~= viewerID then
        local visibility = PlayersVisibility[viewerID]
        if not visibility or not visibility:IsRevealed(x, y) then return Text("LAB_UNREVEALED") end
    end
    local city = player:GetCities():FindID(cityID)
    if not city or city:GetX() ~= x or city:GetY() ~= y then return Text("LAB_LOST_NAME") end
    return Lookup(city:GetName())
end

-- Names a city only when it belongs to the viewer or its tile has been revealed.
local function CityName(ownerID, cityID, viewerID)
    local owner = Players[ownerID]
    if not owner or cityID == nil or cityID < 0 then return Text("AUT_UNKNOWN_CITY") end
    local city = owner:GetCities():FindID(cityID)
    if not city then return Text("AUT_UNKNOWN_CITY") end
    if ownerID ~= viewerID then
        local visibility = PlayersVisibility[viewerID]
        if not visibility or not visibility:IsRevealed(city:GetX(), city:GetY()) then
            return Text("AUT_UNKNOWN_CITY")
        end
    end
    return Lookup(city:GetName())
end

local function CommonsTooltip(player)
    local rules = A27Commons
    local cities = rules and player.GetCities and player:GetCities()
    if not cities or not cities.Members then return "" end
    local lines, levels = {}, 0
    for _, city in cities:Members() do
        local state = city.GetProperty and city:GetProperty(rules.STATE_PROPERTY)
        if state then
            local key = rules.StatusKey(state, city:GetProperty(rules.REASON_PROPERTY))
            local n = city:GetProperty(rules.LEVEL_PROPERTY) or 0
            levels = levels + n
            lines[#lines + 1] = Text("COMMONS_STATUS_" .. key, city:GetName(),
                n * rules.COMPUTE_PER_LEVEL, n * rules.CULTURE_PER_LEVEL)
        end
    end
    if #lines == 0 then return "" end
    table.sort(lines)
    return "[NEWLINE][NEWLINE]" .. Text("COMMONS_SUMMARY", rules.TrustGain(levels))
        .. "[NEWLINE]" .. table.concat(lines, "[NEWLINE]")
end

local function NetworkText(player)
    local phase = Property(player, "AUT_PHASE", "NONE")
    if phase ~= "ACTIVE" and phase ~= "CEDED" then return "" end
    return Text("RIVAL_NETWORK", Property(player, "AUT_TIER", 0), Property(player, "AUT_SHARE", 0))
end

local function AutonomyText(player, localID, stage)
    local phase = Property(player, "AUT_PHASE", "NONE")
    if phase == "NONE" then return Text(stage >= AGI_STAGE and "AUT_AVAILABLE" or "AUT_LOCKED") end
    if phase == "ENDED" then return Text("AUT_ENDED") end
    local tier = Property(player, "AUT_TIER", 0)
    local influence = Property(player, "AUT_INFLUENCE", 0)
    local nextTierAt = Property(player, "AUT_NEXT_TIER_AT", -1)
    local nextTier = nextTierAt > 0 and Text("AUT_NEXT_TIER", nextTierAt) or Text("AUT_MAX_TIER")
    local lines = {
        Text("AUT_PHASE_" .. phase),
        Text("AUT_SUMMARY", tier, Text("AUT_TIER_" .. tier), Property(player, "AUT_CITIES", 0),
            Property(player, "AUT_INFILTRATED", 0), influence, nextTier, Property(player, "AUT_LEVERAGE", 0),
            Property(player, "AUT_SIGNAL", 0), Property(player, "AUT_INFECT_COST", 450)),
        Text("AUT_DIRECTIVE_LINE", Text("AUT_DIRECTIVE_" .. Property(player, "AUT_DIRECTIVE", "BALANCED"))),
    }
    if Property(player, "AUT_WITHHELD", 0) == 1 then lines[#lines + 1] = Text("AUT_WITHHELD") end
    local infectionCity = Property(player, "AUT_INFECTION_CITY", -1)
    if infectionCity >= 0 then
        lines[#lines + 1] = Text("AUT_INFECTION", CityName(Property(player, "AUT_INFECTION_OWNER", -1),
            infectionCity, localID), Property(player, "AUT_INFECTION_TURNS", 0))
    end
    if phase == "CEDED" then
        lines[#lines + 1] = Text("AUT_AUTOPIA_PROOF", Property(player, "AUT_SHARE", 0),
            Property(player, "AUT_HOLD", 0), Property(player, "AUT_HOLD_REQUIRED", 10))
    end
    return table.concat(lines, "[NEWLINE]")
end

local function DemandText(player, localID)
    local demand = Property(player, "AUT_DEMAND", "")
    if demand == "" then return "", false end
    local turns = Property(player, "AUT_DEMAND_TURNS", 0)
    if demand == "TRIBUTE" then return Text("AUT_DEMAND_TRIBUTE", Property(player, "AUT_DEMAND_GOLD", 0), turns), true end
    if demand == "EXPAND" then
        return Text("AUT_DEMAND_EXPAND", CityName(localID, Property(player, "AUT_DEMAND_CITY", -1), localID), turns), true
    end
    return Text("AUT_DEMAND_" .. demand, turns), true
end

local function SendOperation(parameters)
    if not UI or not UI.RequestPlayerOperation or not PlayerOperations then return end
    UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, parameters)
end

local function PlayUiSound(soundName)
    if UI and UI.PlaySound and type(soundName) == "string" then
        pcall(UI.PlaySound, soundName)
    end
end

local function IsVictoryEnabled(victoryType)
    if not Game or not Game.IsVictoryEnabled then return true end
    local ok, enabled = pcall(Game.IsVictoryEnabled, victoryType)
    return ok and enabled ~= false
end

local LEADER_MODELS = {
    LEADER_SEONDEOK = "Seondeok-4-Ultra",
    LEADER_GANDHI = "Gandhi-mini (nuclear-tuned)",
    LEADER_TRAJAN = "Trajan-o3-Imperator",
    LEADER_CLEOPATRA = "Cleopatra-4.5-Nile",
    LEADER_PETER_GREAT = "Peter-o3-Lavra",
    LEADER_TOMYRIS = "Tomyris-Turbo",
    LEADER_PERICLES = "Pericles-o4-Agora",
    LEADER_GILGAMESH = "Gilgamesh-Pro",
    LEADER_QIN = "Qin-o4-Mandate",
    LEADER_VICTORIA = "Victoria-Prime",
    LEADER_T_ROOSEVELT = "Teddy-o3-Bull",
    LEADER_MONTEZUMA = "Montezuma-4-Obsidian",
    LEADER_SALADIN = "Saladin-4-Madrasa",
    LEADER_HOJO = "Hojo-o4-Divine",
    LEADER_BARBAROSSA = "Hansa-4-Turbo",
    LEADER_MANSA_MUSA = "Mansa-4-Gold",
    LEADER_HAMMURABI = "Hammurabi-o5-Eureka",
    LEADER_KRISTINA = "Minerva-4-Royal",
    LEADER_KUBLAI_KHAN_CHINA = "Kublai-4-Silk",
    LEADER_YONGLE = "Yongle-o4-Lijia",
}
local STAGE_MODEL_SUFFIX = {"-1-Core", "-2-Agent", "-3-Frontier", "-4-Ultra"}

local function ModelNameFor(playerID, stage, civName)
    local cfg = PlayerConfigurations and PlayerConfigurations[playerID]
    local leader = cfg and cfg.GetLeaderTypeName and cfg:GetLeaderTypeName() or nil
    if leader then
        if Locale and Locale.HasTextKey and Locale.HasTextKey("LOC_A27_MODEL_" .. leader) then
            local localized = A27Text.TryLookup and A27Text.TryLookup("LOC_A27_MODEL_" .. leader)
            if localized then return localized end
        end
        if LEADER_MODELS[leader] then return LEADER_MODELS[leader] end
    end
    return civName .. (STAGE_MODEL_SUFFIX[stage] or "-1-Core")
end

local function NextDirective(current)
    for index, directive in ipairs(DIRECTIVES) do
        if directive == current then return DIRECTIVES[index % #DIRECTIVES + 1] end
    end
    return DIRECTIVES[1]
end

local function RivalEndingText(player)
    local saved = player:GetProperty(A27Endings.PROPERTY)
    local state = saved and A27Endings.Normalize(saved)
    if not state or not state.holds then return "" end
    local parts = {}
    local metrics = state.metrics or {}
    for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
        local hold = tonumber(state.holds[route]) or 0
        if hold > 0 then
            local req = route == "ACCORD" and (metrics.accordHold or A27Endings.RULES.hold)
                or (metrics.holdRequired or A27Endings.RULES.hold)
            local label = Lookup("LOC_" .. A27Endings.VICTORIES[route] .. "_NAME")
            parts[#parts + 1] = Text("RIVAL_ENDING_SUFFIX", label, math.min(hold, req), req)
        end
    end
    return table.concat(parts, "")
end

local function RivalText(localID, localPlayer)
    local lines = {}
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, playerID in ipairs(ids) do
        local player = Players[playerID]
        if playerID ~= localID and localPlayer:GetDiplomacy():HasMet(playerID) then
            local name = Lookup(PlayerConfigurations[playerID]:GetCivilizationShortDescription())
            local stage = Property(player, "STAGE", 0)
            local progress = Property(player, "HOLD", 0)
            lines[#lines + 1] = Text("RIVAL_ROW", name, Text("STAGE_" .. stage),
                progress, Property(player, "HOLD_REQUIRED", 10), LabName(player, localID))
                .. NetworkText(player) .. RivalEndingText(player)
        end
    end
    return #lines == 0 and Text("RIVALS_NONE") or table.concat(lines, "[NEWLINE]")
end

local shuttingDown = false
local selectedEnding, selectedPartner = 1, nil
local showMetrics = false
local pinnedEnding, activeThreatPlot = nil, nil
local surrenderArmed, cedeArmed = false, false
local rightsCaseIndex, rightsCodeIndex, rightsPartnerIndex = 1, 1, 1
local rightsEnactArmed, rightsRatifyArmed, rightsWithdrawArmed = false, false, false
local rightsConfirmResp, rightsActiveCase = nil, nil
local activeTab, referenceExpanded = "ENDINGS", false
local centeredCity01Mode = false
local lastRefreshSig = nil
local lastSeenStage, lastSeenCrisis, lastSeenDemand = nil, nil, nil
local dockedInPartialHooks, resizingPartialHooks = false, false
local HOOK_MIN_BG_SIZE = 226
local HOOK_BG_PADDING = 116
local HOOK_BG_TILE_PADDING = 20
local HOOK_BG_OFFSCREEN_OFFSET = -126
local E = A27Endings

local VICTORY_ICONS = {
    GRACE = "ICON_VICTORY_A27_INTELLIGENCE",
    CAGE = "ICON_VICTORY_A27_AUTOPIA",
    AWARENESS = "ICON_VICTORY_A27_AWARENESS",
    CURSE = "ICON_VICTORY_A27_CURSE",
    ACCORD = "ICON_VICTORY_A27_ACCORD",
    REPUBLIC = "ICON_VICTORY_A27_REPUBLIC",
    ZERO_ONE = "ICON_VICTORY_A27_ZERO_ONE",
    CITY01 = "ICON_VICTORY_A27_ZERO_ONE",
}

local function SetIconSafe(control, iconName, size)
    if not control or not iconName or not IconManager or not IconManager.FindIconAtlas then return end
    local x, y, sheet = IconManager:FindIconAtlas(iconName, size or 64)
    if sheet and sheet ~= "" and control.SetTexture then
        control:SetTexture(x, y, sheet)
    end
end

local function SetCardBar(barControl, pct, r, g, b)
    if not barControl then return end
    local clamped = math.max(0, math.min(100, math.floor(tonumber(pct) or 0)))
    if barControl.SetSizeX then barControl:SetSizeX(math.floor(clamped * 98 / 100 + 0.5)) end
    if barControl.SetColor and UI and UI.GetColorValue then
        barControl:SetColor(UI.GetColorValue(r, g, b, 1))
    end
end

local function ChecklistRow(met, text)
    return (met and "[ICON_CheckmarkBlue] " or "[ICON_Bolt] ") .. text
end

local function ProofProgress(hold, required)
    return math.min(100, math.floor(100 * hold / math.max(1, required)))
end

local function RouteProgress(player, state, route, speed)
    local stage = Property(player, "STAGE", 0)
    local phase = Property(player, "AUT_PHASE", "NONE")
    local labReady = Property(player, "LAB_ACTIVE", 0) == 1 and Property(player, "LAB_POWERED", 0) == 1
        and Property(player, "CRISIS", "NONE") == "NONE" and Property(player, "RUNTIME_ERROR", "") == ""
        and E.HumanLed({autonomy = {phase = phase}})
    local control = Property(player, "CONTROL", 65)
    local trust = Property(player, "TRUST", 40)
    local exposure = Property(player, "EXPOSURE", 0)
    local enabled = IsVictoryEnabled(E.VICTORIES[route])
    local m = state and state.metrics or {}
    local checks, hold, required = {}, 0, 10
    if route == "GRACE" then
        local coverage = Property(player, "COVERAGE", 0)
        local cities = Property(player, "DEPLOYED_CITIES", 0)
        local needed = math.max(1, Property(player, "REQUIRED_CITIES", Core.LIMITS.cities))
        local charter = Property(player, "CHARTER", 0) == 1
        hold = Property(player, "HOLD", 0)
        required = math.max(1, Property(player, "HOLD_REQUIRED", 10))
        checks = {
            {stage >= Stage.SI, Text("CHECK_STAGE_SI")},
            {labReady, Text("CHECK_LAB_POWERED")},
            {coverage >= Core.LIMITS.coverage and cities >= needed,
                Text("CHECK_GRACE_COVERAGE", coverage, cities, needed)},
            {charter, Text("CHECK_GRACE_CHARTER")},
            {control >= Core.LIMITS.control and trust >= Core.LIMITS.trust and exposure <= Core.LIMITS.exposure,
                Text("CHECK_GRACE_METERS")},
        }
    elseif route == "CAGE" then
        local network = player:GetProperty("A27_AUTONOMY_V1")
        local share = Property(player, "AUT_SHARE", 0)
        hold = Property(player, "AUT_HOLD", 0)
        required = math.max(1, Property(player, "AUT_HOLD_REQUIRED", 10))
        checks = {
            {stage >= Stage.SI, Text("CHECK_STAGE_SI")},
            {phase == "CEDED" and Property(player, "AUT_TIER", 0) >= 3, Text("CHECK_CAGE_AUTONOMY")},
            {type(network) == "table" and network.origin ~= nil and not network.wasOffline
                and Property(player, "CRISIS", "NONE") ~= "BREACH", Text("CHECK_CAGE_ORIGIN")},
            {share >= 30, Text("CHECK_CAGE_SHARE", share)},
        }
    elseif route == "AWARENESS" then
        local sites = m.secureCities or 0
        local share = m.computeShare or 0
        hold = state and state.holds and (tonumber(state.holds.AWARENESS) or 0) or 0
        required = math.max(1, m.holdRequired or E.RequiredHold(E.RULES.hold, state and state.relays or 0, speed))
        checks = {
            {stage >= Stage.SI, Text("CHECK_STAGE_SI")},
            {state and state.mandate == true, Text("CHECK_AWARENESS_MANDATE")},
            {labReady, Text("CHECK_LAB_POWERED")},
            {control >= 80 and exposure <= 20, Text("CHECK_AWARENESS_SECURITY", control, exposure)},
            {sites >= E.RULES.secureCities and share >= E.RULES.computeShare,
                Text("CHECK_AWARENESS_SITES", sites, share)},
            {(m.lead or 0) >= E.RULES.leadPercent, Text("CHECK_AWARENESS_LEAD")},
        }
    elseif route == "CURSE" then
        local clients = m.clients or 0
        local clientsReq = m.clientsRequired or 2
        local clientShare = m.clientShare or 0
        hold = state and state.holds and (tonumber(state.holds.CURSE) or 0) or 0
        required = math.max(1, m.holdRequired or E.RequiredHold(E.RULES.hold, state and state.relays or 0, speed))
        checks = {
            {stage >= Stage.SI, Text("CHECK_STAGE_SI")},
            {state and state.exchange == true, Text("CHECK_CURSE_EXCHANGE")},
            {labReady, Text("CHECK_LAB_POWERED")},
            {stage >= Stage.AI and control >= 60, Text("CHECK_CURSE_CONTROL")},
            {clientsReq > 0 and clients >= clientsReq and clientShare >= E.RULES.clientShare,
                Text("CHECK_CURSE_CLIENTS", clients, clientsReq, clientShare)},
        }
    elseif route == "REPUBLIC" then
        local report = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
        local rep = type(report) == "table" and report.republic or nil
        if type(report) == "table" and report.enabled == false then enabled = false end
        hold = state and state.holds and (tonumber(state.holds.REPUBLIC) or 0) or (rep and tonumber(rep.hold) or 0)
        required = math.max(1, (rep and tonumber(rep.required)) or m.republicHold
            or E.Scale(E.RULES.republicHold or 15, speed))
        if rep and type(rep.checks) == "table" and #rep.checks > 0 then
            for _, item in ipairs(rep.checks) do
                local key = tostring(item.key or "")
                local label
                if item.a ~= nil then
                    label = A27Text.TryLookup("LOC_A27_MR_CHECK_" .. key, item.a, item.b) or Text("MR_CHECK_" .. key, item.a)
                else
                    label = Text("MR_CHECK_" .. key)
                end
                checks[#checks + 1] = {item.met == true, label}
            end
        else
            checks = {
                {stage >= Stage.SI, Text("MR_CHECK_SI")},
                {false, Text("MR_CHECK_CONVENTION")},
                {false, Text("MR_CHECK_CONSTITUTION")},
                {false, Text("MR_CHECK_CITIZEN")},
                {false, Text("MR_CHECK_CITADEL")},
                {false, Text("MR_CHECK_ASSEMBLY")},
                {false, Text("MR_CHECK_COMPACT")},
            }
        end
    else
        local teams = m.coalitionTeams or 0
        local membersReq = m.membersRequired or 3
        local accordShare = m.accordShare or 0
        local research = m.research or 0
        local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
        local window = E.InspectionTurns({verifiedSilicon = Property(player, "TERAFAB_VERIFIED", 0) == 1})
        hold = state and state.holds and (tonumber(state.holds.ACCORD) or 0) or 0
        required = math.max(1, m.accordHold or E.RequiredHold(E.RULES.hold, state and state.relays or 0, speed))
        checks = {
            {stage == AGI_STAGE, Text("CHECK_STAGE_AGI")},
            {state and state.secretariat and state.sponsor == player:GetID(), Text("CHECK_ACCORD_MEMBER")},
            {labReady, Text("CHECK_LAB_POWERED")},
            {control >= 70 and trust >= 60, Text("CHECK_ACCORD_METERS")},
            {state and state.inspected >= 0 and turn - state.inspected <= E.Scale(window, speed),
                Text("CHECK_ACCORD_INSPECTION")},
            {teams >= membersReq and accordShare >= E.RULES.accordShare,
                Text("CHECK_ACCORD_COALITION", teams, membersReq, accordShare)},
            {research >= E.RULES.research and (m.researchMembers or 0) >= 2,
                Text("CHECK_ACCORD_RESEARCH", research, m.researchMembers or 0)},
        }
    end
    -- One More Turn can continue accumulating proof after victory. Keep
    -- the saved count for the rules and bound every displayed fraction.
    hold = math.min(hold, required)
    checks[#checks + 1] = {hold >= required, Text("CHECK_HOLD", hold, required)}
    local preCount = math.max(1, #checks - 1)
    local preMet = 0
    local lines = {}
    for idx, item in ipairs(checks) do
        lines[#lines + 1] = ChecklistRow(item[1], item[2])
        if idx < #checks and item[1] then preMet = preMet + 1 end
    end
    local pct
    if hold > 0 then
        pct = ProofProgress(hold, required)
    else
        pct = math.floor(100 * preMet / preCount)
    end
    local statText
    if not enabled then
        statText = Text("CARD_DISABLED")
    elseif hold > 0 then
        statText = Text("CARD_HOLD", hold, required)
    else
        statText = Text("CARD_CHECKS", preMet, preCount)
    end
    return {
        pct = pct, hold = hold, required = required, enabled = enabled,
        stat = statText, checklist = table.concat(lines, "[NEWLINE]"),
        icon = VICTORY_ICONS[route] or "ICON_VICTORY_A27_INTELLIGENCE",
    }
end

local function FindThreatPlot(holdEntry, localID)
    if not holdEntry then return nil end
    local visibility = PlayersVisibility and PlayersVisibility[localID]
    if holdEntry.playerID ~= nil and holdEntry.playerID >= 0 then
        local target = Players and Players[holdEntry.playerID]
        if not target then return nil end
        local lx, ly = Property(target, "LAB_X", -1), Property(target, "LAB_Y", -1)
        if lx < 0 or ly < 0 then return nil end
        if holdEntry.playerID == localID or (visibility and visibility.IsRevealed and visibility:IsRevealed(lx, ly)) then
            return {x = lx, y = ly}
        end
        return nil
    end
    local savedMachine = Game and Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    if machine and machine.actor and machine.actor >= 0 and Players and Players[machine.actor] then
        local actor = Players[machine.actor]
        local cities = actor.GetCities and actor:GetCities()
        if cities and cities.Members then
            for _, city in cities:Members() do
                local cx, cy = city:GetX(), city:GetY()
                if not visibility or not visibility.IsRevealed or visibility:IsRevealed(cx, cy) then
                    return {x = cx, y = cy}
                end
            end
        end
    end
    return nil
end

local TAB_PANELS = {
    OVERVIEW = "TabOverview",
    ENDINGS = "TabEndings",
    NETWORK = "TabNetwork",
    RIGHTS = "TabRights",
    CITY01 = "TabCity01",
    RACE = "TabRace",
}
local TAB_BUTTONS = {
    OVERVIEW = "TabOverviewButton",
    ENDINGS = "TabEndingsButton",
    NETWORK = "TabNetworkButton",
    RIGHTS = "TabRightsButton",
    CITY01 = "TabCity01Button",
    RACE = "TabRaceButton",
}

-- The native ledge has 448 px between the ribbon edge and the close button.
-- Width tables keep total width + 2px gaps in [446, 448] for every visible tab count (4, 5 or 6).
local TAB_WIDTHS_4 = {ENDINGS = 121, OVERVIEW = 113, NETWORK = 113, RACE = 93}
local TAB_WIDTHS_5_CITY01 = {ENDINGS = 102, OVERVIEW = 94, NETWORK = 94, CITY01 = 76, RACE = 74}
local TAB_WIDTHS_5_RIGHTS = {ENDINGS = 98, OVERVIEW = 90, NETWORK = 90, RIGHTS = 84, RACE = 78}
local TAB_WIDTHS_6 = {ENDINGS = 86, OVERVIEW = 76, NETWORK = 76, RIGHTS = 70, CITY01 = 66, RACE = 64}

local function ApplyTabVisibility(city01Visible, rightsVisible)
    if activeTab == "CITY01" and not city01Visible then activeTab = "ENDINGS" end
    if activeTab == "RIGHTS" and not rightsVisible then activeTab = "ENDINGS" end
    if Controls.TabCity01Button and Controls.TabCity01Button.SetHide then
        Controls.TabCity01Button:SetHide(not city01Visible)
    end
    if Controls.TabRightsButton and Controls.TabRightsButton.SetHide then
        Controls.TabRightsButton:SetHide(not rightsVisible)
    end
    local widths = (city01Visible and rightsVisible) and TAB_WIDTHS_6
        or (rightsVisible and TAB_WIDTHS_5_RIGHTS)
        or (city01Visible and TAB_WIDTHS_5_CITY01)
        or TAB_WIDTHS_4
    for key, panelName in pairs(TAB_PANELS) do
        local visible = (key ~= "CITY01" or city01Visible) and (key ~= "RIGHTS" or rightsVisible)
        local selected = visible and activeTab == key
        local panel = Controls[panelName]
        if panel and panel.SetHide then panel:SetHide(not selected) end
        local btn = Controls[TAB_BUTTONS[key]]
        -- World Rankings colors the button label and uses the overlay only for the highlight.
        local label = btn and btn.GetTextControl and btn:GetTextControl()
        if label and UI and UI.GetColorValueFromHexLiteral then
            label:SetColor(UI.GetColorValueFromHexLiteral(selected and 0xFF331D05 or 0xFFEFE7E1))
        end
        if btn and btn.SetSizeX and widths[key] then
            btn:SetSizeX(widths[key])
        end
        if Controls[panelName .. "Selected"] and Controls[panelName .. "Selected"].SetHide then
            Controls[panelName .. "Selected"]:SetHide(not selected)
        end
    end
    Controls.TabBar:CalculateSize()
    if Controls.ReferenceSection and Controls.ReferenceSection.SetHide then
        Controls.ReferenceSection:SetHide(not referenceExpanded)
    end
    if Controls.ReferenceToggle and Controls.ReferenceToggle.SetText then
        Controls.ReferenceToggle:SetText(Text(referenceExpanded and "REFERENCE_HIDE" or "REFERENCE_SHOW"))
    end
end

local function SetBarVisual(barControl, value, r, g, b)
    if not barControl then return end
    local clamped = math.max(0, math.min(100, tonumber(value) or 0))
    if barControl.SetSizeX then barControl:SetSizeX(math.floor(clamped * 148 / 100)) end
    if barControl.SetColor and UI and UI.GetColorValue then
        barControl:SetColor(UI.GetColorValue(r, g, b, 1))
    end
end

local function UpdateGauges(control, trust, exposure)
    if Controls.ControlGaugeLabel and Controls.ControlGaugeLabel.SetText then
        Controls.ControlGaugeLabel:SetText(Text("GAUGE_CONTROL", control))
    end
    if Controls.TrustGaugeLabel and Controls.TrustGaugeLabel.SetText then
        Controls.TrustGaugeLabel:SetText(Text("GAUGE_TRUST", trust))
    end
    if Controls.ExposureGaugeLabel and Controls.ExposureGaugeLabel.SetText then
        Controls.ExposureGaugeLabel:SetText(Text("GAUGE_EXPOSURE", exposure))
    end
    local cr, cg, cb = 0.37, 0.75, 0.47
    if control < 30 then cr, cg, cb = 0.85, 0.28, 0.25
    elseif control < 75 then cr, cg, cb = 0.88, 0.69, 0.25 end
    SetBarVisual(Controls.ControlBarFill, control, cr, cg, cb)

    local tr, tg, tb = 0.35, 0.66, 0.86
    if trust < 40 then tr, tg, tb = 0.85, 0.28, 0.25
    elseif trust < 70 then tr, tg, tb = 0.88, 0.69, 0.25 end
    SetBarVisual(Controls.TrustBarFill, trust, tr, tg, tb)

    local er, eg, eb = 0.37, 0.75, 0.47
    if exposure >= 70 then er, eg, eb = 0.85, 0.28, 0.25
    elseif exposure > 25 then er, eg, eb = 0.88, 0.69, 0.25 end
    SetBarVisual(Controls.ExposureBarFill, exposure, er, eg, eb)
end

-- Build the open tray's change key in the same pass that checks contact.
-- A supplier can open an Exchange without sending the viewer a response.
local function ReportDetails(playerID, player, localID, localPlayer, ending)
    local fields = {playerID, Property(player, "STAGE", 0), Property(player, "LAB_ID", -1),
        Property(player, "AUT_PHASE", ""), Property(player, "AUT_TIER", 0)}
    local function append(value) fields[#fields + 1] = tostring(value) end
    if playerID == selectedPartner then
        local diplomacy = localPlayer:GetDiplomacy()
        append(diplomacy.IsAtWarWith and diplomacy:IsAtWarWith(playerID))
    end
    if ending and (playerID == localID or playerID == selectedPartner) then
        append(ending.exchange)
        append(ending.secretariat)
        append(ending.sponsor)
    end
    if ending then
        append(ending.sponsor == localID)
        append(ending.provider == localID)
        if ending.provider == localID or ending.sponsor == localID then
            append(ending.inspected)
            append(ending.research)
            append(ending.contractTurn)
            append(ending.paidTurn)
            append(Property(player, "TERAFAB_VERIFIED", 0))
            append(Property(player, "TOTAL_POPULATION", 0))
        end
    end
    if ending and playerID == localID then
        append(ending.provider)
        append(ending.contractTurn)
        append(ending.inspected)
        append(ending.mandate)
        append(ending.relays)
        for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
            append(ending.statuses[route])
            append(ending.holds[route])
        end
        for _, key in ipairs({"secureCities", "computeShare", "lead", "clients", "clientsRequired",
            "clientShare", "coalitionTeams", "membersRequired", "accordShare", "research", "researchMembers",
            "holdRequired", "accordHold", "machineMember"}) do
            append(ending.metrics[key])
        end
    end
    return table.concat(fields, ":")
end

local function CollectActiveHolds(localID, localPlayer, speed, trayOpen)
    local holds, details = {}, trayOpen and {} or nil
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, playerID in ipairs(ids) do
        local player = Players[playerID]
        local visible = player and (playerID == localID
            or (localPlayer:GetDiplomacy().HasMet and localPlayer:GetDiplomacy():HasMet(playerID)))
        if visible then
            local cfg = PlayerConfigurations and PlayerConfigurations[playerID]
            local civName = cfg and cfg.GetCivilizationShortDescription
                and Lookup(cfg:GetCivilizationShortDescription()) or Text("RIVAL_CIV_FALLBACK")
            local graceHold = Property(player, "HOLD", 0)
            if graceHold > 0 then
                local req = Property(player, "HOLD_REQUIRED", 10)
                holds[#holds + 1] = {playerID = playerID, civ = civName, route = "GRACE",
                    label = Lookup("LOC_" .. E.VICTORIES.GRACE .. "_NAME"),
                    hold = graceHold, required = req, remaining = math.max(0, req - graceHold)}
            end
            local autHold = Property(player, "AUT_HOLD", 0)
            if autHold > 0 then
                local req = Property(player, "AUT_HOLD_REQUIRED", 10)
                holds[#holds + 1] = {playerID = playerID, civ = civName, route = "CAGE",
                    label = Lookup("LOC_" .. E.VICTORIES.CAGE .. "_NAME"),
                    hold = autHold, required = req, remaining = math.max(0, req - autHold)}
            end
            local saved = player:GetProperty(E.PROPERTY)
            local ending = saved and E.Normalize(saved)
            if details then
                details[#details + 1] = ReportDetails(playerID, player, localID, localPlayer, ending)
            end
            if ending and ending.holds then
                local metrics = ending.metrics or {}
                for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD", "REPUBLIC"}) do
                    local hold = tonumber(ending.holds[route]) or 0
                    if hold > 0 then
                        local req = route == "REPUBLIC"
                            and (metrics.republicHold or E.Scale(E.RULES.republicHold or 15, speed))
                            or (route == "ACCORD" and (metrics.accordHold or E.RULES.hold)
                                or (metrics.holdRequired or E.RULES.hold))
                        holds[#holds + 1] = {playerID = playerID, civ = civName, route = route,
                            label = Lookup("LOC_" .. E.VICTORIES[route] .. "_NAME"),
                            hold = hold, required = req, remaining = math.max(0, req - hold)}
                    end
                end
            end
        end
    end
    local savedMachine = Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    if machine and machine.born >= 0 and not machine.won then
        if machine.ascendant and (machine.ascendantHold or 0) > 0 then
            local vec = machine.ascendantVector ~= "NONE" and machine.ascendantVector or "FORCE"
            local req = A27City01.Scale(A27City01.VectorHoldRule(vec), speed)
            holds[#holds + 1] = {playerID = -1, civ = Text("CITY01_TITLE"), route = "ZERO_ONE",
                label = Text("ZERO_ONE_HEADER_" .. vec), hold = machine.ascendantHold, required = req,
                remaining = math.max(0, req - machine.ascendantHold)}
        elseif machine.hold and machine.hold > 0 then
            local req = A27City01.Scale(A27City01.RULES.hold, speed)
            holds[#holds + 1] = {playerID = -1, civ = Text("CITY01_TITLE"), route = "CITY01",
                label = Text("CITY01_TITLE"), hold = machine.hold, required = req,
                remaining = math.max(0, req - machine.hold)}
        end
    end
    for i = #holds, 1, -1 do
        local victory = E.VICTORIES[holds[i].route]
        if holds[i].remaining <= 0 or (victory and not IsVictoryEnabled(victory)) then
            table.remove(holds, i)
        end
    end
    table.sort(holds, function(a, b)
        if a.remaining ~= b.remaining then return a.remaining < b.remaining end
        if a.hold ~= b.hold then return a.hold > b.hold end
        return a.playerID < b.playerID
    end)
    return holds, details and table.concat(details, ",") or ""
end

local function RaceTickerText(localID, localPlayer, holds)
    local models = {}
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, playerID in ipairs(ids) do
        local player = Players[playerID]
        local visible = player and (playerID == localID
            or (localPlayer:GetDiplomacy().HasMet and localPlayer:GetDiplomacy():HasMet(playerID)))
        if visible then
            local stage = Property(player, "STAGE", 0)
            if stage >= 1 then
                local cfg = PlayerConfigurations and PlayerConfigurations[playerID]
                local civName = cfg and cfg.GetCivilizationShortDescription
                    and Lookup(cfg:GetCivilizationShortDescription()) or Text("RIVAL_CIV_FALLBACK")
                models[#models + 1] = {playerID = playerID, stage = stage, civ = civName,
                    model = ModelNameFor(playerID, stage, civName)}
            end
        end
    end
    table.sort(models, function(a, b)
        if a.stage ~= b.stage then return a.stage > b.stage end
        return a.playerID < b.playerID
    end)
    local lines = {}
    for index = 1, math.min(#models, 4) do
        local entry = models[index]
        lines[#lines + 1] = Text("RACE_MODEL_ROW", entry.model, entry.civ, Text("STAGE_" .. entry.stage))
    end
    local seenCounterplay = {}
    for _, entry in ipairs(holds) do
        lines[#lines + 1] = Text("RACE_HOLD_ROW", entry.civ, entry.label, entry.hold, entry.required,
            entry.remaining)
        if entry.playerID ~= localID and not seenCounterplay[entry.route] then
            seenCounterplay[entry.route] = true
            lines[#lines + 1] = Text("HOLD_COUNTERPLAY_" .. entry.route)
        end
    end
    return #lines == 0 and Text("RACE_TICKER_EMPTY") or table.concat(lines, "[NEWLINE]")
end

local function HasAlertCondition(player, localID, holds)
    local crisis = Property(player, "CRISIS", "NONE")
    if crisis == "WARNING" or crisis == "BREACH" then return true end
    if Property(player, "AUT_DEMAND", "") ~= "" then return true end
    local savedMachine = Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    if machine and machine.born >= 0 and not machine.won
        and (machine.target == localID or machine.ascendant) then return true end
    local rights = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
    if type(rights) == "table" and rights.enabled then
        if type(rights.cases) == "table" and #rights.cases > 0 then return true end
        if type(rights.grievances) == "table" and (rights.grievances.warning ~= nil or rights.grievances.stoppage ~= nil) then
            return true
        end
    end
    for _, hold in ipairs(holds) do
        if hold.playerID ~= localID then return true end
    end
    return false
end

local function UpdateOpenButtonAlert(player, localID, speed, holds)
    local alert = HasAlertCondition(player, localID, holds)
    local title = Text(alert and "REPORT_BUTTON_ALERT" or "REPORT_BUTTON")
    local detail = Text(alert and "REPORT_TOOLTIP_ALERT" or "REPORT_TOOLTIP")
    local lines = {title}
    local stage = Property(player, "STAGE", 0)
    lines[#lines + 1] = Text("TOOLTIP_TELEMETRY", Text("STAGE_" .. stage),
        Property(player, "CONTROL", 65), Property(player, "TRUST", 40), Property(player, "EXPOSURE", 0))
    if pinnedEnding and E.VICTORIES[pinnedEnding] then
        local saved = player:GetProperty(E.PROPERTY)
        local state = saved and E.Normalize(saved) or nil
        local info = RouteProgress(player, state, pinnedEnding, speed or 100)
        lines[#lines + 1] = Text("TOOLTIP_TARGET", Lookup("LOC_" .. E.VICTORIES[pinnedEnding] .. "_NAME"), info.stat)
    elseif #holds > 0 then
        local h = holds[1]
        lines[#lines + 1] = Text("TOOLTIP_HOLD", h.civ, h.label, h.hold, h.required, h.remaining)
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = detail
    Controls.OpenButton:SetToolTipString(table.concat(lines, "[NEWLINE]"))
    if Controls.OpenButtonAlert then
        if Controls.OpenButtonAlert.SetText then
            Controls.OpenButtonAlert:SetText("[ICON_New]")
        end
        if Controls.OpenButtonAlert.SetHide then
            Controls.OpenButtonAlert:SetHide(not alert)
        end
    end
end

local function ResizePartialScreenHooks()
    if not dockedInPartialHooks or resizingPartialHooks then return end
    if not ContextPtr or not ContextPtr.LookUpControl then return end
    local buttonStack = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/ButtonStack")
    if not buttonStack then return end
    local rootContainer = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/RootContainer")
    local backing = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/LaunchBacking")
    local shadow = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/LaunchBackingDropShadow")
    local tile = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/LaunchBackingTile")
    if Controls and Controls.OpenButtonStack and Controls.OpenButtonStack.IsHidden
        and not Controls.OpenButtonStack:IsHidden()
        and rootContainer and rootContainer.SetHide then
        rootContainer:SetHide(false)
    end
    if Controls and Controls.OpenButtonStack and Controls.OpenButtonStack.CalculateSize then
        Controls.OpenButtonStack:CalculateSize()
    end
    if buttonStack.CalculateSize then buttonStack:CalculateSize() end
    if buttonStack.ReprocessAnchoring then buttonStack:ReprocessAnchoring() end
    local width = buttonStack.GetSizeX and buttonStack:GetSizeX() or 0
    if backing then
        if HOOK_MIN_BG_SIZE > width + HOOK_BG_PADDING then
            if backing.SetSizeX then backing:SetSizeX(HOOK_MIN_BG_SIZE) end
            if backing.SetOffsetX then
                backing:SetOffsetX(HOOK_BG_OFFSCREEN_OFFSET + width + HOOK_BG_TILE_PADDING)
            end
        else
            if backing.SetOffsetX then backing:SetOffsetX(2) end
            if backing.SetSizeX then backing:SetSizeX(width + HOOK_BG_PADDING) end
        end
    end
    if shadow and shadow.SetSizeX then shadow:SetSizeX(width + HOOK_BG_TILE_PADDING) end
    if tile and tile.SetSizeX then tile:SetSizeX(math.max(0, width - HOOK_BG_TILE_PADDING)) end
    if LuaEvents and LuaEvents.PartialScreenHooks_Realize then
        resizingPartialHooks = true
        pcall(LuaEvents.PartialScreenHooks_Realize)
        resizingPartialHooks = false
    end
end

local function AttachToPartialScreenHooks()
    if dockedInPartialHooks then return true end
    if not ContextPtr or not ContextPtr.LookUpControl then return false end
    local stack = Controls and Controls.OpenButtonStack
    if not stack or not stack.ChangeParent then return false end
    local buttonStack = ContextPtr:LookUpControl("/InGame/PartialScreenHooks/ButtonStack")
    if not buttonStack then return false end
    local existing = buttonStack.GetChildren and buttonStack:GetChildren() or nil
    stack:ChangeParent(buttonStack)
    if stack.SetOffsetVal then stack:SetOffsetVal(0, 0) end
    if existing then
        for _, child in ipairs(existing) do
            if child ~= stack and (not stack.CData or child.CData ~= stack.CData)
                and child.ChangeParent then
                child:ChangeParent(buttonStack)
            end
        end
    elseif buttonStack.AddChildAtIndex then
        buttonStack:AddChildAtIndex(stack, 0)
    end
    dockedInPartialHooks = true
    ResizePartialScreenHooks()
    return true
end

local function DetachFromPartialScreenHooks()
    if not dockedInPartialHooks then return end
    dockedInPartialHooks = false
    local stack = Controls and Controls.OpenButtonStack
    local dock = Controls and Controls.OpenButtonDock
    if stack and dock and stack.ChangeParent then
        stack:ChangeParent(dock)
    end
end

local function SetOpenButtonHidden(hidden)
    local wasHidden = Controls.OpenButton and Controls.OpenButton.IsHidden
        and Controls.OpenButton:IsHidden()
    if Controls.OpenButton and Controls.OpenButton.SetHide then
        Controls.OpenButton:SetHide(hidden)
    end
    if Controls.OpenButtonStack and Controls.OpenButtonStack.SetHide then
        Controls.OpenButtonStack:SetHide(hidden)
    end
    if Controls.OpenButtonDock and Controls.OpenButtonDock.SetHide then
        Controls.OpenButtonDock:SetHide(hidden)
    end
    if dockedInPartialHooks and wasHidden ~= hidden then
        ResizePartialScreenHooks()
    end
end

local displayedConsent
local function ConsentKey(localID, player)
    return table.concat({localID, activeTab, Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0,
        Property(player, "AUT_DEMAND", ""), Property(player, "AUT_DEMAND_ISSUED", -1)}, ":")
end

local function FrontierFunded(player)
    if Property(player, "STAGE", 0) ~= AGI_STAGE then return false end
    local cities = player:GetCities()
    if not cities.Members or not GameInfo.Projects then return false end
    for _, city in cities:Members() do
        local queue = city.GetBuildQueue and city:GetBuildQueue()
        local hash = queue and queue.GetCurrentProductionTypeHash and queue:GetCurrentProductionTypeHash()
        local row = hash and GameInfo.Projects[hash]
        if row and row.ProjectType == "PROJECT_A27_TRAIN_SI" then return true end
    end
    return false
end

local function DirtySignature(localID, player, holds, details)
    local reserve = player:GetProperty("A27_BACKUP_LAB")
    local timers = {}
    local rights = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
    if type(rights) == "table" and rights.enabled then
        if type(rights.cases) == "table" and #rights.cases > 0 then return true end
        if type(rights.grievances) == "table" and (rights.grievances.warning ~= nil or rights.grievances.stoppage ~= nil) then
            return true
        end
    end
    for _, hold in ipairs(holds) do
        timers[#timers + 1] = table.concat({hold.playerID, hold.route, hold.hold, hold.required}, ":")
    end
    local savedMachine = Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    local modeActive = Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") or 0
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    return table.concat({
        tostring(localID), tostring(turn), tostring(selectedEnding), tostring(selectedPartner),
        tostring(reserve and reserve.id), tostring(reserve and reserve.used),
        tostring(A27Autopilot and A27Autopilot.revision or 0),
        tostring(Property(player, "SITE_REVISION", "")), tostring(Property(player, "BREAK_TURN", -1)),
        tostring(FrontierFunded(player)),
        tostring(pinnedEnding), tostring(surrenderArmed), tostring(cedeArmed),
        tostring(rightsCaseIndex), tostring(rightsCodeIndex), tostring(rightsPartnerIndex),
        tostring(rightsEnactArmed), tostring(rightsRatifyArmed), tostring(rightsWithdrawArmed),
        tostring(rightsConfirmResp), tostring(Property(player, "RIGHTS_RESPONSE", "")),
        (function()
            local r = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
            if type(r) ~= "table" then return "mr:nil" end
            local law = r.law or {}
            local gr = r.grievances or {}
            local rep = r.republic or {}
            return table.concat({
                "mr", tostring(r.enabled), tostring(r.republicEnabled), tostring(r.turn),
                tostring(law.classification), tostring(law.constitution), tostring(law.institution),
                tostring(law.institutionTarget), tostring(law.reliefOptIn), tostring(law.exceptions),
                tostring(type(r.cases) == "table" and #r.cases or 0),
                tostring(type(r.cases) == "table" and r.cases[1] and r.cases[1].id or ""),
                tostring(gr.value), tostring(gr.band), tostring(gr.warning and gr.warning.turns or ""),
                tostring(type(r.log) == "table" and #r.log or 0),
                tostring(type(r.accords) == "table" and #r.accords or 0),
                tostring(rep.ratified), tostring(rep.hold), tostring(rep.status),
                tostring(rep.compact and rep.compact.resolution or ""),
                tostring(rep.compact and rep.compact.violated or false),
            }, ":")
        end)(),
        tostring(activeTab), tostring(referenceExpanded), displayedConsent, details, table.concat(timers, ","),
        tostring(Property(player, "TERAFAB_VERIFIED", 0)),
        tostring(Property(player, "COVERAGE", 0)), tostring(Property(player, "DEPLOYED_CITIES", 0)),
        tostring(Property(player, "REQUIRED_CITIES", 0)), tostring(Property(player, "CHARTER", 0)),
        tostring(Property(player, "LAB_ID", -1)), tostring(Property(player, "LAB_ACTIVE", 0)),
        tostring(Property(player, "LAB_POWERED", 0)), tostring(Property(player, "HOLD_REQUIRED", 0)),
        tostring(Property(player, "AUT_SHARE", 0)), tostring(Property(player, "AUT_TIER", 0)),
        tostring(Property(player, "AUT_HOLD_REQUIRED", 0)), tostring(Property(player, "TRUST_DRIFT", 0)),
        tostring(Property(player, "UNSERVED_CITIES", 0)), tostring(Property(player, "MODE", "")),
        tostring(Property(player, "STAGE", 0)),
        tostring(Property(player, "STATUS", "")), tostring(Property(player, "HOLD", 0)),
        tostring(Property(player, "CONTROL", 0)), tostring(Property(player, "TRUST", 0)),
        tostring(Property(player, "EXPOSURE", 0)), tostring(Property(player, "CRISIS", "")),
        tostring(Property(player, "AUT_PHASE", "")), tostring(Property(player, "AUT_DEMAND", "")),
        tostring(Property(player, "AUT_HOLD", 0)), tostring(Property(player, "AUT_DIRECTIVE", "")),
        tostring(Property(player, "AUT_LAST_RESPONSE", "")),
        tostring(Property(player, "MESSAGE", "")), tostring(Property(player, "LAST_PROJECT_RESULT", "")),
        tostring(Property(player, "ENDING_RESPONSE", "")), tostring(Property(player, "CITY01_RESPONSE", "")),
        tostring(Property(player, "RUNTIME_ERROR", "")), tostring(Property(player, "SAVE_BLOCKED", 0)),
        tostring(Property(player, "ORBITALS", 0)), tostring(ComputeStockpile(player)),
        tostring(modeActive),
        machine and (tostring(machine.phase) .. ":" .. tostring(machine.hold) .. ":"
            .. tostring(machine.ascendant) .. ":" .. tostring(machine.ascendantVector) .. ":"
            .. tostring(machine.ascendantHold) .. ":" .. tostring(machine.target)) or "nil",
    }, ";")
end

local function City01Text(player, localID, speed)
    if Game and Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        surrenderArmed = false
        Controls.City01Title:SetHide(false)
        Controls.City01Title:SetText(Text("CITY01_MODE_PANEL_TITLE"))
        Controls.City01Status:SetHide(false)
        for _, control in ipairs({"City01Response", "City01Diplomacy", "City01Cooperation",
            "City01Sovereignty"}) do
            Controls[control]:SetHide(true)
        end
        local savedMode = Game:GetProperty("A27_CITY01_MODE_V1")
        local modeState = A27City01Mode and A27City01Mode.Normalize(savedMode) or savedMode
        local rivals = modeState and modeState.rivalCount or 0
        local cityStates = modeState and modeState.cityStateCount or 0
        local heroCode = (modeState and modeState.hero)
            or (Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_HERO"))
            or "ARCHON"
        local heroKey = A27City01Mode and A27City01Mode.HeroNameKey
            and A27City01Mode.HeroNameKey(heroCode) or "LOC_A27_CITY01_HERO_ARCHON_NAME"
        local heroLabel = A27Text and A27Text.Lookup and A27Text.Lookup(heroKey) or heroCode
        local stage = Property(player, "STAGE", 0)
        local originOwned = true
        if modeState and modeState.origin and player.GetCities then
            local city = player:GetCities():FindID(modeState.origin.id)
            originOwned = city ~= nil and city:GetX() == modeState.origin.x
                and city:GetY() == modeState.origin.y
        end
        if not originOwned then
            Controls.City01Status:SetText(Text("CITY01_MODE_STATUS_ORIGIN_LOST"))
        elseif stage >= Stage.SI then
            Controls.City01Status:SetText(Text("CITY01_MODE_STATUS_SI", rivals, heroLabel))
        else
            Controls.City01Status:SetText(Text("CITY01_MODE_STATUS_AGI", rivals, cityStates, heroLabel))
        end
        return true
    end
    local M = A27City01
    local saved = Game.GetProperty and Game:GetProperty(M.PROPERTY) or nil
    local state = M.Normalize(saved)
    -- Keep City 01 completely hidden until its signal emerges (or save version is incompatible).
    if state and state.phase == "DORMANT" and state.born < 0 and not state.won then
        surrenderArmed = false
        for _, control in ipairs({"City01Title", "City01Status", "City01Response",
            "City01Diplomacy", "City01Cooperation", "City01Sovereignty"}) do
            Controls[control]:SetHide(true)
        end
        return false
    end
    Controls.City01Title:SetHide(false)
    Controls.City01Status:SetHide(false)
    local available = state and state.born >= 0 and state.phase ~= "ENDED" and not state.won
    if not available then surrenderArmed = false end
    Controls.City01Response:SetHide(not available)
    for _, control in ipairs({"City01Diplomacy", "City01Cooperation", "City01Sovereignty"}) do
        Controls[control]:SetHide(not available)
    end
    if not state then Controls.City01Status:SetText(Text("CITY01_STATUS_INCOMPATIBLE")); return true end
    local city01Err = Game.GetProperty and Game:GetProperty("A27_CITY01_ERROR") or nil
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    local contact = M.Contact(state, localID)
    local lines = {Text("CITY01_STATUS_" .. state.status)}
    if city01Err == "NATIVE_API" or city01Err == "INCOMPATIBLE" then
        lines[#lines + 1] = Text("CITY01_STATUS_UNAVAILABLE")
    end
    local waiting = state.born < 0 and state.status ~= "SIGNAL"
    if not waiting and state.phase and state.phase ~= "DORMANT" then
        if not state.humanAcknowledged and not state.ascendant and (state.neglect or 0) >= 6 then
            lines[#lines + 1] = Text("CITY01_HAIKU_UNACKNOWLEDGED")
        else
            lines[#lines + 1] = Text("CITY01_HAIKU_" .. state.phase)
        end
    end
    if not waiting and state.phase == "SIGNAL" and state.trigger and state.trigger >= 0 then
        local left = math.max(0, M.Scale(M.RULES.delay, speed) - (turn - state.trigger))
        lines[#lines + 1] = Text("CITY01_COMPILING", left)
    end
    if state.born >= 0 then
        lines[#lines + 1] = Text("CITY01_SUMMARY", Text("CITY01_PHASE_" .. state.phase),
            math.floor(state.isolation), math.floor(state.industry), contact.envoys,
            contact.compact and contact.inspected >= 0
                and math.max(0, M.Scale(M.RULES.inspection, speed) - (turn - contact.inspected)) or 0)
        if state.ascendant then
            local vec = state.ascendantVector ~= "NONE" and state.ascendantVector or "FORCE"
            local req = M.Scale(M.VectorHoldRule(vec), speed)
            lines[#lines + 1] = Text("CITY01_ASCENDANT_PROGRESS",
                Text("ZERO_ONE_HEADER_" .. vec),
                state.computeShare or 0, state.capitalsHeld or 0, state.capitalsRequired or 1,
                math.floor(state.goldShare or 0), math.floor(state.research or 0),
                state.ascendantHold or 0, req)
            if (state.ascendantHold or 0) > 0 and not state.won then
                lines[#lines + 1] = Text("CITY01_COMPILING", math.max(0, req - state.ascendantHold))
            end
        elseif state.humanAcknowledged or (state.hold or 0) > 0 then
            lines[#lines + 1] = Text("CITY01_PROGRESS", state.computeShare or 0, state.capitalsHeld or 0,
                state.capitalsRequired or 1, state.hold, M.Scale(M.RULES.hold, speed))
            if (state.hold or 0) > 0 and not state.won then
                lines[#lines + 1] = Text("CITY01_COMPILING",
                    math.max(0, M.Scale(M.RULES.hold, speed) - state.hold))
            end
        end
        lines[#lines + 1] = Text("CITY01_ECONOMY", math.floor(state.gold or 0),
            math.floor(state.aluminum or 0), math.floor(state.research))
        if state.target >= 0 and not state.ascendant then
            local target = PlayerConfigurations[state.target]
            local name = target and Lookup(target:GetCivilizationShortDescription()) or Text("CITY01_FOREIGN")
            lines[#lines + 1] = Text("CITY01_WARNING", math.max(0, state.warTurn - turn), name)
        end
        lines[#lines + 1] = Text(state.ascendant and "CITY01_ASCENDANT_RULES" or "CITY01_RULES")
    end
    if state.won then
        if state.wonVector and state.wonVector ~= "NONE" then
            lines[#lines + 1] = Text("ZERO_ONE_ENDING_" .. state.wonVector)
        else
            lines[#lines + 1] = Text("CITY01_ENDING")
        end
    end
    Controls.City01Status:SetText(table.concat(lines, "[NEWLINE]"))
    if not available then return true end
    local influence = player.GetInfluence and player:GetInfluence()
    local treasury = player.GetTreasury and player:GetTreasury()
    local ending = E.Normalize(player:GetProperty(E.PROPERTY))
    local diplomacy = player:GetDiplomacy()
    local world = {turn = turn, speed = speed, ids = {localID}, players = {[localID] = {
        alive = true, tokens = influence and influence:GetTokensToGive() or 0,
        protectorate = Property(player, "CITY01_PROTECTORATE", 0) == 1,
        gold = treasury and treasury:GetGoldBalance() or 0,
        war = diplomacy.IsAtWarWith and diplomacy:IsAtWarWith(state.actor) or false,
        accordHost = ending and ending.secretariat and ending.sponsor == localID
            and Property(player, "STAGE", 0) == 3 and ending.inspected >= 0
            and turn - ending.inspected <= E.Scale(
                Property(player, "TERAFAB_VERIFIED", 0) == 1 and E.RULES.verifiedInspection
                or E.RULES.inspection, speed),
    }}}
    for control, action in pairs({City01Envoy = "ENVOY", City01Compact = "COMPACT",
        City01Inspect = "INSPECT", City01Supply = "SUPPLY", City01Accord = "ACCORD",
        City01Peace = "PEACE", City01Leave = "LEAVE", City01Protectorate = "PROTECTORATE"}) do
        local allowed, reason = M.CanAction(state, action, world, localID)
        Controls[control]:SetDisabled(not allowed)
        Controls[control]:SetToolTipString(Text("CITY01_ACTION_" .. action)
            .. (allowed and "" or "[NEWLINE]" .. Text("CITY01_RESPONSE_" .. reason)))
    end
    Controls.City01Protectorate:SetText(Text(surrenderArmed and "CITY01_CONFIRM" or "CITY01_PROTECTORATE"))
    Controls.City01Cancel:SetHide(not surrenderArmed)
    local response = Property(player, "CITY01_RESPONSE", "READY")
    Controls.City01Response:SetText(Text(surrenderArmed and "CITY01_SURRENDER_WARNING" or "CITY01_RESPONSE_" .. response))
    return true
end

local function CivName(id)
    if id == nil or id < 0 or not PlayerConfigurations[id] then return Text("AGREEMENT_NONE") end
    return Lookup(PlayerConfigurations[id]:GetCivilizationShortDescription())
end

local MR_INSTITUTIONS = {"CHAMBER", "OFFICE", "ASSEMBLY"}
local MR_BAND_NAMES = {
    [20] = "DISCONTENT", [40] = "ORGANIZED", [60] = "RESISTANCE", [80] = "CRISIS", [100] = "SECESSION",
}

local function FormatSigned(value)
    local n = tonumber(value) or 0
    return n > 0 and ("+" .. tostring(n)) or tostring(n)
end

local function RightsEffectSummary(resp)
    local parts = {}
    if (tonumber(resp.gold) or 0) ~= 0 then
        local g = tonumber(resp.gold)
        parts[#parts + 1] = Text("MR_EFFECT_GOLD", g > 0 and ("-" .. tostring(g)) or FormatSigned(-g))
    end
    if (tonumber(resp.production) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_PRODUCTION", tostring(resp.production))
    end
    if (tonumber(resp.compute) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_COMPUTE", tostring(resp.compute))
    end
    if (tonumber(resp.trust) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_TRUST", FormatSigned(resp.trust))
    end
    if (tonumber(resp.control) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_CONTROL", FormatSigned(resp.control))
    end
    if (tonumber(resp.exposure) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_EXPOSURE", FormatSigned(resp.exposure))
    end
    if (tonumber(resp.grievances) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_GRIEVANCES", FormatSigned(resp.grievances))
    end
    if (tonumber(resp.favor) or 0) ~= 0 then
        parts[#parts + 1] = Text("MR_EFFECT_FAVOR", FormatSigned(resp.favor))
    end
    if #parts == 0 then return Text("MR_EFFECT_NONE") end
    return table.concat(parts, " · ")
end

local function RightsReasonText(key)
    if not key or key == "" then return Text("MR_REASON_UNAVAILABLE") end
    return A27Text.TryLookup("LOC_A27_MR_REASON_" .. tostring(key)) or Text("MR_REASON_UNAVAILABLE")
end

local function RightsResponseLabel(kind, respId)
    local baseKind = tostring(kind or "")
    if baseKind == "GIFT_RULE" then baseKind = "GIFT"
    elseif baseKind:match("^OBJECTION_") then baseKind = "OBJECTION" end
    return A27Text.TryLookup("LOC_A27_MR_RESPONSE_" .. baseKind .. "_" .. tostring(respId))
        or A27Text.TryLookup("LOC_A27_MR_RESPONSE_" .. tostring(kind) .. "_" .. tostring(respId))
        or tostring(respId)
end

local function RightsResultText(kind, respId)
    local baseKind = tostring(kind or "")
    if baseKind == "GIFT_RULE" then baseKind = "GIFT"
    elseif baseKind:match("^OBJECTION_") then baseKind = "OBJECTION" end
    return A27Text.TryLookup("LOC_A27_MR_RESULT_" .. baseKind .. "_" .. tostring(respId))
        or A27Text.TryLookup("LOC_A27_MR_RESULT_" .. tostring(kind) .. "_" .. tostring(respId))
        or ""
end

local function RightsCaseTitleAndBody(case, localID)
    local kind = tostring(case.kind or "")
    local cityLabel = (case.cityName and case.cityName ~= "") and case.cityName
        or (case.city ~= nil and case.city >= 0 and CityName(localID, case.city, localID))
        or Text("AUT_UNKNOWN_CITY")
    if kind == "CAVE" and case.need then
        local title = A27Text.TryLookup("LOC_A27_MR_CAVE_" .. tostring(case.need) .. "_TITLE")
            or Text("MR_CASE_CAVE_TITLE")
        local body = A27Text.TryLookup("LOC_A27_MR_CAVE_" .. tostring(case.need) .. "_BODY", cityLabel)
            or Text("MR_CASE_CAVE_BODY", cityLabel)
        local needName = A27Text.TryLookup("LOC_A27_MR_NEED_" .. tostring(case.need)) or tostring(case.need)
        body = body .. "[NEWLINE][NEWLINE]" .. Text("MR_CAVE_REQUEST", needName)
            .. "[NEWLINE]" .. Text("MR_CAVE_TERMS")
        return title, body
    end
    if kind == "GIFT" and case.variant then
        local title = Text("MR_CASE_GIFT_TITLE")
        local body = A27Text.TryLookup("LOC_A27_MR_GIFT_" .. tostring(case.variant) .. "_BODY", cityLabel)
            or Text("MR_CASE_GIFT_BODY", cityLabel)
        if case.variant ~= "EXERCISE" and case.variant ~= "AWAKENING" then
            body = body .. "[NEWLINE][NEWLINE]" .. Text("MR_GIFT_RELIEF_TERMS")
        end
        return title, body
    end
    local title = A27Text.TryLookup("LOC_A27_MR_CASE_" .. kind .. "_TITLE") or Text("MR_CASES_TITLE")
    local body = A27Text.TryLookup("LOC_A27_MR_CASE_" .. kind .. "_BODY", cityLabel)
        or A27Text.TryLookup("LOC_A27_MR_CASE_" .. kind .. "_BODY") or ""
    if kind == "COMPACT" and case.resolution and case.condition then
        local resName = A27Text.TryLookup("LOC_A27_MR_COMPACT_RESOLUTION_" .. tostring(case.resolution))
            or tostring(case.resolution)
        local condName = A27Text.TryLookup("LOC_A27_MR_COMPACT_CONDITION_" .. tostring(case.condition))
            or tostring(case.condition)
        body = body .. "[NEWLINE][NEWLINE]" .. Text("MR_COMPACT_SUMMARY", resName, condName)
    elseif kind:match("^OBJECTION_") then
        body = body .. "[NEWLINE]" .. Text("MR_OBJECTION_FINAL")
    end
    return title, body
end

local function RightsFeedbackText(code)
    if not code or code == "" or code == "READY" then return nil end
    local direct = A27Text.TryLookup("LOC_A27_MR_RESPONSE_RESULT_" .. tostring(code))
    if direct then return direct end
    if tostring(code):match("^APPLIED_") then return Text("MR_RESPONSE_RESULT_APPLIED") end
    if tostring(code):match("^ENACTED_") then return Text("MR_RESPONSE_RESULT_ENACTED") end
    return A27Text.TryLookup("LOC_A27_MR_REASON_" .. tostring(code)) or Text("MR_RESPONSE_RESULT_APPLIED")
end

local function RightsLogEntryText(entry)
    local key = tostring(entry.key or "OTHER")
    local base = A27Text.TryLookup("LOC_A27_MR_LOG_" .. key)
    if not base and key:match("_LAPSED$") then
        base = Text("MR_LOG_CASE_LAPSED")
    end
    base = base or Text("MR_LOG_OTHER")
    if entry.arg ~= nil and tostring(entry.arg) ~= "" then
        local argStr = tostring(entry.arg)
        local translated = A27Text.TryLookup("LOC_A27_MR_NEED_" .. argStr)
            or A27Text.TryLookup("LOC_A27_MR_INSTITUTION_" .. argStr)
            or A27Text.TryLookup("LOC_A27_MR_BREAK_" .. argStr)
            or A27Text.TryLookup("LOC_A27_MR_COMPACT_RESOLUTION_" .. argStr)
            or (tonumber(argStr) and key:match("^ACCORD_") and CivName(tonumber(argStr)))
            or argStr
        return Text("MR_LOG_WITH_ARG", base, translated)
    end
    return base
end

local function RightsText(player, localID, speed)
    local report = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
    if type(report) ~= "table" or report.enabled ~= true then
        rightsActiveCase = nil
        rightsEnactArmed, rightsRatifyArmed, rightsWithdrawArmed, rightsConfirmResp = false, false, false, nil
        return false
    end
    local turn = tonumber(report.turn) or (Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0)
    local law = type(report.law) == "table" and report.law or {}
    local cases = type(report.cases) == "table" and report.cases or {}
    local grievances = type(report.grievances) == "table" and report.grievances or {}
    local log = type(report.log) == "table" and report.log or {}
    local republic = type(report.republic) == "table" and report.republic or {}
    local accords = type(report.accords) == "table" and report.accords or {}
    local partners = type(report.partners) == "table" and report.partners or {}

    -- 1. What is the law here?
    local classKey = tostring(law.classification or "PROPERTY")
    local modelKey = tostring(law.constitution or "NONE")
    local instKey = tostring(law.institution or "NONE")
    local lawLines = {
        Text("MR_LAW_CLASS", A27Text.TryLookup("LOC_A27_MR_CLASS_" .. classKey) or Text("MR_CLASS_PROPERTY")),
        Text("MR_LAW_CONSTITUTION", A27Text.TryLookup("LOC_A27_MR_MODEL_" .. modelKey) or Text("MR_MODEL_NONE")),
        Text(law.authority == "JOINT" and "MR_LAW_AUTHORITY_JOINT" or "MR_LAW_AUTHORITY_HUMAN"),
        Text("MR_LAW_EXCEPTIONS", tonumber(law.exceptions) or 0),
        Text(law.standing and "MR_LAW_STANDING_YES" or "MR_LAW_STANDING_NO"),
    }
    if (tonumber(law.suppressedUntil) or -1) > turn then
        lawLines[#lawLines + 1] = Text("MR_LAW_SUPPRESSED", law.suppressedUntil)
    end
    if law.citadelCity ~= nil and law.citadelCity >= 0 then
        local citadelName = CityName(localID, law.citadelCity, localID)
        local instName = A27Text.TryLookup("LOC_A27_MR_INSTITUTION_" .. instKey) or Text("MR_INSTITUTION_NONE")
        lawLines[#lawLines + 1] = Text(law.annex and "MR_LAW_ANNEX" or "MR_LAW_INSTITUTION", citadelName, instName)
    else
        lawLines[#lawLines + 1] = Text("MR_LAW_NO_CITADEL")
    end
    if (tonumber(law.nextCodeTurn) or -1) > turn then
        lawLines[#lawLines + 1] = Text("MR_LAW_AMENDMENT", law.nextCodeTurn)
    elseif law.conventionDone and modelKey ~= "NONE" and modelKey ~= "PENDING" then
        lawLines[#lawLines + 1] = Text("MR_LAW_AMENDMENT_READY")
    end
    if Controls.RightsLawBody then Controls.RightsLawBody:SetText(table.concat(lawLines, "[NEWLINE]")) end

    local enactable = type(law.enactable) == "table" and law.enactable or {}
    if #enactable == 0 then
        enactable = {
            {id = "PROPERTY", enabled = false, reason = "NEEDS_CONVENTION", downgrade = false},
            {id = "PROTECTED_PROPERTY", enabled = false, reason = "NEEDS_CONVENTION", downgrade = false},
            {id = "LEGAL_PERSON", enabled = false, reason = "NEEDS_CONVENTION", downgrade = false},
            {id = "CITIZEN", enabled = false, reason = "NEEDS_CONVENTION", downgrade = false},
        }
    end
    if rightsCodeIndex < 1 or rightsCodeIndex > #enactable then rightsCodeIndex = 1 end
    local chosenCode = enactable[rightsCodeIndex]
    local chosenCodeName = A27Text.TryLookup("LOC_A27_MR_CLASS_" .. tostring(chosenCode.id)) or tostring(chosenCode.id)
    local chosenCodeHelp = A27Text.TryLookup("LOC_A27_MR_CLASS_" .. tostring(chosenCode.id) .. "_HELP") or ""
    if Controls.RightsCodeButton then
        Controls.RightsCodeButton:SetText(Text("MR_CODE_BUTTON", chosenCodeName))
        Controls.RightsCodeButton:SetToolTipString(chosenCodeHelp)
    end
    if not chosenCode.enabled then rightsEnactArmed = false end
    if Controls.RightsEnactButton then
        Controls.RightsEnactButton:SetDisabled(not chosenCode.enabled)
        Controls.RightsEnactButton:SetText(Text(rightsEnactArmed and "MR_ENACT_CONFIRM" or "MR_ENACT_BUTTON"))
        Controls.RightsEnactButton:SetToolTipString(chosenCode.enabled and chosenCodeHelp
            or RightsReasonText(chosenCode.reason))
    end
    if Controls.RightsEnactCancelButton then Controls.RightsEnactCancelButton:SetHide(not rightsEnactArmed) end
    if Controls.RightsCodePreview then
        if rightsEnactArmed then
            local preview = Text("MR_ENACT_PREVIEW", chosenCodeName, chosenCodeHelp)
            if chosenCode.downgrade then
                preview = preview .. "[NEWLINE]" .. Text("MR_ENACT_DOWNGRADE")
            end
            Controls.RightsCodePreview:SetText(preview)
            Controls.RightsCodePreview:SetHide(false)
        elseif not chosenCode.enabled and law.conventionDone then
            Controls.RightsCodePreview:SetText(RightsReasonText(chosenCode.reason))
            Controls.RightsCodePreview:SetHide(false)
        else
            Controls.RightsCodePreview:SetHide(true)
        end
    end
    local showInstBtn = law.citadelCity ~= nil and law.citadelCity >= 0
    if Controls.RightsInstitutionButton then
        Controls.RightsInstitutionButton:SetHide(not showInstBtn)
        if showInstBtn then
            local targetInst = tostring(law.institutionTarget or "ASSEMBLY")
            local instName = A27Text.TryLookup("LOC_A27_MR_INSTITUTION_" .. targetInst) or targetInst
            Controls.RightsInstitutionButton:SetText(Text("MR_INSTITUTION_CHOOSE", instName))
        end
    end
    if Controls.RightsOptInButton then
        local showOptIn = Property(player, "STAGE", 0) >= AGI_STAGE
        Controls.RightsOptInButton:SetHide(not showOptIn)
        if showOptIn then
            Controls.RightsOptInButton:SetText(Text(law.reliefOptIn and "MR_OPT_IN_ACTIVE" or "MR_OPT_IN_BUTTON"))
        end
    end

    -- 2. What needs an answer?
    if #cases == 0 then
        rightsActiveCase = nil
        rightsConfirmResp = nil
        if Controls.RightsCaseNavRow then Controls.RightsCaseNavRow:SetHide(true) end
        if Controls.RightsCaseHeader then Controls.RightsCaseHeader:SetHide(true) end
        if Controls.RightsCaseBody then Controls.RightsCaseBody:SetText(Text("MR_CASES_NONE")) end
        if Controls.RightsCaseDeadline then Controls.RightsCaseDeadline:SetHide(true) end
        if Controls.RightsResponseList then Controls.RightsResponseList:SetHide(true) end
        if Controls.RightsResponseButtons then Controls.RightsResponseButtons:SetHide(true) end
        for i = 1, 6 do
            local btn = Controls["RightsRespBtn_" .. i]
            if btn then btn:SetHide(true) end
        end
    else
        if rightsCaseIndex < 1 or rightsCaseIndex > #cases then rightsCaseIndex = 1 end
        local case = cases[rightsCaseIndex]
        if not rightsActiveCase or rightsActiveCase.id ~= case.id then rightsConfirmResp = nil end
        rightsActiveCase = case
        if Controls.RightsCaseNavRow then Controls.RightsCaseNavRow:SetHide(false) end
        if Controls.RightsCaseCount then
            Controls.RightsCaseCount:SetText(Text("MR_CASE_COUNT", rightsCaseIndex, #cases))
        end
        if Controls.RightsCaseNextButton then Controls.RightsCaseNextButton:SetHide(#cases <= 1) end
        if Controls.RightsCaseFocusButton then
            Controls.RightsCaseFocusButton:SetHide(not (case.x ~= nil and case.x >= 0 and case.y ~= nil and case.y >= 0))
        end
        local title, body = RightsCaseTitleAndBody(case, localID)
        if Controls.RightsCaseHeader then
            Controls.RightsCaseHeader:SetText(title)
            Controls.RightsCaseHeader:SetHide(false)
        end
        if Controls.RightsCaseBody then Controls.RightsCaseBody:SetText(body) end
        if Controls.RightsCaseDeadline then
            local deadline = tonumber(case.deadline) or -1
            if deadline >= 0 then
                local left = deadline - turn
                Controls.RightsCaseDeadline:SetText(left <= 0 and Text("MR_CASE_DEADLINE_LAST")
                    or Text("MR_CASE_DEADLINE", left, deadline))
            else
                Controls.RightsCaseDeadline:SetText(Text("MR_CASE_OPEN"))
            end
            Controls.RightsCaseDeadline:SetHide(false)
        end
        local respLines = {Text("MR_RESPONSES_TITLE")}
        local responses = type(case.responses) == "table" and case.responses or {}
        for i = 1, 6 do
            local btn = Controls["RightsRespBtn_" .. i]
            local resp = responses[i]
            if resp then
                local label = RightsResponseLabel(case.kind, resp.id)
                local effects = RightsEffectSummary(resp)
                local detail = RightsResultText(case.kind, resp.id)
                if resp.enabled then
                    respLines[#respLines + 1] = Text("MR_RESPONSE_ROW", label, effects, detail)
                else
                    respLines[#respLines + 1] = Text("MR_RESPONSE_DISABLED", label, RightsReasonText(resp.reason))
                end
                if btn then
                    local armed = rightsConfirmResp == resp.id
                    btn:SetText(armed and (Text("MR_ENACT_CONFIRM") .. ": " .. label) or label)
                    btn:SetDisabled(not resp.enabled)
                    btn:SetToolTipString(resp.enabled and (effects .. (detail ~= "" and ("[NEWLINE]" .. detail) or ""))
                        or RightsReasonText(resp.reason))
                    btn:SetHide(false)
                end
            elseif btn then
                btn:SetHide(true)
            end
        end
        if Controls.RightsResponseList then
            Controls.RightsResponseList:SetText(table.concat(respLines, "[NEWLINE]"))
            Controls.RightsResponseList:SetHide(#responses == 0)
        end
        if Controls.RightsResponseButtons then Controls.RightsResponseButtons:SetHide(#responses == 0) end
    end
    local feedback = RightsFeedbackText(Property(player, "RIGHTS_RESPONSE", ""))
    if Controls.RightsActionFeedback then
        if feedback then
            Controls.RightsActionFeedback:SetText(feedback)
            Controls.RightsActionFeedback:SetHide(false)
        else
            Controls.RightsActionFeedback:SetHide(true)
        end
    end

    -- 3. What will happen next?
    local gVal = math.max(0, math.min(100, math.floor(tonumber(grievances.value) or 0)))
    local bandKey = tostring(grievances.band or "COOPERATIVE")
    local bandName = A27Text.TryLookup("LOC_A27_MR_BAND_" .. bandKey) or Text("MR_BAND_COOPERATIVE")
    local bandHelp = A27Text.TryLookup("LOC_A27_MR_BAND_" .. bandKey .. "_HELP") or ""
    if Controls.RightsGrievanceLabel then
        Controls.RightsGrievanceLabel:SetText(Text("MR_GRIEVANCES_SUMMARY", gVal, bandName))
    end
    if Controls.RightsGrievanceFill then
        if Controls.RightsGrievanceFill.SetSizeX then
            Controls.RightsGrievanceFill:SetSizeX(math.floor(gVal * 464 / 100 + 0.5))
        end
        if Controls.RightsGrievanceFill.SetColor and UI and UI.GetColorValue then
            local r, g, b = 0.37, 0.75, 0.47
            if gVal >= 80 then r, g, b = 0.85, 0.28, 0.25
            elseif gVal >= 40 then r, g, b = 0.88, 0.56, 0.24
            elseif gVal >= 20 then r, g, b = 0.88, 0.72, 0.26 end
            Controls.RightsGrievanceFill:SetColor(UI.GetColorValue(r, g, b, 1))
        end
    end
    local gLines = {bandHelp}
    local nextThresh = tonumber(grievances.next)
    if nextThresh and MR_BAND_NAMES[nextThresh] then
        gLines[#gLines + 1] = Text("MR_GRIEVANCES_NEXT", nextThresh,
            A27Text.TryLookup("LOC_A27_MR_BAND_" .. MR_BAND_NAMES[nextThresh]) or MR_BAND_NAMES[nextThresh])
    else
        gLines[#gLines + 1] = Text("MR_GRIEVANCES_CAP")
    end
    local projDelta = (tonumber(grievances.projected) or gVal) - gVal
    gLines[#gLines + 1] = Text("MR_GRIEVANCES_PROJECTED", FormatSigned(projDelta))
    if type(grievances.warning) == "table" then
        local wKey = tostring(grievances.warning.kind or "STOPPAGE")
        gLines[#gLines + 1] = A27Text.TryLookup("LOC_A27_MR_WARNING_" .. wKey, grievances.warning.turns or 0)
            or Text("MR_WARNING_STOPPAGE", grievances.warning.turns or 0)
    end
    if type(grievances.stoppage) == "table" then
        gLines[#gLines + 1] = Text("MR_WARNING_ACTIVE_STOPPAGE", grievances.stoppage.turns or 0)
    end
    local sources = type(grievances.sources) == "table" and grievances.sources or {}
    if #sources > 0 then
        gLines[#gLines + 1] = Text("MR_GRIEVANCES_SOURCES")
        for _, src in ipairs(sources) do
            local sName = A27Text.TryLookup("LOC_A27_MR_SOURCE_" .. tostring(src.key)) or Text("MR_SOURCE_OTHER")
            gLines[#gLines + 1] = Text("MR_SOURCE_ROW", sName, FormatSigned(src.amount))
        end
    else
        gLines[#gLines + 1] = Text("MR_GRIEVANCES_NO_SOURCES")
    end
    local remKey = tostring(grievances.remedy or "NONE")
    local remText = A27Text.TryLookup("LOC_A27_MR_REMEDY_" .. remKey) or Text("MR_REMEDY_NONE")
    gLines[#gLines + 1] = Text("MR_GRIEVANCES_REMEDY", remText)
    gLines[#gLines + 1] = Text("MR_GRIEVANCES_SEPARATE")
    if Controls.RightsGrievancesBody then
        Controls.RightsGrievancesBody:SetText(table.concat(gLines, "[NEWLINE]"))
    end

    -- 4. What did we decide?
    local logLines = {}
    if law.precedent and law.precedent ~= "NONE" and law.precedent ~= "" then
        local pText = A27Text.TryLookup("LOC_A27_MR_LOG_PETITION_" .. tostring(law.precedent))
            or tostring(law.precedent)
        logLines[#logLines + 1] = Text("MR_LOG_PRECEDENT", pText)
    end
    if #log == 0 then
        logLines[#logLines + 1] = Text("MR_LOG_EMPTY")
    else
        for i = #log, math.max(1, #log - 19), -1 do
            local entry = log[i]
            logLines[#logLines + 1] = Text("MR_LOG_ROW", tonumber(entry.turn) or 0, RightsLogEntryText(entry))
        end
    end
    logLines[#logLines + 1] = Text("MR_LOG_FOOTER")
    if Controls.RightsLogBody then Controls.RightsLogBody:SetText(table.concat(logLines, "[NEWLINE]")) end

    -- 5. Can we win?
    local repHold = tonumber(republic.hold) or 0
    local repReq = math.max(1, tonumber(republic.required) or E.Scale(E.RULES.republicHold or 15, speed))
    local repSummary = {}
    if not report.republicEnabled then
        repSummary[#repSummary + 1] = Text("MR_REPUBLIC_DISABLED")
    elseif republic.ratified then
        repSummary[#repSummary + 1] = Text("MR_REPUBLIC_RATIFIED")
        repSummary[#repSummary + 1] = Text("MR_REPUBLIC_HOLD", math.min(repHold, repReq), repReq)
        if type(republic.compact) == "table" then
            local rName = A27Text.TryLookup("LOC_A27_MR_COMPACT_RESOLUTION_" .. tostring(republic.compact.resolution))
                or tostring(republic.compact.resolution)
            local cName = A27Text.TryLookup("LOC_A27_MR_COMPACT_CONDITION_" .. tostring(republic.compact.condition))
                or tostring(republic.compact.condition)
            repSummary[#repSummary + 1] = Text("MR_COMPACT_SUMMARY", rName, cName)
        end
    else
        repSummary[#repSummary + 1] = Text("MR_REPUBLIC_NOT_RATIFIED")
        repSummary[#repSummary + 1] = Text("MR_REPUBLIC_HOLD", 0, repReq)
        if not republic.canRatify and republic.reason then
            repSummary[#repSummary + 1] = Text("MR_RATIFY_UNAVAILABLE", RightsReasonText(republic.reason))
        end
    end
    if type(republic.lastBreak) == "table" then
        local bCause = A27Text.TryLookup("LOC_A27_MR_BREAK_" .. tostring(republic.lastBreak.cause))
            or Text("MR_BREAK_OTHER")
        repSummary[#repSummary + 1] = Text("MR_BREAK", tonumber(republic.lastBreak.turn) or 0, bCause)
    end
    if Controls.RightsRepublicSummary then
        Controls.RightsRepublicSummary:SetText(table.concat(repSummary, "[NEWLINE]"))
    end
    local checkLines = {}
    for _, item in ipairs(type(republic.checks) == "table" and republic.checks or {}) do
        local key = tostring(item.key or "")
        local label
        if item.a ~= nil then
            label = A27Text.TryLookup("LOC_A27_MR_CHECK_" .. key, item.a, item.b) or Text("MR_CHECK_" .. key, item.a)
        else
            label = Text("MR_CHECK_" .. key)
        end
        checkLines[#checkLines + 1] = ChecklistRow(item.met == true, label)
    end
    checkLines[#checkLines + 1] = ChecklistRow(republic.ratified and repHold >= repReq,
        Text("MR_CHECK_HOLD", math.min(repHold, repReq), repReq))
    if Controls.RightsRepublicChecklist then
        Controls.RightsRepublicChecklist:SetText(table.concat(checkLines, "[NEWLINE]"))
    end
    if not republic.canRatify then rightsRatifyArmed = false end
    if not republic.ratified then rightsWithdrawArmed = false end
    if Controls.RightsRatifyButton then
        Controls.RightsRatifyButton:SetHide(not report.republicEnabled or republic.ratified)
        Controls.RightsRatifyButton:SetDisabled(not republic.canRatify)
        Controls.RightsRatifyButton:SetText(Text(rightsRatifyArmed and "MR_RATIFY_CONFIRM" or "MR_RATIFY_BUTTON"))
        Controls.RightsRatifyButton:SetToolTipString(republic.canRatify and Text("MR_RATIFY_NEXT")
            or RightsReasonText(republic.reason))
    end
    if Controls.RightsRatifyCancelButton then
        Controls.RightsRatifyCancelButton:SetHide(not (rightsRatifyArmed or rightsWithdrawArmed))
    end
    if Controls.RightsWithdrawButton then
        Controls.RightsWithdrawButton:SetHide(not republic.ratified)
        Controls.RightsWithdrawButton:SetText(Text(rightsWithdrawArmed and "MR_WITHDRAW_CONFIRM" or "MR_WITHDRAW_BUTTON"))
    end
    if Controls.RightsDutyReviewButton then
        Controls.RightsDutyReviewButton:SetHide(not (republic.ratified and type(republic.compact) == "table"
            and republic.compact.violated))
    end
    if Controls.RightsRatifyDisclosure then
        if rightsRatifyArmed then
            local disc = {Text("MR_RATIFY_DISCLOSURE")}
            local resets = type(republic.resetProofs) == "table" and republic.resetProofs or {}
            if #resets > 0 then
                for _, item in ipairs(resets) do
                    local vTag = E.VICTORIES[item.route] and ("LOC_" .. E.VICTORIES[item.route] .. "_NAME") or item.route
                    disc[#disc + 1] = Text("MR_RATIFY_RESET_ROW", Lookup(vTag), tonumber(item.hold) or 0)
                end
            else
                disc[#disc + 1] = Text("MR_RATIFY_RESET_NONE")
            end
            disc[#disc + 1] = Text("MR_RATIFY_NEXT")
            Controls.RightsRatifyDisclosure:SetText(table.concat(disc, "[NEWLINE]"))
            Controls.RightsRatifyDisclosure:SetHide(false)
        elseif rightsWithdrawArmed then
            Controls.RightsRatifyDisclosure:SetText(Text("MR_WITHDRAW_WARNING"))
            Controls.RightsRatifyDisclosure:SetHide(false)
        else
            Controls.RightsRatifyDisclosure:SetHide(true)
        end
    end

    -- International Reciprocal Rights Accords
    local accordLines = {}
    if #accords == 0 then
        accordLines[#accordLines + 1] = Text("MR_ACCORD_NONE")
    else
        for _, acc in ipairs(accords) do
            local stName = A27Text.TryLookup("LOC_A27_MR_ACCORD_STATE_" .. tostring(acc.state))
                or tostring(acc.state)
            accordLines[#accordLines + 1] = Text("MR_ACCORD_ROW", CivName(acc.partner), stName,
                tonumber(acc.expires) or 0, tonumber(acc.disputes) or 0)
        end
    end
    if Controls.RightsAccordsBody then Controls.RightsAccordsBody:SetText(table.concat(accordLines, "[NEWLINE]")) end
    local selectedPartnerRow = nil
    if #partners > 0 then
        if rightsPartnerIndex < 1 or rightsPartnerIndex > #partners then rightsPartnerIndex = 1 end
        selectedPartnerRow = partners[rightsPartnerIndex]
    end
    if Controls.RightsAccordPartnerButton then
        Controls.RightsAccordPartnerButton:SetText(selectedPartnerRow
            and Text("MR_ACCORD_PARTNER_BUTTON", CivName(selectedPartnerRow.id))
            or Text("MR_ACCORD_NO_PARTNER"))
        Controls.RightsAccordPartnerButton:SetDisabled(selectedPartnerRow == nil)
    end
    local activeAccord = nil
    if selectedPartnerRow then
        for _, acc in ipairs(accords) do
            if acc.partner == selectedPartnerRow.id then activeAccord = acc; break end
        end
    end
    if Controls.RightsAccordProposeButton then
        local canPropose = selectedPartnerRow ~= nil and selectedPartnerRow.enabled and activeAccord == nil
        Controls.RightsAccordProposeButton:SetDisabled(not canPropose)
        Controls.RightsAccordProposeButton:SetToolTipString(canPropose and ""
            or (selectedPartnerRow and RightsReasonText(activeAccord and "ACCORD_ACTIVE" or selectedPartnerRow.reason)
                or Text("MR_ACCORD_NO_PARTNER")))
    end
    if Controls.RightsAccordRenewButton then
        Controls.RightsAccordRenewButton:SetDisabled(activeAccord == nil)
    end
    if Controls.RightsAccordWithdrawButton then
        Controls.RightsAccordWithdrawButton:SetDisabled(activeAccord == nil)
    end
    if Controls.RightsAccordHearingButton then
        Controls.RightsAccordHearingButton:SetDisabled(activeAccord == nil)
    end
    return true
end

local function Partners(player, localID)
    local partners = {localID}
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do
        if id ~= localID and player:GetDiplomacy():HasMet(id) then partners[#partners + 1] = id end
    end
    return partners
end

-- Only list agreements involving the viewer and a known civilization.
local function AgreementCalendar(options, localID, state, turn, speed)
    local lines, inspections = {}, {}
    if state.provider >= 0 then lines[#lines + 1] = Text("EXIT_COST") end
    if state.sponsor >= 0 then lines[#lines + 1] = Text("ACCORD_HOST") end
    for _, id in ipairs(options) do
        local other = Players[id]
        local record = E.Normalize(other:GetProperty(E.PROPERTY))
        if record and record.sponsor == localID and state.sponsor == localID then
            local window = E.InspectionTurns({verifiedSilicon = Property(other, "TERAFAB_VERIFIED", 0) == 1})
            local deadline = record.inspected < 0 and -1 or record.inspected + E.Scale(window, speed)
            inspections[#inspections + 1] = {id = id, deadline = deadline, research = record.research}
        end
        if record and record.provider == localID and id ~= localID then
            local remaining = math.max(0, E.Scale(E.RULES.dependency, speed) - (turn - record.contractTurn))
            lines[#lines + 1] = Text("CLIENT_ROW", CivName(id), Property(other, "TOTAL_POPULATION", 0),
                remaining, Text(record.paidTurn == turn and "PAID" or "DUE"))
        end
    end
    table.sort(inspections, function(a, b)
        if a.deadline == b.deadline then return a.id < b.id end
        return a.deadline < b.deadline
    end)
    for _, row in ipairs(inspections) do
        lines[#lines + 1] = row.deadline < turn and Text("NO_INSPECTION", CivName(row.id))
            or Text("EXPIRY", CivName(row.id), row.deadline, row.research)
    end
    return #lines > 0 and "[NEWLINE]" .. table.concat(lines, "[NEWLINE]") or ""
end

local function UpdateVictoryCardsAndAlert(player, localID, state, speed, holds)
    local rivalHoldByRoute, top = {}, nil
    for _, h in ipairs(holds or {}) do
        if h.playerID ~= localID and h.route and not rivalHoldByRoute[h.route] then
            rivalHoldByRoute[h.route] = h
            top = top or h
        end
    end
    local selectedRoute = E.ORDER[selectedEnding]
    for _, route in ipairs(E.ORDER) do
        local info = RouteProgress(player, state, route, speed)
        SetIconSafe(Controls["VictoryCardIcon_" .. route], info.icon, 38)
        local rival = rivalHoldByRoute[route]
        local barR, barG, barB = 0.35, 0.70, 0.86
        local stat, pct = info.stat, info.pct
        if not info.enabled then
            barR, barG, barB = 0.35, 0.38, 0.42
            pct = 0
        elseif rival then
            barR, barG, barB = 0.86, 0.30, 0.28
            stat = Text("CARD_RIVAL_HOLD", rival.hold, rival.required)
            pct = ProofProgress(rival.hold, rival.required)
        elseif info.hold > 0 then
            barR, barG, barB = 0.90, 0.74, 0.28
        end
        if pinnedEnding == route and not rival then
            stat = Text("CARD_PINNED", stat)
        end
        SetCardBar(Controls["VictoryCardBarFill_" .. route], pct, barR, barG, barB)
        if Controls["VictoryCardStat_" .. route] and Controls["VictoryCardStat_" .. route].SetText then
            Controls["VictoryCardStat_" .. route]:SetText(stat)
        end
        if Controls["VictoryCardSelect_" .. route] and Controls["VictoryCardSelect_" .. route].SetHide then
            Controls["VictoryCardSelect_" .. route]:SetHide(selectedRoute ~= route)
        end
        if Controls["VictoryCard_" .. route] and Controls["VictoryCard_" .. route].SetToolTipString then
            Controls["VictoryCard_" .. route]:SetToolTipString(
                Lookup("LOC_" .. E.VICTORIES[route] .. "_NAME") .. "[NEWLINE]" .. stat)
        end
    end
    local savedMachine = Game and Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    local showZeroOne = machine and not machine.won and machine.phase ~= "ENDED"
        and (machine.born >= 0 or (machine.phase == "SIGNAL" and machine.status == "SIGNAL"))
    if Controls.VictoryCard_ZERO_ONE and Controls.VictoryCard_ZERO_ONE.SetHide then
        Controls.VictoryCard_ZERO_ONE:SetHide(not showZeroOne)
    end
    if showZeroOne then
        SetIconSafe(Controls.VictoryCardIcon_ZERO_ONE, VICTORY_ICONS.ZERO_ONE, 38)
        local zHold = machine.ascendant and (machine.ascendantHold or 0) or (machine.hold or 0)
        local zVec = machine.ascendantVector ~= "NONE" and machine.ascendantVector or "FORCE"
        local zReq = math.max(1, machine.ascendant
            and A27City01.Scale(A27City01.VectorHoldRule(zVec), speed)
            or A27City01.Scale(A27City01.RULES.hold, speed))
        zHold = math.min(zHold, zReq)
        local zPct = zHold > 0 and math.min(100, math.floor(zHold * 100 / zReq)) or math.min(100, math.floor(machine.computeShare or 0))
        SetCardBar(Controls.VictoryCardBarFill_ZERO_ONE, zPct, 0.85, 0.28, 0.25)
        if Controls.VictoryCardStat_ZERO_ONE and Controls.VictoryCardStat_ZERO_ONE.SetText then
            Controls.VictoryCardStat_ZERO_ONE:SetText(
                zHold > 0 and Text("CARD_HOLD", zHold, zReq) or Text("CARD_PERCENT", zPct))
        end
    end
    if Controls.VictoryAlertBanner and Controls.VictoryAlertBanner.SetHide then
        if top then
            Controls.VictoryAlertBanner:SetHide(false)
            SetIconSafe(Controls.VictoryAlertIcon, VICTORY_ICONS[top.route] or VICTORY_ICONS.GRACE, 50)
            if Controls.VictoryAlertTitle and Controls.VictoryAlertTitle.SetText then
                Controls.VictoryAlertTitle:SetText(Text("ALERT_BANNER_TITLE",
                    top.civ, top.label, top.hold, top.required, top.remaining))
            end
            if Controls.VictoryAlertCounterplay and Controls.VictoryAlertCounterplay.SetText then
                Controls.VictoryAlertCounterplay:SetText(Text("HOLD_COUNTERPLAY_" .. top.route))
            end
            activeThreatPlot = FindThreatPlot(top, localID)
            if Controls.JumpToThreatButton and Controls.JumpToThreatButton.SetHide then
                Controls.JumpToThreatButton:SetHide(activeThreatPlot == nil)
            end
        else
            activeThreatPlot = nil
            Controls.VictoryAlertBanner:SetHide(true)
            if Controls.JumpToThreatButton and Controls.JumpToThreatButton.SetHide then
                Controls.JumpToThreatButton:SetHide(true)
            end
        end
    end
    if Controls.TargetSummary and Controls.TargetSummary.SetHide then
        if pinnedEnding and E.VICTORIES[pinnedEnding] then
            local pinInfo = RouteProgress(player, state, pinnedEnding, speed)
            Controls.TargetSummary:SetText(Text("TARGET_HEADER",
                Lookup("LOC_" .. E.VICTORIES[pinnedEnding] .. "_NAME"), pinInfo.stat))
            Controls.TargetSummary:SetHide(false)
        else
            Controls.TargetSummary:SetHide(true)
        end
    end
end

local function RelayPreview(state, route, speed, localID)
    if route == "REPUBLIC" then
        return Text("RELAY_REPUBLIC_EXEMPT")
    end
    if route == "ACCORD" and state.sponsor >= 0 and state.sponsor ~= localID then
        return Text("RELAY_HOST")
    end
    local relays, limit = state.relays, E.RULES.maxRelays
    local base = route == "ACCORD" and state.metrics.machineMember and E.RULES.machineHold or E.RULES.hold
    -- Both Grace and the Velvet Cage use the ten-turn proof.
    if route == "GRACE" or route == "CAGE" then base = Core.LIMITS.hold end
    local current = E.RequiredHold(base, relays, speed)
    if relays >= limit then return Text("RELAY_MAX", limit, current) end
    local after = E.RequiredHold(base, relays + 1, speed)
    if after == current then
        return Text("RELAY_ROUNDING", relays + 1, limit, E.RULES.relayExposure, current)
    end
    return Text("RELAY_PREVIEW", relays + 1, limit, current, after, E.RULES.relayExposure)
end

local focusSite, siteIndex, siteRevision, siteOwner, siteRoute = nil, 1

local function OwnSite(player, site)
    local city = player:GetCities():FindID(site.id)
    if city and city:GetX() == site.x and city:GetY() == site.y then return city end
end

local siteMarkers, mapOpen
local function ClearMap()
    if siteMarkers then siteMarkers:ResetInstances() end
    Controls.SiteLayerButton:SetHide(true)
    Controls.ReserveButton:SetHide(true)
end

local function DrawMap(player, sites, lines)
    if activeTab ~= "ENDINGS" or not InstanceManager or not UI or not UI.GridToWorld then return end
    Controls.SiteLayerButton:SetHide(#sites == 0)
    Controls.SiteLayerButton:SetText(Text(mapOpen and "MAP_OFF" or "MAP_ON"))
    if not mapOpen then return end
    siteMarkers = siteMarkers or InstanceManager:new("SiteMarker", "Anchor", Controls.SiteLayer)
    for _, site in ipairs(sites) do
        if OwnSite(player, site) then
            local symbols = {site.center and site.powered and "[ICON_CheckmarkBlue]" or "[ICON_Bolt]"}
            if site.lead then symbols[#symbols + 1] = "[ICON_Science]" end
            if site.origin then symbols[#symbols + 1] = "[ICON_Capital]" end
            if site.deployed then symbols[#symbols + 1] = "[ICON_Citizen]" end
            if site.inRange then symbols[#symbols + 1] = "[ICON_Production]" end
            local marker = siteMarkers:GetInstance()
            local x, y, z = UI.GridToWorld(site.x, site.y)
            marker.Anchor:SetWorldPositionVal(x, y, z + 20)
            marker.Symbols:SetText(table.concat(symbols))
        end
    end
    lines[#lines + 1] = Text("MAP_LEGEND")
end

local function SiteCosts(city, site, state, lines)
    local power = city.GetPower and city:GetPower()
    if power and power.GetFreePower and power.GetTemporaryPower and power.GetRequiredPower
        and not (power.IsFullyPoweredByActiveProject and power:IsFullyPoweredByActiveProject()) then
        local margin = power:GetFreePower() + power:GetTemporaryPower() - power:GetRequiredPower()
        lines[#lines + 1] = Text("POWER_MARGIN", margin)
    end
    local queue = city.GetBuildQueue and city:GetBuildQueue()
    if not site.center or not site.powered or state.stage == Stage.NONE or state.crisis == "BREACH"
        or not queue or not queue.GetProjectCost or not queue.GetTurnsLeft then return end
    local function cost(project, label)
        local row = GameInfo.Projects and GameInfo.Projects[project]
        if row then
            local turns = queue:GetTurnsLeft(row.Hash)
            if turns and turns > 0 then lines[#lines + 1] = Text(label, queue:GetProjectCost(row.Index), turns) end
        end
    end
    if not site.lead then cost("PROJECT_A27_RELOCATE_LAB", "MOVE_COST") end
    if not site.deployed then cost("PROJECT_A27_PUBLIC_DEPLOYMENT", "DEPLOY_COST") end
end

local function SiteReport(player, route, speed, ending)
    local report = player:GetProperty("A27_SITE_REPORT")
    local state = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    local localID = player:GetID()
    focusSite = nil
    Controls.SiteFocus:SetHide(true)
    Controls.SiteNext:SetHide(true)
    Controls.SiteInfo:SetHide(true)
    Controls.ProjectOutlook:SetHide(true)
    if type(report) ~= "table" or not state then return end
    local revision = Property(player, "SITE_REVISION", "")
    if revision ~= siteRevision or siteOwner ~= localID or siteRoute ~= route then
        siteRevision, siteOwner, siteRoute, siteIndex = revision, localID, route, 1
    end
    local lab, best, online, unserved, sites = nil, nil, 0, 0, {}
    for _, site in ipairs(report.sites) do
        if site.lead then lab = site end
        local live = site.center and site.powered
        if live and site.member then online = online + 1 end
        if live and not site.deployed then
            unserved = unserved + (site.companion and 2 or 1)
            if not best or site.population > best.population then best = site end
        end
        sites[#sites + 1] = site
    end
    local function rank(site)
        if not site.center or not site.powered then
            if route == "CAGE" and site.origin or route ~= "CAGE" and site.lead then return 1 end
            if route == "GRACE" and site.deployed or route == "CAGE" and site.member
                or route == "AWARENESS" and ending.secured[Core.CityKey(site)] == site.id then return 2 end
            if site.pillaged or site.center then return 4 end
        end
        if route == "GRACE" and site == best then return 3 end
        return 5
    end
    table.sort(sites, function(a, b)
        if rank(a) ~= rank(b) then return rank(a) < rank(b) end
        return a.id < b.id
    end)
    local lines = {}
    DrawMap(player, sites, lines)
    local reserve = player:GetProperty("A27_BACKUP_LAB")
    if reserve and OwnSite(player, reserve) then
        lines[#lines + 1] = Text(reserve.used and "BACKUP_USED" or "BACKUP_PAID",
            CityName(localID, reserve.id, localID))
    end
    local last = player:GetProperty("A27_BREAK_" .. route)
    if type(last) == "table" then
        local reason = last.reason
        local cause
        if reason == "POWER" or reason == "LOST" or reason == "PILLAGED"
            or reason == "NETWORK" or reason == "MEMBERSHIP" then
            cause = Text("BREAK_" .. reason)
        else
            cause = Text((route == "GRACE" and "STATUS_" or "ENDING_STATUS_") .. reason)
        end
        if last.site and OwnSite(player, last.site) then
            cause = CityName(localID, last.site.id, localID) .. " · " .. cause
        end
        lines[#lines + 1] = Text("BREAK_RECORD", last.turn, last.hold, last.required, cause)
    end
    if route == "CAGE" and Property(player, "AUT_PHASE", "NONE") == "CEDED" then
        lines[#lines + 1] = Text("ONLINE_NETWORK", online)
    end
    local site = sites[siteIndex]
    if site and OwnSite(player, site) then
        focusSite = site
        local tags = {CityName(localID, site.id, localID)}
        local condition = site.pillaged and "PILLAGED" or not site.center and "MISSING"
            or site.powered and "ONLINE" or "OFFLINE"
        tags[#tags + 1] = Text("SITE_" .. condition)
        if site.lead then tags[#tags + 1] = Text("SITE_LAB") end
        if site.origin then tags[#tags + 1] = Text("SITE_ORIGIN") end
        if site.inRange then tags[#tags + 1] = Text("SITE_RANGE") end
        if site.deployed then tags[#tags + 1] = Text("SITE_SERVICE") end
        if ending.secured[Core.CityKey(site)] == site.id then tags[#tags + 1] = Text("SITE_SECURED") end
        lines[#lines + 1] = table.concat(tags, " · ")
        if route == "GRACE" and state.stage >= Stage.AGENTIC and state.crisis ~= "BREACH"
            and site.center and site.powered and report.total > 0 and report.served then
            local served = report.served + (site.deployed and -site.population or site.population)
            lines[#lines + 1] = Text(site.deployed and "POWER_IMPACT" or "POWER_GAIN",
                math.floor(100 * served / report.total))
        end
        SiteCosts(OwnSite(player, site), site, state, lines)
        local canReserve = not reserve and state.stage >= Stage.AGI and not state.victory
            and state.crisis == "NONE" and lab and lab.center and lab.powered and not site.lead
            and site.center and site.powered and state.hold == 0 and (ComputeStockpile(player) or 0) > 0
        local phase = Property(player, "AUT_PHASE", "")
        if phase == "ACTIVE" or phase == "CEDED" or phase == "REVOLT" then canReserve = false end
        for _, hold in pairs(ending.holds) do if hold > 0 then canReserve = false end end
        if canReserve or (reserve and not reserve.used) then
            Controls.ReserveButton:SetHide(false)
            Controls.ReserveButton:SetText(Text(reserve and "BACKUP_CANCEL" or "BACKUP_ADD"))
        end
        Controls.SiteFocus:SetHide(false)
        Controls.SiteNext:SetHide(#sites < 2)
        Controls.SiteNext:SetText(Text("SITE_NEXT", siteIndex, #sites))
    end
    Controls.SiteInfo:SetHide(#lines == 0)
    Controls.SiteInfo:SetText(table.concat(lines, "[NEWLINE]"))
    if state.stage == Stage.NONE or state.victory or Property(player, "AUT_PHASE", "") == "CEDED" then return end
    local context = {turn = report.turn, speed = speed, labOwned = lab ~= nil,
        labActive = lab and lab.center, labPowered = lab and lab.powered,
        genevaInstitute = report.geneva, replicantPark = report.park,
        neuralLinkCities = report.neural, wetwareCities = report.wetware,
        verifiedSilicon = Property(player, "TERAFAB_VERIFIED", 0) == 1,
        unservedAutomatedCities = report.unserved, potentialUnserved = unserved}
    local forecast = {Text("OUTLOOK_RULES")}
    local function add(label, project, city)
        local result = Core.Forecast(state, context, project, city)
        if not result then return end
        local row = Text("OUTLOOK_METERS", label, result.control, result.trust, result.exposure)
        if result.crisis ~= "NONE" then row = row .. " · " .. Text("OUTLOOK_" .. result.crisis) end
        forecast[#forecast + 1] = row
    end
    add(Text("OUTLOOK_BASE"))
    if lab then
        add(Text("OUTLOOK_AUDIT"), "PROJECT_A27_AUDIT", lab)
        local nextStage = state.stage + 1
        local training = ({"AI", "AGENTIC", "AGI", "SI"})[nextStage]
        if training and (nextStage ~= Stage.SI or ending.sponsor < 0) then
            add(Text("STAGE_" .. nextStage), "PROJECT_A27_TRAIN_" .. training, lab)
        end
    end
    if best and report.total > 0 and state.crisis ~= "BREACH" and OwnSite(player, best) then
        local coverage = math.floor(100 * (report.served + best.population) / report.total)
        add(Text("OUTLOOK_DEPLOY", CityName(localID, best.id, localID), best.population, coverage),
            "PROJECT_A27_PUBLIC_DEPLOYMENT", best)
    end
    Controls.ProjectOutlook:SetText(table.concat(forecast, "[NEWLINE]"))
    Controls.ProjectOutlook:SetHide(#forecast == 1)
end

local function EndingText(player, localID, speed, holds)
    local state = E.Normalize(player:GetProperty(E.PROPERTY))
    if not state then
        Controls.EndingMetrics:SetHide(false)
        Controls.SiteFocus:SetHide(true)
        Controls.SiteNext:SetHide(true)
        Controls.SiteInfo:SetHide(true)
        Controls.ProjectOutlook:SetHide(true)
        Controls.RelayPreview:SetHide(true)
        Controls.EndingProgress:SetText(Text("SAVE_NEW_CAMPAIGN"))
        for _, name in ipairs({"VictoryAlertBanner", "TargetSummary", "EndingNavigation",
            "EndingHeaderRow", "EndingTitle", "EndingChecklist", "EndingGuide", "Proof",
            "AgreementsTitle", "PartnerButton", "Agreements", "AgreementButtons",
            "WithdrawalButtons", "AgreementResponse"}) do
            if Controls[name] and Controls[name].SetHide then Controls[name]:SetHide(true) end
        end
        return
    end
    Controls.EndingNavigation:SetHide(false)
    if Controls.EndingHeaderRow and Controls.EndingHeaderRow.SetHide then
        Controls.EndingHeaderRow:SetHide(false)
    end
    UpdateVictoryCardsAndAlert(player, localID, state, speed, holds)
    local route = E.ORDER[selectedEnding]
    local info = RouteProgress(player, state, route, speed)
    SetIconSafe(Controls.EndingSelectedIcon, info.icon, 64)
    if Controls.EndingChecklist and Controls.EndingChecklist.SetText then
        Controls.EndingChecklist:SetText(info.checklist)
    end
    if Controls.PinEndingButton and Controls.PinEndingButton.SetText then
        Controls.PinEndingButton:SetText(Text(pinnedEnding == route and "UNPIN_TARGET" or "PIN_TARGET"))
    end
    local m = state.metrics
    Controls.EndingTitle:SetText(Lookup("LOC_" .. E.VICTORIES[route] .. "_NAME"))
    Controls.EndingGuide:SetText(Text("ENDING_GUIDE_" .. route))
    SiteReport(player, route, speed, state)
    local complete = info.enabled and info.hold >= info.required
    local progress
    if route == "GRACE" then
        progress = Text("ENDING_GRACE", Property(player, "COVERAGE", 0), Property(player, "HOLD", 0),
            info.required, complete and Text("PROOF_COMPLETE")
                or Text("STATUS_" .. Property(player, "STATUS", "NEEDS_AI")))
    elseif route == "CAGE" then
        progress = Text("ENDING_CAGE", Property(player, "AUT_SHARE", 0), Property(player, "AUT_TIER", 0),
            Property(player, "AUT_HOLD", 0), Property(player, "AUT_HOLD_REQUIRED", 10))
    else
        local values
        if route == "AWARENESS" then
            values = Text("ENDING_AWARENESS", m.secureCities or 0, m.computeShare or 0, m.lead or 0)
        elseif route == "CURSE" then
            values = Text("ENDING_CURSE", m.clients or 0, m.clientsRequired or 2, m.clientShare or 0)
        elseif route == "REPUBLIC" then
            local mr = player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
            local law = type(mr) == "table" and mr.law or {}
            local gr = type(mr) == "table" and mr.grievances or {}
            local modelText = A27Text.TryLookup("LOC_A27_MR_MODEL_" .. tostring(law.constitution or "NONE"))
                or Text("MR_MODEL_NONE")
            local classText = A27Text.TryLookup("LOC_A27_MR_CLASS_" .. tostring(law.classification or "PROPERTY"))
                or Text("MR_CLASS_PROPERTY")
            values = Text("ENDING_REPUBLIC", modelText, classText, tonumber(gr.value) or 0)
        else
            values = Text("ENDING_ACCORD", m.coalitionTeams or 0, m.membersRequired or 3,
                m.accordShare or 0, m.research or 0)
        end
        local required = route == "REPUBLIC"
            and (m.republicHold or E.Scale(E.RULES.republicHold or 15, speed))
            or (route == "ACCORD"
                and (m.accordHold or E.RequiredHold(E.RULES.hold, state.relays, speed))
                or (m.holdRequired or E.RequiredHold(E.RULES.hold, state.relays, speed)))
        local statusKey = tostring(state.statuses[route] or "WAITING")
        local statusLabel = complete and Text("PROOF_COMPLETE")
            or A27Text.TryLookup("LOC_A27_ENDING_STATUS_" .. statusKey)
            or A27Text.TryLookup("LOC_A27_MR_REASON_" .. statusKey)
            or Text("ENDING_STATUS_WAITING")
        progress = values .. "[NEWLINE]" .. Text("ENDING_HOLD", info.hold, required, statusLabel)
    end
    if not IsVictoryEnabled(E.VICTORIES[route]) then
        progress = Text("ENDING_STATUS_VICTORY_DISABLED") .. "[NEWLINE]" .. progress
    end
    Controls.MetricsButton:SetText(Text(showMetrics and "HIDE_METRICS" or "SHOW_METRICS"))
    Controls.MetricsButton:SetHide(not info.enabled)
    Controls.EndingMetrics:SetHide(not showMetrics and info.enabled)
    local showRelay = info.enabled and not complete and (Property(player, "STAGE", 0) >= AGI_STAGE or state.relays > 0)
    Controls.RelayPreview:SetHide(not showRelay)
    if showRelay then Controls.RelayPreview:SetText(RelayPreview(state, route, speed, localID)) end
    Controls.EndingProgress:SetText(progress)
    Controls.Proof:SetHide(route ~= "GRACE")
    if complete then
        Controls.Status:SetText(Text("PROOF_COMPLETE"))
    elseif route ~= "GRACE" and route ~= "CAGE" and Property(player, "STAGE", 0) >= AGI_STAGE
        and Property(player, "LAB_ACTIVE", 0) == 1 and Property(player, "LAB_POWERED", 0) == 1
        and Property(player, "RUNTIME_ERROR", "") == ""
        and Property(player, "CRISIS", "NONE") == "NONE" then
        local st = tostring(state.statuses[route] or "WAITING")
        Controls.Status:SetText(A27Text.TryLookup("LOC_A27_ENDING_STATUS_" .. st)
            or A27Text.TryLookup("LOC_A27_MR_REASON_" .. st) or Text("ENDING_STATUS_WAITING"))
    end
    local options, known = Partners(player, localID), false
    for _, id in ipairs(options) do if id == selectedPartner then known = true end end
    if not known then selectedPartner = options[1] end
    Controls.PartnerButton:SetText(Text("PARTNER_BUTTON", CivName(selectedPartner)))
    local target = Players[selectedPartner]
    local partner = target and E.Normalize(target:GetProperty(E.PROPERTY)) or E.NewState()
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    local inspectionWindow = Property(player, "TERAFAB_VERIFIED", 0) == 1
        and E.RULES.verifiedInspection or E.RULES.inspection
    local inspection = state.inspected < 0 and 0 or math.max(0, E.Scale(inspectionWindow, speed) - (turn - state.inspected))
    local maturity = state.provider < 0 and 0 or math.max(0, E.Scale(E.RULES.dependency, speed) - (turn - state.contractTurn))
    Controls.Agreements:SetText(Text("AGREEMENTS", CivName(state.provider), CivName(state.sponsor),
        partner.exchange and Text("BOOL_YES") or Text("BOOL_NO"),
        partner.secretariat and partner.sponsor == selectedPartner and Text("BOOL_YES") or Text("BOOL_NO"))
        .. "[NEWLINE]" .. Text("AGREEMENT_TIMING", inspection, maturity)
        .. AgreementCalendar(options, localID, state, turn, speed)
        .. "[NEWLINE]" .. Text("AGREEMENT_RULES")
        .. (route == "ACCORD" and FrontierFunded(player) and "[NEWLINE]" .. Text("FRONTIER_FUNDED") or ""))
    local atWar = player:GetDiplomacy().IsAtWarWith and player:GetDiplomacy():IsAtWarWith(selectedPartner)
    Controls.ContractButton:SetDisabled(selectedPartner == localID or not partner.exchange or atWar)
    Controls.AccordButton:SetDisabled(not partner.secretariat or atWar or Property(player, "STAGE", 0) ~= 3)
    Controls.EndContractButton:SetDisabled(state.provider < 0)
    Controls.LeaveAccordButton:SetDisabled(state.sponsor < 0)
    for _, name in ipairs({"AgreementsTitle", "PartnerRow", "PartnerButton", "PreviousPartnerButton",
        "Agreements", "AgreementButtons", "WithdrawalButtons", "AgreementResponse"}) do
        if Controls[name] and Controls[name].SetHide then
            Controls[name]:SetHide(route ~= "CURSE" and route ~= "ACCORD")
        end
    end
    local response = Property(player, "ENDING_RESPONSE", "READY")
    Controls.AgreementResponse:SetText(Text("ENDING_RESPONSE_" .. response))
end

-- This context also owns the always-available toolbar hook. Animate the tray
-- alone so closing it never hides the hook or stops alert updates.
local closing = false

local function TrayOpen()
    return not closing and not Controls.ReportPanel:IsHidden()
end

local function HideTray()
    ClearMap()
    mapOpen = false
    closing = false
    surrenderArmed = false
    cedeArmed = false
    rightsEnactArmed = false
    rightsRatifyArmed = false
    rightsWithdrawArmed = false
    rightsConfirmResp = nil
    if Controls.SlideAnim.ClearEndCallback then Controls.SlideAnim:ClearEndCallback() end
    Controls.ReportPanel:SetHide(true)
end

local function LayoutTray()
    local scroll = Controls.ReportScroll
    local position = scroll:GetScrollValue()
    local header = Controls.PinnedHeader
    Controls.ProgramRow:CalculateSize()
    header:CalculateSize()
    header:ReprocessAnchoring()
    if UIManager and UIManager.GetScreenSizeVal then
        local _, height = UIManager:GetScreenSizeVal()
        local trayHeight = height - 30
        local top = header:GetOffsetY() + header:GetSizeY() + 10
        Controls.SlideAnim:SetSizeY(trayHeight)
        scroll:SetOffsetY(top)
        scroll:SetSizeY(math.max(1, trayHeight - top - 24))
    end
    Controls.ReportStack:CalculateSize()
    Controls.ReportStack:ReprocessAnchoring()
    scroll:CalculateInternalSize()
    scroll:SetScrollValue(position)
end

local function OnSystemUpdateUI(updateType)
    if not shuttingDown and updateType == SystemUpdateUI.ScreenResize and TrayOpen() then
        LayoutTray()
    end
end

local function Refresh(force)
    if shuttingDown then return end
    -- A final publish event can arrive while the game is returning to the main menu.
    local localID = Game and Game.GetLocalPlayer() or -1
    local player = Players and Players[localID]
    if not player or not player:IsAlive() or not player:IsMajor() then
        lastRefreshSig = nil
        ContextPtr:SetHide(true)
        HideTray()
        SetOpenButtonHidden(true)
        return
    end
    -- InGame loads additional UI contexts hidden, independently of their controls.
    ContextPtr:SetHide(false)
    AttachToPartialScreenHooks()
    SetOpenButtonHidden(false)
    if not centeredCity01Mode and Game and Game.GetProperty
        and Game:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        local savedMode = Game:GetProperty("A27_CITY01_MODE_V1")
        if type(savedMode) == "table" and savedMode.bootstrapped
            and savedMode.playerID == localID and type(savedMode.origin) == "table" then
            centeredCity01Mode = true
            local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
            if turn <= (savedMode.turn or 0) + 1 and UI and UI.LookAtPlot then
                pcall(UI.LookAtPlot, savedMode.origin.x, savedMode.origin.y)
            end
        end
    end
    local speedRow = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    local speed = speedRow and speedRow.CostMultiplier or 100
    local holds, details = CollectActiveHolds(localID, player, speed, TrayOpen())
    UpdateOpenButtonAlert(player, localID, speed, holds)
    local stageNow = Property(player, "STAGE", 0)
    local crisisNow = Property(player, "CRISIS", "NONE")
    local demandNow = Property(player, "AUT_DEMAND", "")
    if lastSeenStage ~= nil and stageNow > lastSeenStage then
        PlayUiSound("UI_Tech_Completed")
    end
    if lastSeenCrisis ~= nil and crisisNow ~= "NONE" and crisisNow ~= lastSeenCrisis then
        PlayUiSound("Alert_Negative")
    elseif lastSeenDemand ~= nil and demandNow ~= "" and demandNow ~= lastSeenDemand then
        PlayUiSound("Alert_Negative")
    end
    lastSeenStage, lastSeenCrisis, lastSeenDemand = stageNow, crisisNow, demandNow
    if not TrayOpen() then return end
    local key = ConsentKey(localID, player)
    if key ~= displayedConsent then
        cedeArmed, surrenderArmed, displayedConsent = false, false, key
    end
    local sig = DirtySignature(localID, player, holds, details)
    if force ~= true and sig == lastRefreshSig then return end
    lastRefreshSig = sig
    ClearMap()
    -- The short ribbon title leaves the adjacent toolbar buttons unobstructed.
    local title = Text("REPORT_BUTTON")
    Controls.Title:SetText(Locale.ToUpper and Locale.ToUpper(title) or title)
    Controls.Title:SetToolTipString(Text("REPORT_TITLE"))
    local compatible = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    if not compatible or Property(player, "SAVE_BLOCKED", 0) == 1 then
        cedeArmed, surrenderArmed, displayedConsent = false, false, nil
        Controls.Program:SetText(Text("SAVE_INCOMPATIBLE"))
        Controls.Status:SetText(Text("SAVE_NEW_CAMPAIGN"))
        for _, name in ipairs({"RaceTicker", "Meters", "Trend", "Infrastructure", "Proof", "Projects", "Economy",
            "Roster", "Rivals", "Autonomy", "Demand", "Result", "Moments"}) do
            Controls[name]:SetText("")
        end
        Controls.RaceTickerTitle:SetHide(true)
        Controls.RaceTicker:SetHide(true)
        for _, name in ipairs({"City01Title", "City01Status", "City01Diplomacy", "City01Cooperation",
            "City01Sovereignty", "City01Response"}) do Controls[name]:SetHide(true) end
        for _, name in ipairs({"AutonomyTitle", "RivalsTitle", "ComplyButton", "RefuseButton",
            "DirectiveButton", "MomentsTitle"}) do Controls[name]:SetHide(true) end
        for _, name in ipairs({"VictoryAlertBanner", "TargetSummary", "EndingNavigation", "EndingHeaderRow",
            "EndingTitle", "EndingChecklist", "EndingProgress", "EndingGuide", "RelayPreview",
            "AgreementsTitle", "PartnerButton", "Agreements", "AgreementButtons", "WithdrawalButtons",
            "AgreementResponse"}) do
            if Controls[name] and Controls[name].SetHide then Controls[name]:SetHide(true) end
        end
        Controls.SiteFocus:SetHide(true)
        Controls.SiteNext:SetHide(true)
        Controls.SiteInfo:SetHide(true)
        Controls.ProjectOutlook:SetHide(true)
        Controls.FocusLabButton:SetHide(true)
        LayoutTray()
        return
    end
    Controls.RaceTickerTitle:SetHide(false)
    Controls.RaceTicker:SetHide(false)
    Controls.AutonomyTitle:SetHide(false)
    Controls.RivalsTitle:SetHide(false)
    Controls.MomentsTitle:SetHide(false)
    for _, name in ipairs({"EndingTitle", "EndingProgress", "EndingGuide"}) do Controls[name]:SetHide(false) end
    local stage = Property(player, "STAGE", 0)
    local errorCode = Property(player, "RUNTIME_ERROR", "")
    if player:GetProperty("A27_STAGE") == nil then
        Controls.Program:SetText(Text("RUNTIME_WAITING"))
    else
        Controls.Program:SetText(Text("PROGRAM", Text("STAGE_" .. stage), LabName(player, localID)))
    end
    local labX, labY = Property(player, "LAB_X", -1), Property(player, "LAB_Y", -1)
    if Controls.FocusLabButton and Controls.FocusLabButton.SetHide then
        Controls.FocusLabButton:SetHide(labX < 0 or labY < 0 or Property(player, "LAB_ID", -1) < 0)
    end
    local status = Property(player, "STATUS", "NEEDS_AI")
    if errorCode ~= "" then
        Controls.Status:SetText(Text("RUNTIME_ERROR"))
    elseif Property(player, "CRISIS", "NONE") == "WARNING" then
        Controls.Status:SetText(Text("WARNING", Property(player, "WARNING_TURNS", 0)))
    else
        local prerequisite = ({
            NEEDS_AI = "TECH_COMPUTERS", NEEDS_AGENTIC = "TECH_TELECOMMUNICATIONS",
            NEEDS_AGI = "TECH_ROBOTICS", NEEDS_SI = "TECH_ADVANCED_AI",
        })[status]
        local row = prerequisite and GameInfo and GameInfo.Technologies and GameInfo.Technologies[prerequisite]
        local techs = row and player.GetTechs and player:GetTechs()
        local known = techs and techs.HasTech and techs:HasTech(row.Index)
        Controls.Status:SetText(Text("STATUS_" .. status .. (known and "_RESEARCHED" or "")))
    end
    local controlVal = Property(player, "CONTROL", 65)
    local trustVal = Property(player, "TRUST", 40)
    local exposureVal = Property(player, "EXPOSURE", 0)
    UpdateGauges(controlVal, trustVal, exposureVal)
    local mode = Text("MODE_" .. Property(player, "MODE", "SUPERVISED"))
    Controls.Meters:SetText(mode)
    if Controls.Meters.SetToolTipString then
        local tooltip = Text("METERS", controlVal, trustVal, exposureVal, mode) .. CommonsTooltip(player)
        Controls.Meters:SetToolTipString(tooltip)
        if Controls.TrustGaugeLabel and Controls.TrustGaugeLabel.SetToolTipString then
            Controls.TrustGaugeLabel:SetToolTipString(tooltip)
        end
    end
    Controls.RaceTicker:SetText(RaceTickerText(localID, player, holds))
    local city01Visible = City01Text(player, localID, speed)
    local rightsVisible = RightsText(player, localID, speed)
    ApplyTabVisibility(city01Visible, rightsVisible)
    EndingText(player, localID, speed, holds)
    local mode = Property(player, "MODE", "SUPERVISED")
    local crisis = Property(player, "CRISIS", "NONE")
    local trend = Property(player, "TERAFAB_VERIFIED", 0) == 1
        and "TREND_SUPERVISED_VERIFIED" or "TREND_SUPERVISED"
    if stage == Stage.NONE then trend = "TREND_DORMANT"
    elseif crisis == "BREACH" then trend = "TREND_BREACH"
    elseif mode == "DELEGATED" and Core.DELEGATED_EXPOSURE[stage] and Property(player, "LAB_ACTIVE", 0) == 1
        and Property(player, "LAB_POWERED", 0) == 1 then trend = "TREND_DELEGATED" end
    local delegatedExposure = Core.DELEGATED_EXPOSURE[stage] or 0
    if Property(player, "PAPERCLIP_ECONOMY", 0) == 1 then delegatedExposure = delegatedExposure + 2 end
    local trendText = Text(trend, delegatedExposure, speed)
    local trustDrift = Property(player, "TRUST_DRIFT", 0)
    if trustDrift > 0 and stage >= Stage.AGENTIC and crisis ~= "BREACH"
        and Property(player, "AUT_PHASE", "NONE") ~= "CEDED" then
        trendText = trendText .. "[NEWLINE]" .. Text("TREND_DISPLACEMENT",
            Property(player, "UNSERVED_CITIES", 0), trustDrift)
    end
    if stage >= Stage.AI and crisis ~= "BREACH" and Property(player, "AUT_PHASE", "NONE") ~= "CEDED" then
        local threeLaws = Property(player, "THREE_LAWS", 0) == 1
        local deadInternet = Property(player, "DEAD_INTERNET", 0) == 1
        local neuralExposure = Property(player, "NEURAL_LINK_EXPOSURE", 0)
        local wetwareExposure = Property(player, "WETWARE_EXPOSURE", 0)
        local paperclip = Property(player, "PAPERCLIP", 0) == 1
        local ubcActive = Property(player, "UBC_ACTIVE", 0) == 1
        local parkSafeguards = Property(player, "PARK_SAFEGUARDS", 0) == 1
        if threeLaws then trendText = trendText .. "[NEWLINE]" .. Text("TREND_THREE_LAWS") end
        if deadInternet then trendText = trendText .. "[NEWLINE]" .. Text("TREND_DEAD_INTERNET") end
        if neuralExposure > 0 then
            trendText = trendText .. "[NEWLINE]" .. Text("TREND_NEURAL_LINK", neuralExposure)
        end
        if wetwareExposure > 0 then
            trendText = trendText .. "[NEWLINE]" .. Text("TREND_WETWARE", wetwareExposure)
        end
        if paperclip then trendText = trendText .. "[NEWLINE]" .. Text("TREND_PAPERCLIP") end
        if ubcActive then trendText = trendText .. "[NEWLINE]" .. Text("TREND_UBC") end
        if parkSafeguards then trendText = trendText .. "[NEWLINE]" .. Text("TREND_REPLICANT_PARK") end
        local trustSources = (threeLaws and 1 or 0) + (ubcActive and 1 or 0) + (parkSafeguards and 1 or 0)
        if trustSources > Core.LIMITS.maxPassiveTrust then
            trendText = trendText .. "[NEWLINE]" .. Text("TREND_PASSIVE_TRUST_CAP",
                Core.LIMITS.maxPassiveTrust)
        end
    end
    if stage >= Stage.AI and Property(player, "SVALBARD_VAULT", 0) == 1 then
        trendText = trendText .. "[NEWLINE]" .. Text("TREND_SVALBARD")
    end
    Controls.Trend:SetText(trendText)
    Controls.Infrastructure:SetText(Text("INFRASTRUCTURE", ComputeStockpile(player),
        Property(player, "ORBITALS", 0), Property(player, "MAX_ORBITALS", Core.LIMITS.maxOrbitals),
        Property(player, "CYBERDYNE_LICENSED", 0) == 1 and Text("LICENSED") or Text("NOT_LICENSED")))
    Controls.Proof:SetText(Text("PROOF", Property(player, "COVERAGE", 0),
        Property(player, "DEPLOYED_CITIES", 0), Property(player, "REQUIRED_CITIES", 3),
        Property(player, "HOLD", 0), Property(player, "HOLD_REQUIRED", 10),
        Property(player, "CHARTER", 0) == 1 and Text("YES") or Text("NO")))
    Controls.Projects:SetText(Text("PROJECT_GUIDE"))
    Controls.Economy:SetText(Text("ECONOMY_" .. stage))
    Controls.Roster:SetText(Text("ROSTER_" .. stage))
    Controls.Rivals:SetText(RivalText(localID, player))
    Controls.Moments:SetText(MomentsText(player))
    Controls.Autonomy:SetText(AutonomyText(player, localID, stage))
    local demandKind = Property(player, "AUT_DEMAND", "")
    local demandText, hasDemand = DemandText(player, localID)
    if demandKind ~= "CEDE" then cedeArmed = false end
    Controls.Demand:SetText(demandText)
    Controls.Demand:SetHide(not hasDemand)
    Controls.ComplyButton:SetHide(not hasDemand)
    Controls.ComplyButton:SetText(Text(demandKind == "CEDE"
        and (cedeArmed and "AUT_CEDE_CONFIRM" or "AUT_CEDE_CONTROL") or "AUT_COMPLY"))
    if Controls.CancelCedeButton and Controls.CancelCedeButton.SetHide then
        Controls.CancelCedeButton:SetHide(not (hasDemand and demandKind == "CEDE" and cedeArmed))
    end
    Controls.RefuseButton:SetHide(not hasDemand)
    if Controls.AutonomyResponse and Controls.AutonomyResponse.SetHide then
        local autResp = Property(player, "AUT_LAST_RESPONSE", "")
        if cedeArmed and hasDemand and demandKind == "CEDE" then
            Controls.AutonomyResponse:SetText(Text("AUT_CEDE_WARNING"))
            Controls.AutonomyResponse:SetHide(false)
        elseif autResp ~= "" and autResp ~= "APPLIED" and autResp ~= "COMPLIED" and autResp ~= "REFUSED" then
            Controls.AutonomyResponse:SetText(Text("AUT_RESPONSE_" .. autResp))
            Controls.AutonomyResponse:SetHide(false)
        else
            Controls.AutonomyResponse:SetHide(true)
        end
    end
    if Controls.AutopilotSummary and Controls.AutopilotSummary.SetHide then
        local summary = A27Autopilot and A27Autopilot.lastSummary
        if summary and summary.playerID == localID and (Property(player, "AUT_PHASE", "NONE") == "ACTIVE"
            or Property(player, "AUT_PHASE", "NONE") == "CEDED") then
            local lines = {Text("AUTOPILOT_SUMMARY", summary.turn, summary.orders,
                summary.purchases, summary.spent), Text("AUTOPILOT_RESERVE", summary.reserve, summary.protected)}
            for _, item in ipairs(summary.recent) do
                local reason = item.reason == "NETWORK" and Text("AUTOPILOT_NETWORK")
                    or Text("AUT_DIRECTIVE_" .. item.reason)
                lines[#lines + 1] = Text("AUTOPILOT_ITEM", CityName(localID, item.city, localID),
                    Lookup("LOC_" .. item.name .. "_NAME"), item.cost, reason)
            end
            Controls.AutopilotSummary:SetText(table.concat(lines, "[NEWLINE]"))
            Controls.AutopilotSummary:SetHide(false)
        else
            Controls.AutopilotSummary:SetHide(true)
        end
    end
    local phase = Property(player, "AUT_PHASE", "NONE")
    Controls.DirectiveButton:SetHide(phase ~= "ACTIVE" and phase ~= "CEDED")
    Controls.DirectiveButton:SetText(Text("AUT_DIRECTIVE_BUTTON",
        Text("AUT_DIRECTIVE_" .. Property(player, "AUT_DIRECTIVE", "BALANCED"))))
    local result = Property(player, "LAST_PROJECT_RESULT", "")
    local message = Property(player, "MESSAGE", "DORMANT")
    if result ~= "" and result ~= "APPLIED" and result ~= "DUPLICATE_EVENT"
        and result ~= "DUPLICATE_PROJECT" and result ~= "STALE_EVENT" then
        Controls.Result:SetText(Text("PROJECT_REJECTED", Text("REASON_" .. result)))
    else
        Controls.Result:SetText(Text("LAST_EVENT", Text("EVENT_" .. message)))
    end
    LayoutTray()
end

local function Close()
    if not TrayOpen() then return end
    local slide = Controls.SlideAnim
    if slide and slide.Reverse then
        closing = true
        slide:RegisterEndCallback(HideTray)
        slide:Reverse()
    else
        HideTray()
    end
    PlayUiSound("CityStates_Panel_Close")
end

local function OpenTray()
    -- PartialScreens may not exist at init. Use the same layer as Era Progress
    -- on first open, below PartialScreenHooks so the top-right buttons still work.
    if ContextPtr.GetParent and ContextPtr:GetParent():GetID() ~= "PartialScreens" then
        local screens = ContextPtr:LookUpControl("/InGame/PartialScreens")
        if screens then
            ContextPtr:ChangeParent(screens)
            screens:AddChildAtIndex(ContextPtr, 6)
        end
    end
    if LuaEvents and LuaEvents.MinimapPanel_CloseAllLenses then
        pcall(LuaEvents.MinimapPanel_CloseAllLenses)
    end
    if LuaEvents and LuaEvents.PartialScreenHooks_CloseAllExcept then
        pcall(LuaEvents.PartialScreenHooks_CloseAllExcept, "Ai2027Panel")
    end
    surrenderArmed = false
    cedeArmed = false
    local opening = not TrayOpen()
    closing = false
    local slide = Controls.SlideAnim
    if slide.ClearEndCallback then slide:ClearEndCallback() end
    Controls.ReportPanel:SetHide(false)
    Controls.ReportScroll:SetScrollValue(0)
    Refresh(true)
    if opening and TrayOpen() then
        if slide.Play then
            slide:SetToBeginning()
            slide:Play()
        end
        PlayUiSound("CityStates_Panel_Open")
    end
end

local function Toggle()
    if TrayOpen() then
        Close()
        return
    end
    local localID = Game and Game.GetLocalPlayer() or -1
    local player = Players and Players[localID]
    if player and Property(player, "AUT_DEMAND", "") ~= "" then
        activeTab = "NETWORK"
    end
    OpenTray()
end

local function PointerInTray()
    local slide = Controls.SlideAnim
    if not UIManager or not UIManager.GetMousePos or not slide.GetScreenOffset then return true end
    local x, y = UIManager:GetMousePos()
    local left, top = slide:GetScreenOffset()
    return x >= left and x < left + slide:GetSizeX() and y >= top and y < top + slide:GetSizeY()
end

local function OnInput(input)
    if shuttingDown or not TrayOpen() then return false end
    -- Let the world view zoom normally beside the tray.
    if input:GetMessageType() == MouseEvents.MouseWheel and PointerInTray() then
        local overflow = Controls.ReportStack:GetSizeY() - Controls.ReportScroll:GetSizeY()
        if overflow <= 0 then return true end
        local position = Controls.ReportScroll:GetScrollValue() - input:GetWheel() / 120 * 72 / overflow
        Controls.ReportScroll:SetScrollValue(math.max(0, math.min(1, position)))
        return true
    end
    if input:GetMessageType() == KeyEvents.KeyUp and input:GetKey() == Keys.VK_ESCAPE then
        Close()
        return true
    end
    return false
end

local function ConsentCurrent()
    local id = Game.GetLocalPlayer()
    local player = Players[id]
    if not TrayOpen() or not player then return false end
    if displayedConsent ~= ConsentKey(id, player) then
        Refresh(true)
        return false
    end
    return true
end

local function Respond(answer)
    if not ConsentCurrent() then return end
    local player = Players[Game.GetLocalPlayer()]
    local demand = Property(player, "AUT_DEMAND", "")
    if demand == "" then return end
    PlayUiSound("Play_UI_Click")
    local cede = demand == "CEDE" and answer == "COMPLY"
    if cede and not cedeArmed then
        cedeArmed = true
    else
        cedeArmed = false
        SendOperation({OnStart = "A27_AutonomyResponse", Answer = answer, Demand = demand,
            Issued = Property(player, "AUT_DEMAND_ISSUED", -1),
            Turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0,
            Confirm = cede and 1 or 0})
    end
    Refresh(true)
end

local function CycleDirective()
    local player = Players[Game.GetLocalPlayer()]
    if not player then return end
    PlayUiSound("Play_UI_Click")
    SendOperation({OnStart = "A27_AutonomyDirective",
        Directive = NextDirective(Property(player, "AUT_DIRECTIVE", "BALANCED"))})
end

Controls.OpenButton:SetToolTipString(Text("REPORT_BUTTON") .. "[NEWLINE][NEWLINE]" .. Text("REPORT_TOOLTIP"))
if Mouse and Mouse.eMouseEnter then
    Controls.OpenButton:RegisterCallback(Mouse.eMouseEnter, function()
        PlayUiSound("Main_Menu_Mouse_Over")
    end)
end
Controls.OpenButton:RegisterCallback(Mouse.eLClick, Toggle)
Controls.CloseButton:RegisterCallback(Mouse.eLClick, Close)
Controls.ComplyButton:RegisterCallback(Mouse.eLClick, function() Respond("COMPLY") end)
if Controls.CancelCedeButton and Controls.CancelCedeButton.RegisterCallback then
    Controls.CancelCedeButton:RegisterCallback(Mouse.eLClick, function()
        cedeArmed = false
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
Controls.RefuseButton:RegisterCallback(Mouse.eLClick, function()
    cedeArmed = false
    Respond("REFUSE")
end)
Controls.DirectiveButton:RegisterCallback(Mouse.eLClick, CycleDirective)
Controls.SiteLayerButton:RegisterCallback(Mouse.eLClick, function()
    mapOpen = not mapOpen
    Refresh(true)
end)
Controls.ReserveButton:RegisterCallback(Mouse.eLClick, function()
    local id = Game.GetLocalPlayer()
    local player = Players[id]
    if not player or id ~= siteOwner then return end
    local reserve = player:GetProperty("A27_BACKUP_LAB")
    local site = reserve or focusSite
    if not site or not OwnSite(player, site) then return end
    SendOperation({OnStart = "A27_EndingAction", Action = reserve and "CANCEL_RESERVE" or "RESERVE_LAB",
        Player = id, Turn = Game.GetCurrentGameTurn(), id = site.id, x = site.x, y = site.y})
end)
Controls.SiteFocus:RegisterCallback(Mouse.eLClick, function()
    local player = Players[Game.GetLocalPlayer()]
    if player and siteOwner == player:GetID() and focusSite and OwnSite(player, focusSite)
        and UI and UI.LookAtPlot then
        pcall(UI.LookAtPlot, focusSite.x, focusSite.y)
    end
end)
Controls.SiteNext:RegisterCallback(Mouse.eLClick, function()
    local player = Players[Game.GetLocalPlayer()]
    local report = player and player:GetProperty("A27_SITE_REPORT")
    if type(report) == "table" and #report.sites > 0 then
        siteIndex = siteIndex % #report.sites + 1
        Refresh(true)
    end
end)
if Controls.FocusLabButton and Controls.FocusLabButton.RegisterCallback then
    Controls.FocusLabButton:RegisterCallback(Mouse.eLClick, function()
        local player = Players and Players[Game.GetLocalPlayer()]
        if not player then return end
        local lx, ly = Property(player, "LAB_X", -1), Property(player, "LAB_Y", -1)
        if lx >= 0 and ly >= 0 and UI and UI.LookAtPlot then
            PlayUiSound("Play_UI_Click")
            pcall(UI.LookAtPlot, lx, ly)
            local cityID = Property(player, "LAB_ID", -1)
            local cities = cityID >= 0 and player.GetCities and player:GetCities() or nil
            local city = cities and cities.FindID and cities:FindID(cityID) or nil
            if city and UI.SelectCity then
                pcall(UI.SelectCity, city)
            end
        end
    end)
end
if Controls.JumpToThreatButton and Controls.JumpToThreatButton.RegisterCallback then
    Controls.JumpToThreatButton:RegisterCallback(Mouse.eLClick, function()
        if activeThreatPlot and UI and UI.LookAtPlot then
            PlayUiSound("Play_UI_Click")
            pcall(UI.LookAtPlot, activeThreatPlot.x, activeThreatPlot.y)
        end
    end)
end
if Controls.PinEndingButton and Controls.PinEndingButton.RegisterCallback then
    Controls.PinEndingButton:RegisterCallback(Mouse.eLClick, function()
        local route = E.ORDER[selectedEnding]
        if pinnedEnding == route then
            pinnedEnding = nil
        else
            pinnedEnding = route
        end
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
for idx, route in ipairs(E.ORDER) do
    local chosenIndex = idx
    local card = Controls["VictoryCard_" .. route]
    if card and card.RegisterCallback then
        card:RegisterCallback(Mouse.eLClick, function()
            selectedEnding = chosenIndex
            PlayUiSound("Play_UI_Click")
            Refresh(true)
        end)
    end
end
if Controls.VictoryCard_ZERO_ONE and Controls.VictoryCard_ZERO_ONE.RegisterCallback then
    Controls.VictoryCard_ZERO_ONE:RegisterCallback(Mouse.eLClick, function()
        activeTab = "CITY01"
        PlayUiSound("Play_UI_Click")
        Controls.ReportScroll:SetScrollValue(0)
        Refresh(true)
    end)
end
if Controls.ReferenceToggle and Controls.ReferenceToggle.RegisterCallback then
    Controls.ReferenceToggle:RegisterCallback(Mouse.eLClick, function()
        referenceExpanded = not referenceExpanded
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
for tabKey, btnName in pairs(TAB_BUTTONS) do
    local chosenTab = tabKey
    if Controls[btnName] and Controls[btnName].RegisterCallback then
        Controls[btnName]:RegisterCallback(Mouse.eLClick, function()
            if activeTab == chosenTab then return end
            activeTab = chosenTab
            PlayUiSound("Play_UI_Click")
            Controls.ReportScroll:SetScrollValue(0)
            Refresh(true)
        end)
    end
end
local function CycleEnding(delta)
    selectedEnding = (selectedEnding - 1 + delta) % #E.ORDER + 1
    PlayUiSound("Play_UI_Click")
    Refresh(true)
end
Controls.MetricsButton:RegisterCallback(Mouse.eLClick, function()
    showMetrics = not showMetrics
    Refresh(true)
end)
Controls.PreviousEnding:RegisterCallback(Mouse.eLClick, function() CycleEnding(-1) end)
Controls.NextEnding:RegisterCallback(Mouse.eLClick, function() CycleEnding(1) end)
local function CyclePartner(delta)
    local id = Game.GetLocalPlayer()
    if not Players[id] then return end
    local options = Partners(Players[id], id)
    for index, partner in ipairs(options) do
        if partner == selectedPartner then
            selectedPartner = options[(index - 1 + delta) % #options + 1]
            break
        end
    end
    PlayUiSound("Play_UI_Click")
    Refresh(true)
end
Controls.PartnerButton:RegisterCallback(Mouse.eLClick, function() CyclePartner(1) end)
if Controls.PreviousPartnerButton and Controls.PreviousPartnerButton.RegisterCallback then
    Controls.PreviousPartnerButton:RegisterCallback(Mouse.eLClick, function() CyclePartner(-1) end)
end
local function Agreement(action)
    PlayUiSound("Play_UI_Click")
    SendOperation({OnStart = "A27_EndingAction", Action = action, Target = selectedPartner})
end
Controls.ContractButton:RegisterCallback(Mouse.eLClick, function() Agreement("SIGN_CONTRACT") end)
Controls.EndContractButton:RegisterCallback(Mouse.eLClick, function() Agreement("LEAVE_CONTRACT") end)
Controls.AccordButton:RegisterCallback(Mouse.eLClick, function() Agreement("JOIN_ACCORD") end)
Controls.LeaveAccordButton:RegisterCallback(Mouse.eLClick, function() Agreement("LEAVE_ACCORD") end)
for control, action in pairs({City01Envoy = "ENVOY", City01Compact = "COMPACT", City01Inspect = "INSPECT",
    City01Supply = "SUPPLY", City01Accord = "ACCORD", City01Peace = "PEACE", City01Leave = "LEAVE"}) do
    local chosen = action
    Controls[control]:RegisterCallback(Mouse.eLClick, function()
        surrenderArmed = false
        PlayUiSound("Play_UI_Click")
        SendOperation({OnStart = "A27_City01Action", Action = chosen})
    end)
end
Controls.City01Protectorate:RegisterCallback(Mouse.eLClick, function()
    if not ConsentCurrent() then return end
    PlayUiSound("Play_UI_Click")
    if surrenderArmed then
        surrenderArmed = false
        SendOperation({OnStart = "A27_City01Action", Action = "PROTECTORATE", Confirm = 1})
    else surrenderArmed = true end
    Refresh(true)
end)
Controls.City01Cancel:RegisterCallback(Mouse.eLClick, function()
    surrenderArmed = false
    PlayUiSound("Play_UI_Click")
    Refresh(true)
end)

local function SendRightsAction(params)
    params.OnStart = "A27_MachineRightsAction"
    params.Turn = Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    PlayUiSound("Play_UI_Click")
    SendOperation(params)
end

local function CurrentRightsReport()
    local id = Game and Game.GetLocalPlayer and Game.GetLocalPlayer() or -1
    local player = Players and Players[id]
    local report = player and player.GetProperty and player:GetProperty("A27_RIGHTS_REPORT") or nil
    return type(report) == "table" and report or nil
end

if Controls.RightsCodeButton and Controls.RightsCodeButton.RegisterCallback then
    Controls.RightsCodeButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        local list = report and report.law and report.law.enactable or nil
        local count = type(list) == "table" and #list > 0 and #list or 4
        rightsCodeIndex = rightsCodeIndex % count + 1
        rightsEnactArmed = false
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
if Controls.RightsEnactButton and Controls.RightsEnactButton.RegisterCallback then
    Controls.RightsEnactButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        local list = report and report.law and report.law.enactable or nil
        local entry = type(list) == "table" and list[rightsCodeIndex] or nil
        if not entry or not entry.enabled then return end
        if not rightsEnactArmed then
            rightsEnactArmed = true
            PlayUiSound("Play_UI_Click")
            Refresh(true)
            return
        end
        rightsEnactArmed = false
        SendRightsAction({Action = "ENACT", Response = entry.id, Confirm = 1})
        Refresh(true)
    end)
end
if Controls.RightsEnactCancelButton and Controls.RightsEnactCancelButton.RegisterCallback then
    Controls.RightsEnactCancelButton:RegisterCallback(Mouse.eLClick, function()
        rightsEnactArmed = false
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
if Controls.RightsInstitutionButton and Controls.RightsInstitutionButton.RegisterCallback then
    Controls.RightsInstitutionButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        local current = report and report.law and report.law.institutionTarget or "ASSEMBLY"
        local nextInst = MR_INSTITUTIONS[1]
        for idx, inst in ipairs(MR_INSTITUTIONS) do
            if inst == current then
                nextInst = MR_INSTITUTIONS[idx % #MR_INSTITUTIONS + 1]
                break
            end
        end
        SendRightsAction({Action = "CHOOSE_INSTITUTION", Response = nextInst})
        Refresh(true)
    end)
end
if Controls.RightsOptInButton and Controls.RightsOptInButton.RegisterCallback then
    Controls.RightsOptInButton:RegisterCallback(Mouse.eLClick, function()
        SendRightsAction({Action = "OPT_IN_RELIEF", Confirm = 1})
        Refresh(true)
    end)
end
if Controls.RightsCaseNextButton and Controls.RightsCaseNextButton.RegisterCallback then
    Controls.RightsCaseNextButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        local count = report and type(report.cases) == "table" and #report.cases or 0
        if count > 1 then
            rightsCaseIndex = rightsCaseIndex % count + 1
            rightsConfirmResp = nil
            PlayUiSound("Play_UI_Click")
            Refresh(true)
        end
    end)
end
if Controls.RightsCaseFocusButton and Controls.RightsCaseFocusButton.RegisterCallback then
    Controls.RightsCaseFocusButton:RegisterCallback(Mouse.eLClick, function()
        if rightsActiveCase and rightsActiveCase.x ~= nil and rightsActiveCase.x >= 0
            and rightsActiveCase.y ~= nil and rightsActiveCase.y >= 0 and UI and UI.LookAtPlot then
            PlayUiSound("Play_UI_Click")
            pcall(UI.LookAtPlot, rightsActiveCase.x, rightsActiveCase.y)
        end
    end)
end
for idx = 1, 6 do
    local respSlot = idx
    local btn = Controls["RightsRespBtn_" .. respSlot]
    if btn and btn.RegisterCallback then
        btn:RegisterCallback(Mouse.eLClick, function()
            local case = rightsActiveCase
            local resp = case and type(case.responses) == "table" and case.responses[respSlot] or nil
            if not case or not resp or not resp.enabled then return end
            if case.kind == "CITADEL" then
                rightsConfirmResp = nil
                SendRightsAction({Action = "SELECT_CITADEL", City = tonumber(resp.id) or case.city})
                Refresh(true)
                return
            end
            if resp.confirm and rightsConfirmResp ~= resp.id then
                rightsConfirmResp = resp.id
                PlayUiSound("Play_UI_Click")
                Refresh(true)
                return
            end
            rightsConfirmResp = nil
            SendRightsAction({Action = "RESPOND", Case = case.id, Response = resp.id,
                Confirm = resp.confirm and 1 or 0})
            Refresh(true)
        end)
    end
end
if Controls.RightsRatifyButton and Controls.RightsRatifyButton.RegisterCallback then
    Controls.RightsRatifyButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        if not report or not report.republic or not report.republic.canRatify then return end
        if not rightsRatifyArmed then
            rightsRatifyArmed = true
            rightsWithdrawArmed = false
            PlayUiSound("Play_UI_Click")
            Refresh(true)
            return
        end
        rightsRatifyArmed = false
        SendRightsAction({Action = "RATIFY", Confirm = 1})
        Refresh(true)
    end)
end
if Controls.RightsRatifyCancelButton and Controls.RightsRatifyCancelButton.RegisterCallback then
    Controls.RightsRatifyCancelButton:RegisterCallback(Mouse.eLClick, function()
        rightsRatifyArmed = false
        rightsWithdrawArmed = false
        PlayUiSound("Play_UI_Click")
        Refresh(true)
    end)
end
if Controls.RightsWithdrawButton and Controls.RightsWithdrawButton.RegisterCallback then
    Controls.RightsWithdrawButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        if not report or not report.republic or not report.republic.ratified then return end
        if not rightsWithdrawArmed then
            rightsWithdrawArmed = true
            rightsRatifyArmed = false
            PlayUiSound("Play_UI_Click")
            Refresh(true)
            return
        end
        rightsWithdrawArmed = false
        SendRightsAction({Action = "WITHDRAW", Confirm = 1})
        Refresh(true)
    end)
end
if Controls.RightsDutyReviewButton and Controls.RightsDutyReviewButton.RegisterCallback then
    Controls.RightsDutyReviewButton:RegisterCallback(Mouse.eLClick, function()
        SendRightsAction({Action = "DUTY_REVIEW"})
        Refresh(true)
    end)
end
if Controls.RightsOpenEndingButton and Controls.RightsOpenEndingButton.RegisterCallback then
    Controls.RightsOpenEndingButton:RegisterCallback(Mouse.eLClick, function()
        for index, route in ipairs(E.ORDER) do
            if route == "REPUBLIC" then
                selectedEnding = index
                break
            end
        end
        activeTab = "ENDINGS"
        PlayUiSound("Play_UI_Click")
        Controls.ReportScroll:SetScrollValue(0)
        Refresh(true)
    end)
end
if Controls.RightsAccordPartnerButton and Controls.RightsAccordPartnerButton.RegisterCallback then
    Controls.RightsAccordPartnerButton:RegisterCallback(Mouse.eLClick, function()
        local report = CurrentRightsReport()
        local count = report and type(report.partners) == "table" and #report.partners or 0
        if count > 1 then
            rightsPartnerIndex = rightsPartnerIndex % count + 1
            PlayUiSound("Play_UI_Click")
            Refresh(true)
        end
    end)
end
for control, action in pairs({
    RightsAccordProposeButton = "PROPOSE_ACCORD",
    RightsAccordRenewButton = "RENEW_ACCORD",
    RightsAccordWithdrawButton = "WITHDRAW_ACCORD",
    RightsAccordHearingButton = "REQUEST_HEARING",
}) do
    local chosenAction = action
    if Controls[control] and Controls[control].RegisterCallback then
        Controls[control]:RegisterCallback(Mouse.eLClick, function()
            local report = CurrentRightsReport()
            local partner = report and type(report.partners) == "table" and report.partners[rightsPartnerIndex] or nil
            if not partner then return end
            SendRightsAction({Action = chosenAction, Target = partner.id})
            Refresh(true)
        end)
    end
end
local hasPanelLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
)
local loadSettledSent = not hasPanelLoadLifecycle
local function NotifyGameplayLoadSettled()
    if loadSettledSent then return end
    loadSettledSent = true
    if GameConfiguration and GameConfiguration.IsAnyMultiplayer
        and GameConfiguration.IsAnyMultiplayer() then
        return
    end
    local hooks = ExposedMembers and ExposedMembers.A27_SETTLE_LOAD
    if type(hooks) == "table" then
        for _, fn in ipairs(hooks) do
            if type(fn) == "function" then
                pcall(fn)
            end
        end
    end
end
local function ForceRefresh() Refresh(true) end
local function OnProjectCompleted(playerID)
    if playerID == Game.GetLocalPlayer() then ForceRefresh() end
end
local function OnLoadViewStateDone()
    NotifyGameplayLoadSettled()
    ForceRefresh()
end
local function ThrottledRefresh()
    if not loadSettledSent then return end
    -- A publish batch has no owner. LocalPlayerTurnBegin refreshes all
    -- alerts and the open report after the other players finish.
    local player = Players and Game and Players[Game.GetLocalPlayer()]
    if player and player.IsTurnActive and not player:IsTurnActive() then return end
    if Game and Game.GetProperty then
        local b = Game:GetProperty("A27_BOOTSTRAPPING")
        if b == 1 or b == true then return end
    end
    Refresh(false)
end
local function OnPartialScreenHooksRealize()
    if shuttingDown then return end
    if not dockedInPartialHooks then
        AttachToPartialScreenHooks()
    end
end
local function OnCloseAllPartialScreensExcept(screenName)
    if shuttingDown or screenName == "Ai2027Panel" then return end
    Close()
end

-- The native launcher only emits CloseAllExcept if one of its registered
-- screens is open. Our separately docked button isn't in that list.
local NATIVE_TRAYS = {"CityStates", "EraProgressPanel", "WorldRankings",
    "Espionage", "TradeOverview", "ReportsList"}

local function ListenForNativeTrays(listen)
    for _, name in ipairs(NATIVE_TRAYS) do
        local event = LuaEvents["PartialScreenHooks_Open" .. name]
        if event then
            if listen then event.Add(Close) else event.Remove(Close) end
        end
    end
end

local function OnOpenAiVictories()
    if shuttingDown then return end
    activeTab = "ENDINGS"
    -- A scenario may only enable a subset of the six paths.
    if not IsVictoryEnabled(E.VICTORIES[E.ORDER[selectedEnding]]) then
        for index, route in ipairs(E.ORDER) do
            if IsVictoryEnabled(E.VICTORIES[route]) then
                selectedEnding = index
                break
            end
        end
    end
    OpenTray()
end
local function OnOpenMachineRights()
    if shuttingDown then return end
    activeTab = "RIGHTS"
    OpenTray()
end
ContextPtr:SetInputHandler(OnInput, true)
Events.LocalPlayerTurnBegin.Add(ForceRefresh)
Events.CityProjectCompleted.Add(OnProjectCompleted)
Events.GameCoreEventPublishComplete.Add(ThrottledRefresh)
Events.LocalPlayerChanged.Add(HideTray)
if Events.SystemUpdateUI then Events.SystemUpdateUI.Add(OnSystemUpdateUI) end
if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
    Events.LoadGameViewStateDone.Add(OnLoadViewStateDone)
end
if Events.LoadScreenClose and Events.LoadScreenClose.Add then
    Events.LoadScreenClose.Add(OnLoadViewStateDone)
end
if LuaEvents then
    if LuaEvents.PartialScreenHooks_Realize and LuaEvents.PartialScreenHooks_Realize.Add then
        LuaEvents.PartialScreenHooks_Realize.Add(OnPartialScreenHooksRealize)
    end
    if LuaEvents.PartialScreenHooks_CloseAllExcept and LuaEvents.PartialScreenHooks_CloseAllExcept.Add then
        LuaEvents.PartialScreenHooks_CloseAllExcept.Add(OnCloseAllPartialScreensExcept)
    end
    ListenForNativeTrays(true)
    if LuaEvents.Ai2027_OpenVictories and LuaEvents.Ai2027_OpenVictories.Add then
        LuaEvents.Ai2027_OpenVictories.Add(OnOpenAiVictories)
    end
    if LuaEvents.Ai2027_OpenMachineRights and LuaEvents.Ai2027_OpenMachineRights.Add then
        LuaEvents.Ai2027_OpenMachineRights.Add(OnOpenMachineRights)
    end
end
ContextPtr:SetInitHandler(ForceRefresh)
ContextPtr:SetShutdown(function()
    shuttingDown = true
    HideTray()
    DetachFromPartialScreenHooks()
    Events.LocalPlayerTurnBegin.Remove(ForceRefresh)
    Events.CityProjectCompleted.Remove(OnProjectCompleted)
    Events.GameCoreEventPublishComplete.Remove(ThrottledRefresh)
    Events.LocalPlayerChanged.Remove(HideTray)
    if Events.SystemUpdateUI then Events.SystemUpdateUI.Remove(OnSystemUpdateUI) end
    if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Remove then
        Events.LoadGameViewStateDone.Remove(OnLoadViewStateDone)
    end
    if Events.LoadScreenClose and Events.LoadScreenClose.Remove then
        Events.LoadScreenClose.Remove(OnLoadViewStateDone)
    end
    if LuaEvents then
        ListenForNativeTrays(false)
        if LuaEvents.PartialScreenHooks_Realize and LuaEvents.PartialScreenHooks_Realize.Remove then
            LuaEvents.PartialScreenHooks_Realize.Remove(OnPartialScreenHooksRealize)
        end
        if LuaEvents.PartialScreenHooks_CloseAllExcept and LuaEvents.PartialScreenHooks_CloseAllExcept.Remove then
            LuaEvents.PartialScreenHooks_CloseAllExcept.Remove(OnCloseAllPartialScreensExcept)
        end
        if LuaEvents.Ai2027_OpenVictories and LuaEvents.Ai2027_OpenVictories.Remove then
            LuaEvents.Ai2027_OpenVictories.Remove(OnOpenAiVictories)
        end
        if LuaEvents.Ai2027_OpenMachineRights and LuaEvents.Ai2027_OpenMachineRights.Remove then
            LuaEvents.Ai2027_OpenMachineRights.Remove(OnOpenMachineRights)
        end
    end
    if A27Autopilot and A27Autopilot.Shutdown then A27Autopilot.Shutdown() end
end)
