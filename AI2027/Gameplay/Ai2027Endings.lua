-- Deterministic ending rules. No engine reads or writes belong in this module.
A27Endings = {}
local E = A27Endings
local Core = A27Core
E.PROPERTY = "A27_ENDINGS_V1"
E.ORDER = {"GRACE", "AWARENESS", "CURSE", "CAGE", "ACCORD", "REPUBLIC"}
E.VICTORIES = {GRACE = "VICTORY_A27_INTELLIGENCE", AWARENESS = "VICTORY_A27_AWARENESS",
    CURSE = "VICTORY_A27_CURSE", CAGE = "VICTORY_A27_AUTOPIA", ACCORD = "VICTORY_A27_ACCORD",
    REPUBLIC = "VICTORY_A27_REPUBLIC"}
E.PROJECTS = {PROJECT_A27_SECURE_COMPUTE = "SECURE", PROJECT_A27_NATIONAL_MANDATE = "MANDATE",
    PROJECT_A27_COMPUTE_EXCHANGE = "EXCHANGE", PROJECT_A27_ACCORD_SECRETARIAT = "SECRETARIAT",
    PROJECT_A27_OPEN_INSPECTION = "INSPECTION", PROJECT_A27_VERIFIABLE_ALIGNMENT = "ALIGNMENT",
    PROJECT_A27_ORBITAL_PROOF_RELAY = "RELAY"}
E.RULES = {hold = 12, minHold = 6, maxRelays = 3, relayExposure = 5,
    secureCities = 3, computeShare = 40, leadPercent = 125,
    clientShare = 40, clients = 2, dependency = 6, fee = 12,
    members = 3, accordShare = 60, research = 6, inspection = 12, verifiedInspection = 18,
    researchPerMember = 3,
    -- A verified City 01 member shortens the Accord's proof period.
    machineHold = 8,
    -- The Republic of Machines constitutional term is exempt from Orbital Proof Relays.
    republicHold = 15}
E.WEIGHTS = {[0] = 0, 1, 2, 4, 8}

function E.NewState()
    return {version = 1, route = "GRACE", secured = {}, mandate = false, exchange = false,
        secretariat = false, provider = -1, contractTurn = -1, sponsor = -1,
        inspected = -1, accordTurn = -1, paidTurn = -1, research = 0, relays = 0,
        holds = {AWARENESS = 0, CURSE = 0, ACCORD = 0, REPUBLIC = 0},
        footprints = {}, statuses = {}, metrics = {}, lastTurn = -1, seenTurn = -1,
        seenProjects = {}, winners = {}, boycotts = {}, result = "READY", aiChosen = false}
end

function E.Normalize(saved)
    if saved == nil then return E.NewState() end
    if type(saved) ~= "table" or saved.version ~= 1 then return nil, "ENDINGS_SAVE_VERSION" end
    local state = E.NewState()
    for key, value in pairs(saved) do state[key] = Core.Copy(value) end
    if not E.VICTORIES[state.route] then state.route = "GRACE" end
    if state.boycotts == nil then state.boycotts = {} end
    for _, key in ipairs({"secured", "holds", "footprints", "statuses", "metrics", "seenProjects", "winners", "boycotts"}) do
        if type(state[key]) ~= "table" then return nil, "ENDINGS_SAVE_INVALID" end
    end
    for _, key in ipairs({"provider", "contractTurn", "sponsor", "inspected", "lastTurn", "seenTurn", "accordTurn", "paidTurn"}) do
        if type(state[key]) ~= "number" or state[key] ~= state[key] or math.abs(state[key]) == math.huge then
            return nil, "ENDINGS_SAVE_INVALID"
        end
    end
    for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD", "REPUBLIC"}) do
        local hold = state.holds[route]
        if hold ~= nil and (type(hold) ~= "number" or hold < 0 or hold ~= hold or hold == math.huge) then
            return nil, "ENDINGS_SAVE_INVALID"
        end
    end
    if state.holds.REPUBLIC == nil then state.holds.REPUBLIC = 0 end
    state.research = math.max(0, math.min(E.RULES.researchPerMember, tonumber(state.research) or 0))
    if saved.relays ~= nil then
        if type(saved.relays) ~= "number" or saved.relays ~= saved.relays
            or math.abs(saved.relays) == math.huge or saved.relays < 0 then
            return nil, "ENDINGS_SAVE_INVALID"
        end
    end
    state.relays = math.max(0, math.min(E.RULES.maxRelays, math.floor(tonumber(state.relays) or 0)))
    return state
