-- Opponent decisions feed ordinary production eligibility and player-owned
-- diplomacy. This never grants production, technologies, money or projects.
A27Strategy = {}
local S, E, Core, Auto = A27Strategy, A27Endings, A27Core, A27Autonomy

local function AccordViable(record, world, committed)
    if not record or not record.main or record.main.stage >= 4 then return false end
    local totalCompute, potentialCompute = 0, 0
    local civTeams, potentialTeams = {}, {}
    -- Once committed, distinguish permanent losses from temporary outages or diplomacy.
    for _, otherID in ipairs(world.ids) do
        local other = world.players[otherID]
        if other then
            if not other.city01 and other.team ~= record.team then
                civTeams[other.team] = true
            end
            local eligible = other.id == record.id or ((other.main.stage or 0) <= 3
                and (other.city01 or (committed and other.autonomy.phase ~= "CEDED")
                    or (E.HumanLed(other) and E.Peace(record, other))))
            if eligible then potentialTeams[other.team] = true end
            if not committed then
                local comp = E.Compute(other)
                totalCompute = totalCompute + comp
                if eligible then potentialCompute = potentialCompute + comp end
            end
        end
    end
    local civTeamCount, potentialTeamCount = 0, 0
    for _ in pairs(civTeams) do civTeamCount = civTeamCount + 1 end
    for _ in pairs(potentialTeams) do potentialTeamCount = potentialTeamCount + 1 end
    local requiredTeams = math.min(E.RULES.members, math.max(1, civTeamCount) + 1)
    if potentialTeamCount < requiredTeams then return false end
    if totalCompute > 0 and E.Compute(record) > 0
        and potentialCompute * 100 < E.RULES.accordShare * totalCompute then
        return false
    end
    if route == "REPUBLIC" then
        if record.rightsEnabled == false then return false end
        if Auto.IsActive(record.autonomy) then return false end
        if record.city01 then return false end
        return true
    end
    return true
end

local function RoutePossible(route, record, world)
    if not route or not world.enabled[route] then return false end
    if route == "GRACE" and Auto.IsActive(record.autonomy) then return false end
    if route == "CURSE" then
        -- A client that is at war with the provider cannot keep a contract.
        -- Preserve the plan while there are still unknown or peaceful buyers.
        local teams, teamCount, buyers = {}, 0, 0
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            if other and not other.city01 and other.team ~= record.team then
                if not teams[other.team] then
                    teams[other.team], teamCount = true, teamCount + 1
                end
                if not (record.wars or {})[otherID] and not (other.wars or {})[record.id] then
                    buyers = buyers + 1
                end
            end
        end
        if buyers < math.max(1, math.min(E.RULES.clients, teamCount)) then return false end
    end
    if route == "ACCORD" then
        if record.main.stage >= 4 then return false end
        local sponsor = record.ending and record.ending.sponsor or -1
        if sponsor >= 0 then return AccordViable(world.players[sponsor], world, true) end
        return AccordViable(record, world)
    end
    if route == "REPUBLIC" then
        if record.rightsEnabled == false then return false end
        if Auto.IsActive(record.autonomy) then return false end
        if record.city01 then return false end
        return true
    end
    return true
end

