-- Deterministic rules for the nine AI 2027 World Wonders:
-- Colossus Supercluster, Helios Fusion Reactor, The Space Elevator, The Geneva AI Institute,
-- The Luminous Sphere, The Svalbard Digital Vault, Sector 04 Pyramid,
-- Replicant Theme Park, and The Academy of the Good. No engine reads or writes belong in this module.
A27Wonders = {}
local W = A27Wonders
local Core = A27Core

W.VERSION = 1
W.PROPERTY = "A27_WONDERS_V1"
W.COLOSSUS = "BUILDING_A27_COLOSSUS"
W.HELIOS = "BUILDING_A27_HELIOS_FUSION"
W.SPACE_ELEVATOR = "BUILDING_A27_SPACE_ELEVATOR"
W.GENEVA = "BUILDING_A27_GENEVA_INSTITUTE"
W.LUMINOUS_SPHERE = "BUILDING_A27_LUMINOUS_SPHERE"
W.SVALBARD_VAULT = "BUILDING_A27_SVALBARD_VAULT"
W.NEO_ARCOLOGY = "BUILDING_A27_NEO_ARCOLOGY"
W.REPLICANT_THEME_PARK = "BUILDING_A27_EDEN_BIOSPHERE"
W.ACADEMY_OF_THE_GOOD = "BUILDING_A27_ACADEMY_OF_THE_GOOD"
W.COLOSSUS_BOOST = "BUILDING_A27_COLOSSUS_BOOST"
W.COLOSSUS_TERAFAB_SYNERGY = "BUILDING_A27_COLOSSUS_TERAFAB_SYNERGY"
W.HELIOS_POWER = "BUILDING_A27_HELIOS_POWER"
W.HELIOS_CORE_BONUS = "BUILDING_A27_HELIOS_CORE_BONUS"
W.RETURNING_SERIAL = "BUILDING_A27_EDEN_DE_EXTINCTION_SYNERGY"
W.RULES = {
    heliosRange = 6,
    colossusTerafabRange = 6,
    genevaTrust = 10,
    genevaControlCapBonus = 10,
    genevaExposureBonus = 1,
    spaceElevatorExtraOrbitals = 1,
    svalbardRelocateControlPenalty = 2,
}

function W.NewState()
    return {
        version = W.VERSION,
        genevaTrustGranted = false,
        spaceElevatorOrbitalGranted = false,
        neoArcologyUpgradeGranted = false,
    }
end

function W.Normalize(saved)
    if saved == nil then return W.NewState() end
    if type(saved) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    if saved.version ~= nil and type(saved.version) ~= "number" then
        return nil, "INVALID_SAVE_VERSION"
    end
    if saved.version and saved.version > W.VERSION then
        return nil, "UNSUPPORTED_SAVE_VERSION"
    end
    if saved.version ~= W.VERSION then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    local state = W.NewState()
    state.genevaTrustGranted = saved.genevaTrustGranted == true
    state.spaceElevatorOrbitalGranted = saved.spaceElevatorOrbitalGranted == true
    state.neoArcologyUpgradeGranted = saved.neoArcologyUpgradeGranted == true
    return state
end

local function DefaultDistance(x1, y1, x2, y2)
    return math.max(math.abs(x1 - x2), math.abs(y1 - y2))
end