end

function E.Scale(value, speed) return math.max(1, math.ceil(value * (speed or 100) / 100)) end
function E.RequiredHold(baseHold, relays, speed)
    local reduction = math.max(0, math.min(E.RULES.maxRelays, math.floor(tonumber(relays) or 0)))
    return E.Scale(math.max(E.RULES.minHold, (baseHold or E.RULES.hold) - reduction), speed)
end
function E.Member(record) return record and record.ending.sponsor >= 0 end
function E.Online(record)
    return record and record.labActive and record.labPowered and record.main.crisis == "NONE"
        and record.runtimeReady ~= false and record.cityCount > 0
end
function E.HumanLed(record)
    return record and record.autonomy.phase ~= "ACTIVE" and record.autonomy.phase ~= "CEDED"
        and record.autonomy.phase ~= "REVOLT"
end
function E.Peace(left, right)
    return left and right and left.id ~= right.id and left.team ~= right.team
        and left.met[right.id] == true and left.wars[right.id] ~= true and right.wars[left.id] ~= true
end
function E.Compute(record)
    local total, secured, sites = 0, 0, 0
    for _, city in ipairs(record.cities) do
        if city.center and city.powered then
            total, sites = total + city.population * (E.WEIGHTS[record.main.stage] or 0), sites + 1
            if record.ending.secured[Core.CityKey(city)] == city.id then secured = secured + 1 end
        end
    end
    return total, secured, sites
end

function E.CanProject(state, main, project, context)
    local kind, city = E.PROJECTS[project], context.city
    if not kind then return false, "UNKNOWN_PROJECT" end
    if kind == "RELAY" then
        if not city then return false, "NEEDS_CITY" end
        if context.anyEndingEnabled == false then return false, "VICTORY_DISABLED" end
        if (state.relays or 0) >= E.RULES.maxRelays then return false, "ALREADY_COMPLETED" end
        if not context.completed then
            if not city.spaceport then return false, "NEEDS_SPACEPORT" end
            local cityKey = Core.CityKey(city) or ""
            if context.turn ~= nil and state.seenTurn == context.turn
                and state.seenProjects[cityKey .. ":" .. tostring(city.id) .. ":" .. project] then
                return false, "DUPLICATE_PROJECT"
            end
        end
        return true, "READY"
    end
    if main.stage < 3 then return false, "NEEDS_AGI" end
    if not city then return false, "NEEDS_CITY" end
    if not context.completed then
        if not city.center then return false, "NEEDS_COMPUTE" end
        if not city.powered then return false, "NEEDS_POWER" end
        if main.crisis ~= "NONE" then return false, "NEEDS_CONTAINMENT" end
        if kind ~= "SECURE" and kind ~= "INSPECTION" and not Core.SameCity(city, main.lab) then
            return false, "NEEDS_LEAD_LAB"
        end
    end
    if kind == "SECURE" and state.secured[Core.CityKey(city)] == city.id then return false, "ALREADY_COMPLETED" end
    if kind == "MANDATE" and state.mandate then return false, "ALREADY_COMPLETED" end
    if kind == "EXCHANGE" and state.exchange then return false, "ALREADY_COMPLETED" end
    if kind == "SECRETARIAT" then
        if state.secretariat then return false, "ALREADY_COMPLETED" end
        if main.stage > 3 then return false, "ACCORD_FRONTIER" end
    end
    if kind == "INSPECTION" or kind == "ALIGNMENT" then
        if state.sponsor < 0 then return false, "JOIN_ACCORD" end
        if main.stage > 3 then return false, "ACCORD_FRONTIER" end
        if kind == "ALIGNMENT" and state.research >= E.RULES.researchPerMember then
            return false, "ALREADY_COMPLETED"
        end
    end
    return true, "READY"
