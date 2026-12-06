-- Deterministic rules for the Chip Terafab: regional Compute supply, Datacenter Core
-- production discount, post-AGI fab allocations and capture Requalification.
-- No engine reads or writes belong in this module.
A27Terafab = {}
local T = A27Terafab
local Core = A27Core

T.VERSION = 1
T.PROPERTY = "A27_TERAFAB_V1"
T.OWNERS_PROPERTY = "A27_TERAFAB_OWNERS_V1"
T.BUILDING = "BUILDING_A27_TERAFAB"
T.CAN_BUILD = "BUILDING_A27_CAN_TERAFAB"
T.SUPPLY_1 = "BUILDING_A27_TERAFAB_SUPPLY_1"
T.SUPPLY_2 = "BUILDING_A27_TERAFAB_SUPPLY_2"
T.CORE_DISCOUNT = "BUILDING_A27_TERAFAB_CORE_DISCOUNT"
T.CAN_FRONTIER = "BUILDING_A27_CAN_FAB_FRONTIER"
T.CAN_VERIFIED = "BUILDING_A27_CAN_FAB_VERIFIED"
T.PROJECTS = {
    PROJECT_A27_FAB_FRONTIER = "FRONTIER",
    PROJECT_A27_FAB_VERIFIED = "VERIFIED",
}
T.RULES = {
    range = 6,
    maxCities = 4,
    requalifyTurns = 10,
    verifiedTrust = 5,
    verifiedControlCap = 70,
    verifiedInspection = 18,
}

local function Clamp(value, low, high)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return low
    end
    return math.max(low, math.min(high, math.floor(value)))
end

local function ValidAllocation(value)
    if value == "FRONTIER" or value == "VERIFIED" then return value end
    return "NONE"
end

function T.ScaleTurns(turns, speed)
    return math.max(1, math.ceil(turns * Clamp(speed or 100, 25, 1000) / 100))
end

function T.NewState()
    return {
        version = T.VERSION,
        built = false,
        verifiedTrustGranted = false,
        fabs = {},
        seenTurn = -1,
        seenProjects = {},
    }
end

function T.Normalize(saved)
    if saved == nil then return T.NewState() end
    if type(saved) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    if saved.version ~= nil and type(saved.version) ~= "number" then
        return nil, "INVALID_SAVE_VERSION"
    end
    if saved.version and saved.version > T.VERSION then
        return nil, "UNSUPPORTED_SAVE_VERSION"
    end
    if saved.version ~= T.VERSION then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    local state = T.NewState()
    state.built = saved.built == true
    state.verifiedTrustGranted = saved.verifiedTrustGranted == true
    state.seenTurn = Clamp(saved.seenTurn, -1, 1000000)
    if type(saved.seenProjects) == "table" then
        for key, value in pairs(saved.seenProjects) do
            if type(key) == "string" and value == true then state.seenProjects[key] = true end
        end
    end
    if type(saved.fabs) == "table" then
        for key, entry in pairs(saved.fabs) do
            if type(key) == "string" and type(entry) == "table" then
                state.fabs[key] = {
                    cityId = Clamp(entry.cityId, -1, 100000000),
                    requalifyUntil = Clamp(entry.requalifyUntil, -1, 1000000),
                    allocation = ValidAllocation(entry.allocation),
                }
            end
        end
    end
    return state
end

function T.NormalizeOwners(saved)
    local result = {}
    if type(saved) ~= "table" then return result end
    for key, entry in pairs(saved) do
        if type(key) == "string" and type(entry) == "table" and type(entry.owner) == "number" then
            result[key] = {
                owner = math.floor(entry.owner),
                cityId = Clamp(entry.cityId, -1, 100000000),
            }
        end
    end
    return result
end

-- Called when GameEvents.BuildingConstructed fires for BUILDING_A27_TERAFAB.
-- Legitimate construction (or Gold purchase) earns First Silicon and starts operational
-- immediately without capture Requalification.
function T.OnBuilt(saved, savedOwners, playerID, city)
    local state, failure = T.Normalize(saved)
    if not state then return nil, nil, failure end
    local owners = T.NormalizeOwners(savedOwners)
    local key = Core.CityKey(city)
    if not key then return state, owners end
    state.built = true
    state.fabs[key] = {
        cityId = city.id,
        requalifyUntil = -1,
        allocation = "NONE",
    }
    owners[key] = {owner = playerID, cityId = city.id}
    return state, owners
