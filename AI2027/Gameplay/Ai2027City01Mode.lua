-- Deterministic rules for the City 01: Awakening late-game mode.
-- Pure logic only; native Civ VI objects and mutations live in Ai2027City01ModeRuntime.lua.
A27City01Mode = {}
local M = A27City01Mode
local Core = A27Core

M.VERSION = 1
M.PROPERTY = "A27_CITY01_MODE_V1"
M.ACTIVE_PROPERTY = "A27_CITY01_MODE_ACTIVE"
M.PLAYER_PROPERTY = "A27_CITY01_MODE_PLAYER"
M.HERO_PROPERTY = "A27_CITY01_MODE_HERO"
M.CONFIG_ID = "GAMEMODE_A27_CITY01"
M.HERO_CONFIG_ID = "A27_CITY01_HERO"
M.DEFAULT_HERO = "ARCHON"
M.HEROES = {
    ARCHON = "UNIT_A27_ZERO_ONE_ARCHON",
    MECHAGODZILLA = "UNIT_A27_MECHAGODZILLA",
}
M.HERO_NAME_KEYS = {
    ARCHON = "LOC_A27_CITY01_HERO_ARCHON_NAME",
    MECHAGODZILLA = "LOC_A27_CITY01_HERO_MECHAGODZILLA_NAME",
}
M.CORE_BUILDING = "BUILDING_A27_CITY01_MODE_CORE"
M.OVERSEER_UNIT = "UNIT_A27_COORDINATION_FRAME"
M.OVERSEER_MAX_CHARGES = 4
M.OVERSEER_RECHARGE_TURNS = 10
M.OVERSEER_PRODUCTION_PERCENT = 25
M.OVERSEER_PRODUCTION_MIN = 12

-- Barren terrain preference weights for spawning City 01 in unclaimed wastelands
-- (remote deserts and sub-zero Arctic snow/tundra are weighted equally).
M.BARREN_TERRAINS = {
    TERRAIN_DESERT = 45,
    TERRAIN_DESERT_HILLS = 45,
    TERRAIN_SNOW = 45,
    TERRAIN_SNOW_HILLS = 45,
    TERRAIN_TUNDRA = 40,
    TERRAIN_TUNDRA_HILLS = 40,
}

-- Verified remote barren and polar spawn enclaves on Firaxis's True Start Location Earth maps.
-- Each site is passable land with generous buildable neighbors (>= 12-18 in rings 1-2) and far
-- from all 9 TSL rival capitals; one is chosen per match via Game.GetRandNum on Turn 1.
M.TSL_EARTH_ENCLAVES = {
    HUGE = {
        mapMatch = "TSLWorldMapHuge_XP2",
        width = 130,
        height = 66,
        sites = {
            {
                id = "ARABIAN_DESERT",
                name = "Arabian Empty Quarter",
                x = 78,
                y = 36,
                plot = 4758,
                terrain = "TERRAIN_DESERT",
            },
            {
                id = "ARCTIC_SIBERIA",
                name = "Arctic Siberia",
                x = 116,
                y = 62,
                plot = 8176,
                terrain = "TERRAIN_SNOW",
            },
            {
                id = "CANADIAN_ARCTIC",
                name = "Canadian High Arctic",
                x = 22,
                y = 59,
                plot = 7692,
                terrain = "TERRAIN_SNOW",
            },
            {
                id = "AUSTRALIAN_OUTBACK",
                name = "Australian Outback",
                x = 108,
                y = 18,
                plot = 2448,
                terrain = "TERRAIN_DESERT",
            },
            {
                id = "DEEP_SAHARA",
                name = "Deep Sahara",
                x = 62,
                y = 36,
                plot = 4742,
                terrain = "TERRAIN_DESERT",
            },
        },
    },
    STANDARD = {
        mapMatch = "TSLEarthStandard_XP2",
        width = 84,
        height = 54,
        sites = {
            {
                id = "ARABIAN_DESERT",
                name = "Arabian Empty Quarter",
                x = 50,
                y = 32,
                plot = 2738,
                terrain = "TERRAIN_DESERT",
            },
            {
                id = "ARCTIC_SIBERIA",
                name = "Arctic Siberia",
                x = 69,
                y = 50,
                plot = 4269,
                terrain = "TERRAIN_TUNDRA",
            },
            {
                id = "CANADIAN_ARCTIC",
                name = "Canadian High Arctic",
                x = 14,
                y = 51,
                plot = 4298,
                terrain = "TERRAIN_SNOW",
            },
            {
                id = "AUSTRALIAN_OUTBACK",
                name = "Australian Outback",
                x = 70,
                y = 14,
                plot = 1246,
                terrain = "TERRAIN_DESERT",
            },
            {
                id = "DEEP_SAHARA",
                name = "Deep Sahara",
                x = 37,
                y = 30,
                plot = 2557,
                terrain = "TERRAIN_DESERT",
            },
        },
    },
}

