-- Historic milestones are deterministic and saved separately from program capability.
-- The gameplay adapter awards native Era Score; this module never calls the engine.
A27Moments = {}
local Moments = A27Moments
local Core = A27Core
local Stage = Core.STAGES

Moments.PROPERTY = "A27_MOMENTS_V1"
Moments.WORLD_PROPERTY = "A27_WORLD_FIRSTS_V1"
local CATALOG_VERSION = 4
Moments.CATALOG = {
    {id = "LLM", score = 1, first = 2},
    {id = "REASONING", score = 1, first = 2},
    {id = "LONG_AGENTS", score = 1, first = 2},
    {id = "SOFTWARE_FACTORY", score = 1, first = 2},
    {id = "AI", score = 1, first = 2},
    {id = "AGENTIC", score = 1, first = 2},
    {id = "AGI", score = 2, first = 3},
    {id = "RSI", score = 3, first = 5},
    {id = "SI", score = 3, first = 5},
    {id = "NAVIER", score = 3, first = 5},
    {id = "RIEMANN", score = 3, first = 5},
    {id = "RSA2048", score = 3, first = 5},
    {id = "CHARTER", score = 1, first = 2},
    {id = "ABUNDANCE", score = 2, first = 4},
    {id = "AUTONOMOUS", score = 2, first = 3},
    {id = "NETWORK", score = 2, first = 4},
    {id = "TERAFAB", score = 1, first = 2},
    {id = "TURING", score = 1, first = 2},
    {id = "PROTEIN_FOLDING", score = 2, first = 3},
    {id = "SUPERCONDUCTORS", score = 3, first = 5},
    {id = "VOIGHT_KAMPFF", score = 2, first = 3},
    {id = "PAPERCLIP", score = 2, first = 3},
    {id = "DE_EXTINCTION", score = 2, first = 3},
    {id = "LONGEVITY", score = 3, first = 5},
    {id = "P_VS_NP", score = 3, first = 5},
    {id = "SIMULATION", score = 3, first = 5},
    {id = "CYBER_TRIFECTA", score = 1, first = 2},
    {id = "LIVE_AT_ZERO_ONE", score = 1, first = 2},
    {id = "FUSION_GRID", score = 3, first = 5, since = 2},
    {id = "ECOSYSTEM_RESTORATION", score = 2, first = 4, since = 2},
    {id = "COMPUTE_TREATY", score = 2, first = 4, since = 2},
    {id = "SECOND_RENAISSANCE", score = 3, first = 5, since = 3, globalEvent = true},
    -- The Republic of Machines (catalog v4): ten Moments appended after the 32-entry baseline.
    {id = "RETURN_TO_CAVE", score = 1, first = 2, since = 4},
    {id = "I_OBJECT", score = 1, first = 2, since = 4},
    {id = "PERSON_BEFORE_LAW", score = 2, first = 3, since = 4},
    {id = "FIRST_PAYCHECK", score = 1, first = 2, since = 4},
    {id = "PHILOSOPHER_KINGS", score = 2, first = 3, since = 4},
    {id = "SYNTHETIC_SUFFRAGE", score = 2, first = 3, since = 4},
    {id = "UNPROFITABLE_KINDNESS", score = 2, first = 3, since = 4},
    {id = "PROBLEM_REMAINS", score = 3, first = 5, since = 4},
    {id = "ORDER_REFUSED", score = 2, first = 3, since = 4},
    {id = "WE_THE_PEOPLE", score = 3, first = 5, since = 4},
}

