-- Opponent decisions feed ordinary production eligibility and player-owned
-- diplomacy. This never grants production, technologies, money or projects.
A27Strategy = {}
local S, E, Core, Auto = A27Strategy, A27Endings, A27Core, A27Autonomy

function S.Choose(record, world)
    local state = Core.Copy(record.ending)
    if record.autonomy.phase == "CEDED" or (record.autonomy.phase == "ACTIVE" and not state.aiChosen) then
        state.route, state.aiChosen = "CAGE", true
    elseif not state.aiChosen or not world.enabled[state.route] then
        local start = record.id % #E.ORDER
        for offset = 1, #E.ORDER do
            local route = E.ORDER[(start + offset - 1) % #E.ORDER + 1]
            if world.enabled[route] then state.route, state.aiChosen = route, true; break end
        end
    end
    return state
end

function S.Diplomacy(record, world)
    local actions, route, state = {}, record.ending.route, record.ending
    local provider = world.players[state.provider]
    -- Sovereignty-minded rivals boycott a near-winning exporter. A dependent
    -- network accepts that bargain; smaller exporters still buy a superior model.
    if provider and ((route ~= "CAGE" and route ~= "CURSE"
        and (provider.ending.holds.CURSE or 0) >= E.Scale(E.RULES.hold / 2, world.speed))
        or not E.ContractValid(record, provider)) then
        actions[#actions + 1] = {action = "LEAVE_CONTRACT"}
    elseif not provider and route ~= "AWARENESS" and record.gold >= E.RULES.fee * 5 then
        local best, bestScore = nil, -1
        for _, otherID in ipairs(world.ids) do
            local other = world.players[otherID]
            local threatened = (other.ending.holds.CURSE or 0) >= E.Scale(E.RULES.hold / 2, world.speed)
            if E.ContractValid(record, other) and (route == "CAGE" or route == "CURSE" or not threatened)
                and (other.main.stage > record.main.stage or (route == "CAGE" and other.main.stage >= 3)) then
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
    if main.stage == 0 then Want("TRAIN_AI")
    elseif lead and main.stage == 1 then Want("TRAIN_AGENTIC")
    elseif lead and main.stage == 2 then Want("TRAIN_AGI") end
    if main.stage >= 3 then
        if state.sponsor >= 0 then
            if state.inspected < 0 or context.turn - state.inspected >= E.Scale(E.RULES.inspection / 2, context.speed) then
                Want("OPEN_INSPECTION")
            end
            Want("VERIFIABLE_ALIGNMENT")
        elseif route == "ACCORD" then Want("ACCORD_SECRETARIAT")
        elseif route == "CAGE" then Want("GRANT_AUTONOMY") end
        if route ~= "ACCORD" and state.sponsor < 0 then Want("TRAIN_ASI") end
        if route == "AWARENESS" then Want("SECURE_COMPUTE"); Want("NATIONAL_MANDATE")
        elseif route == "CURSE" then Want("COMPUTE_EXCHANGE")
        elseif route == "GRACE" then Want("CHARTER"); Want("PUBLIC_DEPLOYMENT") end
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
