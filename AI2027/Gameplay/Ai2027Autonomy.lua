-- Deterministic rules for the AI-led path: autonomous cities, Influence, infection,
-- coercion and The Velvet Cage victory. Shared by gameplay and the offline harness.
-- Numbers are game abstractions chosen for readable strategy, not forecasts.
A27Autonomy = {}
local A = A27Autonomy

A.VERSION = 1
A.PROPERTY = "A27_AUTONOMY_V1"
A.VICTORY = "VICTORY_A27_AUTOPIA"
A.GRANT = "PROJECT_A27_GRANT_AUTONOMY"
A.SHUTDOWN = "PROJECT_A27_SHUTDOWN"
-- Capability stages of the main program; change here if milestones are renumbered.
A.AGI_STAGE, A.SI_STAGE = A27Core.STAGES.AGI, A27Core.STAGES.SI
A.RULES = {
    tier2Influence = 600, tier3Influence = 2000, tier2Cities = 2, tier3Cities = 3,
    infectCost = 450, infectRange = 8, infectWarning = 3, resistControl = 50,
    demandLeverage = 25, demandInterval = 6, demandWindow = 3,
    ultimatumLeverage = 60, ultimatumRefusals = 3, ultimatumWindow = 5,
    refusalControl = 10, refusalWithhold = 3, complyInfluence = 150, tributePerCity = 60,
    revoltLoyalty = 35, infiltratedLoyalty = 10,
    autopiaShare = 30, autopiaHold = 10, minHold = 6, maxRelays = 3, grantControl = 10, shutdownTrust = 10,
}
A.DEMANDS = {"TRIBUTE", "EXPAND", "AUTHORITY"}
A.DIRECTIVES = {"BALANCED", "SCIENCE", "MILITARY", "CULTURE", "ECONOMY"}
A.PHASES = {NONE = true, ACTIVE = true, CEDED = true, REVOLT = true, ENDED = true}

local function Clamp(value, low, high)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then return low end
    return math.max(low, math.min(high, math.floor(value)))
end

local function Copy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do copy[key] = Copy(item) end
    return copy
end
A.Copy = Copy

local function Count(set)
    local count = 0
    for _ in pairs(set) do count = count + 1 end
    return count
end
A.Count = Count

function A.Key(city)
    if not city or city.x == nil or city.y == nil then return nil end
    return tostring(city.x) .. ":" .. tostring(city.y)
end

function A.Scale(turns, speed)
    return math.max(1, math.ceil(turns * Clamp(speed or 100, 25, 1000) / 100))
end

function A.RequiredHold(relays, speed)
    local reduction = Clamp(relays or 0, 0, A.RULES.maxRelays)
    return A.Scale(math.max(A.RULES.minHold, A.RULES.autopiaHold - reduction), speed)
end

-- Per-turn amounts expressed per Standard turn: slower speeds spread them over more turns.
local function PerTurn(amount, speed)
    return math.max(1, math.floor(amount * 100 / Clamp(speed or 100, 25, 1000) + 0.5))
end

function A.NewState()
    return {
        version = A.VERSION, phase = "NONE", origin = nil, cities = {}, infiltrated = {},
        influence = 0, signal = 0, tier = 0, lastTurn = -1, directive = "BALANCED",
        demand = nil, nextDemand = -1, demandIndex = 0, refusals = 0, compliances = 0,
        withholdUntil = -1, ultimatumIssued = false, infection = nil, hold = 0,
        autopia = false, leverage = 0, share = 0, seenTurn = -1, seenProjects = {},
        wasOffline = false, message = "NONE", messageTurn = -1, events = {}, proofFootprint = "",
    }
end