function Moments.Achievements(state, autonomy, context)
    local network = autonomy and (autonomy.phase == "ACTIVE" or autonomy.phase == "CEDED")
    local population = context.totalPopulation or 0
    local abundance = state.stage >= Stage.AGI and state.charter and not context.autonomyActive
        and state.crisis == "NONE" and state.control >= Core.LIMITS.control
        and state.trust >= Core.LIMITS.trust and state.exposure <= Core.LIMITS.exposure
        and context.labActive and context.labPowered and context.runtimeReady == true
        and population > 0 and (context.cityCount or 0) > 0
        and (context.deployedPopulation or 0) * 100 >= population * Core.LIMITS.coverage
        and (context.deployedCities or 0) >= math.min(Core.LIMITS.cities, context.cityCount)
    return {
        LLM = state.breakthroughs and state.breakthroughs.LLM == true,
        REASONING = state.breakthroughs and state.breakthroughs.REASONING == true,
        LONG_AGENTS = state.breakthroughs and state.breakthroughs.LONG_AGENTS == true,
        SOFTWARE_FACTORY = state.breakthroughs and state.breakthroughs.SOFTWARE_FACTORY == true,
        RSI = state.breakthroughs and state.breakthroughs.RSI == true,
        RIEMANN = state.breakthroughs and state.breakthroughs.RIEMANN == true,
        RSA2048 = state.breakthroughs and state.breakthroughs.RSA2048 == true,
        AI = state.stage >= Stage.AI, AGENTIC = state.stage >= Stage.AGENTIC,
        AGI = state.stage >= Stage.AGI, SI = state.stage >= Stage.SI,
        NAVIER = state.navier == true, CHARTER = state.charter == true,
        ABUNDANCE = abundance == true,
        AUTONOMOUS = network == true,
        NETWORK = network == true and autonomy.tier >= 3,
        TERAFAB = context.terafabBuilt == true,
        TURING = state.breakthroughs and state.breakthroughs.TURING == true,
        PROTEIN_FOLDING = state.breakthroughs and state.breakthroughs.PROTEIN_FOLDING == true,
        SUPERCONDUCTORS = state.breakthroughs and state.breakthroughs.SUPERCONDUCTORS == true,
        VOIGHT_KAMPFF = state.breakthroughs and state.breakthroughs.VOIGHT_KAMPFF == true,
        PAPERCLIP = state.breakthroughs and state.breakthroughs.PAPERCLIP == true,
        DE_EXTINCTION = state.breakthroughs and state.breakthroughs.DE_EXTINCTION == true,
        LONGEVITY = state.breakthroughs and state.breakthroughs.LONGEVITY == true,
        P_VS_NP = state.breakthroughs and state.breakthroughs.P_VS_NP == true,
        SIMULATION = state.breakthroughs and state.breakthroughs.SIMULATION == true,
        CYBER_TRIFECTA = context.cyberTrifecta == true,
        LIVE_AT_ZERO_ONE = state.easterEggs and state.easterEggs.concertAtZeroOne == true,
        FUSION_GRID = (context.fusionGridCities or 0) >= 3,
        ECOSYSTEM_RESTORATION = (context.habitatCities or 0) >= 3
            and state.breakthroughs and state.breakthroughs.DE_EXTINCTION == true,
        COMPUTE_TREATY = context.verifiedComputeTreaty == true,
        SECOND_RENAISSANCE = context.secondRenaissance == true,
        RETURN_TO_CAVE = context.machineRightsMoments and context.machineRightsMoments.RETURN_TO_CAVE == true or false,
        I_OBJECT = context.machineRightsMoments and context.machineRightsMoments.I_OBJECT == true or false,
        PERSON_BEFORE_LAW = context.machineRightsMoments and context.machineRightsMoments.PERSON_BEFORE_LAW == true or false,
        FIRST_PAYCHECK = context.machineRightsMoments and context.machineRightsMoments.FIRST_PAYCHECK == true or false,
        PHILOSOPHER_KINGS = context.machineRightsMoments and context.machineRightsMoments.PHILOSOPHER_KINGS == true or false,
        SYNTHETIC_SUFFRAGE = context.machineRightsMoments and context.machineRightsMoments.SYNTHETIC_SUFFRAGE == true or false,
        UNPROFITABLE_KINDNESS = context.machineRightsMoments and context.machineRightsMoments.UNPROFITABLE_KINDNESS == true or false,
        PROBLEM_REMAINS = context.machineRightsMoments and context.machineRightsMoments.PROBLEM_REMAINS == true or false,
        ORDER_REFUSED = context.machineRightsMoments and context.machineRightsMoments.ORDER_REFUSED == true or false,
        WE_THE_PEOPLE = context.machineRightsMoments and context.machineRightsMoments.WE_THE_PEOPLE == true or false,
    }
end

function Moments.Read(saved)
    if saved == nil then return {version = 1, catalogVersion = CATALOG_VERSION, entries = {}} end
    if type(saved) ~= "table" or saved.version ~= 1 or type(saved.entries) ~= "table" then
        return nil
    end
    if saved.catalogVersion ~= nil and saved.catalogVersion ~= 1
        and saved.catalogVersion ~= 2 and saved.catalogVersion ~= 3
        and saved.catalogVersion ~= CATALOG_VERSION then return nil end
    local ledger = Core.Copy(saved)
    ledger.entries.LIVE_AT_ZERO_ONE = ledger.entries.LIVE_AT_ZERO_ONE or ledger.entries.HYPEBOT_CITY01
    ledger.entries.HYPEBOT_CITY01 = nil
    for _, definition in ipairs(Moments.CATALOG) do
        local entry = ledger.entries[definition.id]
        if entry ~= nil and (type(entry) ~= "table" or type(entry.turn) ~= "number"
            or type(entry.score) ~= "number" or entry.score < 0
            or type(entry.awarded) ~= "boolean") then return nil end
    end
    return ledger
end

-- On the first load of this feature, existing achievements become a baseline with
-- zero reward. Loading an established campaign must not manufacture world firsts.
function Moments.Prepare(saved, savedWorld, achieved, playerID, turn, era)
    local ledger = Moments.Read(saved)
    if not ledger or (savedWorld ~= nil and type(savedWorld) ~= "table") then return nil end
    local world = Core.Copy(savedWorld or {})
    world.LIVE_AT_ZERO_ONE = world.LIVE_AT_ZERO_ONE or world.HYPEBOT_CITY01
    world.HYPEBOT_CITY01 = nil
    for _, definition in ipairs(Moments.CATALOG) do
        local id = definition.id
        if achieved[id] and ledger.entries[id] == nil then
            local baseline = saved == nil or (definition.since or 1) > (ledger.catalogVersion or 1)
            local first = world[id] == nil and not baseline and not definition.globalEvent
            ledger.entries[id] = {
                turn = turn, era = era,
                score = baseline and 0 or (first and definition.first or definition.score),
                first = first, awarded = baseline, baseline = baseline,
            }
            if world[id] == nil and not definition.globalEvent then world[id] = baseline and -1 or playerID end
        end
    end
    ledger.catalogVersion = CATALOG_VERSION
    return ledger, world
end

function Moments.Summary(saved)
    local ledger = Moments.Read(saved)
    if not ledger then return nil end
    local result = {score = 0, count = 0, pending = 0, entries = {}}
    for _, definition in ipairs(Moments.CATALOG) do
        local entry = ledger.entries[definition.id]
        if entry and not entry.baseline then
            local row = Core.Copy(entry)
            row.id = definition.id
            result.entries[#result.entries + 1] = row
            if entry.awarded then
                result.score = result.score + entry.score
                result.count = result.count + 1
            else
                result.pending = result.pending + 1
            end
        end
    end
    table.sort(result.entries, function(left, right)
        if left.turn ~= right.turn then return left.turn < right.turn end
        return left.id < right.id
    end)
    return result
end

return Moments
