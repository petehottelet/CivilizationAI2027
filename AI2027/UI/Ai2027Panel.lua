-- Native UI context: reads persistent properties. Game-state changes travel as networked
-- player operations (PlayerOperations.EXECUTE_SCRIPT) handled by the gameplay script.
if include then
    include("Ai2027Core")
    include("Ai2027Moments")
    include("Ai2027Endings")
    include("Ai2027Text")
    include("Ai2027City01")
    include("Ai2027City01Mode")
    include("Ai2027Autopilot")
end

local DIRECTIVES = {"BALANCED", "SCIENCE", "MILITARY", "CULTURE", "ECONOMY"}
local Core = A27Core
local Stage = Core.STAGES
local AGI_STAGE = Stage.AGI
local Lookup = A27Text.Lookup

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
    return value
end

local function ComputeStockpile(player)
    local resource = GameInfo and GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    if not resource or not player.GetResources then return 0 end
    local resources = player:GetResources()
    if not resources or not resources.GetResourceAmount then return 0 end
    return math.max(0, math.floor(tonumber(resources:GetResourceAmount(resource.Index)) or 0))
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
            parts[#parts + 1] = Text("RIVAL_ENDING_SUFFIX", label, hold, req)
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
local surrenderArmed, cedeArmed = false, false
local activeTab, referenceExpanded = "OVERVIEW", false
local centeredCity01Mode = false
local lastRefreshSig = nil
local lastSeenStage, lastSeenCrisis, lastSeenDemand = nil, nil, nil
local E = A27Endings

local TAB_PANELS = {
    OVERVIEW = "TabOverview",
    ENDINGS = "TabEndings",
    NETWORK = "TabNetwork",
    CITY01 = "TabCity01",
    RACE = "TabRace",
}
local TAB_BUTTONS = {
    OVERVIEW = "TabOverviewButton",
    ENDINGS = "TabEndingsButton",
    NETWORK = "TabNetworkButton",
    CITY01 = "TabCity01Button",
    RACE = "TabRaceButton",
}

local function ApplyTabVisibility(city01Visible)
    if activeTab == "CITY01" and not city01Visible then activeTab = "OVERVIEW" end
    if Controls.TabCity01Button and Controls.TabCity01Button.SetHide then
        Controls.TabCity01Button:SetHide(not city01Visible)
    end
    for key, panelName in pairs(TAB_PANELS) do
        local panel = Controls[panelName]
        if panel and panel.SetHide then panel:SetHide(activeTab ~= key) end
        local btn = Controls[TAB_BUTTONS[key]]
        if btn and btn.SetDisabled then btn:SetDisabled(activeTab == key) end
    end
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
    if barControl.SetSizeX then barControl:SetSizeX(math.floor(clamped * 234 / 100)) end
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

local function CollectActiveHolds(localID, localPlayer, speed)
    local holds = {}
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
            if ending and ending.holds then
                local metrics = ending.metrics or {}
                for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
                    local hold = tonumber(ending.holds[route]) or 0
                    if hold > 0 then
                        local req = route == "ACCORD" and (metrics.accordHold or E.RULES.hold)
                            or (metrics.holdRequired or E.RULES.hold)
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
    table.sort(holds, function(a, b)
        if a.remaining ~= b.remaining then return a.remaining < b.remaining end
        if a.hold ~= b.hold then return a.hold > b.hold end
        return a.playerID < b.playerID
    end)
    return holds
end

local function RaceTickerText(localID, localPlayer, speed)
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
    local holds = CollectActiveHolds(localID, localPlayer, speed)
    local seenCounterplay = {}
    for _, entry in ipairs(holds) do
        lines[#lines + 1] = Text("RACE_HOLD_ROW", entry.civ, entry.label, entry.hold, entry.required,
            entry.remaining)
        if not seenCounterplay[entry.route] then
            seenCounterplay[entry.route] = true
            lines[#lines + 1] = Text("HOLD_COUNTERPLAY_" .. entry.route)
        end
    end
    return #lines == 0 and Text("RACE_TICKER_EMPTY") or table.concat(lines, "[NEWLINE]")
end

local function HasAlertCondition(player, localID)
    local crisis = Property(player, "CRISIS", "NONE")
    if crisis == "WARNING" or crisis == "BREACH" then return true end
    if Property(player, "AUT_DEMAND", "") ~= "" then return true end
    local savedMachine = Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    if machine and machine.born >= 0 and not machine.won
        and (machine.target == localID or (machine.hold or 0) > 0
            or machine.ascendant or (machine.ascendantHold or 0) > 0) then
        return true
    end
    local ids = PlayerManager and PlayerManager.GetAliveMajorIDs and PlayerManager.GetAliveMajorIDs() or {}
    for _, playerID in ipairs(ids) do
        local other = Players[playerID]
        if playerID ~= localID and other and player:GetDiplomacy().HasMet
            and player:GetDiplomacy():HasMet(playerID) then
            if Property(other, "HOLD", 0) > 0 or Property(other, "AUT_HOLD", 0) > 0 then return true end
            local saved = other:GetProperty(E.PROPERTY)
            local ending = saved and E.Normalize(saved)
            if ending and ending.holds then
                for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
                    if (tonumber(ending.holds[route]) or 0) > 0 then return true end
                end
            end
        end
    end
    return false
end

local function UpdateOpenButtonAlert(player, localID)
    local alert = HasAlertCondition(player, localID)
    Controls.OpenButton:SetText(Text(alert and "REPORT_BUTTON_ALERT" or "REPORT_BUTTON"))
    Controls.OpenButton:SetToolTipString(Text(alert and "REPORT_TOOLTIP_ALERT" or "REPORT_TOOLTIP"))
end

local function DirtySignature(localID, player)
    local savedMachine = Game.GetProperty and Game:GetProperty(A27City01.PROPERTY) or nil
    local machine = savedMachine and A27City01.Normalize(savedMachine)
    local modeActive = Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") or 0
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    return table.concat({
        tostring(localID), tostring(turn), tostring(selectedEnding), tostring(selectedPartner),
        tostring(surrenderArmed), tostring(cedeArmed), tostring(activeTab), tostring(referenceExpanded),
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
            Controls.City01Status:SetText(Text("CITY01_MODE_STATUS_SI", rivals))
        else
            Controls.City01Status:SetText(Text("CITY01_MODE_STATUS_AGI", rivals, cityStates))
        end
        return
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
    if state.phase and state.phase ~= "DORMANT" then
        if not state.humanAcknowledged and not state.ascendant and (state.neglect or 0) >= 6 then
            lines[#lines + 1] = Text("CITY01_HAIKU_UNACKNOWLEDGED")
        else
            lines[#lines + 1] = Text("CITY01_HAIKU_" .. state.phase)
        end
    end
    if state.phase == "SIGNAL" and state.signalTurn and state.signalTurn >= 0 then
        local left = math.max(0, M.Scale(M.RULES.signal, speed) - (turn - state.signalTurn))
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

local function Partners(player, localID)
    local partners = {localID}
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do
        if id ~= localID and player:GetDiplomacy():HasMet(id) then partners[#partners + 1] = id end
    end
    return partners
end

local function EndingText(player, localID, speed)
    local state = E.Normalize(player:GetProperty(E.PROPERTY))
    if not state then
        Controls.EndingProgress:SetText(Text("SAVE_NEW_CAMPAIGN"))
        for _, name in ipairs({"EndingNavigation", "EndingTitle", "EndingGuide", "Proof",
            "AgreementsTitle", "PartnerButton", "Agreements", "AgreementButtons",
            "WithdrawalButtons", "AgreementResponse"}) do Controls[name]:SetHide(true) end
        return
    end
    Controls.EndingNavigation:SetHide(false)
    local route = E.ORDER[selectedEnding]
    local m = state.metrics
    Controls.EndingTitle:SetText(Lookup("LOC_" .. E.VICTORIES[route] .. "_NAME"))
    Controls.EndingGuide:SetText(Text("ENDING_GUIDE_" .. route))
    local progress
    if route == "GRACE" then
        progress = Text("ENDING_GRACE", Property(player, "COVERAGE", 0), Property(player, "HOLD", 0),
            Property(player, "HOLD_REQUIRED", 10), Text("STATUS_" .. Property(player, "STATUS", "NEEDS_AI")))
    elseif route == "CAGE" then
        progress = Text("ENDING_CAGE", Property(player, "AUT_SHARE", 0), Property(player, "AUT_TIER", 0),
            Property(player, "AUT_HOLD", 0), Property(player, "AUT_HOLD_REQUIRED", 10))
    else
        local values
        if route == "AWARENESS" then
            values = Text("ENDING_AWARENESS", m.secureCities or 0, m.computeShare or 0, m.lead or 0)
        elseif route == "CURSE" then
            values = Text("ENDING_CURSE", m.clients or 0, m.clientsRequired or 2, m.clientShare or 0)
        else
            values = Text("ENDING_ACCORD", m.coalitionTeams or 0, m.membersRequired or 3,
                m.accordShare or 0, m.research or 0)
        end
        local required = route == "ACCORD"
            and (m.accordHold or E.RequiredHold(E.RULES.hold, state.relays, speed))
            or (m.holdRequired or E.RequiredHold(E.RULES.hold, state.relays, speed))
        progress = values .. "[NEWLINE]" .. Text("ENDING_HOLD", state.holds[route] or 0,
            required, Text("ENDING_STATUS_" .. (state.statuses[route] or "WAITING")))
    end
    if not IsVictoryEnabled(E.VICTORIES[route]) then
        progress = Text("ENDING_STATUS_VICTORY_DISABLED") .. "[NEWLINE]" .. progress
    end
    Controls.EndingProgress:SetText(progress)
    Controls.Proof:SetHide(route ~= "GRACE")
    if route ~= "GRACE" and route ~= "CAGE" and Property(player, "STAGE", 0) >= AGI_STAGE
        and Property(player, "LAB_ACTIVE", 0) == 1 and Property(player, "LAB_POWERED", 0) == 1
        and Property(player, "RUNTIME_ERROR", "") == ""
        and Property(player, "CRISIS", "NONE") == "NONE" then
        Controls.Status:SetText(Text("ENDING_STATUS_" .. (state.statuses[route] or "WAITING")))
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
        .. "[NEWLINE]" .. Text("AGREEMENT_RULES"))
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

local function Refresh(force)
    if shuttingDown then return end
    -- A final publish event can arrive while the game is returning to the main menu.
    local localID = Game and Game.GetLocalPlayer() or -1
    local player = Players and Players[localID]
    if not player or not player:IsAlive() or not player:IsMajor() then
        lastRefreshSig = nil
        ContextPtr:SetHide(true)
        Controls.ReportPanel:SetHide(true)
        Controls.OpenButton:SetHide(true)
        return
    end
    -- InGame loads additional UI contexts hidden, independently of their controls.
    ContextPtr:SetHide(false)
    Controls.OpenButton:SetHide(false)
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
    UpdateOpenButtonAlert(player, localID)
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
    if Controls.ReportPanel:IsHidden() then return end
    local sig = DirtySignature(localID, player)
    if force ~= true and sig == lastRefreshSig then return end
    lastRefreshSig = sig
    local compatible = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    if not compatible or Property(player, "SAVE_BLOCKED", 0) == 1 then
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
        for _, name in ipairs({"EndingNavigation", "EndingTitle", "EndingProgress", "EndingGuide",
            "AgreementsTitle", "PartnerButton", "Agreements", "AgreementButtons", "WithdrawalButtons",
            "AgreementResponse"}) do Controls[name]:SetHide(true) end
        Controls.ReportStack:CalculateSize()
        Controls.ReportScroll:CalculateInternalSize()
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
        Controls.Status:SetText(Text("STATUS_" .. status))
    end
    local controlVal = Property(player, "CONTROL", 65)
    local trustVal = Property(player, "TRUST", 40)
    local exposureVal = Property(player, "EXPOSURE", 0)
    UpdateGauges(controlVal, trustVal, exposureVal)
    Controls.Meters:SetText(Text("METERS", controlVal, trustVal, exposureVal,
        Text("MODE_" .. Property(player, "MODE", "SUPERVISED"))))
    local speedRow = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    local speed = speedRow and speedRow.CostMultiplier or 100
    Controls.RaceTicker:SetText(RaceTickerText(localID, player, speed))
    local city01Visible = City01Text(player, localID, speed)
    ApplyTabVisibility(city01Visible)
    EndingText(player, localID, speed)
    local mode = Property(player, "MODE", "SUPERVISED")
    local crisis = Property(player, "CRISIS", "NONE")
    local trend = Property(player, "TERAFAB_VERIFIED", 0) == 1
        and "TREND_SUPERVISED_VERIFIED" or "TREND_SUPERVISED"
    if stage == Stage.NONE then trend = "TREND_DORMANT"
    elseif crisis == "BREACH" then trend = "TREND_BREACH"
    elseif mode == "DELEGATED" and Core.DELEGATED_EXPOSURE[stage] and Property(player, "LAB_ACTIVE", 0) == 1
        and Property(player, "LAB_POWERED", 0) == 1 then trend = "TREND_DELEGATED" end
    local trendText = Text(trend, Core.DELEGATED_EXPOSURE[stage] or 0, speed)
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
        local paperclip = Property(player, "PAPERCLIP", 0) == 1
        local ubcActive = Property(player, "UBC_ACTIVE", 0) == 1
        local parkSafeguards = Property(player, "PARK_SAFEGUARDS", 0) == 1
        if threeLaws then trendText = trendText .. "[NEWLINE]" .. Text("TREND_THREE_LAWS") end
        if deadInternet then trendText = trendText .. "[NEWLINE]" .. Text("TREND_DEAD_INTERNET") end
        if neuralExposure > 0 then
            trendText = trendText .. "[NEWLINE]" .. Text("TREND_NEURAL_LINK", neuralExposure)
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
        if summary and (Property(player, "AUT_PHASE", "NONE") == "ACTIVE"
            or Property(player, "AUT_PHASE", "NONE") == "CEDED") then
            Controls.AutopilotSummary:SetText(Text("AUTOPILOT_SUMMARY",
                summary.turn or 0, summary.orders or 0, summary.purchases or 0, summary.spent or 0))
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
    local scrollPosition = Controls.ReportScroll:GetScrollValue()
    Controls.ReportStack:CalculateSize()
    Controls.ReportStack:ReprocessAnchoring()
    Controls.ReportScroll:CalculateInternalSize()
    Controls.ReportScroll:SetScrollValue(scrollPosition)
end

local function Close()
    surrenderArmed = false
    cedeArmed = false
    Controls.ReportPanel:SetHide(true)
    PlayUiSound("Play_UI_Click")
end

local function Toggle()
    surrenderArmed = false
    cedeArmed = false
    local opening = Controls.ReportPanel:IsHidden()
    Controls.ReportPanel:SetHide(not opening)
    if opening then
        local localID = Game and Game.GetLocalPlayer() or -1
        local player = Players and Players[localID]
        if player and Property(player, "AUT_DEMAND", "") ~= "" then
            activeTab = "NETWORK"
        end
    end
    PlayUiSound("Play_UI_Click")
    Refresh(true)
end

local function OnInput(input)
    if shuttingDown then return false end
    -- Additional InGame contexts receive wheel input before the map. Consume it
    -- while this report is open, including when the pointer is over a text label.
    if input:GetMessageType() == MouseEvents.MouseWheel and not Controls.ReportPanel:IsHidden() then
        local overflow = math.max(1, Controls.ReportStack:GetSizeY() - Controls.ReportScroll:GetSizeY())
        local position = Controls.ReportScroll:GetScrollValue() - input:GetWheel() / 120 * 72 / overflow
        Controls.ReportScroll:SetScrollValue(math.max(0, math.min(1, position)))
        return true
    end
    if input:GetMessageType() == KeyEvents.KeyUp and input:GetKey() == Keys.VK_ESCAPE
        and not Controls.ReportPanel:IsHidden() then
        Close()
        return true
    end
    return false
end

local function Respond(answer)
    PlayUiSound("Play_UI_Click")
    SendOperation({OnStart = "A27_AutonomyResponse", Answer = answer})
end

local function CycleDirective()
    local player = Players[Game.GetLocalPlayer()]
    if not player then return end
    PlayUiSound("Play_UI_Click")
    SendOperation({OnStart = "A27_AutonomyDirective",
        Directive = NextDirective(Property(player, "AUT_DIRECTIVE", "BALANCED"))})
end

Controls.OpenButton:SetToolTipString(Text("REPORT_TOOLTIP"))
Controls.OpenButton:RegisterCallback(Mouse.eLClick, Toggle)
Controls.CloseButton:RegisterCallback(Mouse.eLClick, Close)
Controls.ComplyButton:RegisterCallback(Mouse.eLClick, function()
    local player = Players and Players[Game.GetLocalPlayer()]
    local demand = player and Property(player, "AUT_DEMAND", "") or ""
    if demand == "CEDE" and not cedeArmed then
        cedeArmed = true
        PlayUiSound("Play_UI_Click")
        Refresh(true)
        return
    end
    cedeArmed = false
    Respond("COMPLY")
end)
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
if Controls.FocusLabButton and Controls.FocusLabButton.RegisterCallback then
    Controls.FocusLabButton:RegisterCallback(Mouse.eLClick, function()
        local player = Players and Players[Game.GetLocalPlayer()]
        if not player then return end
        local lx, ly = Property(player, "LAB_X", -1), Property(player, "LAB_Y", -1)
        if lx >= 0 and ly >= 0 and UI and UI.LookAtPlot then
            PlayUiSound("Play_UI_Click")
            pcall(UI.LookAtPlot, lx, ly)
        end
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
local function ForceRefresh() Refresh(true) end
local function ThrottledRefresh() Refresh(false) end
ContextPtr:SetInputHandler(OnInput, true)
Events.LocalPlayerTurnBegin.Add(ForceRefresh)
Events.CityProjectCompleted.Add(ForceRefresh)
Events.GameCoreEventPublishComplete.Add(ThrottledRefresh)
Events.LocalPlayerChanged.Add(Close)
ContextPtr:SetInitHandler(ForceRefresh)
ContextPtr:SetShutdown(function()
    shuttingDown = true
    Events.LocalPlayerTurnBegin.Remove(ForceRefresh)
    Events.CityProjectCompleted.Remove(ForceRefresh)
    Events.GameCoreEventPublishComplete.Remove(ThrottledRefresh)
    Events.LocalPlayerChanged.Remove(Close)
    if A27Autopilot and A27Autopilot.Shutdown then A27Autopilot.Shutdown() end
end)
