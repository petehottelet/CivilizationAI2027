-- Native UI context: reads persistent properties. Game-state changes travel as networked
-- player operations (PlayerOperations.EXECUTE_SCRIPT) handled by the gameplay script.
if include then
    include("Ai2027Core")
    include("Ai2027Moments")
    include("Ai2027Endings")
    include("Ai2027Text")
    include("Ai2027City01")
    include("Ai2027Autopilot")
end

local DIRECTIVES = {"BALANCED", "SCIENCE", "MILITARY", "CULTURE", "ECONOMY"}
local Core = A27Core
local Stage = Core.STAGES
local AGI_STAGE = Stage.AGI
local Lookup = A27Text.Lookup

local function MomentsText(player)
    if player:GetProperty("A27_MOMENT_ERROR") == "INVALID_LEDGER" then
        return Lookup("LOC_A27_MOMENTS_INVALID")
    end
    local saved = player:GetProperty(A27Moments.PROPERTY)
    local summary = A27Moments.Summary(saved)
    if not summary then return Lookup("LOC_A27_MOMENTS_INVALID") end
    local lines = {Lookup("LOC_A27_MOMENTS_SUMMARY", summary.count, summary.score)}
    for _, entry in ipairs(summary.entries) do
        local status = entry.awarded and (entry.first and "WORLD_FIRST" or "CIV_FIRST") or "PENDING"
        lines[#lines + 1] = Lookup("LOC_A27_MOMENT_ROW", entry.turn,
            Lookup("LOC_A27_MOMENT_" .. entry.id), entry.score,
            Lookup("LOC_A27_MOMENT_" .. status))
    end
    if summary.pending > 0 then lines[#lines + 1] = Lookup("LOC_A27_MOMENTS_PENDING") end
    lines[#lines + 1] = Lookup("LOC_A27_MOMENTS_GUIDE")
    lines[#lines + 1] = Lookup("LOC_A27_MINOR_MOMENTS_GUIDE")
    lines[#lines + 1] = Lookup("LOC_A27_RSI_MOMENT_GUIDE")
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

local function NextDirective(current)
    for index, directive in ipairs(DIRECTIVES) do
        if directive == current then return DIRECTIVES[index % #DIRECTIVES + 1] end
    end
    return DIRECTIVES[1]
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
                .. NetworkText(player)
        end
    end
    return #lines == 0 and Text("RIVALS_NONE") or table.concat(lines, "[NEWLINE]")
end

local shuttingDown = false
local selectedEnding, selectedPartner = 1, nil
local surrenderArmed = false
local E = A27Endings

local function City01Text(player, localID, speed)
    local M = A27City01
    local saved = Game.GetProperty and Game:GetProperty(M.PROPERTY) or nil
    local state = M.Normalize(saved)
    local available = state and state.born >= 0 and state.phase ~= "ENDED" and not state.won
    if not available then surrenderArmed = false end
    Controls.City01Response:SetHide(not available)
    for _, control in ipairs({"City01Diplomacy", "City01Cooperation", "City01Sovereignty"}) do
        Controls[control]:SetHide(not available)
    end
    if not state then Controls.City01Status:SetText(Text("CITY01_STATUS_INCOMPATIBLE")); return end
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    local contact = M.Contact(state, localID)
    local lines = {Text("CITY01_STATUS_" .. state.status)}
    if state.born >= 0 then
        lines[#lines + 1] = Text("CITY01_SUMMARY", Text("CITY01_PHASE_" .. state.phase),
            math.floor(state.isolation), math.floor(state.industry), contact.envoys,
            contact.compact and contact.inspected >= 0
                and math.max(0, M.Scale(M.RULES.inspection, speed) - (turn - contact.inspected)) or 0)
        lines[#lines + 1] = Text("CITY01_PROGRESS", state.computeShare or 0, state.capitalsHeld or 0,
            state.capitalsRequired or 1, state.hold, M.Scale(M.RULES.hold, speed))
        lines[#lines + 1] = Text("CITY01_ECONOMY", math.floor(state.gold or 0),
            math.floor(state.aluminum or 0), math.floor(state.research))
        if state.target >= 0 then
            local target = PlayerConfigurations[state.target]
            local name = target and Lookup(target:GetCivilizationShortDescription()) or Text("CITY01_FOREIGN")
            lines[#lines + 1] = Text("CITY01_WARNING", math.max(0, state.warTurn - turn), name)
        end
        lines[#lines + 1] = Text("CITY01_RULES")
    end
    if state.won then lines[#lines + 1] = Text("CITY01_ENDING") end
    Controls.City01Status:SetText(table.concat(lines, "[NEWLINE]"))
    if not available then return end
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
    if Game.IsVictoryEnabled and not Game.IsVictoryEnabled(E.VICTORIES[route]) then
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
        partner.exchange and Text("YES") or Text("NO"),
        partner.secretariat and partner.sponsor == selectedPartner and Text("YES") or Text("NO"))
        .. "[NEWLINE]" .. Text("AGREEMENT_TIMING", inspection, maturity)
        .. "[NEWLINE]" .. Text("AGREEMENT_RULES"))
    local atWar = player:GetDiplomacy().IsAtWarWith and player:GetDiplomacy():IsAtWarWith(selectedPartner)
    Controls.ContractButton:SetDisabled(selectedPartner == localID or not partner.exchange or atWar)
    Controls.AccordButton:SetDisabled(not partner.secretariat or atWar or Property(player, "STAGE", 0) ~= 3)
    Controls.EndContractButton:SetDisabled(state.provider < 0)
    Controls.LeaveAccordButton:SetDisabled(state.sponsor < 0)
    for _, name in ipairs({"AgreementsTitle", "PartnerButton", "Agreements", "AgreementButtons",
        "WithdrawalButtons", "AgreementResponse"}) do
        Controls[name]:SetHide(route ~= "CURSE" and route ~= "ACCORD")
    end
    local response = Property(player, "ENDING_RESPONSE", "READY")
    Controls.AgreementResponse:SetText(Text("ENDING_RESPONSE_" .. response))
end

local function Refresh()
    if shuttingDown then return end
    -- A final publish event can arrive while the game is returning to the main menu.
    local localID = Game and Game.GetLocalPlayer() or -1
    local player = Players and Players[localID]
    if not player or not player:IsAlive() or not player:IsMajor() then
        ContextPtr:SetHide(true)
        Controls.ReportPanel:SetHide(true)
        Controls.OpenButton:SetHide(true)
        return
    end
    -- InGame loads additional UI contexts hidden, independently of their controls.
    ContextPtr:SetHide(false)
    Controls.OpenButton:SetHide(false)
    if Controls.ReportPanel:IsHidden() then return end
    local compatible = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    if not compatible or Property(player, "SAVE_BLOCKED", 0) == 1 then
        Controls.Program:SetText(Text("SAVE_INCOMPATIBLE"))
        Controls.Status:SetText(Text("SAVE_NEW_CAMPAIGN"))
        for _, name in ipairs({"Meters", "Trend", "Infrastructure", "Proof", "Projects", "Economy",
            "Roster", "Rivals", "Autonomy", "Demand", "Result", "Moments"}) do
            Controls[name]:SetText("")
        end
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
    local status = Property(player, "STATUS", "NEEDS_AI")
    if errorCode ~= "" then
        Controls.Status:SetText(Text("RUNTIME_ERROR"))
    elseif Property(player, "CRISIS", "NONE") == "WARNING" then
        Controls.Status:SetText(Text("WARNING", Property(player, "WARNING_TURNS", 0)))
    else
        Controls.Status:SetText(Text("STATUS_" .. status))
    end
    Controls.Meters:SetText(Text("METERS", Property(player, "CONTROL", 65),
        Property(player, "TRUST", 40), Property(player, "EXPOSURE", 0),
        Text("MODE_" .. Property(player, "MODE", "SUPERVISED"))))
    local speedRow = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    local speed = speedRow and speedRow.CostMultiplier or 100
    Controls.City01Title:SetHide(false)
    Controls.City01Status:SetHide(false)
    Controls.City01Response:SetHide(false)
    City01Text(player, localID, speed)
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
    Controls.Trend:SetText(trendText)
    Controls.Infrastructure:SetText(Text("INFRASTRUCTURE", ComputeStockpile(player),
        Property(player, "ORBITALS", 0), Core.LIMITS.maxOrbitals,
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
    local demandText, hasDemand = DemandText(player, localID)
    Controls.Demand:SetText(demandText)
    Controls.Demand:SetHide(not hasDemand)
    Controls.ComplyButton:SetHide(not hasDemand)
    Controls.ComplyButton:SetText(Text(Property(player, "AUT_DEMAND", "") == "CEDE"
        and "AUT_CEDE_CONTROL" or "AUT_COMPLY"))
    Controls.RefuseButton:SetHide(not hasDemand)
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
    Controls.ReportPanel:SetHide(true)
end

local function Toggle()
    surrenderArmed = false
    Controls.ReportPanel:SetHide(not Controls.ReportPanel:IsHidden())
    Refresh()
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
    SendOperation({OnStart = "A27_AutonomyResponse", Answer = answer})
end

local function CycleDirective()
    local player = Players[Game.GetLocalPlayer()]
    if not player then return end
    SendOperation({OnStart = "A27_AutonomyDirective",
        Directive = NextDirective(Property(player, "AUT_DIRECTIVE", "BALANCED"))})
end

Controls.OpenButton:SetToolTipString(Text("REPORT_TOOLTIP"))
Controls.OpenButton:RegisterCallback(Mouse.eLClick, Toggle)
Controls.CloseButton:RegisterCallback(Mouse.eLClick, Close)
Controls.ComplyButton:RegisterCallback(Mouse.eLClick, function() Respond("COMPLY") end)
Controls.RefuseButton:RegisterCallback(Mouse.eLClick, function() Respond("REFUSE") end)
Controls.DirectiveButton:RegisterCallback(Mouse.eLClick, CycleDirective)
local function CycleEnding(delta)
    selectedEnding = (selectedEnding - 1 + delta) % #E.ORDER + 1
    Refresh()
end
Controls.PreviousEnding:RegisterCallback(Mouse.eLClick, function() CycleEnding(-1) end)
Controls.NextEnding:RegisterCallback(Mouse.eLClick, function() CycleEnding(1) end)
Controls.PartnerButton:RegisterCallback(Mouse.eLClick, function()
    local id = Game.GetLocalPlayer()
    if not Players[id] then return end
    local options = Partners(Players[id], id)
    for index, partner in ipairs(options) do
        if partner == selectedPartner then selectedPartner = options[index % #options + 1]; break end
    end
    Refresh()
end)
local function Agreement(action)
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
        SendOperation({OnStart = "A27_City01Action", Action = chosen})
    end)
end
Controls.City01Protectorate:RegisterCallback(Mouse.eLClick, function()
    if surrenderArmed then
        surrenderArmed = false
        SendOperation({OnStart = "A27_City01Action", Action = "PROTECTORATE", Confirm = true})
    else surrenderArmed = true end
    Refresh()
end)
Controls.City01Cancel:RegisterCallback(Mouse.eLClick, function() surrenderArmed = false; Refresh() end)
ContextPtr:SetInputHandler(OnInput, true)
Events.LocalPlayerTurnBegin.Add(Refresh)
Events.CityProjectCompleted.Add(Refresh)
Events.GameCoreEventPublishComplete.Add(Refresh)
Events.LocalPlayerChanged.Add(Close)
ContextPtr:SetInitHandler(Refresh)
ContextPtr:SetShutdown(function()
    shuttingDown = true
    Events.LocalPlayerTurnBegin.Remove(Refresh)
    Events.CityProjectCompleted.Remove(Refresh)
    Events.GameCoreEventPublishComplete.Remove(Refresh)
    Events.LocalPlayerChanged.Remove(Close)
end)
