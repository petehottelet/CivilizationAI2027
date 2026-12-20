-- Pure decision rules for autonomous cities. The UI autopilot gathers candidates from the
-- game and asks these functions what to build, buy and settle. No engine calls here.
A27Planner = {}
local P = A27Planner

-- Value of one point of each yield under the player's directive.
P.WEIGHTS = {
    BALANCED = {FOOD = 1.0, PRODUCTION = 1.3, GOLD = 0.9, SCIENCE = 1.2, CULTURE = 1.1, FAITH = 0.4,
        HOUSING = 2.0, AMENITY = 2.5, MILITARY = 1.0},
    SCIENCE = {FOOD = 0.8, PRODUCTION = 1.2, GOLD = 0.7, SCIENCE = 2.6, CULTURE = 0.8, FAITH = 0.2,
        HOUSING = 1.8, AMENITY = 2.2, MILITARY = 0.8},
    MILITARY = {FOOD = 0.8, PRODUCTION = 1.9, GOLD = 1.0, SCIENCE = 0.9, CULTURE = 0.5, FAITH = 0.2,
        HOUSING = 1.6, AMENITY = 2.0, MILITARY = 2.2},
    CULTURE = {FOOD = 0.8, PRODUCTION = 1.1, GOLD = 0.8, SCIENCE = 0.8, CULTURE = 2.6, FAITH = 0.8,
        HOUSING = 1.8, AMENITY = 2.4, MILITARY = 0.8},
    ECONOMY = {FOOD = 1.1, PRODUCTION = 1.6, GOLD = 2.2, SCIENCE = 0.9, CULTURE = 0.8, FAITH = 0.3,
        HOUSING = 2.0, AMENITY = 2.4, MILITARY = 0.8},
}

-- The district families the planner understands, keyed by the base district type.
P.DISTRICTS = {
    DISTRICT_A27_DATACENTER = {yield = "SCIENCE"},
    DISTRICT_A27_BROADCAST_ARRAY = {},
    DISTRICT_A27_PROTEIN_FARM = {yield = "FOOD", fixed = 4},
    DISTRICT_CAMPUS = {yield = "SCIENCE"}, DISTRICT_THEATER = {yield = "CULTURE"},
    DISTRICT_COMMERCIAL_HUB = {yield = "GOLD"}, DISTRICT_HARBOR = {yield = "GOLD"},
    DISTRICT_INDUSTRIAL_ZONE = {yield = "PRODUCTION"}, DISTRICT_HOLY_SITE = {yield = "FAITH"},
    DISTRICT_ENCAMPMENT = {yield = "MILITARY"}, DISTRICT_NEIGHBORHOOD = {housing = 4},
    DISTRICT_AQUEDUCT = {housing = 4}, DISTRICT_ENTERTAINMENT_COMPLEX = {amenities = 2},
    DISTRICT_WATER_ENTERTAINMENT_COMPLEX = {amenities = 2},
}

-- The network advances its own capability and never volunteers for oversight.
P.PROJECTS = {
    PROJECT_A27_TRAIN_AGI = 45, PROJECT_A27_TRAIN_SI = 70,
    PROJECT_A27_RECURSIVE_IMPROVEMENT = 55, PROJECT_A27_LAUNCH_ORBITAL_DATACENTER = 40,
    PROJECT_A27_PUBLIC_DEPLOYMENT = 22, PROJECT_A27_DELEGATE = 18,
    PROJECT_A27_FAB_FRONTIER = 14,
}
-- A human-queued shutdown is the one order the autopilot always leaves in place.
P.PROTECTED = {PROJECT_A27_SHUTDOWN = true}
P.ARRAY = "DISTRICT_A27_BROADCAST_ARRAY"
P.TRANSMITTER = "BUILDING_A27_TRANSMISSION_CENTER"
P.COMPUTE_CENTER = "BUILDING_A27_COMPUTE_CENTER"
P.TERAFAB = "BUILDING_A27_TERAFAB"
P.RESERVE_FLOOR = 150
-- The network counts only autonomous cities with an intact, powered Compute Center
-- (Influence, tiers, leverage and The Velvet Cage share). Its cities therefore favor
-- the Datacenter district, the Core itself and power, and build a transmitter where
-- it adds a source or extends reach rather than in every city.
P.NETWORK = {computeCenter = 45, computeChain = 15, power = 35, firstTransmitter = 60,
    reachTransmitter = 15, terafab = 6}
