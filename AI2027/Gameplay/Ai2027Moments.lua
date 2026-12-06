-- Historic milestones are deterministic and saved separately from program capability.
-- The gameplay adapter awards native Era Score; this module never calls the engine.
A27Moments = {}
local Moments = A27Moments
local Core = A27Core
local Stage = Core.STAGES

Moments.PROPERTY = "A27_MOMENTS_V1"
Moments.WORLD_PROPERTY = "A27_WORLD_FIRSTS_V1"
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
    }
end

function Moments.Read(saved)
    if saved == nil then return {version = 1, entries = {}} end
    if type(saved) ~= "table" or saved.version ~= 1 or type(saved.entries) ~= "table" then
        return nil
    end
    local ledger = Core.Copy(saved)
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
    for _, definition in ipairs(Moments.CATALOG) do
        local id = definition.id
        if achieved[id] and ledger.entries[id] == nil then
            local baseline = saved == nil
            local first = world[id] == nil and not baseline
            ledger.entries[id] = {
                turn = turn, era = era,
                score = baseline and 0 or (first and definition.first or definition.score),
                first = first, awarded = baseline, baseline = baseline,
            }
            if world[id] == nil then world[id] = baseline and -1 or playerID end
        end
    end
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