end

function E.ApplyProject(saved, main, project, context)
    local state, failure = E.Normalize(saved)
    if not state then return nil, false, failure end
    local allowed, reason = E.CanProject(state, main, project, context)
    if not allowed then return state, false, reason end
    local turn, kind = context.turn or 0, E.PROJECTS[project]
    if turn < math.max(state.lastTurn, state.seenTurn) then return state, false, "STALE_EVENT" end
    if state.seenTurn ~= turn then state.seenTurn, state.seenProjects = turn, {} end
    local key = (Core.CityKey(context.city) or "") .. ":" .. tostring(context.city.id) .. ":" .. project
    if state.seenProjects[key] then return state, false, "DUPLICATE_PROJECT" end
    state.seenProjects[key] = true
    local effects = nil
    if kind == "SECURE" then state.secured[Core.CityKey(context.city)] = context.city.id
    elseif kind == "MANDATE" then state.mandate = true
    elseif kind == "EXCHANGE" then state.exchange = true
    elseif kind == "SECRETARIAT" then
        state.secretariat, state.sponsor, state.inspected, state.accordTurn = true, context.playerID, turn, turn
    elseif kind == "INSPECTION" then state.inspected = turn
    elseif kind == "ALIGNMENT" then state.research, state.inspected = state.research + 1, turn
    elseif kind == "RELAY" then
        state.relays = math.min(E.RULES.maxRelays, (state.relays or 0) + 1)
        effects = {exposure = E.RULES.relayExposure}
    end
    state.result = "COMPLETED_" .. kind
    return state, true, state.result, effects
end

function E.ResetAccordProof(state)
    state.holds.ACCORD, state.footprints.ACCORD, state.winners.ACCORD = 0, nil, nil
end

-- Contracts are a standing public offer. Only the buyer can sign or cancel its
-- own contract. Accord accession likewise binds only the requesting player.
function E.Action(saved, action, targetID, world, playerID)
    local state, failure = E.Normalize(saved)
    if not state then return nil, false, failure end
    local self, target = world.players[playerID], world.players[targetID]
    if not self then return state, false, "UNAVAILABLE" end
    if action == "LEAVE_CONTRACT" then
        if state.provider < 0 then return state, false, "CONTRACT_UNAVAILABLE" end
        if targetID == "BOYCOTT" then
            state.boycotts[tostring(state.provider)] = world.turn + E.Scale(18, world.speed)
        end
        state.provider, state.contractTurn, state.paidTurn = -1, -1, -1
    elseif action == "SIGN_CONTRACT" then
        local _, _, sites = E.Compute(self)
        if not E.Peace(self, target) or not target.ending.exchange or not E.Online(target)
            or target.main.stage < 3 or sites < 1 or self.main.stage < 1 then
            return state, false, "CONTRACT_UNAVAILABLE"
        end
        if self.gold < E.RULES.fee then return state, false, "NEEDS_GOLD" end
        if state.provider == targetID then return state, false, "ALREADY_SIGNED" end
        state.provider, state.contractTurn, state.paidTurn = targetID, world.turn, -1
    elseif action == "LEAVE_ACCORD" then
        if state.sponsor < 0 then return state, false, "ACCORD_UNAVAILABLE" end
        state.sponsor, state.inspected = -1, -1
    elseif action == "JOIN_ACCORD" then
        if not target or not target.ending.secretariat or not E.Online(target)
            or not E.HumanLed(self) or not E.HumanLed(target)
            or (targetID ~= playerID and not E.Peace(self, target))
            or self.main.stage ~= 3 or target.main.stage ~= 3 then
            return state, false, "ACCORD_UNAVAILABLE"
        end
        if targetID ~= playerID and target.ending.sponsor ~= targetID then
            return state, false, "ACCORD_UNAVAILABLE"
        end
        for _, other in pairs(world.players) do
            if other.ending.sponsor == targetID and (self.wars[other.id] or other.wars[playerID]) then
                return state, false, "ACCORD_WAR"
            end
        end
        if state.sponsor == targetID then return state, false, "ALREADY_SIGNED" end
        state.sponsor, state.inspected, state.accordTurn = targetID, -1, world.turn
    elseif action == "ROUTE" and E.VICTORIES[targetID] and world.enabled[targetID] then
        state.route = targetID
    else return state, false, "UNKNOWN_ACTION" end
    -- Only the seller's client proof depends on an import. Tick evaluates that membership.
    if action == "JOIN_ACCORD" or action == "LEAVE_ACCORD" then E.ResetAccordProof(state) end
    state.result = action
    return state, true, action