M.RULES = {
    city01Population = 100,
    city01Gold = 500,
    city01Compute = 30,
    city01Aluminum = 80,
    city01Oil = 20,
    city01Uranium = 20,
    rivalMinCities = 5,
    rivalMaxCities = 7,
    rivalCapitalPop = 16,
    rivalSatellitePop = 11,
    rivalGold = 1800,
    rivalCompute = 30,
    rivalAluminum = 45,
    rivalOil = 100,
    rivalCoal = 30,
    rivalUranium = 20,
    cityStatePop = 10,
    minCitySpacing = 4,
    city01BufferDistance = 6,
    preferredBarrenDistance = 6,
    minBuildableNeighbors = 4,
    preferredBuildableNeighbors = 6,
    rivalMinExpansionDist = 4,
    rivalMaxExpansionDist = 14,
}

-- Late-game endpoints (prerequisites granted recursively by the runtime adapter).
-- City 01 awakens directly at Superintelligence (Advanced AI + Robotics unlocked).
M.CITY01_TECHS = {
    "TECH_ADVANCED_AI",
    "TECH_ROBOTICS",
    "TECH_TELECOMMUNICATIONS",
    "TECH_SATELLITES",
    "TECH_LASERS",
    "TECH_COMPOSITES",
    "TECH_GUIDANCE_SYSTEMS",
    "TECH_ADVANCED_FLIGHT",
    "TECH_NUCLEAR_FISSION",
    "TECH_COMBINED_ARMS",
    "TECH_COMPUTERS",
    "TECH_ELECTRICITY",
    "TECH_SYNTHETIC_MATERIALS",
    "TECH_PLASTICS",
}

-- Rival major empires begin thriving on the doorstep of the AI frontier.
M.RIVAL_TECHS = {
    "TECH_TELECOMMUNICATIONS",
    "TECH_SATELLITES",
    "TECH_COMPOSITES",
    "TECH_GUIDANCE_SYSTEMS",
    "TECH_ADVANCED_FLIGHT",
    "TECH_NUCLEAR_FISSION",
    "TECH_COMBINED_ARMS",
    "TECH_COMPUTERS",
    "TECH_ELECTRICITY",
    "TECH_SYNTHETIC_MATERIALS",
    "TECH_PLASTICS",
    "TECH_ROCKETRY",
}

-- City-states begin in the late Modern / Atomic era with modern garrisons.
M.CITY_STATE_TECHS = {
    "TECH_ELECTRICITY",
    "TECH_PLASTICS",
    "TECH_COMBINED_ARMS",
    "TECH_FLIGHT",
    "TECH_RADIO",
    "TECH_CHEMISTRY",
    "TECH_STEEL",
    "TECH_REPLACEABLE_PARTS",
}

