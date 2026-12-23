-- Score just the first order. A forecast is never a commitment to a second build.
A27GovernorPlanner = {}
local P = A27GovernorPlanner
local Stage = A27Core.STAGES
local specialties = {GROWTH = "FOOD", INDUSTRY = "PRODUCTION", ECONOMY = "GOLD",
    SCIENCE = "SCIENCE", CULTURE = "CULTURE", FAITH = "FAITH", MILITARY = "MILITARY"}

-- Player preferences from the citizen screen supplement the chosen role.
function P.Weights(mode, favored, ignored)
    local weights = {}
    for name, value in pairs(A27Planner.Weights(mode)) do
        if name == specialties[mode] then value = 3.5 end
        if favored[name] then value = value * 1.4 end
        if ignored[name] then value = value * 0.25 end
        weights[name] = value
    end
    return weights
end

function P.Site(adjacency, lost, stage)
    -- The engine handles legality. Prefer empty, low-output land even at equal adjacency.
    local cost = stage == Stage.SI and 0.85 or (stage == Stage.AGI and 0.5 or 0.2)
    return 1.5 * adjacency - lost * cost
end

local function Value(item, ctx)
    local weight = ctx.weights
    local value, reason = 0, "PRIORITY"
    for name, amount in pairs(item.yields or {}) do
        value = value + amount * (weight[name] or 0)
    end
    if item.kind == "UNIT" then
        value = item.combat * (ctx.threat and 0.50 or 0.12)
        if ctx.threat then reason = "DEFENSE" end
    end
    if item.defense and ctx.threat then
        value, reason = value + 34, "DEFENSE"
    end
    if item.power and not ctx.powered then
        value, reason = value + 26, "POWER"
    end
    local food = item.yields and item.yields.FOOD or 0
    if ctx.food < 0 and food > 0 then
        value, reason = value + math.min(4, food) * 10, "FOOD"
    end
    local housing = item.housing or 0
    if ctx.room <= 1 and housing > 0 then
        value, reason = value + 12 + 4 * math.min(4, housing), "HOUSING"
    else
        value = value + housing * (ctx.mode == "GROWTH" and 2 or 0.65)
    end
    local amenities = item.amenities or 0
    if ctx.amenities < 0 and amenities > 0 then
        value, reason = value + 12 + 5 * math.min(3, amenities), "AMENITIES"
    else
        value = value + amenities * 1.5
    end
    if ctx.stage == Stage.SI and (item.neighbors or 0) > 0 then
        value, reason = value + item.neighbors * math.min(8, math.max(2, value * 0.65)), "REGION"
    end
    if item.repair then value, reason = value + 24, "REPAIR" end
    if item.resume then value = value + 6 end
    return value - (item.maintenance or 0) * (ctx.deficit and 1.2 or 0.25), reason
end

-- Compare each branch against its siblings, never add the benefits of incompatible
-- alternatives. Discount a successor by the time to finish it, including its parents.
local function Forecast(item, ctx, depth, elapsed, path)
    if depth == 0 or not item.children then return 0 end
    path[item.name] = true
    local best = 0
    for _, child in ipairs(item.children) do
        if not path[child.name] then
            local finish = elapsed + math.max(1, child.turns)
            local gain = Value(child, ctx) / math.sqrt(finish)
            gain = gain + Forecast(child, ctx, depth - 1, finish, path)
            best = math.max(best, gain)
        end
    end
    path[item.name] = nil
    return best * 0.72
end

function P.Choose(items, ctx)
    local best, score, why = nil, 0, nil
    local depth = ctx.stage == Stage.SI and 2 or (ctx.stage == Stage.AGI and 1 or 0)
    for _, item in ipairs(items) do
        local value, reason = Value(item, ctx)
        local turns = math.max(1, item.turns)
        local immediate = value / math.sqrt(turns)
        local future = Forecast(item, ctx, depth, turns, {})
        local total = immediate + future
        if future > 0 and future >= 0.4 * immediate then reason = "CHAIN" end
        if total > score or (total == score and best and item.name < best.name) then
            best, score, why = item, total, reason
        end
    end
    return best, why
end

return P