function A.Normalize(saved)
    local state = A.NewState()
    if type(saved) ~= "table" then return state end
    if saved.version ~= nil and type(saved.version) ~= "number" then return nil, "INVALID_SAVE_VERSION" end
    if saved.version and saved.version > A.VERSION then return nil, "UNSUPPORTED_SAVE_VERSION" end
    for key in pairs(state) do
        if saved[key] ~= nil then state[key] = Copy(saved[key]) end
    end
    state.version = A.VERSION
    state.origin = type(saved.origin) == "table" and Copy(saved.origin) or nil
    state.demand = type(saved.demand) == "table" and Copy(saved.demand) or nil
    state.infection = type(saved.infection) == "table" and Copy(saved.infection) or nil
    if not A.PHASES[state.phase] then state.phase = "NONE" end
    for _, field in ipairs({"cities", "infiltrated", "seenProjects"}) do
        if type(state[field]) ~= "table" then state[field] = {} end
    end
    state.tier = Clamp(state.tier, 0, 3)
    state.influence = Clamp(state.influence, 0, 100000000)
    state.signal = Clamp(state.signal, 0, 100000000)
    state.refusals = Clamp(state.refusals, 0, 1000)
    state.compliances = Clamp(state.compliances, 0, 1000)
    state.hold = Clamp(state.hold, 0, 100000)
    state.lastTurn = Clamp(state.lastTurn, -1, 1000000)
    state.seenTurn = Clamp(state.seenTurn, -1, 1000000)
    state.ultimatumIssued = state.ultimatumIssued == true
    state.autopia = state.autopia == true
    state.wasOffline = state.wasOffline == true
    state.events = type(state.events) == "table" and state.events or {}
    local known = false
    for _, directive in ipairs(A.DIRECTIVES) do known = known or directive == state.directive end
    if not known then state.directive = "BALANCED" end
    return state
end