M.LATE_CIVICS = {
    "CIVIC_IDEOLOGY",
    "CIVIC_NUCLEAR_PROGRAM",
    "CIVIC_COLD_WAR",
    "CIVIC_PROFESSIONAL_SPORTS",
    "CIVIC_MASS_MEDIA",
    "CIVIC_MOBILIZATION",
    "CIVIC_CAPITALISM",
    "CIVIC_CONSERVATION",
    "CIVIC_CULTURAL_HERITAGE",
    "CIVIC_SPACE_RACE",
    "CIVIC_SUFFRAGE",
    "CIVIC_TOTALITARIANISM",
    "CIVIC_CLASS_STRUGGLE",
}

M.CITY01_UNITS = {
    "UNIT_A27_COORDINATION_FRAME",
    "UNIT_A27_PATHFINDER_SCOUT",
    "UNIT_A27_VANGUARD",
    "UNIT_A27_SUPPRESSOR",
    "UNIT_A27_HUMANOID_WORKER",
    "UNIT_A27_HUMANOID_WORKER",
    "UNIT_SETTLER",
}

M.RIVAL_UNITS = {
    "UNIT_MECHANIZED_INFANTRY",
    "UNIT_MECHANIZED_INFANTRY",
    "UNIT_MODERN_ARMOR",
    "UNIT_MODERN_ARMOR",
    "UNIT_ROCKET_ARTILLERY",
    "UNIT_MOBILE_SAM",
    "UNIT_A27_REMOTE_ARMOR",
    "UNIT_A27_GUARDIAN",
    "UNIT_A27_SENTINEL_DRONE",
    "UNIT_BUILDER",
    "UNIT_BUILDER",
}

M.RIVAL_AGENTIC_UNITS = {
    "UNIT_A27_ADVANCED_ARMOR",
    "UNIT_A27_PRECISION_DRONE",
    "UNIT_A27_AUTONOMOUS_INFANTRY",
}

M.RIVAL_SATELLITE_UNITS = {
    "UNIT_MODERN_ARMOR",
    "UNIT_ROCKET_ARTILLERY",
    "UNIT_A27_REMOTE_ARMOR",
    "UNIT_A27_AUTONOMOUS_INFANTRY",
}

M.RIVAL_NAVAL_UNITS = {
    "UNIT_NUCLEAR_SUBMARINE",
    "UNIT_MISSILE_CRUISER",
}

M.RIVAL_AIR_UNITS = {
    "UNIT_JET_FIGHTER",
}

M.CITY_STATE_UNITS = {
    "UNIT_INFANTRY",
    "UNIT_INFANTRY",
    "UNIT_AT_CREW",
}

local function Copy(value)
    if Core and Core.Copy then return Core.Copy(value) end
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do copy[k] = Copy(v) end
    return copy
end

local function ValidNumber(value)
    return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

function M.Key(city)
    if not city or city.x == nil or city.y == nil then return nil end
    return tostring(city.x) .. ":" .. tostring(city.y)
end

function M.NormalizeHero(value)
    if type(value) == "string" then
        local upper = string.upper(value)
        if M.HEROES[upper] then return upper end
    end
    return M.DEFAULT_HERO
end

function M.HeroUnitType(hero)
    return M.HEROES[M.NormalizeHero(hero)]
end

function M.HeroNameKey(hero)
    return M.HERO_NAME_KEYS[M.NormalizeHero(hero)]
end

function M.OverseerProductionBonus(cityBaseProduction)
    local base = math.max(0, tonumber(cityBaseProduction) or 0)
    local scaled = math.floor(base * M.OVERSEER_PRODUCTION_PERCENT / 100 + 0.5)
    return math.max(M.OVERSEER_PRODUCTION_MIN, scaled)
end

function M.OverseerRechargeReadyTurn(spentTurn)
    return math.floor(tonumber(spentTurn) or 0) + M.OVERSEER_RECHARGE_TURNS
end

