-- Deterministic rules shared by gameplay and the offline test harness.
-- All balance numbers are game abstractions, not forecasts about real AI.
A27Core = {}
local Core = A27Core

-- Keep the property key stable so prior database schemas are rejected, never reset.
Core.VERSION = 3
Core.PROPERTY = "A27_STATE_V2"
Core.LEGACY_PROPERTY = "A27_STATE_V1"
Core.STAGES = {NONE = 0, AI = 1, AGENTIC = 2, AGI = 3, SI = 4}
local Stage = Core.STAGES
local STAGE_REQUIREMENTS = {
    [Stage.AI] = "NEEDS_AI", [Stage.AGENTIC] = "NEEDS_AGENTIC",
    [Stage.AGI] = "NEEDS_AGI", [Stage.SI] = "NEEDS_SI",
}
Core.TRAINING = {
    [Stage.AI] = {stage = Stage.AI, previous = Stage.NONE, control = -8, exposure = 0},
    [Stage.AGENTIC] = {stage = Stage.AGENTIC, previous = Stage.AI, control = -10, exposure = 5},
    [Stage.AGI] = {stage = Stage.AGI, previous = Stage.AGENTIC, control = -15, exposure = 10},
    [Stage.SI] = {stage = Stage.SI, previous = Stage.AGI, control = -20, exposure = 15},
}
-- Optional research milestones do not gate the main capability or victory paths.
Core.BREAKTHROUGHS = {
    LLM = {stage = Stage.NONE, anyCity = true},
    REASONING = {stage = Stage.AI, prerequisite = "LLM"},
    LONG_AGENTS = {stage = Stage.AGENTIC, prerequisite = "REASONING"},
    SOFTWARE_FACTORY = {stage = Stage.AGENTIC, prerequisite = "LONG_AGENTS"},
    RSI = {stage = Stage.AGI, prerequisite = "SOFTWARE_FACTORY"},
    RIEMANN = {stage = Stage.AGI},
    RSA2048 = {stage = Stage.AGI},
    TURING = {stage = Stage.NONE, anyCity = true, immediateTrust = 4},
    PROTEIN_FOLDING = {stage = Stage.AI},
    SUPERCONDUCTORS = {stage = Stage.AGI},
    VOIGHT_KAMPFF = {stage = Stage.AGENTIC, immediateControl = 8},
    PAPERCLIP = {stage = Stage.AGI},
    DE_EXTINCTION = {stage = Stage.AGENTIC, requiresZooOrPreserve = true},
    LONGEVITY = {stage = Stage.SI},
    P_VS_NP = {stage = Stage.SI},
    SIMULATION = {stage = Stage.SI},
    UBC = {stage = Stage.AGI},
}
Core.DELEGATED_EXPOSURE = {[Stage.AGI] = 4, [Stage.SI] = 6}
Core.STAGE_TECH_BOOSTS = {
    [Stage.AI] = "TECH_TELECOMMUNICATIONS",
    [Stage.AGENTIC] = "TECH_ROBOTICS",
    [Stage.AGI] = "TECH_ADVANCED_AI",
}
Core.STAGE_BOOST_CHAIN = {
    "TECH_TELECOMMUNICATIONS",
    "TECH_ROBOTICS",
    "TECH_ADVANCED_AI",
}
Core.VICTORY = "VICTORY_A27_INTELLIGENCE"
Core.LIMITS = {
    control = 75, trust = 70, exposure = 25, coverage = 60,
    cities = 3, hold = 10, minHold = 6, warning = 3,
    warningExposure = 70, warningControl = 30,
    supervisedControlCap = 60, verifiedControlCap = 70, auditDecayTurns = 4,
    maxOrbitals = 3, maxRelays = 3, maxPassiveTrust = 2,
}
Core.AUDIT_EXPOSURE_STEPS = {15, 10, 6, 5}
Core.PROJECTS = {
    PROJECT_A27_TRAIN_AI = "AI",
    PROJECT_A27_TRAIN_AGENTIC = "AGENTIC",
    PROJECT_A27_TRAIN_AGI = "AGI",
    PROJECT_A27_TRAIN_SI = "SI",
    PROJECT_A27_AUDIT = "AUDIT",
    PROJECT_A27_PUBLIC_DEPLOYMENT = "DEPLOY",
    PROJECT_A27_CONTAINMENT = "CONTAIN",
    PROJECT_A27_RELOCATE_LAB = "RELOCATE",
    PROJECT_A27_CHARTER = "CHARTER",
    PROJECT_A27_DELEGATE = "DELEGATE",
    PROJECT_A27_OVERSIGHT = "OVERSIGHT",
    PROJECT_A27_RESOLVE_NAVIER = "NAVIER",
    PROJECT_A27_SOLVE_RIEMANN = "RIEMANN",
    PROJECT_A27_BREAK_RSA2048 = "RSA2048",
    PROJECT_A27_DEVELOP_LLM = "LLM",
    PROJECT_A27_REASONING_MODELS = "REASONING",
    PROJECT_A27_LONG_AGENTS = "LONG_AGENTS",
    PROJECT_A27_SOFTWARE_FACTORY = "SOFTWARE_FACTORY",
    PROJECT_A27_RECURSIVE_IMPROVEMENT = "RSI",
    PROJECT_A27_LAUNCH_ORBITAL_DATACENTER = "ORBITAL",
    PROJECT_A27_PASS_TURING_TEST = "TURING",
    PROJECT_A27_PROTEIN_FOLDING = "PROTEIN_FOLDING",
    PROJECT_A27_SUPERCONDUCTORS = "SUPERCONDUCTORS",
    PROJECT_A27_VOIGHT_KAMPFF = "VOIGHT_KAMPFF",
    PROJECT_A27_PAPERCLIP_TEST = "PAPERCLIP",
    PROJECT_A27_DE_EXTINCTION = "DE_EXTINCTION",
    PROJECT_A27_LONGEVITY_ESCAPE = "LONGEVITY",
    PROJECT_A27_PROVE_P_VS_NP = "P_VS_NP",
    PROJECT_A27_SIMULATION_TEST = "SIMULATION",
    PROJECT_A27_UNIVERSAL_BASIC_COMPUTE = "UBC",
    PROJECT_A27_THREE_LAWS = "THREE_LAWS",
    PROJECT_A27_DEAD_INTERNET = "DEAD_INTERNET",
}