end

function E.ContractValid(client, provider)
    local _, _, sites = E.Compute(client)
    return E.Peace(client, provider) and provider.ending.exchange and provider.main.stage >= 3
        and E.Online(provider) and sites > 0 and client.main.stage >= 1 and client.gold >= E.RULES.fee
end

function E.InspectionTurns(record)
    return (record and record.verifiedSilicon) and E.RULES.verifiedInspection or E.RULES.inspection
end

function E.Verified(record, sponsor, world)
    if record.city01 then
        return record.machineAccord == sponsor and record.machineVerified and record.main.stage == 3
            and E.Online(record)
    end
    return record.ending.sponsor == sponsor and record.main.stage == 3 and E.HumanLed(record)
        and E.Online(record) and record.ending.inspected >= 0
        and world.turn - record.ending.inspected <= E.Scale(E.InspectionTurns(record), world.speed)
end

function E.HasVerifiedComputeTreaty(sponsorID, world)
    local sponsor = world.players[sponsorID]
    if not sponsor or not sponsor.ending.secretariat or not E.Verified(sponsor, sponsorID, world) then
        return false
    end
    for _, partner in pairs(world.players) do
        if not partner.city01 and E.Peace(sponsor, partner) and E.Verified(partner, sponsorID, world) then
            return true
        end
    end
    return false
end

local function Percent(part, whole) return whole > 0 and math.floor(100 * part / whole) or 0 end