function M.OverseerChargesReady(currentTurn, readyTurn)
    if readyTurn == nil then return false end
    return (tonumber(currentTurn) or 0) >= tonumber(readyTurn)
end

function M.NewState()
    return {
        version = M.VERSION,
        bootstrapped = false,
        turn = -1,
        playerID = -1,
        origin = nil,
        rivalCount = 0,
        cityStateCount = 0,
        hero = M.DEFAULT_HERO,
        siNotified = false,
        status = "PENDING",
    }
end

function M.Normalize(saved)
    if saved == nil then return M.NewState() end
    if type(saved) ~= "table" or saved.version ~= M.VERSION then
        return nil, "INCOMPATIBLE"
    end
    local state = Copy(saved)
    if state.siNotified == nil then state.siNotified = false end
    if state.status == nil then state.status = state.bootstrapped and "ACTIVE" or "PENDING" end
    if state.hero == nil then
        state.hero = M.DEFAULT_HERO
    elseif type(state.hero) ~= "string" or not M.HEROES[string.upper(state.hero)] then
        return nil, "INCOMPATIBLE"
    else
        state.hero = string.upper(state.hero)
    end
    if type(state.bootstrapped) ~= "boolean" or type(state.siNotified) ~= "boolean"
        or type(state.status) ~= "string" then
        return nil, "INCOMPATIBLE"
    end
    for _, key in ipairs({"turn", "playerID", "rivalCount", "cityStateCount"}) do
        if not ValidNumber(state[key]) then return nil, "INCOMPATIBLE" end
    end
    if state.bootstrapped then
        if state.playerID < 0 or type(state.origin) ~= "table"
            or not ValidNumber(state.origin.id)
            or not ValidNumber(state.origin.x)
            or not ValidNumber(state.origin.y) then
            return nil, "INCOMPATIBLE"
        end
    end
    return state
end

-- Determine how many cities each thriving rival major empire should hold for a given map.
function M.TargetRivalCities(plotCount, majorCount)
    local plots = tonumber(plotCount) or 2600
    local majors = math.max(1, tonumber(majorCount) or 6)
    local plotsPerMajor = plots / majors
    if plotsPerMajor >= 620 then return M.RULES.rivalMaxCities end
    if plotsPerMajor >= 450 then return 6 end
    return M.RULES.rivalMinCities
end

-- Top 2 rival powers start at Agentic AI (Stage 2); remaining rivals at Applied AI (Stage 1).
function M.RivalAIStage(rivalRank)
    if (tonumber(rivalRank) or 99) <= 2 then return 2 end
    return 1
end

-- Deterministic late-game population for thriving rival empires.
function M.RivalCityPopulation(isCapital, cityIndex, playerID)
    local salt = ((tonumber(playerID) or 0) * 3 + (tonumber(cityIndex) or 1) * 5) % 5
    if isCapital then
        return 14 + salt -- 14..18
    end
    return 9 + salt -- 9..13
end

function M.IsBarrenTerrain(terrainType)
    return terrainType ~= nil and M.BARREN_TERRAINS[terrainType] ~= nil
end