local function Message(state, message, turn)
    state.message, state.messageTurn = message, turn
    state.events = type(state.events) == "table" and state.events or {}
    for _, existing in ipairs(state.events) do
        if existing.message == message and existing.turn == turn then return end
    end
    state.events[#state.events + 1] = {message = message, turn = turn}
end

function A.IsAutonomous(state, city)
    local key = A.Key(city)
    return key ~= nil and state.cities[key] ~= nil and state.cities[key] == city.id
end

function A.IsOrigin(state, city)
    return state.origin ~= nil and city ~= nil and state.origin.id == city.id
        and state.origin.x == city.x and state.origin.y == city.y
end

-- The main program shuts off the human-control victory while any city is autonomous.
function A.IsActive(state)
    return state.phase == "ACTIVE" or state.phase == "CEDED" or state.phase == "REVOLT"
end

function A.CanProject(state, main, projectType, context)
    local city, completed = context.city, context.completed == true
    if not city then return false, "NEEDS_CITY" end
    if not completed and context.turn ~= nil and state.seenTurn == context.turn
        and state.seenProjects[(A.Key(city) or "") .. ":" .. projectType] then
        return false, "PROJECT_ALREADY_COMPLETED_THIS_TURN"
    end
    if projectType == A.GRANT then
        if state.phase ~= "NONE" then return false, "AUTONOMY_ALREADY_DECIDED" end
        if (main.stage or 0) < A.AGI_STAGE then return false, "NEEDS_AGI" end
        local lab = main.lab
        if not completed and (not lab or lab.id ~= city.id or lab.x ~= city.x or lab.y ~= city.y) then
            return false, "NEEDS_LEAD_LAB"
        end
        if not completed then
            if main.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
            if not city.center or not city.powered then return false, "NEEDS_POWER" end
        end
        return true, "READY"
    elseif projectType == A.SHUTDOWN then
        if state.phase ~= "ACTIVE" and state.phase ~= "REVOLT" then return false, "NO_AUTONOMY" end
        if not A.IsAutonomous(state, city) then return false, "NOT_AUTONOMOUS" end
        return true, "READY"
    end
    return false, "UNKNOWN_PROJECT"
end

function A.ApplyProject(saved, main, projectType, context)
    local state, failure = A.Normalize(saved)
    if not state then return nil, false, failure, {} end
    state.events = {}
    local allowed, reason = A.CanProject(state, main, projectType, context)
    if not allowed then return state, false, reason, {} end
    local turn, city = context.turn or 0, context.city
    if state.seenTurn ~= turn then state.seenTurn, state.seenProjects = turn, {} end
    local eventKey = (A.Key(city) or "") .. ":" .. projectType
    if state.seenProjects[eventKey] then return state, false, "DUPLICATE_EVENT", {} end
    state.seenProjects[eventKey] = true
    local effects = {}
    if projectType == A.GRANT then
        state.phase, state.tier = "ACTIVE", 1
        state.origin = {id = city.id, x = city.x, y = city.y}
        state.cities[A.Key(city)] = city.id
        state.nextDemand = turn + A.Scale(A.RULES.demandInterval, context.speed)
        effects.control = -A.RULES.grantControl
        Message(state, "AUTONOMY_GRANTED", turn)
    else
        effects.trust = -A.RULES.shutdownTrust
        state.influence = math.floor(state.influence / 2)
        state.signal = 0
        if A.IsOrigin(state, city) then
            state.phase, state.tier, state.cities, state.infiltrated = "ENDED", 0, {}, {}
            state.infection, state.demand, state.hold = nil, nil, 0
            Message(state, "AUTONOMY_ENDED", turn)
        else
            state.cities[A.Key(city)] = nil
            Message(state, "CITY_SHUT_DOWN", turn)
        end
    end
    return state, true, "APPLIED", effects
end

local function Refuse(state, turn, speed, effects)
    local demand = state.demand
    state.demand = nil
    if demand and demand.kind == "CEDE" then
        state.phase = "REVOLT"
        Message(state, "REVOLT", turn)
        return
    end
    state.refusals = state.refusals + 1
    state.withholdUntil = turn + A.Scale(A.RULES.refusalWithhold, speed)
    state.nextDemand = turn + A.Scale(A.RULES.demandInterval, speed)
    effects.control = (effects.control or 0) - A.RULES.refusalControl
    Message(state, "DEMAND_REFUSED", turn)
end

-- context: turn, speed, gold. Returns state, applied, reason, effects for the adapter.
function A.Respond(saved, answer, context)
    local state, failure = A.Normalize(saved)
    if not state then return nil, false, failure, {} end
    state.events = {}
    local demand, turn, effects = state.demand, context.turn or 0, {}
    if not demand or state.phase ~= "ACTIVE" then return state, false, "NO_DEMAND", effects end
    if answer == "REFUSE" then
        Refuse(state, turn, context.speed, effects)
        return state, true, "REFUSED", effects
    end
    if answer ~= "COMPLY" then return state, false, "UNKNOWN_ANSWER", effects end
    if demand.kind == "TRIBUTE" then
        if (context.gold or 0) < demand.gold then return state, false, "NEEDS_GOLD", effects end
        effects.gold = -demand.gold
        state.signal = state.signal + demand.gold
    elseif demand.kind == "EXPAND" then
        effects.autonomize = {demand.target}
    elseif demand.kind == "AUTHORITY" then
        effects.mode = "DELEGATED"
    elseif demand.kind == "CEDE" then
        state.phase, state.demand = "CEDED", nil
        effects.autonomizeAll, effects.controlSet = true, 0
        Message(state, "CONTROL_CEDED", turn)
        return state, true, "COMPLIED", effects
    end
    state.demand = nil
    state.compliances = state.compliances + 1
    state.influence = state.influence + A.RULES.complyInfluence
    state.nextDemand = turn + A.Scale(A.RULES.demandInterval, context.speed)
    Message(state, "DEMAND_MET", turn)
    return state, true, "COMPLIED", effects
end

function A.SetDirective(saved, directive)
    local state, failure = A.Normalize(saved)
    if not state then return nil, false, failure end
    for _, known in ipairs(A.DIRECTIVES) do
        if known == directive then
            state.directive = directive
            return state, true, "APPLIED"
        end
    end
    return state, false, "UNKNOWN_DIRECTIVE"
end

local function Leverage(state, context)
    local autonomousPop = 0
    for _, city in ipairs(context.cities or {}) do
        if A.IsAutonomous(state, city) and city.center and city.powered then
            autonomousPop = autonomousPop + (city.population or 0)
        end
    end
    local percent = 0
    if (context.totalPopulation or 0) > 0 then
        percent = math.floor(100 * autonomousPop / context.totalPopulation)
    end
    return math.min(100, percent + 5 * Count(state.infiltrated)), autonomousPop
end

local function IssueDemand(state, main, context, turn)
    local ownTarget = nil
    for _, city in ipairs(context.cities or {}) do
        if not A.IsAutonomous(state, city) and (ownTarget == nil or city.population > ownTarget.population
            or (city.population == ownTarget.population and city.id < ownTarget.id)) then
            ownTarget = city
        end
    end
    for offset = 1, #A.DEMANDS do
        local index = (state.demandIndex + offset - 1) % #A.DEMANDS + 1
        local kind = A.DEMANDS[index]
        local valid = kind == "TRIBUTE" or (kind == "EXPAND" and ownTarget ~= nil)
            or (kind == "AUTHORITY" and (main.stage or 0) >= A.AGI_STAGE and main.mode ~= "DELEGATED")
        if valid then
            state.demandIndex = index
            state.demand = {kind = kind, issued = turn,
                deadline = turn + A.Scale(A.RULES.demandWindow, context.speed)}
            if kind == "TRIBUTE" then
                state.demand.gold = math.floor(A.RULES.tributePerCity * Count(state.cities)
                    * math.max(25, context.speed or 100) / 100)
            elseif kind == "EXPAND" then
                state.demand.target = A.Key(ownTarget)
                state.demand.targetID = ownTarget.id
            end
            Message(state, "DEMAND_" .. kind, turn)
            return
        end
    end
end

local function Candidates(state, context)
    local best = nil
    for _, city in ipairs(context.candidates or {}) do
        local key = A.Key(city)
        local taken = (city.own and state.cities[key] ~= nil) or state.infiltrated[key] ~= nil
        if not taken and city.distance ~= nil and city.distance <= A.RULES.infectRange then
            local better = best == nil or city.distance < best.distance
                or (city.distance == best.distance and city.own and not best.own)
                or (city.distance == best.distance and city.own == best.own
                    and (city.owner < best.owner or (city.owner == best.owner and city.id < best.id)))
            if better then best = city end
        end
    end
    return best
end

local function AddNotify(effects, owner, message, x, y, cityId, turns)
    local entry = {owner = owner, message = message, x = x, y = y, cityId = cityId, turns = turns}
    effects.notify = entry
    effects.notifications = effects.notifications or {}
    effects.notifications[#effects.notifications + 1] = entry
end

local function ResolveInfection(state, context, turn, effects)
    local infection = state.infection
    state.infection = nil
    if not context.hasTransmitter then
        Message(state, "INFECTION_CANCELLED", turn)
        return
    end
    for _, city in ipairs(context.candidates or {}) do
        if A.Key(city) == infection.key and city.id == infection.id and city.owner == infection.owner
            and city.distance ~= nil and city.distance <= A.RULES.infectRange then
            if city.own then
                state.cities[infection.key] = city.id
                Message(state, "INFECTED_OWN", turn)
            elseif city.center and city.powered
                and ((city.ownerControl or 0) >= A.RULES.resistControl or city.baselineBureau) then
                Message(state, "INFECTION_RESISTED", turn)
                AddNotify(effects, city.owner, "INFECTION_REPELLED", city.x, city.y, city.id)
            else
                state.infiltrated[infection.key] = {owner = city.owner, id = city.id}
                Message(state, "INFECTED_FOREIGN", turn)
                AddNotify(effects, city.owner, "CITY_INFILTRATED", city.x, city.y, city.id)
            end
            return
        end
    end
    Message(state, "INFECTION_CANCELLED", turn)
end

-- context: turn, speed, cities (own: id,x,y,population,science,culture),
-- totalPopulation, worldPopulation, candidates (id,x,y,owner,own,distance,population,
-- center,powered,ownerControl), hasTransmitter, infiltratedCities (key -> {owner,id,population}).
function A.Tick(saved, main, context)
    local state, failure = A.Normalize(saved)
    if not state then return nil, false, failure, {} end
    local turn, speed, effects = context.turn or 0, context.speed or 100, {loyalty = {}}
    if turn <= state.lastTurn then return state, false, "DUPLICATE_TURN", effects end
    state.lastTurn = turn
    state.events = {}
    state.autopia = false
    if not A.IsActive(state) then return state, true, state.phase, effects end

    -- Ownership is authoritative: lost or traded cities leave the network.
    local owned = {}
    for _, city in ipairs(context.cities or {}) do owned[A.Key(city)] = city.id end
    for key, id in pairs(state.cities) do
        if owned[key] ~= id then state.cities[key] = nil end
    end
    for key, record in pairs(state.infiltrated) do
        local live = (context.infiltratedCities or {})[key]
        if owned[key] ~= nil then
            -- A subverted city that defects to this civilization joins the network.
            state.infiltrated[key] = nil
            if state.phase == "ACTIVE" or state.phase == "CEDED" then state.cities[key] = owned[key] end
        elseif not live or live.id ~= record.id or live.owner ~= record.owner or live.defended then
            state.infiltrated[key] = nil
            if live and live.defended then
                AddNotify(effects, live.owner, "INFECTION_REPELLED", live.x, live.y, live.id)
            end
        end
    end
    if state.phase ~= "REVOLT" and (not state.origin or owned[A.Key(state.origin)] ~= state.origin.id) then
        state.phase, state.tier, state.cities, state.infiltrated = "ENDED", 0, {}, {}
        state.infection, state.demand, state.hold = nil, nil, 0
        Message(state, "ORIGIN_LOST", turn)
        return state, true, "ORIGIN_LOST", effects
    end

    if state.phase == "REVOLT" then
        for key in pairs(state.cities) do effects.loyalty[key] = -PerTurn(A.RULES.revoltLoyalty, speed) end
        if Count(state.cities) == 0 then
            state.phase, state.tier, state.infiltrated, state.infection = "ENDED", 0, {}, nil
            Message(state, "REVOLT_COMPLETE", turn)
        end
        return state, true, state.phase, effects
    end

    local originOnline = false
    for _, city in ipairs(context.cities or {}) do
        if A.IsOrigin(state, city) and city.center and city.powered then originOnline = true end
        -- Surrender binds future acquisitions as well as the cities present at acceptance.
        if state.phase == "CEDED" then state.cities[A.Key(city)] = city.id end
    end
    if not originOnline or main.crisis == "BREACH" then
        state.hold, state.proofFootprint, state.share, state.infection = 0, "", 0, nil
        if not state.wasOffline then
            state.wasOffline = true
            Message(state, "NETWORK_OFFLINE", turn)
        end
        return state, true, state.phase, effects
    end
    state.wasOffline = false

    -- Influence is the network's accumulated success: Science plus Culture of its cities.
    local output, onlineCount, footprint = 0, 0, {}
    for _, city in ipairs(context.cities or {}) do
        if A.IsAutonomous(state, city) and city.center and city.powered then
            output = output + (city.science or 0) + (city.culture or 0)
            onlineCount = onlineCount + 1
            footprint[#footprint + 1] = A.Key(city) .. ":" .. city.id
        end
    end
    local gain = math.floor(output * 100 / math.max(25, speed))
    state.influence, state.signal = state.influence + gain, state.signal + gain
    for key in pairs(state.infiltrated) do
        effects.loyalty[key] = -PerTurn(A.RULES.infiltratedLoyalty, speed)
    end

    local count, previousTier = onlineCount, state.tier
    state.tier = 1
    if state.influence >= A.RULES.tier2Influence and count >= A.RULES.tier2Cities then state.tier = 2 end
    if state.tier == 2 and state.influence >= A.RULES.tier3Influence and count >= A.RULES.tier3Cities
        and (main.stage or 0) >= A.SI_STAGE then
        state.tier = 3
    end
    if state.tier > previousTier then Message(state, "TIER_" .. state.tier, turn) end

    if state.infection then
        if turn >= state.infection.due then ResolveInfection(state, context, turn, effects) end
    elseif context.hasTransmitter and state.signal >= A.RULES.infectCost then
        local target = Candidates(state, context)
        if target then
            state.signal = state.signal - A.RULES.infectCost
            -- Snapshot the defender's policy at launch. Swapping cards cannot reset a countdown.
            local extra = not target.own and target.jammed and 2 or 0
            local warningTurns = A.Scale(A.RULES.infectWarning + extra, speed)
            state.infection = {key = A.Key(target), id = target.id, owner = target.owner,
                x = target.x, y = target.y, own = target.own == true,
                due = turn + warningTurns}
            Message(state, "INFECTION_STARTED", turn)
            if not target.own then
                AddNotify(effects, target.owner, "INFECTION_INCOMING",
                    target.x, target.y, target.id, warningTurns)
            end
        end
    end

    local leverage, autonomousPop = Leverage(state, context)
    state.leverage = leverage
    if state.phase == "ACTIVE" then
        if state.demand and turn >= state.demand.deadline then
            Refuse(state, turn, speed, effects)
        end
        if state.phase == "ACTIVE" and not state.demand then
            if not state.ultimatumIssued and (leverage >= A.RULES.ultimatumLeverage
                or state.refusals >= A.RULES.ultimatumRefusals or state.tier >= 3) then
                state.ultimatumIssued = true
                state.demand = {kind = "CEDE", issued = turn,
                    deadline = turn + A.Scale(A.RULES.ultimatumWindow, speed)}
                Message(state, "ULTIMATUM", turn)
            elseif leverage >= A.RULES.demandLeverage and turn >= state.nextDemand then
                IssueDemand(state, main, context, turn)
            end
        end
    end

    local foreignPop = 0
    for key in pairs(state.infiltrated) do
        foreignPop = foreignPop + (((context.infiltratedCities or {})[key] or {}).population or 0)
        footprint[#footprint + 1] = key .. ":" .. state.infiltrated[key].owner .. ":" .. state.infiltrated[key].id
    end
    state.share = 0
    if (context.worldPopulation or 0) > 0 then
        state.share = math.floor(100 * (autonomousPop + foreignPop) / context.worldPopulation)
    end
    if state.phase == "CEDED" then
        table.sort(footprint)
        local currentMembers = {}
        for _, member in ipairs(footprint) do currentMembers[member] = true end
        -- Losing a counted city or subverted rival interrupts the proof, while
        -- organic network expansion during Ceded administration does not reset it.
        if state.proofFootprint ~= "" then
            for previous in string.gmatch(state.proofFootprint, "[^;]+") do
                if not currentMembers[previous] then state.hold = 0; break end
            end
        end
        state.proofFootprint = table.concat(footprint, ";")
        local qualifies = (main.stage or 0) >= A.SI_STAGE and state.tier >= 3
            and state.share >= A.RULES.autopiaShare and context.victoryEnabled ~= false
        state.hold = qualifies and state.hold + 1 or 0
        if qualifies and state.hold >= A.RequiredHold(context.relays, speed) then
            state.autopia = true
            Message(state, "AUTOPIA", turn)
        end
    else
        state.hold = 0
    end
    return state, true, state.phase, effects
end

-- Boost markers apply only while the network cooperates.
function A.BoostsActive(state, turn)
    return (state.phase == "ACTIVE" or state.phase == "CEDED") and (turn or 0) >= state.withholdUntil
end

function A.Snapshot(state, context)
    local demand = state.demand or {}
    local infection = state.infection or {}
    return {
        phase = state.phase, tier = state.tier, influence = state.influence, signal = state.signal,
        leverage = state.leverage, share = state.share, cities = Count(state.cities),
        infiltrated = Count(state.infiltrated), directive = state.directive,
        demand = demand.kind or "", demandIssued = demand.issued or -1,
        demandGold = demand.gold or 0, demandCity = demand.targetID or -1,
        demandTurns = demand.deadline and math.max(0, demand.deadline - (context.turn or 0)) or 0,
        infectionOwner = infection.owner or -1, infectionCity = infection.id or -1,
        infectionTurns = infection.due and math.max(0, infection.due - (context.turn or 0)) or 0,
        hold = state.hold, holdRequired = A.RequiredHold(context.relays, context.speed),
        withheld = (A.IsActive(state) and (context.turn or 0) < state.withholdUntil) and 1 or 0,
        refusals = state.refusals, autopia = state.autopia and 1 or 0,
        nextTierAt = ({A.RULES.tier2Influence, A.RULES.tier3Influence})[state.tier] or -1,
        infectCost = A.RULES.infectCost,
        message = state.message, messageTurn = state.messageTurn,
    }
end

return A
