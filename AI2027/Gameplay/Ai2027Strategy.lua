-- Opponent decisions feed ordinary production eligibility and player-owned
-- diplomacy. This never grants production, technologies, money or projects.
A27Strategy = {}
local S, E, Core, Auto = A27Strategy, A27Endings, A27Core, A27Autonomy

local function RoutePossible(route, record, world)
    if not route or not world.enabled[route] then return false end
    if route == "GRACE" and Auto.IsActive(record.autonomy) then return false end
    if route == "ACCORD" then
        if record.main.stage >= 4 then return false end
        local sponsor = record.ending and record.ending.sponsor or -1
        if sponsor >= 0 and not world.players[sponsor] then return false end
    end
    return true
end

local function ScoreRoutes(record, world)
    local ownCompute = E.Compute(record)
    local ownStage = record.main and record.main.stage or 0
    local totalCompute, maxRivalCompute = 0, 0
    local anyWar, rivals, metPeaceful, metPeacefulLower = false, 0, 0, 0
    for _, otherID in ipairs(world.ids) do
        local other = world.players[otherID]
        if other and not other.city01 then
            local comp = E.Compute(other)
            totalCompute = totalCompute + comp
            if other.team ~= record.team then
                rivals = rivals + 1
                if comp > maxRivalCompute then maxRivalCompute = comp end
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
        GRACE = trust * 0.55 + control * 0.35 + math.min(6, cities) * 3.5 + (anyWar and -14 or 7),
        AWARENESS = (leadRatio >= 90 and (leadRatio - 65) * 0.85 or 0)
            + computeShare * 1.1 + (anyWar and 26 or 12),
        CURSE = clientShare * 66 + math.min(45, math.floor(gold / 25)) + (anyWar and -10 or 12),
        ACCORD = (not anyWar and behindLeader)
            and (28 + peaceShare * 30 + deficitBonus)
            or (not anyWar and 20 or -15),
        CAGE = 56 + (control < 55 and (55 - control) * 0.8 or 0)
            + (exposure >= 25 and (exposure - 20) * 0.6 or 0)
            + (trust < 40 and (40 - trust) * 0.5 or 0),
    }
    return scores
end

function S.Choose(record, world)
    local state = Core.Copy(record.ending)
    if record.autonomy.phase == "CEDED" or (record.autonomy.phase == "ACTIVE" and not state.aiChosen) then
        state.route, state.aiChosen = "CAGE", true
        return state
    end
    local stage = record.main and record.main.stage or 0
    local committed = state.aiChosen == true and stage >= 3 and RoutePossible(state.route, record, world)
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
    -- Sovereignty-minded rivals boycott a near-winning exporter with a cooldown
    -- so they do not immediately re-sign after resetting the supplier's hold.
    local boycott = provider and route ~= "CAGE" and route ~= "CURSE"
        and (provider.ending.holds.CURSE or 0) >= E.Scale(E.RULES.hold / 2, world.speed)
    if provider and (boycott or not E.ContractValid(record, provider)) then
        actions[#actions + 1] = {action = "LEAVE_CONTRACT", target = boycott and "BOYCOTT" or nil}
    elseif not provider and record.gold >= E.RULES.fee * 5
        and (route ~= "AWARENESS" or rivalTeamCount <= 1) then
        local best, bestScore = nil, -1
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            local threatened = (other.ending.holds.CURSE or 0) >= E.Scale(E.RULES.hold / 2, world.speed)
            local cooling = (boycotts[tostring(otherID)] or -1) > world.turn
            local stageAdvantage = other.main.stage > record.main.stage
                and (route ~= "AWARENESS" or other.main.stage >= record.main.stage + 2)
            if E.ContractValid(record, other) and not cooling
                and (route == "CAGE" or route == "CURSE" or not threatened)
                and (stageAdvantage or (route == "CAGE" and other.main.stage >= 3)) then
                local score = other.main.stage * 100 + math.min(99, E.Compute(other))
                if score > bestScore then best, bestScore = otherID, score end
            end
        end
        if best then actions[#actions + 1] = {action = "SIGN_CONTRACT", target = best} end
    end
    if state.sponsor < 0 and record.main.stage == 3 and E.HumanLed(record)
        and (route == "ACCORD" or route == "GRACE") then
        local best, score = nil, -1
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            local _, allowed = E.Action(state, "JOIN_ACCORD", otherID, world, record.id)
            if allowed then
                local value = other.ending.research * 100 + E.Compute(other)
                if value > score then best, score = otherID, value end
            end
        end
        if best then actions[#actions + 1] = {action = "JOIN_ACCORD", target = best} end
    end
    -- A grace-oriented participant contributes three proofs, then resumes its
    -- own frontier if the coalition still cannot sustain a verified slowdown.
    if route == "GRACE" and state.sponsor >= 0 and state.research >= E.RULES.researchPerMember
        and world.turn - state.accordTurn >= E.Scale(36, world.speed) then
        local host = world.players[state.sponsor]
        local statuses = host and E.Evaluate(host, world)
        if host and statuses.ACCORD ~= "HOLD" then
            actions[#actions + 1] = {action = "LEAVE_ACCORD"}
        end
    end
    return actions
end

function S.Project(main, state, autonomy, context)
    local city, lead, route = context.city, Core.SameCity(context.city, main.lab), state.route
    local function Available(project)
        if E.PROJECTS[project] then return E.CanProject(state, main, project, context) end
        if A27Terafab and A27Terafab.PROJECTS[project] then
            return A27Terafab.CanProject(context.terafab, main, state, project, context)
        end
        if project == Auto.GRANT or project == Auto.SHUTDOWN then return Auto.CanProject(autonomy, main, project, context) end
        return Core.CanProject(main, project, context)
    end
    local candidates = {}
    local function Want(name) candidates[#candidates + 1] = "PROJECT_A27_" .. name end
    if main.crisis ~= "NONE" and autonomy.phase ~= "CEDED" then Want("CONTAINMENT") end
    if main.labMissing and city.center and city.powered then Want("RELOCATE_LAB") end
    if lead and autonomy.phase ~= "CEDED" and (main.control < (route == "AWARENESS" and 85 or 78)
        or main.exposure > 20) then Want("AUDIT") end
    if route ~= "CAGE" and Auto.IsActive(autonomy) then Want("SHUTDOWN") end
    local trustDrift = Core.TrustDrift(main.stage, main.crisis, autonomy.phase == "CEDED",
        context.unservedAutomatedCities)
    if trustDrift > 0 and (route == "GRACE" or route == "ACCORD") then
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
        elseif route == "GRACE" then Want("CHARTER"); Want("PUBLIC_DEPLOYMENT") end
        if route == "GRACE" or route == "ACCORD" then Want("FAB_VERIFIED")
        else Want("FAB_FRONTIER") end
        local activeHold = (route == "GRACE" and (main.hold or 0) > 0)
            or (route == "CAGE" and (autonomy.hold or 0) > 0)
            or ((state.holds and state.holds[route] or 0) > 0)
        local exposureRoom = (route == "GRACE"
                and main.exposure <= Core.LIMITS.exposure - E.RULES.relayExposure)
            or (route == "AWARENESS" and main.exposure <= 20 - E.RULES.relayExposure)
            or ((route == "CURSE" or route == "ACCORD" or route == "CAGE")
                and main.exposure < Core.LIMITS.warningExposure - E.RULES.relayExposure)
        if activeHold and exposureRoom then Want("ORBITAL_PROOF_RELAY") end
        if lead and route ~= "CAGE" and main.trust < (route == "ACCORD" and 65 or 75) then Want("AUDIT") end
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