-- Score fertile expansion sites for thriving rival empires (opposite of City 01's barren bias).
function M.ScoreRivalExpansionSite(site)
    if not site or not site.legal or site.owned or site.occupied or site.water
        or site.impassable or site.wonder then
        return nil
    end
    local spacing = site.distance or 0
    local capDist = site.capitalDistance or 0
    if spacing < M.RULES.minCitySpacing then return nil end
    if capDist < M.RULES.rivalMinExpansionDist or capDist > M.RULES.rivalMaxExpansionDist then
        return nil
    end
    local barrenPenalty = M.IsBarrenTerrain(site.terrain) and -35 or 0
    local landmassBonus = site.sameArea ~= false and 25 or -20
    local waterBonus = (site.freshWater and 18 or 0) + (site.coastal and 8 or 0)
    return (site.fertility or 0) * 14
        + (site.adjacentFood or 0) * 4
        + (site.resources or 0) * 12
        + waterBonus
        + landmassBonus
        + barrenPenalty
        - math.abs(capDist - 6) * 3
end

function M.ChooseRivalSite(sites)
    local best, bestScore
    for _, site in ipairs(sites or {}) do
        local score = M.ScoreRivalExpansionSite(site)
        if score and (not best or score > bestScore
            or (score == bestScore and (site.index or 0) < (best.index or 0))) then
            best, bestScore = site, score
        end
    end
    return best
end

-- Score barren, remote, unclaimed founding sites for City 01 across four graceful fallback tiers.
-- Tier 1: Barren terrain (Desert/Snow/Tundra), >= 6 tiles from all cities, >= 6 buildable land neighbors.
-- Tier 2: Barren terrain, >= 4 tiles from all cities, >= 4 buildable land neighbors.
-- Tier 3: Any remote low-fertility land tile, >= 4 tiles from all cities, >= 4 buildable land neighbors.
-- Tier 4: A cramped but legal site still needs a separate Datacenter tile.
function M.ScoreBarrenSite(site, tier)
    if not site or not site.legal or site.owned or site.occupied or site.water
        or site.impassable or site.wonder then
        return nil
    end
    local dist = site.distance or 0
    local buildable = site.buildableLand or 0
    if buildable < 1 then return nil end
    local barrenBonus = M.BARREN_TERRAINS[site.terrain] or 0
    tier = tier or 1
    if tier == 1 then
        if barrenBonus <= 0 or dist < M.RULES.preferredBarrenDistance
            or buildable < M.RULES.preferredBuildableNeighbors then
            return nil
        end
    elseif tier == 2 then
        if barrenBonus <= 0 or dist < M.RULES.minCitySpacing
            or buildable < M.RULES.minBuildableNeighbors then
            return nil
        end
    elseif tier == 3 then
        if dist < M.RULES.minCitySpacing or buildable < M.RULES.minBuildableNeighbors then
            return nil
        end
    else
        if dist < M.RULES.minCitySpacing then return nil end
    end
    return barrenBonus
        + math.min(18, dist) * 6
        + math.min(10, buildable) * 3
        - (site.fertility or 0) * 10
        - (site.adjacentFood or 0) * 3
        - (site.resources or 0) * 8
end

function M.GetTSLEnclavePool(mapScript)
    if type(mapScript) ~= "string" or mapScript == "" then return nil end
    for _, key in ipairs({"HUGE", "STANDARD"}) do
        local pool = M.TSL_EARTH_ENCLAVES[key]
        if pool and string.find(mapScript, pool.mapMatch, 1, true) then
            return pool
        end
    end
    return nil
end

function M.ChooseTSLEnclave(candidates, randFn)
    if type(candidates) ~= "table" or #candidates == 0 then return nil end
    if #candidates == 1 or type(randFn) ~= "function" then
        return candidates[1]
    end
    local roll = tonumber(randFn(#candidates)) or 0
    local idx = (math.abs(math.floor(roll)) % #candidates) + 1
    return candidates[idx]
end

function M.ChooseBarrenSite(sites, randFn)
    for tier = 1, 4 do
        local scored = {}
        local bestScore
        for _, site in ipairs(sites or {}) do
            local score = M.ScoreBarrenSite(site, tier)
            if score then
                scored[#scored + 1] = {site = site, score = score}
                if not bestScore or score > bestScore then
                    bestScore = score
                end
            end
        end
        if bestScore then
            table.sort(scored, function(a, b)
                if a.score ~= b.score then return a.score > b.score end
                return (a.site.index or 0) < (b.site.index or 0)
            end)
            if type(randFn) ~= "function" then
                return scored[1].site, tier
            end
            local pool = {}
            local threshold = bestScore - 18
            for _, entry in ipairs(scored) do
                if entry.score < threshold then break end
                local distinct = true
                for _, kept in ipairs(pool) do
                    local dx = math.abs((entry.site.x or 0) - (kept.x or 0))
                    local dy = math.abs((entry.site.y or 0) - (kept.y or 0))
                    if math.max(dx, dy) < 8 then
                        distinct = false
                        break
                    end
                end
                if distinct then
                    pool[#pool + 1] = entry.site
                    if #pool >= 5 then break end
                end
            end
            if #pool <= 1 then return scored[1].site, tier end
            local roll = tonumber(randFn(#pool)) or 0
            local pick = (math.abs(math.floor(roll)) % #pool) + 1
            return pool[pick], tier
        end
    end
    return nil, 0
end

-- Build City 01's starting AI 2027 program state: Superintelligence (Stage 4) online on Turn 1.
function M.BuildCity01CoreState(origin)
    local state = Core.NewState()
    state.stage = Core.STAGES.SI
    state.control = 70
    state.trust = 65
    state.exposure = 15
    state.mode = "SUPERVISED"
    state.crisis = "NONE"
    state.lab = origin and Copy(origin) or nil
    state.breakthroughs = {
        LLM = true,
        REASONING = true,
        LONG_AGENTS = true,
        SOFTWARE_FACTORY = true,
    }
    state.status = "NEEDS_CHARTER"
    state.message = "STAGE_4"
    return state
end

-- Build a thriving rival empire's starting AI 2027 program state (Stage 1 or Stage 2).
function M.BuildRivalCoreState(stage, labCity)
    local clamped = (stage and stage >= 2) and Core.STAGES.AGENTIC or Core.STAGES.AI
    local state = Core.NewState()
    state.stage = clamped
    state.control = 65
    state.trust = 60
    state.exposure = clamped == Core.STAGES.AGENTIC and 12 or 5
    state.mode = "SUPERVISED"
    state.crisis = "NONE"
    state.lab = labCity and Copy(labCity) or nil
    state.breakthroughs = clamped == Core.STAGES.AGENTIC
        and {LLM = true, REASONING = true} or {LLM = true}
    state.status = clamped == Core.STAGES.AGENTIC and "NEEDS_AGI" or "NEEDS_AGENTIC"
    state.message = clamped == Core.STAGES.AGENTIC and "STAGE_2" or "STAGE_1"
    return state
end

-- City 01 unlocks War Foundries (and the Zero One Archon) once it reaches Superintelligence (Stage 4)
-- while its founding core remains owned and powered.
function M.WarFoundryAllowed(modeState, coreState, originOwned, originPowered, cityPowered)
    if not modeState or not modeState.bootstrapped or not coreState then return false end
    return coreState.stage >= Core.STAGES.SI and originOwned == true
        and originPowered == true and cityPowered == true
end

-- Record initial world bootstrap idempotently.
function M.RecordBootstrap(saved, playerID, origin, turn, rivalCount, cityStateCount, hero)
    local state, failure = M.Normalize(saved)
    if not state then return nil, false, failure end
    if state.bootstrapped then return state, false, "ALREADY_BOOTSTRAPPED" end
    if not ValidNumber(playerID) or playerID < 0 or type(origin) ~= "table"
        or not ValidNumber(origin.id) or not ValidNumber(origin.x) or not ValidNumber(origin.y) then
        return state, false, "INVALID_ORIGIN"
    end
    state.bootstrapped = true
    state.playerID = playerID
    state.origin = Copy(origin)
    state.turn = tonumber(turn) or 0
    state.rivalCount = math.max(0, math.floor(tonumber(rivalCount) or 0))
    state.cityStateCount = math.max(0, math.floor(tonumber(cityStateCount) or 0))
    state.hero = M.NormalizeHero(hero)
    state.siNotified = true
    state.status = "ACTIVE"
    return state, true, "BOOTSTRAPPED"
end

return M