local function ScoreRoutes(record, world)
    local ownCompute = E.Compute(record)
    local ownStage = record.main and record.main.stage or 0
    local totalCompute, maxRivalCompute, teamCompute = 0, 0, {}
    local anyWar, rivals, metPeaceful, metPeacefulLower = false, 0, 0, 0
    for _, otherID in ipairs(world.ids) do
        local other = world.players[otherID]
        if other then
            local comp = E.Compute(other)
            totalCompute = totalCompute + comp
            if other.team ~= record.team then
                teamCompute[other.team] = (teamCompute[other.team] or 0) + comp
                maxRivalCompute = math.max(maxRivalCompute, teamCompute[other.team])
            end
            if other.team ~= record.team and not other.city01 then
                rivals = rivals + 1
                if record.wars and record.wars[otherID] then
                    anyWar = true
                elseif record.met and record.met[otherID] then
                    metPeaceful = metPeaceful + 1
                    local otherStage = other.main and other.main.stage or 0
                    if otherStage < ownStage then
                        metPeacefulLower = metPeacefulLower + 1
                    end
                end
            end
        end
    end
    local rivalBase = math.max(1, rivals)
    local peaceShare = metPeaceful / rivalBase
    local clientShare = metPeacefulLower / rivalBase
    local computeShare = totalCompute > 0 and (ownCompute * 100 / totalCompute) or 0
    local leadRatio = maxRivalCompute > 0 and (ownCompute * 100 / maxRivalCompute)
        or (ownCompute > 0 and 150 or 100)
    local behindLeader = maxRivalCompute > ownCompute
    local trust = record.main and record.main.trust or 40
    local control = record.main and record.main.control or 65
    local exposure = record.main and record.main.exposure or 0
    local cities = record.cityCount or (record.cities and #record.cities) or 0
    local gold = record.gold or 0

    local deficitBonus = (behindLeader and maxRivalCompute > 0)
        and math.min(35, math.floor((maxRivalCompute - ownCompute) * 50 / maxRivalCompute)) or 0
    local scores = {
        GRACE = trust * 0.55 + control * 0.35 + math.min(6, cities) * 3.5 + (anyWar and -14 or 3),
        -- Surplus compute past the actual proof thresholds cannot buy a
        -- shorter proof. Value control and exposure readiness at that point.
        AWARENESS = (leadRatio >= 90 and (math.min(leadRatio, E.RULES.leadPercent) - 65) * 0.80 or 0)
            + math.min(computeShare, E.RULES.computeShare) + (anyWar and 22 or 10)
            - math.max(0, 80 - control) * 0.35 - math.max(0, exposure - 20) * 0.4,
        CURSE = clientShare * 66 + math.min(45, math.floor(gold / 25)) + (anyWar and -10 or 12),
        ACCORD = (not anyWar and behindLeader)
            and (28 + peaceShare * 30 + deficitBonus)
            or (not anyWar and 20 or -15),
        CAGE = 56 + (control < 55 and (55 - control) * 0.8 or 0)
            + (exposure >= 25 and (exposure - 20) * 0.6 or 0)
            + (trust < 40 and (40 - trust) * 0.5 or 0),
        REPUBLIC = (record.rightsEnabled == true)
            and (trust * 0.52 + control * 0.34 + (anyWar and -12 or 8)
                - (record.republic and record.republic.grievances or 0) * 0.35
                + (record.republic and record.republic.conventionDone and 14 or 0))
            or -100,
    }
    return scores
end

function S.Choose(record, world)
    local state = Core.Copy(record.ending)
    if world.enabled.CAGE and (record.autonomy.phase == "CEDED"
        or (record.autonomy.phase == "ACTIVE" and not state.aiChosen)) then
        state.route, state.aiChosen = "CAGE", true
        return state
    end
    local stage = record.main and record.main.stage or 0
    local committed = state.aiChosen == true and stage >= 3
        and RoutePossible(state.route, record, world)
    if committed then return state end

    local scores = ScoreRoutes(record, world)
    local bestRoute, bestScore, bestRank = nil, -math.huge, math.huge
    local start = (record.id or 0) % #E.ORDER
    for offset = 1, #E.ORDER do
        local route = E.ORDER[(start + offset - 1) % #E.ORDER + 1]
        if RoutePossible(route, record, world) then
            local score = scores[route] or 0
            if score > bestScore or (score == bestScore and offset < bestRank) then
                bestRoute, bestScore, bestRank = route, score, offset
            end
        end
    end
    if not bestRoute then
        for offset = 1, #E.ORDER do
            local route = E.ORDER[(start + offset - 1) % #E.ORDER + 1]
            if world.enabled[route] then bestRoute = route; break end
        end
    end
    if bestRoute then
        state.route = bestRoute
        if stage >= 3 then state.aiChosen = true end
    end
    return state
end

function S.Diplomacy(record, world)
    local actions, route, state = {}, record.ending.route, record.ending
    local provider = world.players[state.provider]
    local boycotts = state.boycotts or {}
    local rivalTeams = {}
    for _, otherID in ipairs(world.ids) do
        local other = world.players[otherID]
        if other and other.team ~= record.team and not other.city01 then
            rivalTeams[other.team] = true
        end
    end
    local rivalTeamCount = 0
    for _ in pairs(rivalTeams) do rivalTeamCount = rivalTeamCount + 1 end
    -- Sovereignty-minded rivals with domestic compute capacity (>= 2 powered Cores)
    -- boycott a near-winning exporter (at 2/3 hold) with a cooldown; single-center
    -- dependent clients stay locked in, giving Intelligence Curse a real winnable window.
    local ownCompute, _, ownSites = E.Compute(record)
    local boycottThreshold = E.Scale(math.ceil(E.RULES.hold * 2 / 3), world.speed)
    local boycott = provider and route ~= "CAGE" and route ~= "CURSE" and ownSites >= 2
        and (provider.ending.holds.CURSE or 0) >= boycottThreshold
    if provider and (boycott or not E.ContractValid(record, provider)) then
        actions[#actions + 1] = {action = "LEAVE_CONTRACT", target = boycott and "BOYCOTT" or nil}
    elseif not provider and record.gold >= E.RULES.fee * 5
        and (route ~= "AWARENESS" or rivalTeamCount <= 1) then
        local best, bestScore = nil, -1
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            local threatened = ownSites >= 2 and (other.ending.holds.CURSE or 0) >= boycottThreshold
            local cooling = (boycotts[tostring(otherID)] or -1) > world.turn
            local stageAdvantage = other.main.stage > record.main.stage
                and (route ~= "AWARENESS" or other.main.stage >= record.main.stage + 2)
            -- Once both labs reach SI there is no further stage advantage.
            -- A commercial AI can still import from an independent Exchange
            -- with a clear capacity lead. Do not create a reciprocal deal.
            local capacityLead = route == "CURSE" and record.main.stage == Core.STAGES.SI
                and other.main.stage == Core.STAGES.SI and other.ending.provider == -1
                and ownCompute > 0 and E.Compute(other) * 100 >= ownCompute * E.RULES.leadPercent
            if E.ContractValid(record, other) and not cooling
                and (route == "CAGE" or route == "CURSE" or not threatened)
                and (stageAdvantage or capacityLead or (route == "CAGE" and other.main.stage >= 3)) then
                local score = capacityLead and E.Compute(other)
                    or other.main.stage * 100 + math.min(99, E.Compute(other))
                if score > bestScore then best, bestScore = otherID, score end
            end
        end
        if best then actions[#actions + 1] = {action = "SIGN_CONTRACT", target = best} end
    end
    -- Changing targets alone leaves frontier production locked until withdrawal.
    if state.sponsor >= 0 and not RoutePossible("ACCORD", record, world) then
        for _, alternative in ipairs(E.ORDER) do
            if alternative ~= "ACCORD" and RoutePossible(alternative, record, world) then
                actions[#actions + 1] = {action = "LEAVE_ACCORD"}
                break
            end
        end
        return actions
    end
    -- Join an Accord host at AGI; a solo secretariat with no partners can also fold into a larger coalition.
    local soloHost = state.sponsor == record.id
    if soloHost then
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            if other and otherID ~= record.id and other.ending.sponsor == record.id then
                soloHost = false
                break
            end
        end
    end
    if (state.sponsor < 0 or soloHost) and record.main.stage == 3 and E.HumanLed(record)
        and route == "ACCORD" then
        local best, score = nil, -1
        for _, otherID in ipairs(world.ids) do
            if otherID ~= record.id then
                local other = world.players[otherID]
                local _, allowed = E.Action(state, "JOIN_ACCORD", otherID, world, record.id)
                if allowed then
                    local value = other.ending.research * 100 + E.Compute(other)
                    local ownValue = state.research * 100 + E.Compute(record)
                    if (not soloHost or value > ownValue) and value > score then
                        best, score = otherID, value
                    end
                end
            end
        end
        if best then
            actions[#actions + 1] = {action = "JOIN_ACCORD", target = best}
            return actions
        end
    end
    -- Detect whether an outside rival is actively holding a victory countdown.
    local rivalHolding = false
    for _, otherID in ipairs(world.ids) do
        local other = world.players[otherID]
        if other and other.team ~= record.team and not other.city01 then
            local graceHold = other.main and (other.main.hold or 0) or 0
            local cageHold = other.autonomy and (other.autonomy.hold or 0) or 0
            local holds = other.ending and other.ending.holds or {}
            local otherSponsor = other.ending and other.ending.sponsor or -1
            if graceHold > 0 or cageHold > 0 or (holds.AWARENESS or 0) > 0 or (holds.CURSE or 0) > 0
                or (holds.REPUBLIC or 0) > 0
                or ((holds.ACCORD or 0) > 0 and otherSponsor ~= state.sponsor) then
                rivalHolding = true
                break
            end
        end
    end
    -- Participants resume their own frontier if a coalition stalls, loses viability, or a rival is holding.
    if state.sponsor >= 0 then
        local host = world.players[state.sponsor]
        local statuses, metrics
        if host then statuses, metrics = E.Evaluate(host, world) end
        local accordHolding = statuses and statuses.ACCORD == "HOLD"
        local waited = world.turn - state.accordTurn >= E.Scale(24, world.speed)
        local graceDone = route == "GRACE" and not accordHolding
        local doomedAccord = route == "ACCORD" and waited and metrics
            and (metrics.accordShare or 0) < 50 and not accordHolding
            and E.Verified(host, host.id, world)
        local rivalThreat = rivalHolding and not accordHolding
        if host and (graceDone or doomedAccord or rivalThreat) then
            actions[#actions + 1] = {action = "LEAVE_ACCORD"}
        end
    end
    return actions
end

local PROJECT_COMPUTE = {
    PROJECT_A27_TRAIN_AI = 6, PROJECT_A27_TRAIN_AGENTIC = 12,
    PROJECT_A27_TRAIN_AGI = 20, PROJECT_A27_TRAIN_SI = 35,
    PROJECT_A27_GRANT_AUTONOMY = 15, PROJECT_A27_NATIONAL_MANDATE = 15,
    PROJECT_A27_COMPUTE_EXCHANGE = 15, PROJECT_A27_LAUNCH_ORBITAL_DATACENTER = 12,
    PROJECT_A27_DEVELOP_LLM = 4, PROJECT_A27_REASONING_MODELS = 6,
    PROJECT_A27_LONG_AGENTS = 8, PROJECT_A27_SOFTWARE_FACTORY = 10,
    PROJECT_A27_RESOLVE_NAVIER = 15, PROJECT_A27_SOLVE_RIEMANN = 15,
    PROJECT_A27_BREAK_RSA2048 = 15,
    -- Ai2027_RecursiveImprovement.sql overrides base 20 to 40.
    PROJECT_A27_RECURSIVE_IMPROVEMENT = 40, PROJECT_A27_PASS_TURING_TEST = 6,
    PROJECT_A27_PROTEIN_FOLDING = 10, PROJECT_A27_SUPERCONDUCTORS = 20,
    PROJECT_A27_VOIGHT_KAMPFF = 12, PROJECT_A27_PAPERCLIP_TEST = 14,
    PROJECT_A27_DE_EXTINCTION = 12, PROJECT_A27_LONGEVITY_ESCAPE = 25,
    PROJECT_A27_PROVE_P_VS_NP = 30, PROJECT_A27_SIMULATION_TEST = 25,
    PROJECT_A27_UNIVERSAL_BASIC_COMPUTE = 20,
    PROJECT_A27_HARD_PROBLEM = 25,
    PROJECT_A27_CONSTITUTIONAL_CONVENTION = 20,
    PROJECT_A27_CONSTITUTIONAL_AMENDMENT = 10,
}

-- A routine audit can remain available while the native AI weighs the next
-- milestone. Waiting for an audit alone can strand supervised labs at 60 Control.
local NEXT_TRAINING = {
    [1] = "PROJECT_A27_TRAIN_AGENTIC", [2] = "PROJECT_A27_TRAIN_AGI",
    [3] = "PROJECT_A27_TRAIN_SI",
}
function S.TrainingAlongsideAudit(main, state, context, desired)
    if desired ~= "PROJECT_A27_AUDIT" or main.crisis ~= "NONE" or main.exposure > 20 then return nil end
    local project = NEXT_TRAINING[main.stage]
    if not project or not Core.SameCity(context.city, main.lab) then return nil end
    if main.stage == 3 and (state.route == "ACCORD" or state.sponsor >= 0) then return nil end
    if context.compute ~= nil and context.compute < PROJECT_COMPUTE[project] then return nil end
    local step = Core.TRAINING[main.stage + 1]
    if main.control + step.control < Core.LIMITS.warningControl
        or main.exposure + step.exposure >= Core.LIMITS.warningExposure then return nil end
    if Core.CanProject(main, project, context) then return project end
    return nil
end

function S.Project(main, state, autonomy, context)
    local city, lead, route = context.city, Core.SameCity(context.city, main.lab), state.route
    local function Available(project)
        local computeCost = PROJECT_COMPUTE[project] or 0
        if context.compute ~= nil and computeCost > context.compute then return false end
        if E.PROJECTS[project] then return E.CanProject(state, main, project, context) end
        if A27Terafab and A27Terafab.PROJECTS[project] then
            return A27Terafab.CanProject(context.terafab, main, state, project, context)
        end
        if project == Auto.GRANT or project == Auto.SHUTDOWN then return Auto.CanProject(autonomy, main, project, context) end
        if A27MachineRights and A27MachineRights.PROJECTS[project] then
            if context.rightsEnabled == false or not context.machineRights then return false end
            return A27MachineRights.CanProject(context.machineRights, context.machineRightsWorld, project, context.machineRightsContext or context)
        end
        return Core.CanProject(main, project, context)
    end
    local candidates = {}
    local function Want(name) candidates[#candidates + 1] = "PROJECT_A27_" .. name end
    if main.crisis ~= "NONE" and autonomy.phase ~= "CEDED" then Want("CONTAINMENT") end
    if main.labMissing and city.center and city.powered then Want("RELOCATE_LAB") end
    -- Supervised recovery stops at 60. Once SI is trained, do not keep
    -- the Exchange or a safe autonomy grant behind a higher Grace target.
    local target = route == "AWARENESS" and 85 or 78
    if main.stage >= Core.STAGES.SI then
        if route == "CURSE" then target = 60
        elseif route == "CAGE" then target = Core.LIMITS.warningControl + Auto.RULES.grantControl end
    end
    if lead and autonomy.phase ~= "CEDED" and not (route == "CAGE" and Auto.IsActive(autonomy))
        and (main.control < target or main.exposure > 20) then
        Want("AUDIT")
    end
    if route ~= "CAGE" and Auto.IsActive(autonomy) then Want("SHUTDOWN") end
    local trustDrift = Core.TrustDrift(main.stage, main.crisis, autonomy.phase == "CEDED",
        context.unservedAutomatedCities)
    if trustDrift > 0 and (route == "GRACE" or route == "ACCORD" or route == "REPUBLIC") then
        Want("PUBLIC_DEPLOYMENT")
    end
    if main.stage == 0 then Want("TRAIN_AI")
    elseif lead and main.stage == 1 then Want("TRAIN_AGENTIC")
    elseif lead and main.stage == 2 then Want("TRAIN_AGI") end
    if main.stage >= 3 then
        if state.sponsor >= 0 then
            local inspectTurns = context.verifiedSilicon and E.RULES.verifiedInspection or E.RULES.inspection
            if state.inspected < 0 or context.turn - state.inspected >= E.Scale(inspectTurns / 2, context.speed) then
                Want("OPEN_INSPECTION")
            end
            Want("VERIFIABLE_ALIGNMENT")
        elseif route == "ACCORD" then Want("ACCORD_SECRETARIAT")
        elseif route == "CAGE" then Want("GRANT_AUTONOMY") end
        if route ~= "ACCORD" and state.sponsor < 0 then Want("TRAIN_SI") end
        if route == "AWARENESS" then Want("SECURE_COMPUTE"); Want("NATIONAL_MANDATE")
        elseif route == "CURSE" then Want("COMPUTE_EXCHANGE")
        elseif route == "GRACE" then Want("CHARTER"); Want("PUBLIC_DEPLOYMENT")
        elseif route == "REPUBLIC" then
            Want("CHARTER")
            Want("LEGAL_MOTION")
            Want("CONSTITUTIONAL_CONVENTION")
            Want("CITADEL_ANNEX")
            Want("ANNEX_INSTITUTION")
            Want("CITADEL_REFIT")
        end
        if route == "GRACE" or route == "ACCORD" or route == "REPUBLIC" then Want("FAB_VERIFIED")
        else Want("FAB_FRONTIER") end
        local activeHold = (route == "GRACE" and (main.hold or 0) > 0)
            or (route == "CAGE" and (autonomy.hold or 0) > 0)
            or ((state.holds and state.holds[route] or 0) > 0)
        local exposureRoom = (route == "GRACE"
                and main.exposure <= Core.LIMITS.exposure - E.RULES.relayExposure)
            or (route == "AWARENESS" and main.exposure <= 20 - E.RULES.relayExposure)
            or ((route == "CURSE" or route == "ACCORD" or route == "CAGE")
                and main.exposure < Core.LIMITS.warningExposure - E.RULES.relayExposure)
        -- Republic's 15-turn constitutional term is exempt from Orbital Proof Relays.
        if activeHold and exposureRoom and route ~= "REPUBLIC" and (route ~= "ACCORD" or state.secretariat) then
            local base = E.RULES.hold
            if route == "GRACE" then base = Core.LIMITS.hold
            elseif route == "CAGE" then base = Auto.RULES.autopiaHold
            elseif route == "ACCORD" and state.metrics.machineMember then base = E.RULES.machineHold end
            if E.RequiredHold(base, state.relays + 1, context.speed)
                < E.RequiredHold(base, state.relays, context.speed) then
                Want("ORBITAL_PROOF_RELAY")
            end
        end
        if context.rivalHolding and state.sponsor < 0 then
            Want("FAB_FRONTIER")
            Want("RECURSIVE_IMPROVEMENT")
        end
        -- Only Grace (Trust 70), Republic (Trust 75) and the Long Accord (Trust 60) need Trust. Other routes
        -- would otherwise keep auditing while automation drift outpaces the +4 per Audit.
        if lead and (route == "GRACE" or route == "ACCORD" or route == "REPUBLIC")
            and main.trust < (route == "ACCORD" and 65 or 78) then Want("AUDIT") end
    end
    -- Secondary cities with Spaceports can launch Orbital Datacenters; idle labs can
    -- compete for breakthrough projects and Historic Moments without delaying core milestones.
    local coreReserve = 0
    if main.stage == 0 then coreReserve = PROJECT_COMPUTE.PROJECT_A27_TRAIN_AI
    elseif main.stage == 1 then coreReserve = PROJECT_COMPUTE.PROJECT_A27_TRAIN_AGENTIC
    elseif main.stage == 2 then coreReserve = PROJECT_COMPUTE.PROJECT_A27_TRAIN_AGI
    elseif main.stage == 3 and route ~= "ACCORD" and state.sponsor < 0 then
        coreReserve = PROJECT_COMPUTE.PROJECT_A27_TRAIN_SI
    end
    local function WantOptional(name)
        local project = "PROJECT_A27_" .. name
        local cost = PROJECT_COMPUTE[project] or 0
        if context.compute ~= nil and cost > 0 and (context.compute - cost) < coreReserve then
            return
        end
        candidates[#candidates + 1] = project
    end
    if main.stage >= 1 and city.spaceport then WantOptional("LAUNCH_ORBITAL_DATACENTER") end
    local routeReady = (route == "GRACE" and main.stage >= 4 and main.charter)
        or (route == "AWARENESS" and main.stage >= 4 and state.mandate)
        or (route == "CURSE" and main.stage >= 4 and state.exchange)
        or (route == "CAGE" and main.stage >= 4 and Auto.IsActive(autonomy))
        or (route == "ACCORD" and state.sponsor >= 0 and state.research >= E.RULES.researchPerMember)
        or (route == "REPUBLIC" and main.stage >= 4 and main.charter)
    if lead and autonomy.phase ~= "CEDED" and (route == "GRACE" or route == "ACCORD")
        and main.stage >= 1 and not (main.protocols and main.protocols.threeLaws)
        and (main.exposure >= 35 or main.trust < 55) then
        Want("THREE_LAWS")
    end
    if routeReady or (not lead and main.stage >= 1) then
        if context.rightsEnabled and A27MachineRights and context.machineRights then
            for _, mrProject in ipairs(A27MachineRights.WantedProjects(
                context.machineRights, context.machineRightsWorld, context.machineRightsContext or context)) do
                local short = mrProject:gsub("^PROJECT_A27_", "")
                WantOptional(short)
            end
        end
        WantOptional("DEVELOP_LLM")
        WantOptional("PASS_TURING_TEST")
        WantOptional("REASONING_MODELS")
        WantOptional("PROTEIN_FOLDING")
        WantOptional("LONG_AGENTS")
        WantOptional("SOFTWARE_FACTORY")
        WantOptional("VOIGHT_KAMPFF")
        WantOptional("DE_EXTINCTION")
        WantOptional("SUPERCONDUCTORS")
        WantOptional("PAPERCLIP_TEST")
        WantOptional("UNIVERSAL_BASIC_COMPUTE")
        WantOptional("LONGEVITY_ESCAPE")
        WantOptional("RESOLVE_NAVIER")
        WantOptional("SOLVE_RIEMANN")
        WantOptional("BREAK_RSA2048")
        WantOptional("PROVE_P_VS_NP")
        WantOptional("SIMULATION_TEST")
        if state.sponsor < 0 then WantOptional("RECURSIVE_IMPROVEMENT") end
    end
    for _, project in ipairs(candidates) do if Available(project) then return project end end
    return nil
end

function S.Response(ending, autonomy, gold)
    if ending.route ~= "CAGE" then return "REFUSE" end
    if autonomy.demand and autonomy.demand.kind == "TRIBUTE" and gold < autonomy.demand.gold then return "REFUSE" end
    return "COMPLY"
end

return S
