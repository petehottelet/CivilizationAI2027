-- Anthrocompute Commons: pure participation rules shared by gameplay, the Trust tooltip
-- and the offline tests. Volunteers cannot be conscripted: the Commons contributes only
-- while its city is at least Content and the empire's AI program is trusted and uncoerced.
-- Native SQL supplies every yield through four internal participation tiers; this module
-- only decides how many tiers a city holds. All numbers are game abstractions.
A27Commons = {}
local C = A27Commons

C.DISTRICT = "DISTRICT_A27_ANTHROCOMPUTE_COMMONS"
C.TIERS = {
    "BUILDING_A27_COMMONS_READING_CIRCLES",
    "BUILDING_A27_COMMONS_OPEN_SEMINARS",
    "BUILDING_A27_COMMONS_CIVIC_ASSEMBLY",
    "BUILDING_A27_COMMONS_LIT_BEACON",
}
C.SERVICES = {
    "BUILDING_A27_PUBLIC_SERVICE",
    "BUILDING_A27_UNIVERSAL_TOKEN_ALLOWANCE_SERVICE",
}
C.MACHINE_TRAIT = "TRAIT_A27_CITY01"
C.STATE_PROPERTY = "A27_COMMONS_STATE"
C.REASON_PROPERTY = "A27_COMMONS_REASON"
C.LEVEL_PROPERTY = "A27_COMMONS_LEVEL"
C.LEDGER_PROPERTY = "A27_COMMONS_LEDGER_V1"
C.MAX_LEVEL = #C.TIERS
C.TRUST_FLOOR = 50
C.COERCIVE_EXPOSURE = 70
C.POPULATION_STEPS = {10, 20}
C.CULTURE_PER_LEVEL = 2
C.COMPUTE_PER_LEVEL = 1
C.TRUST_SHARED_LEVELS = 8
-- Matches the engine's Happinesses table; the runtime reads the live rows when present.
C.DEFAULT_MOOD = {happy = 3, ecstatic = 5}

local function Number(value, fallback)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return fallback
    end
    return value
end

local function Result(state, reason, level)
    return {
        state = state, reason = reason, level = level,
        culture = level * C.CULTURE_PER_LEVEL, compute = level * C.COMPUTE_PER_LEVEL,
    }
end

-- Why a society has stopped being one people volunteer for. Nil when it has not.
function C.Coercion(snapshot)
    if snapshot.suppressed == true then return "SUPPRESSION" end
    if snapshot.ceded == true then return "CEDED" end
    if snapshot.crisis == "BREACH" then return "BREACH" end
    if snapshot.mode == "DELEGATED"
        and Number(snapshot.exposure, 0) >= C.COERCIVE_EXPOSURE then
        return "DELEGATED"
    end
    return nil
end

-- One step each for 10 and 20 Citizens, one for Happy, two for Ecstatic and one for an
-- active post-labor service, on top of the first tier every active Commons holds.
function C.Participation(snapshot)
    local level = 1
    local population = Number(snapshot.population, 0)
    for _, threshold in ipairs(C.POPULATION_STEPS) do
        if population >= threshold then level = level + 1 end
    end
    local surplus = Number(snapshot.amenitySurplus, 0)
    local happy = Number(snapshot.happyAt, C.DEFAULT_MOOD.happy)
    local ecstatic = Number(snapshot.ecstaticAt, C.DEFAULT_MOOD.ecstatic)
    if surplus >= ecstatic then
        level = level + 2
    elseif surplus >= happy then
        level = level + 1
    end
    if snapshot.hasService == true then level = level + 1 end
    return math.max(1, math.min(C.MAX_LEVEL, level))
end

-- Pure decision. A dormant Commons keeps its district and adjacency and loses every tier.
-- Order: none > pillaged > construction > the first unmet condition > active.
function C.Resolve(snapshot)
    if not snapshot or not snapshot.hasDistrict then return Result("none", nil, 0) end
    if snapshot.districtPillaged == true then return Result("pillaged", "PILLAGED", 0) end
    if not snapshot.districtComplete then return Result("construction", "CONSTRUCTION", 0) end
    if snapshot.humanOwner ~= true then return Result("dormant", "MACHINE_RULE", 0) end
    if Number(snapshot.stage, 0) < 1 then return Result("dormant", "NO_MODEL", 0) end
    if C.Coercion(snapshot) then return Result("dormant", "COERCION", 0) end
    if Number(snapshot.trust, 0) < C.TRUST_FLOOR then return Result("dormant", "TRUST", 0) end
    if Number(snapshot.amenitySurplus, 0) < 0 then return Result("dormant", "AMENITIES", 0) end
    return Result("active", nil, C.Participation(snapshot))
end

-- Trust earned per Standard turn from every active Commons in one empire.
function C.TrustGain(totalLevels)
    local total = math.floor(Number(totalLevels, 0))
    if total >= C.TRUST_SHARED_LEVELS then return 2 end
    if total >= 1 then return 1 end
    return 0
end

-- Advances the per-player ledger once per game turn and scales by game speed exactly as
-- the main program does. Returns the next ledger and the Trust earned this turn.
function C.AdvanceLedger(saved, turn, speed, totalLevels)
    local ledger = {turn = -1, budget = 0}
    if type(saved) == "table" then
        ledger.turn = math.floor(Number(saved.turn, -1))
        ledger.budget = math.max(0, math.floor(Number(saved.budget, 0)))
    end
    turn = math.floor(Number(turn, 0))
    if turn <= ledger.turn then return ledger, 0 end
    ledger.turn = turn
    local pace = math.max(25, math.min(1000, math.floor(Number(speed, 100))))
    local gain = C.TrustGain(totalLevels)
    -- Settle the whole saved balance in constant time, even after a speed change.
    local budget = ledger.budget + 100
    ledger.budget = budget % pace
    return ledger, math.floor(budget / pace) * gain
end

-- Text key suffix for a city's status line: ACTIVE, or the dormancy reason.
function C.StatusKey(state, reason)
    if state == "active" then return "ACTIVE" end
    if state == "none" or state == nil then return nil end
    return reason and reason ~= "" and reason or "DORMANT"
end

return C