end

-- Reconciles owned Terafab sites against live city ownership and tracks transfers.
-- Captured Terafabs enter 10 Standard turns of Requalification and reset allocation.
function T.Reconcile(saved, savedOwners, playerID, cities, turn, speed, isCity01)
    local owners = T.NormalizeOwners(savedOwners)
    if isCity01 then
        for _, city in ipairs(cities or {}) do
            local key = Core.CityKey(city)
            if key and city.hasTerafab then
                owners[key] = {owner = playerID, cityId = city.id}
            elseif key and owners[key] and owners[key].owner == playerID then
                owners[key] = nil
            end
        end
        return T.NewState(), owners
    end
    local state, failure = T.Normalize(saved)
    if not state then return nil, nil, failure end
    local ownedCities = {}
    local fabCities = {}
    for _, city in ipairs(cities or {}) do
        local key = Core.CityKey(city)
        if key then
            ownedCities[key] = city
            if city.hasTerafab then fabCities[key] = city end
        end
    end
    for key in pairs(state.fabs) do
        if not fabCities[key] then
            state.fabs[key] = nil
            -- If we still own the city and the building is gone, release the world site record.
            if ownedCities[key] and owners[key] and owners[key].owner == playerID then
                owners[key] = nil
            end
        end
    end
    for key, city in pairs(fabCities) do
        local existing = state.fabs[key]
        local prior = owners[key]
        if existing and (not prior or prior.owner == playerID) then
            existing.cityId = city.id
            owners[key] = {owner = playerID, cityId = city.id}
        elseif prior and prior.owner ~= playerID then
            state.fabs[key] = {
                cityId = city.id,
                requalifyUntil = (turn or 0) + T.ScaleTurns(T.RULES.requalifyTurns, speed),
                allocation = "NONE",
            }
            owners[key] = {owner = playerID, cityId = city.id}
        else
            state.fabs[key] = {
                cityId = city.id,
                requalifyUntil = -1,
                allocation = "NONE",
            }
            owners[key] = {owner = playerID, cityId = city.id}
        end
    end
    return state, owners
end

function T.IsOperational(fab, city, turn)
    if not fab or not city then return false end
    if not city.terafabIntact or not city.izIntact or not city.terafabPowered then
        return false
    end
    return (turn or 0) >= (fab.requalifyUntil or -1)
end

local function DefaultDistance(x1, y1, x2, y2)
    return math.max(math.abs(x1 - x2), math.abs(y1 - y2))
end