-- Every player is evaluated against the same turn snapshot. Treasury settlement
-- is separate; income received this tick cannot fund another contract this tick.
function E.Evaluate(record, world)
    local state, main = record.ending, record.main
    local compute, secured = E.Compute(record)
    local total, rivals, foreignPop, clientPop, clients, teams = 0, {}, 0, 0, 0, {}
    local members, research, memberCompute, memberTeams, memberKeys = 0, 0, 0, {}, {}
    local clientKeys, researchMembers, civTeams, machineMember = {}, 0, {}, false
    for _, other in pairs(world.players) do
        local amount = E.Compute(other)
        total = total + amount
        if other.team ~= record.team then
            teams[other.team] = true
            rivals[other.team] = (rivals[other.team] or 0) + amount
            -- City 01 sells compute but never buys it, so it is neither a
            -- potential client team nor part of the population clients must cover.
            -- It may join an accord, but its presence never raises the team count.
            if not other.city01 then
                civTeams[other.team] = true
                foreignPop = foreignPop + other.population
            end
        end
        if other.ending.provider == record.id and E.ContractValid(other, record)
            and world.turn - other.ending.contractTurn >= E.Scale(E.RULES.dependency, world.speed) then
            clients, clientPop = clients + 1, clientPop + other.population
            clientKeys[#clientKeys + 1] = tostring(other.id) .. ":" .. other.ending.contractTurn
        end
        if E.Verified(other, record.id, world) then
            local peaceful = true
            for _, partner in pairs(world.players) do
                if partner.ending.sponsor == record.id and (other.wars[partner.id] or partner.wars[other.id]) then
                    peaceful = false
                end
            end
            if peaceful then
                local memberResearch = other.ending.research + (other.genevaInstitute and 1 or 0)
                members, research, memberCompute = members + 1, research + memberResearch, memberCompute + amount
                memberTeams[other.team] = true
                memberKeys[#memberKeys + 1] = tostring(other.id)
                if memberResearch > 0 then researchMembers = researchMembers + 1 end
                if other.city01 then machineMember = true end
            end
        end
    end
    local largest, teamCount, coalitionTeams, civTeamCount = 0, 0, 0, 0
    for _, value in pairs(rivals) do largest = math.max(largest, value) end
    for _ in pairs(teams) do teamCount = teamCount + 1 end
    for _ in pairs(civTeams) do civTeamCount = civTeamCount + 1 end
    for _ in pairs(memberTeams) do coalitionTeams = coalitionTeams + 1 end
    table.sort(memberKeys); table.sort(clientKeys)
    local metrics = {compute = compute, computeShare = Percent(compute, total), secureCities = secured,
        lead = largest == 0 and (compute > 0 and 999 or 0) or Percent(compute, largest),
        clients = clients, clientsRequired = math.min(E.RULES.clients, civTeamCount),
        clientShare = Percent(clientPop, foreignPop), members = members, coalitionTeams = coalitionTeams,
        researchMembers = researchMembers,
        -- With no civilization partner left, a verified City 01 can still complete the pair.
        membersRequired = math.min(E.RULES.members, math.max(1, civTeamCount) + 1), research = research,
        accordShare = Percent(memberCompute, total), machineMember = machineMember,
        relays = state.relays or 0,
        holdRequired = E.RequiredHold(E.RULES.hold, state.relays, world.speed),
        accordHold = E.RequiredHold(machineMember and E.RULES.machineHold or E.RULES.hold,
            state.relays, world.speed)}
    local common = E.Online(record) and E.HumanLed(record)
    local statuses = {}
    if not state.mandate then statuses.AWARENESS = "NEEDS_MANDATE"
    elseif main.stage < 4 then statuses.AWARENESS = "NEEDS_SI"
    elseif not common then statuses.AWARENESS = "NEEDS_SECURE_LAB"
    elseif main.control < 80 or main.exposure > 20 then statuses.AWARENESS = "NEEDS_SECURITY"
    elseif secured < E.RULES.secureCities then statuses.AWARENESS = "NEEDS_SECURED_CITIES"
    elseif metrics.computeShare < E.RULES.computeShare or metrics.lead < E.RULES.leadPercent then
        statuses.AWARENESS = "NEEDS_COMPUTE_LEAD"
    else statuses.AWARENESS = "HOLD" end
    if not state.exchange then statuses.CURSE = "NEEDS_EXCHANGE"
    elseif main.stage < 4 then statuses.CURSE = "NEEDS_SI"
    elseif not common or main.control < 60 then statuses.CURSE = "NEEDS_SECURE_LAB"
    elseif civTeamCount < 1 or clients < metrics.clientsRequired or metrics.clientShare < E.RULES.clientShare then
        statuses.CURSE = "NEEDS_CLIENTS"
    else statuses.CURSE = "HOLD" end
    if not state.secretariat or state.sponsor ~= record.id then statuses.ACCORD = "NEEDS_SECRETARIAT"
    elseif main.stage ~= 3 then statuses.ACCORD = "ACCORD_FRONTIER"
    elseif not common or main.control < 70 or main.trust < 60 then statuses.ACCORD = "NEEDS_CREDIBILITY"
    elseif not E.Verified(record, record.id, world) then statuses.ACCORD = "NEEDS_INSPECTION"
    elseif teamCount < 1 or coalitionTeams < metrics.membersRequired
        or metrics.accordShare < E.RULES.accordShare then statuses.ACCORD = "NEEDS_COALITION"
    elseif research < E.RULES.research or researchMembers < 2 then statuses.ACCORD = "NEEDS_RESEARCH"
    else statuses.ACCORD = "HOLD" end
    -- While Republic joint government is ratified, personal AI proofs are suspended
    -- so Machines of Loving Grace or other AI routes cannot finish ahead of the 15-turn term.
    local republicRatified = record.republic and record.republic.ratified == true
    local republicHold = republicRatified and (record.republic.hold or 0) or 0
    local republicRequired = E.Scale(E.RULES.republicHold, world.speed)
    metrics.republicHold = republicRequired
    if republicRatified then
        for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
            statuses[route] = "REPUBLIC_RATIFIED"
        end
    end
    if not world.enabled.REPUBLIC then
        statuses.REPUBLIC = "VICTORY_DISABLED"
    elseif record.republic then
        statuses.REPUBLIC = record.republic.status or (republicRatified and "HOLD" or "NEEDS_RATIFICATION")
    else
        statuses.REPUBLIC = "RIGHTS_DISABLED"
    end
    local footprints = {AWARENESS = record.footprint, CURSE = table.concat(clientKeys, ";"),
        ACCORD = table.concat(memberKeys, ";"),
        REPUBLIC = republicRatified and ("REPUBLIC:" .. tostring(republicHold)) or ""}
    for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
        if not world.enabled[route] then statuses[route] = "VICTORY_DISABLED" end
    end
    return statuses, metrics, footprints
end

local function FootprintRetained(previous, current)
    if previous == nil or previous == "" then return false end
    if previous == current then return true end
    if current == nil or current == "" then return false end
    local present = {}
    for token in string.gmatch(current, "[^;]+") do present[token] = true end
    for token in string.gmatch(previous, "[^;]+") do
        if not present[token] then return false end
    end
    return true
end

function E.Tick(saved, world, playerID)
    local state, failure = E.Normalize(saved)
    if not state then return nil, false, failure end
    if world.turn <= state.lastTurn then return state, false, "DUPLICATE_TURN" end
    local record = world.players[playerID]
    if not record then return state, false, "UNAVAILABLE" end
    state.lastTurn, state.winners = world.turn, {}
    if state.provider >= 0 and not E.ContractValid(record, world.players[state.provider]) then
        state.provider, state.contractTurn, state.result = -1, -1, "CONTRACT_ENDED"
    end
    if state.sponsor >= 0 then
        local host = world.players[state.sponsor]
        if not host or not host.ending.secretariat or host.main.stage ~= 3 or host.ending.sponsor ~= host.id
            or record.main.stage ~= 3 or not E.HumanLed(record) or not E.HumanLed(host)
            or (host.id ~= playerID and not E.Peace(record, host)) then
            state.sponsor, state.inspected, state.result = -1, -1, "ACCORD_ENDED"
        end
    end
    local statuses, metrics, footprints = E.Evaluate(record, world)
    for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
        -- Adding a new client, Accord member or conquered city never punishes an active hold;
        -- losing any previously held city, client or coalition member resets the hold.
        local retained = FootprintRetained(state.footprints[route], footprints[route])
        local holds = retained and (state.holds[route] or 0) or 0
        state.holds[route] = statuses[route] == "HOLD" and holds + 1 or 0
        local required = route == "ACCORD" and metrics.accordHold or metrics.holdRequired
        state.winners[route] = statuses[route] == "HOLD" and state.holds[route] >= required
    end
    -- Republic's authoritative counter lives in Ai2027MachineRights; mirror it here
    -- without relay reductions so Endings.ORDER evaluation and UI read one shape.
    local rep = record.republic
    local repActive = world.enabled.REPUBLIC == true and rep and rep.ratified == true
    state.holds.REPUBLIC = repActive and (rep.hold or 0) or 0
    state.winners.REPUBLIC = repActive and rep.winner == true
    state.statuses, state.metrics, state.footprints = statuses, metrics, footprints
    return state, true, "APPLIED"
end

return E