local function Clamp(value, low, high)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return low
    end
    return math.max(low, math.min(high, math.floor(value)))
end

function Core.Copy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do copy[key] = Core.Copy(item) end
    return copy
end

function Core.NewState()
    return {
        version = Core.VERSION, stage = Stage.NONE, control = 65, trust = 40,
        exposure = 0, mode = "SUPERVISED", crisis = "NONE",
        charter = false, navier = false, breakthroughs = {},
        protocols = {threeLaws = false, deadInternet = false},
        easterEggs = {concertAtZeroOne = false, exposure100 = false},
        cyberdyneLicensed = false, orbitals = {}, boostedTechs = {}, boostedStages = {},
        lab = nil, deployments = {}, deploymentCredits = {}, hold = 0,
        lastTurn = -1, standardBudget = 0, seenTurn = -1, seenProjects = {},
        auditStrain = 0, auditDecay = 0,
        warningTurn = -1, breachCount = 0, victory = false,
        labMissing = false, proofFootprint = "", trustDriftWarned = false,
        message = "DORMANT", messageTurn = -1, events = {}, status = "NEEDS_AI",
    }
end

function Core.Normalize(saved)
    if saved == nil then return Core.NewState() end
    if type(saved) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    if saved.version ~= nil and type(saved.version) ~= "number" then
        return nil, "INVALID_SAVE_VERSION"
    end
    if saved.version and saved.version > Core.VERSION then
        return nil, "UNSUPPORTED_SAVE_VERSION"
    end
    if saved.version ~= Core.VERSION then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    local state = Core.NewState()
    for key in pairs(state) do
        if saved[key] ~= nil then state[key] = Core.Copy(saved[key]) end
    end
    state.lab = type(saved.lab) == "table" and Core.Copy(saved.lab) or nil
    state.version = Core.VERSION
    state.stage = Clamp(state.stage, Stage.NONE, Stage.SI)
    state.control = Clamp(state.control, 0, 100)
    state.trust = Clamp(state.trust, 0, 100)
    state.exposure = Clamp(state.exposure, 0, 100)
    state.hold = Clamp(state.hold, 0, 100000)
    state.standardBudget = Clamp(state.standardBudget, 0, 10000)
    state.lastTurn = Clamp(state.lastTurn, -1, 1000000)
    state.seenTurn = Clamp(state.seenTurn, -1, 1000000)
    state.auditStrain = Clamp(state.auditStrain, 0, #Core.AUDIT_EXPOSURE_STEPS - 1)
    state.auditDecay = Clamp(state.auditDecay, 0, Core.LIMITS.auditDecayTurns)
    state.warningTurn = Clamp(state.warningTurn, -1, 1000000)
    state.breachCount = Clamp(state.breachCount, 0, 1000000)
    state.deployments = type(state.deployments) == "table" and state.deployments or {}
    state.deploymentCredits = type(state.deploymentCredits) == "table" and state.deploymentCredits or {}
    state.seenProjects = type(state.seenProjects) == "table" and state.seenProjects or {}
    state.cyberdyneLicensed = state.cyberdyneLicensed == true
    state.orbitals = type(state.orbitals) == "table" and state.orbitals or {}
    local boosted = type(state.boostedTechs) == "table" and state.boostedTechs or {}
    state.boostedTechs = {}
    for _, techType in pairs(Core.STAGE_TECH_BOOSTS) do
        if boosted[techType] == true then state.boostedTechs[techType] = true end
    end
    local boostedStages = type(state.boostedStages) == "table" and state.boostedStages or {}
    state.boostedStages = {}
    for stage in pairs(Core.STAGE_TECH_BOOSTS) do
        if boostedStages[stage] == true then state.boostedStages[stage] = true end
    end
    state.charter = state.charter == true
    state.navier = state.navier == true
    local breakthroughs = type(state.breakthroughs) == "table" and state.breakthroughs or {}
    state.breakthroughs = {}
    for key in pairs(Core.BREAKTHROUGHS) do
        if breakthroughs[key] == true then state.breakthroughs[key] = true end
    end
    local protocols = type(state.protocols) == "table" and state.protocols or {}
    state.protocols = {
        threeLaws = protocols.threeLaws == true,
        deadInternet = protocols.deadInternet == true,
    }
    local easterEggs = type(state.easterEggs) == "table" and state.easterEggs or {}
    state.easterEggs = {
        concertAtZeroOne = easterEggs.concertAtZeroOne == true or easterEggs.hypebotCity01 == true,
        exposure100 = easterEggs.exposure100 == true,
    }
    state.victory = state.victory == true
    state.labMissing = state.labMissing == true
    state.trustDriftWarned = state.trustDriftWarned == true
    state.events = type(state.events) == "table" and state.events or {}
    state.mode = state.mode == "DELEGATED" and "DELEGATED" or "SUPERVISED"
    if state.crisis ~= "WARNING" and state.crisis ~= "BREACH" then state.crisis = "NONE" end
    return state
end

-- Check the legacy property before treating a missing current property as a new program.
-- Existing campaigns are never migrated, reset or reinterpreted by this build.
function Core.Read(saved, legacy)
    if legacy ~= nil then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    return Core.Normalize(saved)
end

function Core.ScaleTurns(turns, speed)
    return math.max(1, math.ceil(turns * Clamp(speed or 100, 25, 1000) / 100))
end

function Core.CityKey(city)
    if not city or city.x == nil or city.y == nil then return nil end
    return tostring(city.x) .. ":" .. tostring(city.y)
end

function Core.SameCity(left, right)
    return left ~= nil and right ~= nil and left.id == right.id
        and left.x == right.x and left.y == right.y
end

function Core.MaxOrbitals(context)
    return Core.LIMITS.maxOrbitals + (context and context.spaceElevator and 1 or 0)
end

function Core.OrbitalCount(state)
    local count = 0
    if state and type(state.orbitals) == "table" then
        for _ in pairs(state.orbitals) do count = count + 1 end
    end
    return count
end

function Core.ReconcileOrbitals(state, cities)
    if not state or type(state.orbitals) ~= "table" then return end
    local owned = {}
    for _, city in ipairs(cities or {}) do
        local info = city.info or city
        local key = Core.CityKey(info)
        if key then owned[key] = info.id end
    end
    for key, id in pairs(state.orbitals) do
        if owned[key] ~= id then state.orbitals[key] = nil end
    end
end

function Core.GrantCyberdyneLicense(saved, turn)
    local state, failure = Core.Normalize(saved)
    if not state then return nil, false, failure end
    if state.cyberdyneLicensed then return state, false, "ALREADY_LICENSED" end
    state.cyberdyneLicensed = true
    if turn ~= nil then
        state.message = "CYBERDYNE_LICENSED"
        state.messageTurn = turn
    end
    return state, true, "APPLIED"
end

function Core.RecordConcertAtZeroOne(saved)
    local state, failure = Core.Normalize(saved)
    if not state then return nil, false, failure end
    if state.easterEggs.concertAtZeroOne then return state, false, "ALREADY_RECORDED" end
    state.easterEggs.concertAtZeroOne = true
    return state, true, "APPLIED"
end

function Core.AuditExposureReduction(strain)
    local steps = Core.AUDIT_EXPOSURE_STEPS
    local index = Clamp((tonumber(strain) or 0) + 1, 1, #steps)
    return steps[index]
end

local function Message(state, message, turn)
    state.message = message
    state.messageTurn = turn
    state.events = type(state.events) == "table" and state.events or {}
    for _, existing in ipairs(state.events) do
        if existing.message == message and existing.turn == turn then return end
    end
    state.events[#state.events + 1] = {message = message, turn = turn}
end

function Core.CanProject(state, projectType, context)
    local action = Core.PROJECTS[projectType]
    local training = Core.TRAINING[Stage[action]]
    local breakthrough = Core.BREAKTHROUGHS[action]
    if not action then return false, "UNKNOWN_PROJECT" end
    if state.victory then return false, "VICTORY_ALREADY_EARNED" end
    local city = context.city
    local fundedMilestone = context.completed == true and
        (training ~= nil or breakthrough ~= nil or action == "CHARTER" or action == "DEPLOY"
         or action == "NAVIER" or action == "ORBITAL")
    if not city or (not city.center and context.completed ~= true) then
        return false, "NEEDS_COMPUTE_CENTER"
    end
    -- Match production availability to the persisted commissioning limit. The
    -- native event has no verified gameplay completion serial; funded callbacks
    -- still pass through ApplyProject's duplicate guard below.
    local cityKey = Core.CityKey(city)
    if context.completed ~= true and context.turn ~= nil and state.seenTurn == context.turn
        and cityKey and state.seenProjects[cityKey .. ":" .. projectType] then
        return false, "PROJECT_ALREADY_COMPLETED_THIS_TURN"
    end
    if action == "ORBITAL" then
        if state.orbitals[Core.CityKey(city)] == city.id then
            return false, "ORBITAL_ALREADY_LAUNCHED"
        end
        if Core.OrbitalCount(state) >= Core.MaxOrbitals(context) then
            return false, "ORBITAL_LIMIT_REACHED"
        end
        if not context.completed then
            if not city.spaceport then return false, "NEEDS_SPACEPORT" end
            if not city.powered then return false, "NEEDS_POWER" end
            if state.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
        end
        return true, "READY"
    end
    if action ~= "AI" and not (breakthrough and breakthrough.anyCity) and state.stage == Stage.NONE then
        return false, "NEEDS_AI"
    end
    if breakthrough then
        if state.stage < breakthrough.stage then return false, STAGE_REQUIREMENTS[breakthrough.stage] end
        if state.breakthroughs[action] then return false, "BREAKTHROUGH_ALREADY_COMPLETED" end
        if breakthrough.prerequisite and not state.breakthroughs[breakthrough.prerequisite] then
            return false, "NEEDS_BREAKTHROUGH_" .. breakthrough.prerequisite
        end
        if not fundedMilestone then
            if breakthrough.requiresZooOrPreserve and not context.hasZooOrPreserve then
                return false, "NEEDS_ZOO_OR_PRESERVE"
            end
            if not breakthrough.anyCity and not Core.SameCity(city, state.lab) then return false, "NEEDS_LEAD_LAB" end
            if state.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
            if not city.powered then return false, "NEEDS_POWER" end
        end
    end
    if action == "THREE_LAWS" then
        if state.stage < Stage.AI then return false, "NEEDS_AI" end
        if not context.completed then
            if not Core.SameCity(city, state.lab) then return false, "NEEDS_LEAD_LAB" end
            if state.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
            if not city.powered then return false, "NEEDS_POWER" end
        end
    end
    if action == "DEAD_INTERNET" then
        if state.stage < Stage.AGENTIC then return false, "NEEDS_AGENTIC" end
        if not context.completed then
            if not Core.SameCity(city, state.lab) then return false, "NEEDS_LEAD_LAB" end
            if state.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
            if not city.powered then return false, "NEEDS_POWER" end
        end
    end
    if training then
        if state.stage ~= training.previous then return false, "WRONG_STAGE" end
        if training.stage > Stage.AI and not Core.SameCity(city, state.lab) and not fundedMilestone then
            return false, "NEEDS_LEAD_LAB"
        end
        if state.crisis == "BREACH" and not fundedMilestone then
            return false, "NEEDS_CONTAINMENT"
        end
    end
    if training and not context.completed and not city.powered then
        return false, "NEEDS_POWER"
    end
    if action == "DEPLOY" and state.deployments[Core.CityKey(city)] == city.id and not context.completed then
        return false, "ALREADY_DEPLOYED"
    end
    if action == "CHARTER" then
        if state.stage < Stage.AGI then return false, "NEEDS_AGI" end
        if state.charter then return false, "CHARTER_ALREADY_ADOPTED" end
    end
    if action == "NAVIER" then
        if state.stage < Stage.AGI then return false, "NEEDS_AGI" end
        if state.navier then return false, "NAVIER_ALREADY_RESOLVED" end
        if not fundedMilestone then
            if not Core.SameCity(city, state.lab) then return false, "NEEDS_LEAD_LAB" end
            if state.crisis == "BREACH" then return false, "NEEDS_CONTAINMENT" end
            if not city.powered then return false, "NEEDS_POWER" end
        end
    end
    if action == "AUDIT" and not context.completed then
        if not Core.SameCity(city, state.lab) then return false, "NEEDS_LEAD_LAB" end
        if state.control >= 100 and state.trust >= 100 and state.exposure == 0 then
            return false, "AUDIT_CURRENT"
        end
    end
    if action == "CONTAIN" and state.crisis == "NONE" and not context.completed then
        return false, "NOTHING_TO_CONTAIN"
    end
    if action == "RELOCATE" and Core.SameCity(city, state.lab) and not context.completed then
        return false, "ALREADY_LEAD_LAB"
    end
    if action == "DELEGATE" then
        if state.stage < Stage.AGI then return false, "NEEDS_AGI" end
        if state.mode == "DELEGATED" and not context.completed then return false, "ALREADY_DELEGATED" end
        if state.crisis == "BREACH" and not context.completed then return false, "NEEDS_CONTAINMENT" end
    end
    if action == "OVERSIGHT" and state.mode == "SUPERVISED" and not context.completed then
        return false, "ALREADY_SUPERVISED"
    end
    return true, "READY"
end

function Core.ApplyProject(saved, projectType, context)
    local state, failure = Core.Normalize(saved)
    if not state then return nil, false, failure end
    local allowed, reason = Core.CanProject(state, projectType, context)
    if not allowed then return state, false, reason end
    local turn = context.turn or 0
    if turn < math.max(state.lastTurn, state.seenTurn) then return state, false, "STALE_EVENT" end
    state.events = {}
    if state.seenTurn ~= turn then
        state.seenTurn, state.seenProjects = turn, {}
    end
    local eventKey = (Core.CityKey(context.city) or "") .. ":" .. projectType
    if state.seenProjects[eventKey] then return state, false, "DUPLICATE_EVENT" end
    state.seenProjects[eventKey] = true
    local action = Core.PROJECTS[projectType]
    local training = Core.TRAINING[Stage[action]]
    if Core.BREAKTHROUGHS[action] then
        local spec = Core.BREAKTHROUGHS[action]
        state.breakthroughs[action] = true
        if spec.immediateTrust then
            state.trust = Clamp(state.trust + spec.immediateTrust, 0, 100)
        end
        if spec.immediateControl then
            state.control = Clamp(state.control + spec.immediateControl, 0, 100)
        end
        Message(state, "BREAKTHROUGH_" .. action, turn)
    elseif action == "THREE_LAWS" then
        state.protocols.threeLaws = not state.protocols.threeLaws
        Message(state, state.protocols.threeLaws and "THREE_LAWS_ENABLED" or "THREE_LAWS_REPEALED", turn)
    elseif action == "DEAD_INTERNET" then
        state.protocols.deadInternet = not state.protocols.deadInternet
        Message(state, state.protocols.deadInternet and "DEAD_INTERNET_ENABLED" or "DEAD_INTERNET_REPEALED", turn)
    elseif training then
        state.stage = training.stage
        state.control = Clamp(state.control + training.control, 0, 100)
        state.exposure = Clamp(state.exposure + training.exposure, 0, 100)
        if state.stage == Stage.AI then
            state.lab = {id = context.city.id, x = context.city.x, y = context.city.y}
        end
        Message(state, "STAGE_" .. tostring(state.stage), turn)
    elseif action == "AUDIT" then
        local reduction = Core.AuditExposureReduction(state.auditStrain)
        state.control = math.min(100, state.control + 18)
        state.exposure = math.max(0, state.exposure - reduction)
        state.trust = math.min(100, state.trust + 4)
        state.auditStrain = math.min(#Core.AUDIT_EXPOSURE_STEPS - 1, (state.auditStrain or 0) + 1)
        state.auditDecay = 0
        Message(state, "AUDIT_COMPLETE", turn)
    elseif action == "DEPLOY" then
        local site = Core.CityKey(context.city)
        state.deployments[site] = context.city.id
        if not state.deploymentCredits[site] then
            state.trust = math.min(100, state.trust + 12)
            state.deploymentCredits[site] = true
        else
            state.trust = math.min(100, state.trust + 4)
        end
        Message(state, "PUBLIC_DEPLOYMENT", turn)
    elseif action == "CHARTER" then
        state.charter = true
        state.trust = math.min(100, state.trust + 20)
        Message(state, "CHARTER_ADOPTED", turn)
    elseif action == "NAVIER" then
        state.navier = true
        Message(state, "NAVIER_RESOLVED", turn)
    elseif action == "CONTAIN" then
        state.crisis, state.warningTurn = "NONE", -1
        state.exposure = math.max(0, state.exposure - 65)
        state.control = math.min(100, state.control + 10)
        state.mode = "SUPERVISED"
        state.hold = 0
        Message(state, "CONTAINED", turn)
    elseif action == "RELOCATE" then
        if Core.SameCity(context.city, state.lab) then
            state.control = math.min(100, state.control + 5)
            state.exposure = math.max(0, state.exposure - 5)
            Message(state, "LAB_HARDENED", turn)
        else
            state.lab = {id = context.city.id, x = context.city.x, y = context.city.y}
            local penalty = context.svalbardVault and 2 or 5
            state.control = math.max(0, state.control - penalty)
            state.hold = context.svalbardVault and math.floor((state.hold or 0) / 2) or 0
            Message(state, "LAB_RELOCATED", turn)
        end
    elseif action == "DELEGATE" then
        if state.crisis == "BREACH" then
            state.control = math.min(100, state.control + 5)
            state.exposure = math.max(0, state.exposure - 5)
            Message(state, "DELEGATION_WITHHELD", turn)
        elseif state.mode == "DELEGATED" then
            state.trust = math.min(100, state.trust + 3)
            state.exposure = math.min(100, state.exposure + 5)
            Message(state, "DELEGATION_RENEWED", turn)
        else
            state.mode = "DELEGATED"
            Message(state, "DELEGATED", turn)
        end
    elseif action == "OVERSIGHT" then
        if state.mode == "SUPERVISED" then
            state.control = math.min(100, state.control + 5)
            state.exposure = math.max(0, state.exposure - 5)
        end
        state.mode = "SUPERVISED"
        Message(state, "SUPERVISED", turn)
    elseif action == "ORBITAL" then
        local site = Core.CityKey(context.city)
        state.orbitals[site] = context.city.id
        Message(state, "ORBITAL_LAUNCHED", turn)
    end
    return state, true, "APPLIED"
end

function Core.RequiredHold(relays, speed)
    local reduction = Clamp(relays or 0, 0, Core.LIMITS.maxRelays)
    return Core.ScaleTurns(math.max(Core.LIMITS.minHold, Core.LIMITS.hold - reduction), speed)
end

-- Applies meter changes requested by the AI-led path or ending projects, bounded like every other change.
function Core.AdjustMeters(saved, effects)
    local state, failure = Core.Normalize(saved)
    if not state then return nil, failure end
    effects = effects or {}
    if effects.controlSet ~= nil then state.control = Clamp(effects.controlSet, 0, 100) end
    state.control = Clamp(state.control + (effects.control or 0), 0, 100)
    state.trust = Clamp(state.trust + (effects.trust or 0), 0, 100)
    state.exposure = Clamp(state.exposure + (effects.exposure or 0), 0, 100)
    if effects.mode == "DELEGATED" and state.stage >= Stage.AGI and state.crisis ~= "BREACH" then
        state.mode = "DELEGATED"
    end
    return state
end

function Core.Evaluate(state, context)
    local cityCount = math.max(0, context.cityCount or 0)
    local requiredCities = math.min(Core.LIMITS.cities, cityCount)
    local coverage = 0
    if (context.totalPopulation or 0) > 0 then
        coverage = math.floor(100 * (context.deployedPopulation or 0) / context.totalPopulation)
    end
    local reason = "QUALIFIED"
    if context.runtimeReady == false then reason = "RUNTIME_INCOMPLETE"
    elseif state.crisis == "BREACH" then reason = "NEEDS_CONTAINMENT"
    elseif state.crisis == "WARNING" then reason = "WARNING_ACTIVE"
    elseif context.victoryEnabled == false then reason = "VICTORY_DISABLED"
    elseif context.autonomyActive then reason = "AUTONOMY_ACTIVE"
    elseif state.stage == Stage.NONE then reason = "NEEDS_AI"
    elseif not context.labOwned then reason = "LAB_LOST"
    elseif not context.labActive then reason = "LAB_INACTIVE"
    elseif not context.labPowered then reason = "NEEDS_POWER"
    elseif state.stage == Stage.AI then reason = "NEEDS_AGENTIC"
    elseif state.stage == Stage.AGENTIC then reason = "NEEDS_AGI"
    elseif state.stage == Stage.AGI then reason = "NEEDS_SI"
    elseif not state.charter then reason = "NEEDS_CHARTER"
    elseif state.control < Core.LIMITS.control then reason = "NEEDS_CONTROL"
    elseif state.trust < Core.LIMITS.trust then reason = "NEEDS_TRUST"
    elseif state.exposure > Core.LIMITS.exposure then reason = "EXPOSURE_HIGH"
    elseif cityCount == 0 or (context.deployedCities or 0) < requiredCities then reason = "NEEDS_CITIES"
    elseif coverage < Core.LIMITS.coverage then reason = "NEEDS_COVERAGE"
    end
    return reason == "QUALIFIED", reason, coverage, requiredCities
end

local function FootprintRetained(previous, current)
    if previous == nil or previous == "" then return true end
    if previous == current then return true end
    if current == nil or current == "" then return false end
    local present = {}
    for token in string.gmatch(current, "[^;]+") do present[token] = true end
    for token in string.gmatch(previous, "[^;]+") do
        if not present[token] then return false end
    end
    return true
end

function Core.RefreshProof(state, context)
    local qualifies = Core.Evaluate(state, context)
    local footprint = context.footprint or ""
    if not qualifies or not FootprintRetained(state.proofFootprint, footprint) then
        state.hold = 0
    end
    state.proofFootprint = footprint
end

-- Automation without public services erodes Trust from Agentic AI onward:
-- -1 Trust per 2 unserved automated cities per Standard turn, capped at -3.
function Core.TrustDrift(stage, crisis, ceded, unservedCities)
    if (stage or Stage.NONE) < Stage.AGENTIC or crisis == "BREACH" or ceded then return 0 end
    local count = math.max(0, math.floor(tonumber(unservedCities) or 0))
    return math.min(3, math.floor(count / 2))
end

local function ParkSafeguardsActive(state, context)
    return context.replicantPark == true and state.crisis ~= "BREACH"
        and state.protocols and state.protocols.threeLaws == true
end

-- Only Neural Link Clinics share the two-point cap. Each active Exchange adds one.
local function CityExposure(context)
    local clinics = math.max(0, math.floor(tonumber(context.neuralLinkCities) or 0))
    local exchanges = math.max(0, math.floor(tonumber(context.wetwareCities) or 0))
    return math.min(2, clinics), exchanges
end

-- The adapter settles cross-player breach effects before advancing Grace.
function Core.AdvanceProgram(saved, context)
    local state, failure = Core.Normalize(saved)
    if not state then return nil, false, failure end
    local turn = context.turn or 0
    if turn <= state.lastTurn then return state, false, "DUPLICATE_TURN" end
    state.lastTurn = turn
    state.events = {}
    if state.victory then return state, true, "VICTORY_ALREADY_EARNED" end
    if state.stage > Stage.NONE then
        local speed = Clamp(context.speed or 100, 25, 1000)
        local neuralExposure, wetwareExposure = CityExposure(context)
        state.standardBudget = state.standardBudget + 100
        while state.standardBudget >= speed do
            state.standardBudget = state.standardBudget - speed
            if state.crisis ~= "BREACH" and not context.ceded then
                local paperclip = state.breakthroughs and state.breakthroughs.PAPERCLIP == true
                local threeLaws = state.protocols and state.protocols.threeLaws == true
                local deadInternet = state.protocols and state.protocols.deadInternet == true
                if state.mode == "DELEGATED" and Core.DELEGATED_EXPOSURE[state.stage]
                    and context.labActive and context.labPowered then
                    state.control = math.max(0, state.control - 1)
                    -- The Dark Age policy compounds risk even with the Paperclip safety test.
                    local economy = context.policies and context.policies.PAPERCLIP_ECONOMY
                    local gain = Core.DELEGATED_EXPOSURE[state.stage] - (paperclip and 1 or 0)
                        + (economy and 2 or 0)
                    state.exposure = math.min(100, state.exposure + math.max(1, gain))
                else
                    local cap = context.verifiedSilicon and Core.LIMITS.verifiedControlCap
                        or Core.LIMITS.supervisedControlCap
                    if context.genevaInstitute then
                        cap = math.min(100, cap + 10)
                    end
                    if state.control < cap then
                        state.control = math.min(cap, state.control + 1)
                    end
                    local exposureDrop = 2 + (context.genevaInstitute and 1 or 0)
                        + (paperclip and 1 or 0)
                    state.exposure = math.max(0, state.exposure - exposureDrop)
                end
                state.exposure = math.min(100, state.exposure + neuralExposure + wetwareExposure)
                local ubcActive = state.breakthroughs and state.breakthroughs.UBC == true
                    and context.labActive and context.labPowered
                local parkSafeguards = ParkSafeguardsActive(state, context)
                local passiveTrust = math.min(Core.LIMITS.maxPassiveTrust,
                    (threeLaws and 1 or 0) + (ubcActive and 1 or 0) + (parkSafeguards and 1 or 0))
                if passiveTrust > 0 then
                    state.trust = math.min(100, state.trust + passiveTrust)
                end
                if threeLaws then
                    state.exposure = math.max(0, state.exposure - 1)
                end
                if deadInternet then
                    state.trust = math.max(0, state.trust - 1)
                end
                local drift = Core.TrustDrift(state.stage, state.crisis, context.ceded,
                    context.unservedAutomatedCities)
                if drift > 0 then
                    state.trust = math.max(0, state.trust - drift)
                    if not state.trustDriftWarned then
                        state.trustDriftWarned = true
                        Message(state, "TRUST_DRIFT_ADVISORY", turn)
                    end
                end
            end
            if (state.auditStrain or 0) > 0 then
                state.auditDecay = (state.auditDecay or 0) + 1
                local decayTurns = (state.breakthroughs and state.breakthroughs.PAPERCLIP == true)
                    and 3 or Core.LIMITS.auditDecayTurns
                if state.auditDecay >= decayTurns then
                    state.auditDecay = 0
                    state.auditStrain = math.max(0, state.auditStrain - 1)
                end
            end
        end
        local unsafe = state.stage >= Stage.AGI and (state.exposure >= Core.LIMITS.warningExposure
            or state.control < Core.LIMITS.warningControl)
        if context.ceded then
            -- Ceding hands the program to the network: no lab containment remains to fail,
            -- and the meters stay where the cession left them.
            state.crisis, state.warningTurn = "NONE", -1
        elseif state.crisis ~= "BREACH" then
            if unsafe and state.crisis == "NONE" then
                state.crisis, state.warningTurn = "WARNING", turn
                Message(state, "CONTAINMENT_WARNING", turn)
            elseif not unsafe and state.crisis == "WARNING" then
                state.crisis, state.warningTurn = "NONE", -1
                Message(state, "WARNING_RESOLVED", turn)
            elseif unsafe and state.crisis == "WARNING"
                and turn - state.warningTurn >= Core.ScaleTurns(Core.LIMITS.warning, context.speed) then
                state.crisis = "BREACH"
                state.breachCount = state.breachCount + 1
                state.trust = math.max(0, state.trust - 20)
                state.exposure = math.max(85, state.exposure)
                state.hold = 0
                Message(state, "LAB_BREACH", turn)
            end
        end
        if not context.labOwned and not state.labMissing then
            Message(state, "LAB_LOST", turn)
        end
        state.labMissing = not context.labOwned
    end
    return state, true
end

-- Compare one hypothetical completion now with the next local program tick.
-- Native construction time, diplomacy, network actions and rival breaches are
-- intentionally outside this projection. ApplyProject and AdvanceProgram copy state.
function Core.Forecast(saved, context, project, site)
    if not saved or saved.victory or context.ceded then return nil end
    local state = saved
    local nextContext = Core.Copy(context)
    if project then
        local changed
        state, changed = Core.ApplyProject(saved, project, {city = site, turn = context.turn})
        if not changed then return nil end
        if project == "PROJECT_A27_PUBLIC_DEPLOYMENT" and site.powered and state.stage >= Stage.AGENTIC then
            nextContext.unservedAutomatedCities = math.max(0,
                (context.unservedAutomatedCities or 0) - (site.companion and 2 or 1))
        elseif project == "PROJECT_A27_TRAIN_AGENTIC" then
            nextContext.unservedAutomatedCities = context.potentialUnserved or 0
        elseif project == "PROJECT_A27_TRAIN_AI" then
            nextContext.labOwned, nextContext.labActive, nextContext.labPowered = true, true, true
        end
    end
    nextContext.turn = context.turn + 1
    local result, advanced = Core.AdvanceProgram(state, nextContext)
    if not advanced then return nil end
    return {control = result.control, trust = result.trust, exposure = result.exposure,
        crisis = result.crisis}
end

function Core.AdvanceProof(state, context, previousHold)
    local turn = context.turn or 0
    Core.RefreshProof(state, context)
    local qualifies, reason = Core.Evaluate(state, context)
    state.status = reason
    if qualifies then state.hold = state.hold + 1 else state.hold = 0 end
    previousHold = tonumber(previousHold) or 0
    if previousHold == 0 and state.hold == 1 and not state.victory then
        Message(state, "HOLD_STARTED", turn)
    elseif previousHold > 0 and state.hold == 0 and not state.victory
        and state.crisis ~= "BREACH" and not state.labMissing then
        Message(state, "HOLD_RESET", turn)
    end
    if qualifies and state.hold >= Core.RequiredHold(context.relays, context.speed) then
        state.victory = true
        state.status = "VICTORY_EARNED"
        Message(state, "VICTORY_EARNED", turn)
    end
    return state, true, state.status
end

function Core.Tick(saved, context)
    local state, changed, reason = Core.AdvanceProgram(saved, context)
    if not changed or reason then return state, changed, reason end
    return Core.AdvanceProof(state, context, saved and saved.hold or 0)
end

function Core.Snapshot(state, context)
    local _, reason, coverage, requiredCities = Core.Evaluate(state, context)
    local neuralExposure, wetwareExposure = CityExposure(context)
    local warningRemaining = 0
    if state.crisis == "WARNING" then
        warningRemaining = math.max(0, Core.ScaleTurns(Core.LIMITS.warning, context.speed)
            - ((context.turn or 0) - state.warningTurn))
    end
    return {
        stage = state.stage, control = state.control, trust = state.trust, exposure = state.exposure,
        mode = state.mode, crisis = state.crisis, charter = state.charter and 1 or 0,
        hold = state.hold, holdRequired = Core.RequiredHold(context.relays, context.speed),
        coverage = coverage, deployedCities = context.deployedCities or 0,
        requiredCities = requiredCities, labID = state.lab and state.lab.id or -1,
        labX = state.lab and state.lab.x or -1, labY = state.lab and state.lab.y or -1,
        labActive = context.labActive and 1 or 0, labPowered = context.labPowered and 1 or 0,
        victoryReady = state.victory and 1 or 0, warningTurns = warningRemaining,
        status = state.victory and "VICTORY_EARNED" or reason,
        message = state.message, messageTurn = state.messageTurn, breachCount = state.breachCount,
        orbitals = Core.OrbitalCount(state),
        maxOrbitals = Core.MaxOrbitals(context),
        cyberdyneLicensed = state.cyberdyneLicensed and 1 or 0,
        unservedCities = math.max(0, math.floor(tonumber(context.unservedAutomatedCities) or 0)),
        trustDrift = Core.TrustDrift(state.stage, state.crisis, context.ceded,
            context.unservedAutomatedCities),
        nextAuditExposure = Core.AuditExposureReduction(state.auditStrain),
        threeLaws = (state.protocols and state.protocols.threeLaws) and 1 or 0,
        deadInternet = (state.protocols and state.protocols.deadInternet) and 1 or 0,
        neuralLinkExposure = neuralExposure,
        wetwareExposure = wetwareExposure,
        paperclip = (state.breakthroughs and state.breakthroughs.PAPERCLIP) and 1 or 0,
        paperclipEconomy = (context.policies and context.policies.PAPERCLIP_ECONOMY) and 1 or 0,
        ubcActive = (state.breakthroughs and state.breakthroughs.UBC and context.labActive
            and context.labPowered and state.crisis ~= "BREACH") and 1 or 0,
        parkSafeguards = ParkSafeguardsActive(state, context) and 1 or 0,
        svalbardVault = context.svalbardVault and 1 or 0,
        passiveTrust = math.min(Core.LIMITS.maxPassiveTrust,
            ((state.protocols and state.protocols.threeLaws) and 1 or 0)
            + ((state.breakthroughs and state.breakthroughs.UBC and context.labActive
                and context.labPowered and state.crisis ~= "BREACH") and 1 or 0)
            + (ParkSafeguardsActive(state, context) and 1 or 0)),
    }
end

return Core