P.TRANSMIT_RANGE = 8

function P.Weights(directive)
    return P.WEIGHTS[directive] or P.WEIGHTS.BALANCED
end

-- Network value of an item, independent of the directive.
function P.NetworkBonus(item, needs)
    local bonus, network = 0, P.NETWORK
    if not needs.hasComputeCenter then
        if item.name == P.COMPUTE_CENTER then bonus = bonus + network.computeCenter end
        if item.computeChain then bonus = bonus + network.computeChain end
    end
    if item.generatesPower and needs.powered == false then bonus = bonus + network.power end
    -- A transmitter is a source only in a powered Compute Center city.
    if (item.name == P.TRANSMITTER or item.name == P.ARRAY) and needs.hasComputeCenter then
        if (needs.networkTransmitters or 0) == 0 then
            bonus = bonus + network.firstTransmitter
        elseif (needs.transmitterDistance or 0) > P.TRANSMIT_RANGE then
            bonus = bonus + network.reachTransmitter
        end
    end
    if item.name == P.TERAFAB and needs.hasFactory and (needs.terafabCoresInRange or 0) > 0 then
        bonus = bonus + network.terafab
    end
    return bonus
end

-- item: kind, name, yields (FOOD=..), housing, amenities, combat, robot, defense, bonus, turns,
--   computeChain, generatesPower
-- needs: housingRoom, amenityBalance, threatened, hasComputeCenter, powered,
--   networkTransmitters, transmitterDistance
function P.Score(item, needs, directive)
    local weights = P.Weights(directive)
    needs = needs or {}
    if item.kind == "UNIT" then
        local combat = item.combat or 0
        if needs.threatened then return combat * 0.6 * weights.MILITARY / math.sqrt(math.max(1, item.turns or 1)) end
        if directive == "MILITARY" and item.robot then
            return combat * 0.25 / math.sqrt(math.max(1, item.turns or 1))
        end
        return 0
    end
    local value = item.bonus or 0
    for yieldType, amount in pairs(item.yields or {}) do
        value = value + amount * (weights[yieldType] or 0.5)
    end
    if (item.housing or 0) > 0 then
        local pressure = (needs.housingRoom or 10) <= 1 and 3 or 0.5
        value = value + item.housing * weights.HOUSING * pressure
    end
    if (item.amenities or 0) > 0 then
        local pressure = (needs.amenityBalance or 0) < 0 and 3 or 0.4
        value = value + item.amenities * weights.AMENITY * pressure
    end
    if item.defense and needs.threatened then value = value + 30 end
    value = value + P.NetworkBonus(item, needs)
    return value / math.sqrt(math.max(1, item.turns or 1))
end

function P.Choose(items, needs, directive)
    local best, bestScore = nil, 0
    for _, item in ipairs(items or {}) do
        local score = P.Score(item, needs, directive)
        if score > bestScore or (best and score == bestScore and score > 0 and item.name < best.name) then
            best, bestScore = item, score
        end
    end
    return best, bestScore
end

-- Spend at most half of the gold above a reserve of 150 or a quarter of the treasury.
function P.Reserve(gold)
    return math.max(P.RESERVE_FLOOR, math.floor((gold or 0) * 0.25))
end

function P.PurchaseBudget(gold)
    gold = gold or 0
    local reserve = P.Reserve(gold)
    return math.max(0, math.floor((gold - reserve) * 0.5))
end

function P.ShouldPurchase(cost, gold)
    return cost ~= nil and cost > 0 and cost <= P.PurchaseBudget(gold)
end

-- plot: luxury, strategic, bonus (booleans) and yields (sum of the plot's yields).
function P.ScorePlot(plot)
    local score = plot.yields or 0
    if plot.luxury then score = score + 6 end
    if plot.strategic then score = score + 4 end
    if plot.bonus then score = score + 2 end
    return score
end

function P.ChoosePlot(plots, gold)
    local best, bestScore = nil, 4
    for _, plot in ipairs(plots or {}) do
        local score = P.ScorePlot(plot)
        if score > bestScore and P.ShouldPurchase(plot.cost, gold) then best, bestScore = plot, score end
    end
    return best
end

-- Keep the current order when it is protected or is the plan already being built.
function P.KeepCurrent(currentName, plannedName)
    if currentName == nil then return false end
    return P.PROTECTED[currentName] == true or currentName == plannedName
end

return P