-- Evaluates live regional Chip Supply, Chip-ready Core discount and active allocations.
-- Breach has no effect on Terafab hardware.
function T.Evaluate(state, cities, turn, inAccord, distanceFn)
    local dist = distanceFn or DefaultDistance
    local result = {
        ownedFabCount = 0,
        supply = {},
        discount = {},
        verifiedActive = false,
        frontierActive = false,
        operationalFabs = {},
        requalifying = {},
    }
    if not state then return result end
    local activeFabs = {}
    for _, city in ipairs(cities or {}) do
        local key = Core.CityKey(city)
        if key and city.hasTerafab then
            result.ownedFabCount = result.ownedFabCount + 1
            local fab = state.fabs[key]
            if fab then
                if (turn or 0) < (fab.requalifyUntil or -1) then
                    result.requalifying[key] = fab.requalifyUntil - (turn or 0)
                elseif T.IsOperational(fab, city, turn) then
                    local amount = (fab.allocation == "FRONTIER" and not inAccord) and 2 or 1
                    result.operationalFabs[key] = fab
                    if fab.allocation == "VERIFIED" then result.verifiedActive = true end
                    if amount == 2 then result.frontierActive = true end
                    activeFabs[#activeFabs + 1] = {
                        key = key,
                        cityId = city.id,
                        izX = city.izX ~= nil and city.izX or city.x,
                        izY = city.izY ~= nil and city.izY or city.y,
                        amount = amount,
                    }
                end
            end
        end
    end
    -- Process stronger (Frontier) fabs before base fabs, then ascending host city ID,
    -- so overlapping captured fabs never double-supply and always apply deterministic priority.
    table.sort(activeFabs, function(left, right)
        if left.amount ~= right.amount then return left.amount > right.amount end
        return left.cityId < right.cityId
    end)
    for _, fab in ipairs(activeFabs) do
        local candidates = {}
        for _, target in ipairs(cities or {}) do
            local targetKey = Core.CityKey(target)
            if targetKey then
                local d = dist(fab.izX, fab.izY, target.x, target.y)
                if d <= T.RULES.range then
                    result.discount[targetKey] = true
                    if target.center and target.powered and result.supply[targetKey] == nil then
                        candidates[#candidates + 1] = {
                            key = targetKey,
                            id = target.id,
                            distance = d,
                        }
                    end
                end
            end
        end
        table.sort(candidates, function(left, right)
            if left.distance ~= right.distance then return left.distance < right.distance end
            return left.id < right.id
        end)
        for index = 1, math.min(T.RULES.maxCities, #candidates) do
            result.supply[candidates[index].key] = fab.amount
        end
    end
    return result
end

function T.CanProject(state, main, ending, projectType, context)
    local kind = T.PROJECTS[projectType]
    if not kind then return false, "UNKNOWN_PROJECT" end
    if main and main.victory then return false, "VICTORY_ALREADY_EARNED" end
    if not main or (main.stage or 0) < Core.STAGES.AGI then return false, "NEEDS_AGI" end
    if not state then return false, "NEEDS_TERAFAB" end
    local city = context and context.city
    if not city then return false, "NEEDS_CITY" end
    local key = Core.CityKey(city)
    if not key then return false, "NEEDS_CITY" end
    if not context.completed and context.turn ~= nil and state.seenTurn == context.turn
        and state.seenProjects[key .. ":" .. projectType] then
        return false, "PROJECT_ALREADY_COMPLETED_THIS_TURN"
    end
    local fab = state and state.fabs and state.fabs[key]
    if not fab or not city.hasTerafab then return false, "NEEDS_TERAFAB" end
    if not context.completed then
        if (context.turn or 0) < (fab.requalifyUntil or -1) then
            return false, "TERAFAB_REQUALIFYING"
        end
        if not city.terafabIntact or not city.izIntact or not city.terafabPowered then
            return false, "NEEDS_TERAFAB"
        end
        if fab.allocation == kind then return false, "FAB_ALREADY_ALLOCATED" end
        if kind == "FRONTIER" and ending and (ending.sponsor or -1) >= 0 then
            return false, "ACCORD_BLOCKS_FRONTIER"
        end
    end
    return true, "READY"
end

function T.ApplyProject(saved, main, ending, projectType, context)
    local state, failure = T.Normalize(saved)
    if not state then return nil, false, failure, {} end
    local allowed, reason = T.CanProject(state, main, ending, projectType, context)
    if not allowed then return state, false, reason, {} end
    local turn = context.turn or 0
    if turn < state.seenTurn then return state, false, "STALE_EVENT", {} end
    if state.seenTurn ~= turn then state.seenTurn, state.seenProjects = turn, {} end
    local key = Core.CityKey(context.city)
    local eventKey = key .. ":" .. projectType
    if state.seenProjects[eventKey] then return state, false, "DUPLICATE_EVENT", {} end
    state.seenProjects[eventKey] = true
    local kind = T.PROJECTS[projectType]
    -- Completing one allocation replaces the other across the civilization's fabs
    -- so capturing a second fab cannot combine Frontier and Verified simultaneously.
    for siteKey, fab in pairs(state.fabs) do
        if siteKey == key then
            fab.allocation = kind
        elseif fab.allocation ~= kind then
            fab.allocation = "NONE"
        end
    end
    local effects = {}
    if kind == "VERIFIED" and not state.verifiedTrustGranted then
        state.verifiedTrustGranted = true
        effects.trust = T.RULES.verifiedTrust
    end
    local message = kind == "FRONTIER" and "FAB_FRONTIER" or "FAB_VERIFIED"
    return state, true, "APPLIED", effects, message
end

return T