-- Evaluates live map effects for owned wonders.
-- City 01 receives no scripted wonder markers beyond native building yields.
function W.Evaluate(cities, distanceFn, isCity01)
    local dist = distanceFn or DefaultDistance
    local result = {
        colossusBoostCityKey = nil,
        colossusTerafabCityKey = nil,
        heliosPower = {},
        heliosCoreBonus = {},
        hasSpaceElevator = false,
        spaceElevatorCityKey = nil,
        hasGeneva = false,
        hasLuminousSphere = false,
        hasSvalbardVault = false,
        hasNeoArcology = false,
        neoArcologyCityKey = nil,
        hasReplicantPark = false,
        replicantParkCityKey = nil,
        hasAcademyOfTheGood = false,
        academyCityKey = nil,
    }
    if isCity01 then return result end
    local heliosSites = {}
    local colossusSites = {}
    for _, city in ipairs(cities or {}) do
        local key = Core.CityKey(city)
        if key then
            if city.colossus and city.colossusPowered then
                if result.colossusBoostCityKey == nil then result.colossusBoostCityKey = key end
                colossusSites[#colossusSites + 1] = {key = key, x = city.x, y = city.y}
            end
            if city.helios then
                heliosSites[#heliosSites + 1] = {key = key, x = city.x, y = city.y}
            end
            if city.spaceElevator and not result.hasSpaceElevator then
                result.hasSpaceElevator = true
                result.spaceElevatorCityKey = key
            end
            if city.geneva then
                result.hasGeneva = true
            end
            if city.luminousSphere then
                result.hasLuminousSphere = true
            end
            if city.svalbardVault then
                result.hasSvalbardVault = true
            end
            if city.neoArcology and not result.hasNeoArcology then
                result.hasNeoArcology = true
                result.neoArcologyCityKey = key
            end
            if city.replicantPark then
                result.hasReplicantPark = true
                if result.replicantParkCityKey == nil then result.replicantParkCityKey = key end
            end
            if city.academy then
                result.hasAcademyOfTheGood = true
                if result.academyCityKey == nil then result.academyCityKey = key end
            end
        end
    end
    for _, site in ipairs(colossusSites) do
        for _, target in ipairs(cities or {}) do
            local targetKey = Core.CityKey(target)
            if targetKey and target.terafabIntact and target.izIntact and target.terafabPowered then
                local tx = target.izX ~= nil and target.izX or target.x
                local ty = target.izY ~= nil and target.izY or target.y
                if dist(site.x, site.y, tx, ty) <= W.RULES.colossusTerafabRange then
                    result.colossusTerafabCityKey = site.key
                    break
                end
            end
        end
        if result.colossusTerafabCityKey ~= nil then break end
    end
    for _, site in ipairs(heliosSites) do
        for _, target in ipairs(cities or {}) do
            local targetKey = Core.CityKey(target)
            if targetKey and dist(site.x, site.y, target.x, target.y) <= W.RULES.heliosRange then
                result.heliosPower[targetKey] = true
                if target.center and target.powered then
                    result.heliosCoreBonus[targetKey] = true
                end
            end
        end
    end
    return result
end

-- Grants The Geneva AI Institute's one-time +10 Trust award per civilization.
function W.ApplyGenevaTrust(saved)
    local state, failure = W.Normalize(saved)
    if not state then return nil, false, nil, nil, failure end
    if state.genevaTrustGranted then return state, false, nil, nil, "ALREADY_GRANTED" end
    state.genevaTrustGranted = true
    return state, true, {trust = W.RULES.genevaTrust}, "GENEVA_TRUST", "APPLIED"
end

-- Grants The Space Elevator's one-time free Orbital Datacenter ground station
-- in an eligible Datacenter Core city (preferring the Space Elevator's host city).
function W.TryGrantSpaceElevatorOrbital(saved, mainSaved, cities, spaceElevatorCityKey, turn)
    local state, failure = W.Normalize(saved)
    if not state then return nil, nil, false, failure end
    if state.spaceElevatorOrbitalGranted then return state, mainSaved, false, "ALREADY_GRANTED" end
    local main, mainFailure = Core.Normalize(mainSaved)
    if not main then return state, nil, false, mainFailure end
    local chosen = nil
    local fallback = nil
    for _, city in ipairs(cities or {}) do
        local key = Core.CityKey(city)
        if key and city.center and main.orbitals[key] ~= city.id then
            if key == spaceElevatorCityKey then
                chosen = city
                break
            elseif fallback == nil or city.id < fallback.id then
                fallback = city
            end
        end
    end
    local target = chosen or fallback
    if not target then return state, main, false, "NO_ELIGIBLE_CITY" end
    local targetKey = Core.CityKey(target)
    main.orbitals[targetKey] = target.id
    if turn ~= nil then
        main.message = "SPACE_ELEVATOR_ORBITAL"
        main.messageTurn = turn
    end
    state.spaceElevatorOrbitalGranted = true
    return state, main, true, "APPLIED"
end

-- Chooses the one-time free residential AI upgrade for Sector 04 Pyramid:
-- FDVR Simulacrum first, or Domestic Robots if FDVR is already built in that city.
function W.TryGrantNeoArcologyUpgrade(saved, cityInfo)
    local state, failure = W.Normalize(saved)
    if not state then return nil, nil, false, failure end
    if state.neoArcologyUpgradeGranted then return state, nil, false, "ALREADY_GRANTED" end
    if not cityInfo or not cityInfo.center then return state, nil, false, "NEEDS_COMPUTE_CENTER" end
    local building = nil
    if not cityInfo.hasSimulacrum then
        building = "BUILDING_A27_VR_SIMULACRUM"
    elseif not cityInfo.hasDomesticRobots then
        building = "BUILDING_A27_DOMESTIC_ROBOTS"
    else
        return state, nil, false, "ALREADY_UPGRADED"
    end
    state.neoArcologyUpgradeGranted = true
    return state, building, true, "APPLIED"
end

return W
