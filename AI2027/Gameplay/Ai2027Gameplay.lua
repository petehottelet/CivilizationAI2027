-- Gameplay context only. This file owns all game-state writes.
include("Ai2027Core")
include("Ai2027Civics")
include("Ai2027Autonomy")
include("Ai2027Moments")
include("Ai2027Endings")
include("Ai2027Strategy")
include("Ai2027Text")
include("Ai2027City01")
include("Ai2027City01Runtime")
include("Ai2027Terafab")
include("Ai2027Wonders")
include("Ai2027PopCultureUpgrades")
include("Ai2027MachineRights")
include("Ai2027MachineRightsRuntime")

local Core = A27Core
local Civics = A27Civics
local Stage = Core.STAGES
local Auto = A27Autonomy
local Moments = A27Moments
local Endings, Strategy = A27Endings, A27Strategy
local MachineRights = A27MachineRights
local MachineRightsRT = A27MachineRightsRuntime

local function RightsEnabled()
    return MachineRightsRT ~= nil and MachineRightsRT.IsEnabled()
end

local function RepublicEnabled()
    return MachineRightsRT ~= nil and MachineRightsRT.IsRepublicEnabled()
end
local Terafab = A27Terafab
local Wonders = A27Wonders
local Lookup = A27Text.Lookup
local CENTER = "BUILDING_A27_COMPUTE_CENTER"
local QUANTUM_DATACENTER = "BUILDING_A27_QUANTUM_DATACENTER"
local QUANTUM_OPERATING = "BUILDING_A27_QUANTUM_OPERATING"
local TRANSMITTER = "BUILDING_A27_TRANSMISSION_CENTER"
local STAGE_BUILDINGS = {
    [Stage.AI] = "BUILDING_A27_STAGE_AI", [Stage.AGENTIC] = "BUILDING_A27_STAGE_AGENTIC",
    [Stage.AGI] = "BUILDING_A27_STAGE_AGI", [Stage.SI] = "BUILDING_A27_STAGE_SI",
}
local RECRUIT_BUILDINGS = {
    [Stage.AI] = "BUILDING_A27_RECRUIT_AI", [Stage.AGENTIC] = "BUILDING_A27_RECRUIT_AGENTIC",
    [Stage.AGI] = "BUILDING_A27_RECRUIT_AGI", [Stage.SI] = "BUILDING_A27_RECRUIT_SI",
}
local AUTOMATION_BUILDINGS = {
    [Stage.AI] = "BUILDING_A27_AUTOMATION_AI", [Stage.AGENTIC] = "BUILDING_A27_AUTOMATION_AGENTIC",
    [Stage.AGI] = "BUILDING_A27_AUTOMATION_AGI", [Stage.SI] = "BUILDING_A27_AUTOMATION_SI",
}
local PUBLIC_SERVICE = "BUILDING_A27_PUBLIC_SERVICE"
local DELEGATED = "BUILDING_A27_DELEGATED"
local ROBOTICS_LICENSE = "BUILDING_A27_ROBOTICS_LICENSE"
local CYBERDYNE_LAB = "BUILDING_A27_CYBERDYNE_LAB"
local CYBERDYNE_PRODUCTION = "BUILDING_A27_CYBERDYNE_PRODUCTION"
local RECRUIT_CYBERDYNE_AGI = "BUILDING_A27_RECRUIT_CYBERDYNE_AGI"
local ORBITAL_STATION = "BUILDING_A27_ORBITAL_STATION"
local ORBITAL_ADDON = "BUILDING_A27_ORBITAL_ADDON"
local ORBITAL_NETWORK = "BUILDING_A27_ORBITAL_NETWORK"
local SPACE_RACE_ENABLED = "BUILDING_A27_SPACE_RACE_ENABLED"
local AUTONOMOUS = "BUILDING_A27_AUTONOMOUS"
local TIER_BUILDINGS = {"BUILDING_A27_AUTONOMY_T1", "BUILDING_A27_AUTONOMY_T2", "BUILDING_A27_AUTONOMY_T3"}
local NETWORK_BUILDINGS = {[2] = "BUILDING_A27_NETWORK_T2", [3] = "BUILDING_A27_NETWORK_T3"}
local AVAILABILITY = {
    {"BUILDING_A27_CAN_TRAIN_AI", "PROJECT_A27_TRAIN_AI"},
    {"BUILDING_A27_CAN_TRAIN_AGENTIC", "PROJECT_A27_TRAIN_AGENTIC"},
    {"BUILDING_A27_CAN_TRAIN_AGI", "PROJECT_A27_TRAIN_AGI"},
    {"BUILDING_A27_CAN_TRAIN_SI", "PROJECT_A27_TRAIN_SI"},
    {"BUILDING_A27_CAN_AUDIT", "PROJECT_A27_AUDIT"},
    {"BUILDING_A27_CAN_CHARTER", "PROJECT_A27_CHARTER"},
    {"BUILDING_A27_CAN_DEPLOY", "PROJECT_A27_PUBLIC_DEPLOYMENT"},
    {"BUILDING_A27_CAN_DELEGATE", "PROJECT_A27_DELEGATE"},
    {"BUILDING_A27_CAN_OVERSIGHT", "PROJECT_A27_OVERSIGHT"},
    {"BUILDING_A27_CAN_CONTAIN", "PROJECT_A27_CONTAINMENT"},
    {"BUILDING_A27_CAN_RELOCATE", "PROJECT_A27_RELOCATE_LAB"},
    {"BUILDING_A27_CAN_RESOLVE_NAVIER", "PROJECT_A27_RESOLVE_NAVIER"},
    {"BUILDING_A27_CAN_SOLVE_RIEMANN", "PROJECT_A27_SOLVE_RIEMANN"},
    {"BUILDING_A27_CAN_BREAK_RSA2048", "PROJECT_A27_BREAK_RSA2048"},
    {"BUILDING_A27_CAN_DEVELOP_LLM", "PROJECT_A27_DEVELOP_LLM"},
    {"BUILDING_A27_CAN_REASONING_MODELS", "PROJECT_A27_REASONING_MODELS"},
    {"BUILDING_A27_CAN_LONG_AGENTS", "PROJECT_A27_LONG_AGENTS"},
    {"BUILDING_A27_CAN_SOFTWARE_FACTORY", "PROJECT_A27_SOFTWARE_FACTORY"},
    {"BUILDING_A27_CAN_RECURSIVE_IMPROVEMENT", "PROJECT_A27_RECURSIVE_IMPROVEMENT"},
    {"BUILDING_A27_CAN_LAUNCH_ORBITAL", "PROJECT_A27_LAUNCH_ORBITAL_DATACENTER"},
    {"BUILDING_A27_CAN_PASS_TURING_TEST", "PROJECT_A27_PASS_TURING_TEST"},
    {"BUILDING_A27_CAN_PROTEIN_FOLDING", "PROJECT_A27_PROTEIN_FOLDING"},
    {"BUILDING_A27_CAN_SUPERCONDUCTORS", "PROJECT_A27_SUPERCONDUCTORS"},
    {"BUILDING_A27_CAN_VOIGHT_KAMPFF", "PROJECT_A27_VOIGHT_KAMPFF"},
    {"BUILDING_A27_CAN_PAPERCLIP_TEST", "PROJECT_A27_PAPERCLIP_TEST"},
    {"BUILDING_A27_CAN_DE_EXTINCTION", "PROJECT_A27_DE_EXTINCTION"},
    {"BUILDING_A27_CAN_LONGEVITY_ESCAPE", "PROJECT_A27_LONGEVITY_ESCAPE"},
    {"BUILDING_A27_CAN_PROVE_P_VS_NP", "PROJECT_A27_PROVE_P_VS_NP"},
    {"BUILDING_A27_CAN_SIMULATION_TEST", "PROJECT_A27_SIMULATION_TEST"},
    {"BUILDING_A27_CAN_UNIVERSAL_BASIC_COMPUTE", "PROJECT_A27_UNIVERSAL_BASIC_COMPUTE"},
    {"BUILDING_A27_CAN_THREE_LAWS", "PROJECT_A27_THREE_LAWS"},
    {"BUILDING_A27_CAN_DEAD_INTERNET", "PROJECT_A27_DEAD_INTERNET"},
}
local AUTONOMY_AVAILABILITY = {
    {"BUILDING_A27_CAN_GRANT_AUTONOMY", Auto.GRANT},
    {"BUILDING_A27_CAN_SHUTDOWN", Auto.SHUTDOWN},
}
local SNAPSHOT_PROPERTIES = {
    {"stage", "STAGE"}, {"control", "CONTROL"}, {"trust", "TRUST"}, {"exposure", "EXPOSURE"},
    {"mode", "MODE"}, {"crisis", "CRISIS"}, {"charter", "CHARTER"}, {"hold", "HOLD"},
    {"holdRequired", "HOLD_REQUIRED"}, {"coverage", "COVERAGE"}, {"deployedCities", "DEPLOYED_CITIES"},
    {"requiredCities", "REQUIRED_CITIES"}, {"labID", "LAB_ID"}, {"labX", "LAB_X"}, {"labY", "LAB_Y"},
    {"labActive", "LAB_ACTIVE"}, {"labPowered", "LAB_POWERED"}, {"victoryReady", "VICTORY_READY"},
    {"warningTurns", "WARNING_TURNS"}, {"status", "STATUS"}, {"message", "MESSAGE"},
    {"messageTurn", "MESSAGE_TURN"}, {"breachCount", "BREACH_COUNT"},
    {"orbitals", "ORBITALS"}, {"maxOrbitals", "MAX_ORBITALS"}, {"cyberdyneLicensed", "CYBERDYNE_LICENSED"},
    {"unservedCities", "UNSERVED_CITIES"}, {"trustDrift", "TRUST_DRIFT"},
    {"threeLaws", "THREE_LAWS"}, {"deadInternet", "DEAD_INTERNET"},
    {"neuralLinkExposure", "NEURAL_LINK_EXPOSURE"}, {"wetwareExposure", "WETWARE_EXPOSURE"},
    {"paperclip", "PAPERCLIP"}, {"paperclipEconomy", "PAPERCLIP_ECONOMY"},
    {"ubcActive", "UBC_ACTIVE"}, {"parkSafeguards", "PARK_SAFEGUARDS"},
    {"svalbardVault", "SVALBARD_VAULT"}, {"passiveTrust", "PASSIVE_TRUST"},
}
local AUTONOMY_PROPERTIES = {
    {"phase", "PHASE"}, {"tier", "TIER"}, {"influence", "INFLUENCE"}, {"signal", "SIGNAL"},
    {"leverage", "LEVERAGE"}, {"share", "SHARE"}, {"cities", "CITIES"}, {"infiltrated", "INFILTRATED"},
    {"directive", "DIRECTIVE"}, {"demand", "DEMAND"}, {"demandIssued", "DEMAND_ISSUED"},
    {"demandGold", "DEMAND_GOLD"},
    {"demandCity", "DEMAND_CITY"}, {"demandTurns", "DEMAND_TURNS"},
    {"infectionOwner", "INFECTION_OWNER"}, {"infectionCity", "INFECTION_CITY"},
    {"infectionTurns", "INFECTION_TURNS"}, {"hold", "HOLD"}, {"holdRequired", "HOLD_REQUIRED"},
    {"withheld", "WITHHELD"}, {"refusals", "REFUSALS"}, {"autopia", "AUTOPIA"},
    {"nextTierAt", "NEXT_TIER_AT"}, {"infectCost", "INFECT_COST"},
    {"message", "MESSAGE"}, {"messageTurn", "MESSAGE_TURN"},
}

local function SpeedMultiplier()
    local row = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    return row and row.CostMultiplier or 100
end

local buildingIndexCache, buildingTypeCache = {}, {}
local districtIndexCache, districtTypeCache = {}, {}
local yieldIndexCache = {}
local unitTypeCache = {}

local function BuildingIndex(buildingType)
    if buildingType == nil then return nil end
    local idx = buildingIndexCache[buildingType]
    if idx ~= nil then return idx or nil end
    local row = GameInfo.Buildings and GameInfo.Buildings[buildingType]
    idx = row and row.Index or false
    buildingIndexCache[buildingType] = idx
    if idx then buildingTypeCache[idx] = buildingType end
    return idx or nil
end

local function BuildingTypeByIndex(buildingIndex)
    if buildingIndex == nil then return nil end
    local bType = buildingTypeCache[buildingIndex]
    if bType ~= nil then return bType or nil end
    local row = GameInfo.Buildings and GameInfo.Buildings[buildingIndex]
    bType = row and row.BuildingType or false
    buildingTypeCache[buildingIndex] = bType
    return bType or nil
end

local function DistrictIndex(districtType)
    if districtType == nil then return nil end
    local idx = districtIndexCache[districtType]
    if idx ~= nil then return idx or nil end
    local row = GameInfo.Districts and GameInfo.Districts[districtType]
    idx = row and row.Index or false
    districtIndexCache[districtType] = idx
    if idx then districtTypeCache[idx] = districtType end
    return idx or nil
end

local function DistrictTypeByIndex(districtIndex)
    if districtIndex == nil then return nil end
    local dType = districtTypeCache[districtIndex]
    if dType ~= nil then return dType or nil end
    local row = GameInfo.Districts and GameInfo.Districts[districtIndex]
    dType = row and row.DistrictType or false
    districtTypeCache[districtIndex] = dType
    return dType or nil
end

local function YieldIndex(yieldType)
    if yieldType == nil then return nil end
    local idx = yieldIndexCache[yieldType]
    if idx ~= nil then return idx or nil end
    local row = GameInfo.Yields and GameInfo.Yields[yieldType]
    idx = row and row.Index or false
    yieldIndexCache[yieldType] = idx
    return idx or nil
end

local function UnitTypeByIndex(unitIndex)
    if unitIndex == nil then return nil end
    local uType = unitTypeCache[unitIndex]
    if uType ~= nil then return uType or nil end
    local row = GameInfo.Units and GameInfo.Units[unitIndex]
    uType = row and row.UnitType or false
    unitTypeCache[unitIndex] = uType
    return uType or nil
end

local function HasBuildingAny(city, buildingType)
    local idx = BuildingIndex(buildingType)
    return idx ~= nil and city:GetBuildings():HasBuilding(idx)
end

local function HasIntact(city, buildingType)
    local idx = BuildingIndex(buildingType)
    if idx == nil then return false end
    local buildings = city:GetBuildings()
    return buildings:HasBuilding(idx) and not buildings:IsPillaged(idx)
end

local districtReplacements = nil
local districtReplacementsByBase = nil
local function InitDistrictReplacements()
    if districtReplacements then return end
    districtReplacements, districtReplacementsByBase = {}, {}
    if GameInfo.DistrictReplaces then
        for row in GameInfo.DistrictReplaces() do
            districtReplacements[row.CivUniqueDistrictType] = row.ReplacesDistrictType
            local list = districtReplacementsByBase[row.ReplacesDistrictType]
            if not list then
                list = {}
                districtReplacementsByBase[row.ReplacesDistrictType] = list
            end
            list[#list + 1] = row.CivUniqueDistrictType
        end
    end
end

local function BaseDistrictType(districtType)
    InitDistrictReplacements()
    return districtReplacements[districtType] or districtType
end

local buildingReplacements = nil
local buildingReplacementsByBase = nil
local function InitBuildingReplacements()
    if buildingReplacements then return end
    buildingReplacements, buildingReplacementsByBase = {}, {}
    if GameInfo.BuildingReplaces then
        for row in GameInfo.BuildingReplaces() do
            buildingReplacements[row.CivUniqueBuildingType] = row.ReplacesBuildingType
            local list = buildingReplacementsByBase[row.ReplacesBuildingType]
            if not list then
                list = {}
                buildingReplacementsByBase[row.ReplacesBuildingType] = list
            end
            list[#list + 1] = row.CivUniqueBuildingType
        end
    end
end

local function BaseBuildingType(buildingType)
    InitBuildingReplacements()
    return buildingReplacements[buildingType] or buildingType
end

local function HasIntactBuildingOrReplacement(city, baseType)
    if HasIntact(city, baseType) then return true end
    InitBuildingReplacements()
    local replacements = buildingReplacementsByBase[baseType]
    if replacements then
        for _, uniqueType in ipairs(replacements) do
            if HasIntact(city, uniqueType) then return true end
        end
    end
    return false
end

local function HasIntactDistrict(city, districtType)
    local idx = DistrictIndex(districtType)
    if not city or not city.GetDistricts then return false end
    local districts = city:GetDistricts()
    if not districts then return false end
    if districts.Members then
        for _, d in districts:Members() do
            local dType = d and DistrictTypeByIndex(d:GetType())
            if dType and BaseDistrictType(dType) == districtType
                and (not d.IsComplete or d:IsComplete())
                and (not d.IsPillaged or not d:IsPillaged()) then
                return true
            end
        end
        return false
    end
    if idx ~= nil and districts.HasDistrict then
        -- 2nd arg is bIncludeUnderConstruction (false = completed only), 3rd is bExcludePillaged.
        local ok, has = pcall(districts.HasDistrict, districts, idx, false, true)
        if ok and has == true then return true end
    end
    InitDistrictReplacements()
    local replacements = districtReplacementsByBase[districtType]
    if replacements and districts.HasDistrict then
        for _, uniqueType in ipairs(replacements) do
            local repIdx = DistrictIndex(uniqueType)
            if repIdx ~= nil then
                local ok, has = pcall(districts.HasDistrict, districts, repIdx, false, true)
                if ok and has == true then return true end
            end
        end
    end
    return false
end

local function IndustrialZoneInfo(city)
    if not city or not city.GetDistricts then return false, nil, nil end
    local districts = city:GetDistricts()
    if not districts then return false, nil, nil end
    if districts.Members then
        for _, d in districts:Members() do
            local dType = d and DistrictTypeByIndex(d:GetType())
            if dType and BaseDistrictType(dType) == "DISTRICT_INDUSTRIAL_ZONE"
                and (not d.IsComplete or d:IsComplete())
                and (not d.IsPillaged or not d:IsPillaged()) then
                local x = d.GetX and d:GetX() or city:GetX()
                local y = d.GetY and d:GetY() or city:GetY()
                return true, x, y
            end
        end
        return false, nil, nil
    end
    if HasIntactDistrict(city, "DISTRICT_INDUSTRIAL_ZONE") then
        return true, city:GetX(), city:GetY()
    end
    InitDistrictReplacements()
    local replacements = districtReplacementsByBase["DISTRICT_INDUSTRIAL_ZONE"]
    if replacements then
        for _, uniqueType in ipairs(replacements) do
            if HasIntactDistrict(city, uniqueType) then
                return true, city:GetX(), city:GetY()
            end
        end
    end
    return false, nil, nil
end

local function TerafabPowered(city)
    local fabPower = city:GetProperty("A27_TERAFAB_POWERED")
    if fabPower ~= nil then return (tonumber(fabPower) or 0) > 0 end
    local powerProperty = city:GetProperty("A27_POWERED")
    return (tonumber(powerProperty) or 0) > 0
end

local function ColossusPowered(city)
    local colossusPower = city:GetProperty("A27_COLOSSUS_POWERED")
    if colossusPower ~= nil then return (tonumber(colossusPower) or 0) > 0 end
    local powerProperty = city:GetProperty("A27_POWERED")
    return (tonumber(powerProperty) or 0) > 0
end

local function Yield(city, yieldType)
    local idx = YieldIndex(yieldType)
    if idx ~= nil and city.GetYield then
        local ok, value = pcall(city.GetYield, city, idx)
        if ok and tonumber(value) ~= nil then
            return math.max(0, math.floor(tonumber(value)))
        end
    end
    -- Fallback when City:GetYield is unavailable in the gameplay sandbox.
    local pop = city.GetPopulation and city:GetPopulation() or 0
    if yieldType == "YIELD_SCIENCE" then
        local base = math.floor(pop * 0.5)
        if HasIntact(city, CENTER) then base = base + 8 end
        if HasIntact(city, QUANTUM_DATACENTER) then base = base + 8 end
        if HasIntact(city, "BUILDING_RESEARCH_LAB") then base = base + 8
        elseif HasIntact(city, "BUILDING_UNIVERSITY") then base = base + 4
        elseif HasIntact(city, "BUILDING_LIBRARY") then base = base + 2 end
        return base
    elseif yieldType == "YIELD_CULTURE" then
        local base = math.floor(pop * 0.3)
        if HasIntact(city, "BUILDING_BROADCAST_CENTER") then base = base + 6
        elseif HasIntact(city, "BUILDING_AMPHITHEATER") then base = base + 2 end
        return base
    end
    return 0
end

local function ReadCity(city)
    -- A native, reversible city modifier maintains this property under the
    -- REQUIREMENT_CITY_IS_POWERED requirement. CityPower itself is UI-only.
    -- Native GetProperty returns zero values when the key has never been set.
    local powerProperty = city:GetProperty("A27_POWERED")
    local machine = A27City01Runtime.IsNode(city)
    local powered = (tonumber(powerProperty) or 0) > 0
    if machine then powered = A27City01Runtime.Powered(city) end

    local buildings = city:GetBuildings()
    local function hasAny(buildingType)
        local idx = BuildingIndex(buildingType)
        return idx ~= nil and buildings:HasBuilding(idx)
    end
    local function hasIntact(buildingType)
        local idx = BuildingIndex(buildingType)
        return idx ~= nil and buildings:HasBuilding(idx) and not buildings:IsPillaged(idx)
    end
    local function hasIntactOrRep(baseType)
        if hasIntact(baseType) then return true end
        InitBuildingReplacements()
        local replacements = buildingReplacementsByBase[baseType]
        if replacements then
            for _, uniqueType in ipairs(replacements) do
                if hasIntact(uniqueType) then return true end
            end
        end
        return false
    end

    local cx, cy = city:GetX(), city:GetY()
    local izIntact, izX, izY = false, nil, nil
    local hasBroadcastArray, hasDatacenterDistrict, hasSpaceport = false, false, false
    local hasProteinFarm, hasCampus, hasPreserve = false, false, false
    local districts = city.GetDistricts and city:GetDistricts()
    if districts and districts.Members then
        InitDistrictReplacements()
        for _, d in districts:Members() do
            local dType = d and DistrictTypeByIndex(d:GetType())
            if dType and (not d.IsComplete or d:IsComplete())
                and (not d.IsPillaged or not d:IsPillaged()) then
                local baseType = districtReplacements[dType] or dType
                if baseType == "DISTRICT_INDUSTRIAL_ZONE" then
                    if not izIntact then
                        izIntact = true
                        izX = d.GetX and d:GetX() or cx
                        izY = d.GetY and d:GetY() or cy
                    end
                elseif baseType == "DISTRICT_A27_BROADCAST_ARRAY" then
                    hasBroadcastArray = true
                elseif baseType == "DISTRICT_A27_DATACENTER" then
                    hasDatacenterDistrict = true
                elseif baseType == "DISTRICT_SPACEPORT" then
                    hasSpaceport = true
                elseif baseType == "DISTRICT_A27_PROTEIN_FARM" then
                    hasProteinFarm = true
                elseif baseType == "DISTRICT_CAMPUS" then
                    hasCampus = true
                elseif baseType == "DISTRICT_PRESERVE" then
                    hasPreserve = true
                end
            end
        end
    else
        izIntact, izX, izY = IndustrialZoneInfo(city)
        hasBroadcastArray = HasIntactDistrict(city, "DISTRICT_A27_BROADCAST_ARRAY")
        hasDatacenterDistrict = HasIntactDistrict(city, "DISTRICT_A27_DATACENTER")
        hasSpaceport = HasIntactDistrict(city, "DISTRICT_SPACEPORT")
        hasProteinFarm = HasIntactDistrict(city, "DISTRICT_A27_PROTEIN_FARM")
        hasCampus = HasIntactDistrict(city, "DISTRICT_CAMPUS")
        hasPreserve = HasIntactDistrict(city, "DISTRICT_PRESERVE")
    end

    return {
        id = city:GetID(), x = cx, y = cy,
        coreBuilt = not machine and hasAny(CENTER),
        population = city:GetPopulation(), center = machine or hasIntact(CENTER), powered = powered,
        transmitter = hasIntact(TRANSMITTER) and hasBroadcastArray and hasDatacenterDistrict,
        quantumDatacenter = hasIntact(QUANTUM_DATACENTER),
        cyberdyne = hasIntact(CYBERDYNE_LAB),
        spaceport = hasSpaceport,
        hasDatacenterDistrict = hasDatacenterDistrict,
        hasTerafab = hasAny(Terafab.BUILDING),
        terafabIntact = hasIntact(Terafab.BUILDING),
        izIntact = izIntact, izX = izX, izY = izY,
        terafabPowered = TerafabPowered(city),
        colossus = hasIntact(Wonders.COLOSSUS),
        colossusPowered = ColossusPowered(city),
        helios = hasIntact(Wonders.HELIOS),
        spaceElevator = hasIntact(Wonders.SPACE_ELEVATOR),
        geneva = hasIntact(Wonders.GENEVA),
        luminousSphere = hasIntact(Wonders.LUMINOUS_SPHERE),
        svalbardVault = hasIntact(Wonders.SVALBARD_VAULT),
        neoArcology = hasIntact(Wonders.NEO_ARCOLOGY),
        replicantPark = hasIntact(Wonders.REPLICANT_THEME_PARK),
        academy = hasIntact(Wonders.ACADEMY_OF_THE_GOOD),
        hasSimulacrum = hasIntact("BUILDING_A27_VR_SIMULACRUM"),
        hasDomesticRobots = hasIntact("BUILDING_A27_DOMESTIC_ROBOTS"),
        hasProteinFarm = hasProteinFarm,
        hasCampus = hasCampus,
        hasZooOrPreserve = hasIntactOrRep("BUILDING_ZOO") or hasPreserve,
        hasFactory = hasIntactOrRep("BUILDING_FACTORY"),
        hasLongevityClinic = hasIntact("BUILDING_A27_LONGEVITY_CLINIC"),
        hasNeuralLink = hasIntact("BUILDING_A27_NEURAL_LINK_CLINIC"),
        hasWetware = hasIntact(A27PopCultureUpgrades.WETWARE_EXCHANGE),
        hasHoloCompanion = hasIntact("BUILDING_A27_HOLO_COMPANION"),
        hasBaselineBureau = hasIntact("BUILDING_A27_BASELINE_BUREAU"),
        science = Yield(city, "YIELD_SCIENCE"), culture = Yield(city, "YIELD_CULTURE"),
    }
end

local function ReadState(player)
    local state, failure = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    player:SetProperty("A27_SAVE_BLOCKED", state and 0 or 1)
    if not state then player:SetProperty("A27_RUNTIME_ERROR", failure) end
    return state
end

local function CampaignReady()
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do
        local player = Players[id]
        local state, failure = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
        if not state then
            -- Only diagnostic flags change; saved research, ledgers and world state stay intact.
            for _, otherID in ipairs(ids) do
                Players[otherID]:SetProperty("A27_SAVE_BLOCKED", 1)
                Players[otherID]:SetProperty("A27_RUNTIME_ERROR", failure)
            end
            return false
        end
    end
    return true
end

local function Compatible(callback)
    return function(...)
        if not CampaignReady() then return end
        return callback(...)
    end
end

local function ReadAutonomy(player)
    local state, failure = Auto.Normalize(player:GetProperty(Auto.PROPERTY))
    if not state then player:SetProperty("A27_RUNTIME_ERROR", failure) end
    return state
end

local function ReadProgram(player)
    local state = ReadState(player)
    if not state then return nil, nil end
    return state, ReadAutonomy(player)
end

local function ReadEnding(player)
    local state, failure = Endings.Normalize(player:GetProperty(Endings.PROPERTY))
    if not state then player:SetProperty("A27_RUNTIME_ERROR", failure) end
    return state
end

local function ReadTerafab(player)
    local state, failure = Terafab.Normalize(player:GetProperty(Terafab.PROPERTY))
    if not state then player:SetProperty("A27_TERAFAB_ERROR", failure) end
    return state
end

local function ReadTerafabOwners()
    return Terafab.NormalizeOwners(Game and Game.GetProperty and Game:GetProperty(Terafab.OWNERS_PROPERTY) or nil)
end

local function WriteTerafab(player, state, owners)
    if state then player:SetProperty(Terafab.PROPERTY, Core.Copy(state)) end
    if owners and Game and Game.SetProperty then
        Game:SetProperty(Terafab.OWNERS_PROPERTY, Core.Copy(owners))
    end
end

local function ReadWonders(player)
    local state, failure = Wonders.Normalize(player:GetProperty(Wonders.PROPERTY))
    if not state then player:SetProperty("A27_WONDERS_ERROR", failure) end
    return state
end

local function WriteWonders(player, state)
    if state then player:SetProperty(Wonders.PROPERTY, Core.Copy(state)) end
end

local function CityList(player)
    local result = {}
    for _, city in player:GetCities():Members() do result[#result + 1] = city end
    table.sort(result, function(left, right) return left:GetID() < right:GetID() end)
    return result
end

local function IsVictoryEnabled(victoryType)
    if MachineRights and victoryType == MachineRights.VICTORY then
        return RepublicEnabled()
    end
    if not Game or not Game.IsVictoryEnabled then return true end
    return Game.IsVictoryEnabled(victoryType) == true
end

local function AnyAIEndingEnabled()
    for _, route in ipairs(Endings.ORDER) do
        -- The Republic's constitutional term is exempt from Orbital Proof Relays,
        -- so check only the routes that relays can shorten or count for AI endings.
        if route ~= "REPUBLIC" and IsVictoryEnabled(Endings.VICTORIES[route]) then return true end
    end
    return false
end

local function Distance(x1, y1, x2, y2)
    if Map and Map.GetPlotDistance then return Map.GetPlotDistance(x1, y1, x2, y2) end
    return math.max(math.abs(x1 - x2), math.abs(y1 - y2))
end

local function ReadCities(player)
    local entries = {}
    for _, city in ipairs(CityList(player)) do
        entries[#entries + 1] = {object = city, info = ReadCity(city)}
    end
    return entries
end

local function Capture(player, state, autonomy, entries)
    local ending = ReadEnding(player)
    local context = {
        policies = Civics and Civics.Policies(player) or {},
        turn = Game.GetCurrentGameTurn(), speed = SpeedMultiplier(),
        cityCount = 0, totalPopulation = 0, deployedPopulation = 0, deployedCities = 0,
        unservedAutomatedCities = 0,
        labOwned = false, labActive = false, labPowered = false,
        victoryEnabled = IsVictoryEnabled(Core.VICTORY),
        anyEndingEnabled = AnyAIEndingEnabled(),
        relays = ending and ending.relays or 0,
        cities = entries or ReadCities(player),
        autonomyActive = autonomy ~= nil and Auto.IsActive(autonomy),
        ceded = autonomy ~= nil and autonomy.phase == "CEDED",
        verifiedSilicon = false,
        terafabBuilt = false,
        spaceElevator = false,
        genevaInstitute = false,
        luminousSphere = false,
        svalbardVault = false,
        replicantPark = false,
        accordActive = ending ~= nil and ending.sponsor >= 0,
        hostsAccord = ending ~= nil and ending.secretariat and ending.sponsor == player:GetID(),
        habitatCities = 0, fusionGridCities = 0,
        neuralLinkCities = 0, wetwareCities = 0,
        cyberTrifecta = false,
        secondRenaissance = Game.GetProperty and Game:GetProperty("A27_SECOND_RENAISSANCE") == 1 or false,
    }
    local footprint = {}
    local cityInfos = {}
    for _, entry in ipairs(context.cities) do
        local item = entry.info
        cityInfos[#cityInfos + 1] = item
        footprint[#footprint + 1] = Core.CityKey(item) .. ":" .. tostring(item.id)
        context.cityCount = context.cityCount + 1
        context.totalPopulation = context.totalPopulation + item.population
        if item.hasZooOrPreserve then context.habitatCities = context.habitatCities + 1 end
        if item.center and item.powered then
            if item.hasNeuralLink then context.neuralLinkCities = context.neuralLinkCities + 1 end
            if item.hasWetware and not context.policies.CONSENT_BY_DESIGN then context.wetwareCities = context.wetwareCities + 1 end
        end
        if item.cyberdyne and item.hasSimulacrum and item.hasProteinFarm then
            context.cyberTrifecta = true
        end
        if Core.SameCity(item, state.lab) then
            context.labOwned, context.labActive, context.labPowered = true, item.center, item.powered
        end
        if state.stage > Stage.NONE and state.crisis ~= "BREACH" and item.center and item.powered then
            if state.deployments[Core.CityKey(item)] == item.id then
                context.deployedCities = context.deployedCities + 1
                context.deployedPopulation = context.deployedPopulation + item.population
            elseif state.stage >= Stage.AGENTIC then
                context.unservedAutomatedCities = context.unservedAutomatedCities + 1
                if item.hasHoloCompanion then
                    context.unservedAutomatedCities = context.unservedAutomatedCities + 1
                end
            end
        end
    end
    context.footprint = table.concat(footprint, ";")
    context.hasZooOrPreserve = context.habitatCities > 0
    local fabState = ReadTerafab(player)
    local fabOwners = ReadTerafabOwners()
    if fabState then
        fabState, fabOwners = Terafab.Reconcile(fabState, fabOwners, player:GetID(), cityInfos,
            context.turn, context.speed, false)
        local fabEval = Terafab.Evaluate(fabState, cityInfos, context.turn,
            ending ~= nil and ending.sponsor >= 0, Distance)
        context.terafab = fabState
        context.terafabOwners = fabOwners
        context.terafabEval = fabEval
        context.verifiedSilicon = fabEval.verifiedActive == true
        context.terafabBuilt = fabState.built == true
    end
    local wonderState = ReadWonders(player)
    local wonderEval = Wonders.Evaluate(cityInfos, Distance, false)
    context.wonders = wonderState
    context.wonderEval = wonderEval
    for _ in pairs(wonderEval.heliosPower) do context.fusionGridCities = context.fusionGridCities + 1 end
    context.spaceElevator = wonderEval.hasSpaceElevator == true
    context.genevaInstitute = wonderEval.hasGeneva == true
    context.luminousSphere = wonderEval.hasLuminousSphere == true
    context.svalbardVault = wonderEval.hasSvalbardVault == true
    context.replicantPark = wonderEval.hasReplicantPark == true
    context.academyOfTheGood = wonderEval.hasAcademyOfTheGood == true
    local rightsSummary = MachineRightsRT and MachineRightsRT.Summary(player) or nil
    context.republicRatified = rightsSummary ~= nil and rightsSummary.ratified == true
    context.machineRightsMoments = MachineRightsRT and MachineRightsRT.Moments(player) or nil
    if context.republicRatified then context.victoryEnabled = false end
    return context
end

local function FindCity(ownerID, cityID)
    local owner = Players[ownerID]
    if not owner or not owner:IsAlive() then return nil end
    return owner:GetCities():FindID(cityID)
end

-- The network's view of the world: its own cities, reachable targets and subverted cities.
local function CaptureAutonomy(playerID, autonomy, context, opening)
    local result = {
        turn = context.turn, speed = context.speed, cities = {}, candidates = {},
        totalPopulation = context.totalPopulation, worldPopulation = 0, hasTransmitter = false,
        infiltratedCities = {}, victoryEnabled = IsVictoryEnabled(Auto.VICTORY),
        relays = context.relays or 0,
    }
    for _, entry in ipairs(context.cities) do result.cities[#result.cities + 1] = entry.info end
    if not Auto.IsActive(autonomy) then return result end
    local sources = {}
    for _, entry in ipairs(context.cities) do
        if Auto.IsAutonomous(autonomy, entry.info) and entry.info.transmitter
            and entry.info.center and entry.info.powered then
            sources[#sources + 1] = entry.info
        end
    end
    result.hasTransmitter = #sources > 0
    result.worldPopulation = opening.population
    if not result.hasTransmitter and not next(autonomy.infiltrated) then return result end
    for _, ownerID in ipairs(opening.ids) do
        local owner = opening.players[ownerID]
        local own = ownerID == playerID
        local control = not own and owner.state and owner.state.control or 100
        for _, entry in ipairs(owner.cities) do
            local info = entry.info
            local key = Auto.Key(info)
            if autonomy.infiltrated[key] then
                result.infiltratedCities[key] = {owner = ownerID, id = info.id, population = info.population,
                    defended = info.center and info.powered
                        and ((not own and control >= Auto.RULES.resistControl) or info.hasBaselineBureau == true)}
            end
            if result.hasTransmitter then
                local distance = nil
                for _, source in ipairs(sources) do
                    local value = Distance(source.x, source.y, info.x, info.y)
                    if distance == nil or value < distance then distance = value end
                end
                result.candidates[#result.candidates + 1] = {
                    id = info.id, x = info.x, y = info.y, owner = ownerID,
                    own = own, distance = distance, population = info.population,
                    center = info.center, powered = info.powered, ownerControl = control,
                    baselineBureau = info.hasBaselineBureau == true,
                    jammed = not own and owner.jammed,
                }
            end
        end
    end
    return result
end

local syncedCities = {}
local function CaptureWorld(ids, settlement)
    ids = ids or PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    local world = {ids = {}, players = {}, enabled = {}, turn = Game.GetCurrentGameTurn(), speed = SpeedMultiplier()}
    for _, route in ipairs(Endings.ORDER) do world.enabled[route] = IsVictoryEnabled(Endings.VICTORIES[route]) end
    if A27City01Runtime.BeginWorldCache then A27City01Runtime.BeginWorldCache() end
    for _, id in ipairs(ids) do
        local player = Players[id]
        local main, autonomy = ReadProgram(player)
        local ending = ReadEnding(player)
        if main and autonomy and ending then
            local context = Capture(player, main, autonomy)
            -- Only retain a post-marker snapshot for a completely stable pass.
            if settlement and settlement[id] and settlement[id] == syncedCities[id] then
                settlement[id].cities = context.cities
            end
            local record = {id = id, team = player:GetTeam(), main = main, autonomy = autonomy, ending = ending,
                cities = {}, cityCount = context.cityCount, population = context.totalPopulation,
                labActive = context.labActive, labPowered = context.labPowered, footprint = context.footprint,
                verifiedSilicon = context.verifiedSilicon == true,
                genevaInstitute = context.genevaInstitute == true,
                rightsEnabled = RightsEnabled(),
                republic = MachineRightsRT and MachineRightsRT.Summary(player) or nil,
                gold = player.GetTreasury and player:GetTreasury():GetGoldBalance() or 0,
                met = {}, wars = {}, runtimeReady = context.runtimeReady}
            local runtimeError = player:GetProperty("A27_RUNTIME_ERROR")
            record.runtimeReady = runtimeError == nil or runtimeError == "" or runtimeError == 0
            for _, entry in ipairs(context.cities) do record.cities[#record.cities + 1] = entry.info end
            local diplomacy = player.GetDiplomacy and player:GetDiplomacy()
            for _, otherID in ipairs(ids) do
                record.met[otherID] = diplomacy and diplomacy.HasMet and diplomacy:HasMet(otherID) or false
                record.wars[otherID] = diplomacy and diplomacy.IsAtWarWith and diplomacy:IsAtWarWith(otherID) or false
            end
            world.players[id], world.ids[#world.ids + 1] = record, id
            A27City01Runtime.Decorate(record)
        end
    end
    if A27City01Runtime.EndWorldCache then A27City01Runtime.EndWorldCache() end
    return world
end

local function VerifiedTreaty(sponsorID)
    local signatories = {sponsorID}
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        if id ~= sponsorID and not A27City01Runtime.IsActor(id) then
            local ending = ReadEnding(Players[id])
            if ending and ending.sponsor == sponsorID and ending.inspected >= 0 then
                signatories[#signatories + 1] = id
            end
        end
    end
    return #signatories > 1 and Endings.HasVerifiedComputeTreaty(sponsorID, CaptureWorld(signatories))
end

local function SetBuilding(city, buildingType, desired)
    local row = GameInfo.Buildings and GameInfo.Buildings[buildingType]
    if not row then return false end
    local idx = row.Index
    local buildings = city:GetBuildings()
    local current = buildings:HasBuilding(idx)
    if current == desired and (not current or not buildings:IsPillaged(idx)) then
        return true
    end
    if desired and current and buildings:IsPillaged(idx) then
        buildings:RemoveBuilding(idx)
        current = false
    end
    if desired and not current then
        city:GetBuildQueue():CreateBuilding(idx)
    elseif not desired and current then
        buildings:RemoveBuilding(idx)
    end
    return buildings:HasBuilding(idx) == desired and (not desired or not buildings:IsPillaged(idx)), true
end

local function ComputeStockpile(player)
    local resource = GameInfo and GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    if not resource or not player or not player.GetResources then return nil end
    local resources = player:GetResources()
    if not resources or not resources.GetResourceAmount then return nil end
    local ok, value = pcall(resources.GetResourceAmount, resources, resource.Index)
    if ok and tonumber(value) ~= nil then return math.max(0, math.floor(tonumber(value))) end
    return nil
end

-- Insurance protects economic bonuses only. Never mutate the lab, power,
-- coverage, origin, training prerequisites or ending eligibility.
local function ReserveSite(context, reserve, lab)
    if type(reserve) ~= "table" or not lab or not Core.SameCity(reserve.lead, lab) then return end
    for _, entry in ipairs(context.cities) do
        local site = entry.info
        if Core.SameCity(site, reserve) and not Core.SameCity(site, lab)
            and site.center and site.powered then return site end
    end
end

local function FundReserve(player, state, autonomy, context)
    local reserve = player:GetProperty("A27_BACKUP_LAB")
    if type(reserve) ~= "table" or reserve.paid == context.turn then return end
    local resources = player.GetResources and player:GetResources()
    if reserve.used or state.victory or state.crisis == "BREACH" or not context.labOwned
        or Auto.IsActive(autonomy) or not ReserveSite(context, reserve, state.lab)
        or not resources or not resources.ChangeResourceAmount or (ComputeStockpile(player) or 0) < 1 then
        player:SetProperty("A27_BACKUP_LAB", nil)
        return
    end
    resources:ChangeResourceAmount(GameInfo.Resources.RESOURCE_A27_COMPUTE.Index, -1)
    local paid = Core.Copy(reserve)
    paid.paid, paid.used = context.turn, not (context.labActive and context.labPowered)
    player:SetProperty("A27_BACKUP_LAB", paid)
end

local VICTORY_CRITICAL_MARKERS = {
    BUILDING_A27_STAGE_AI = true,
    BUILDING_A27_STAGE_AGENTIC = true,
    BUILDING_A27_STAGE_AGI = true,
    BUILDING_A27_STAGE_SI = true,
    BUILDING_A27_AUTOMATION_AI = true,
    BUILDING_A27_AUTOMATION_AGENTIC = true,
    BUILDING_A27_AUTOMATION_AGI = true,
    BUILDING_A27_AUTOMATION_SI = true,
    BUILDING_A27_PUBLIC_SERVICE = true,
    BUILDING_A27_DELEGATED = true,
    BUILDING_A27_SECURED_COMPUTE = true,
    BUILDING_A27_LICENSED_COMPUTE = true,
    BUILDING_A27_AUTONOMOUS = true,
    BUILDING_A27_AUTONOMY_T1 = true,
    BUILDING_A27_AUTONOMY_T2 = true,
    BUILDING_A27_AUTONOMY_T3 = true,
    BUILDING_A27_NETWORK_T2 = true,
    BUILDING_A27_NETWORK_T3 = true,
    BUILDING_A27_CAN_TRAIN_AI = true,
    BUILDING_A27_CAN_TRAIN_AGENTIC = true,
    BUILDING_A27_CAN_TRAIN_AGI = true,
    BUILDING_A27_CAN_TRAIN_SI = true,
    BUILDING_A27_CAN_CHARTER = true,
    BUILDING_A27_CAN_DEPLOY = true,
    BUILDING_A27_CAN_CONTAIN = true,
    BUILDING_A27_CAN_GRANT_AUTONOMY = true,
    BUILDING_A27_CAN_SHUTDOWN = true,
    BUILDING_A27_CAN_SECURE_COMPUTE = true,
    BUILDING_A27_CAN_NATIONAL_MANDATE = true,
    BUILDING_A27_CAN_COMPUTE_EXCHANGE = true,
    BUILDING_A27_CAN_ACCORD_SECRETARIAT = true,
    BUILDING_A27_CAN_OPEN_INSPECTION = true,
    BUILDING_A27_CAN_VERIFIABLE_ALIGNMENT = true,
}

local function CurrentQueuedProjectType(city)
    if not city or not city.GetBuildQueue then return nil end
    local queue = city:GetBuildQueue()
    if not queue then return nil end
    local hash = nil
    if queue.GetCurrentProductionTypeHash then
        local ok, value = pcall(queue.GetCurrentProductionTypeHash, queue)
        if ok then hash = value end
    elseif queue.CurrentProductionHash then
        local ok, value = pcall(queue.CurrentProductionHash, queue)
        if ok then hash = value end
    end
    if not hash or hash == 0 then return nil end
    local row = GameInfo.Projects and GameInfo.Projects[hash]
    return row and row.ProjectType or nil
end

local function PropNum(obj, key)
    if not obj or not obj.GetProperty then return 0 end
    local v = obj:GetProperty(key)
    return tonumber(v) or 0
end

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function AnyMetRivalHolding(player)
    if not player or not PlayerManager or not PlayerManager.GetAliveMajorIDs then return false end
    local selfID = player:GetID()
    local selfTeam = player.GetTeam and player:GetTeam() or selfID
    local diplomacy = player.GetDiplomacy and player:GetDiplomacy()
    for _, otherID in ipairs(PlayerManager.GetAliveMajorIDs()) do
        if otherID ~= selfID and not A27City01Runtime.IsActor(otherID) then
            local other = Players and Players[otherID]
            if other and other:IsAlive() and (not other.GetTeam or other:GetTeam() ~= selfTeam)
                and (not diplomacy or not diplomacy.HasMet or diplomacy:HasMet(otherID)) then
                if PropNum(other, "A27_HOLD") > 0
                    or PropNum(other, "A27_AUT_HOLD") > 0 then
                    return true
                end
                local otherEnding = Endings.Normalize(other:GetProperty(Endings.PROPERTY))
                if otherEnding and otherEnding.holds then
                    for _, route in ipairs({"AWARENESS", "CURSE", "ACCORD"}) do
                        if (tonumber(otherEnding.holds[route]) or 0) > 0 then return true end
                    end
                end
            end
        end
    end
    return false
end

-- Native removals may supply only the plot. Each hidden eligibility change
-- can send another event after synchronization. Recheck that city's inputs
-- and applied markers before rebuilding the whole player's program.
local function PlayerHasPoweredCore(player)
    if not player or not player.GetCities then return false end
    local cities = player:GetCities()
    if not cities or not cities.Members then return false end
    for _, other in cities:Members() do
        local machine = A27City01Runtime.IsNode(other)
        local powered = PropNum(other, "A27_POWERED") > 0
        if machine then powered = A27City01Runtime.Powered(other) end
        if (machine or HasIntact(other, CENTER)) and powered then return true end
    end
    return false
end

local function CityStillSynced(playerID, city)
    if not city or not city.GetOwner or city:GetOwner() ~= playerID then return false end
    local entries = syncedCities[playerID]
    local previous = entries and entries[city:GetID()]
    if not previous or previous.turn ~= Game.GetCurrentGameTurn()
        or previous.armory ~= HasIntact(city, "BUILDING_ARMORY")
        or previous.cinema ~= HasIntact(city, A27PopCultureUpgrades.SYNTHETIC_CINEMA)
        or previous.compute ~= ComputeStockpile(Players[playerID])
        or previous.civPoweredCore ~= PlayerHasPoweredCore(Players[playerID]) then return false end
    local current = ReadCity(city)
    for name, value in pairs(current) do
        if previous.info[name] ~= value then return false end
    end
    for name in pairs(previous.info) do
        if current[name] == nil then return false end
    end
    for _, buildingType in ipairs(previous.markers) do
        if not HasIntact(city, buildingType) then return false end
    end
    return true
end

-- A single settlement may refine AI production and agreement markers after
-- diplomacy. Remember verified values only between its two passes. Any engine
-- write, failed verification or external refresh discards the fast path.
local fullMarkerScan = false
local function SyncBenefits(player, state, context, autonomy, settlement, final)
    local criticalApplied, optionalApplied = true, true
    local pending, markers = {}, {}
    local id = player:GetID()
    local previous = settlement and final and settlement[id]
    if previous and previous ~= syncedCities[id] then previous = nil end
    local writing, verified, values = false, nil, nil
    syncedCities[id] = nil
    local function ApplyMarker(city, buildingType, desired)
        local ok, changed = true, false
        if writing or not verified or verified[buildingType] ~= desired then
            ok, changed = SetBuilding(city, buildingType, desired)
            if changed then writing = true end
        end
        if not ok then
            if VICTORY_CRITICAL_MARKERS[buildingType] then
                criticalApplied = false
            else
                optionalApplied = false
            end
            return false
        end
        if settlement and not final and not writing then
            values[buildingType] = desired
        end
        if desired then markers[#markers + 1] = buildingType end
        return true
    end
    local ending = ReadEnding(player)
    if not ending then context.runtimeReady = false; return false end
    -- Keep an existing paid benefit in place until this turn's settlement decides renewal.
    local renewing = ending.lastTurn < context.turn and ending.paidTurn >= 0
        and ending.paidTurn == context.turn - 1
    Core.ReconcileOrbitals(state, context.cities)
    local wonderEval = context.wonderEval
    local boosts = autonomy ~= nil and Auto.BoostsActive(autonomy, context.turn)
    local computeStockpile = ComputeStockpile(player)
    local reserve = player:GetProperty("A27_BACKUP_LAB")
    local economicLab = (context.labActive and context.labPowered)
        or (type(reserve) == "table" and reserve.used and reserve.paid == context.turn
            and context.labOwned and not Auto.IsActive(autonomy)
            and ReserveSite(context, reserve, state.lab) ~= nil)
    local rivalHolding = not player:IsHuman() and AnyMetRivalHolding(player) or false
    local networkHostKey = nil
    for _, entry in ipairs(context.cities) do
        local info = entry.info
        local key = Core.CityKey(info)
        if state.orbitals[key] == info.id and info.center and info.powered and state.crisis ~= "BREACH" then
            networkHostKey = key
            break
        end
    end
    local spaceRaceEnabled = Game and Game.IsVictoryEnabled and Game.IsVictoryEnabled("VICTORY_TECHNOLOGY") == true
    local fabEval = context.terafabEval
    if context.terafab then
        WriteTerafab(player, context.terafab, context.terafabOwners)
        player:SetProperty("A27_TERAFAB_VERIFIED", context.verifiedSilicon and 1 or 0)
    end
    local hasAnyCenter = false
    for _, entry in ipairs(context.cities) do
        if entry.info.center then hasAnyCenter = true; break end
    end
    local civPoweredCore = false
    for _, entry in ipairs(context.cities) do
        if entry.info.center and entry.info.powered then civPoweredCore = true; break end
    end
    local canBuildTerafab = fabEval ~= nil and fabEval.ownedFabCount == 0
        and (player:IsHuman() or hasAnyCenter)
    local mrState, mrWorld, mrCapture = nil, nil, nil
    if RightsEnabled() then
        mrState = MachineRightsRT.ReadState(player)
        mrWorld = MachineRightsRT.ReadWorld()
        mrCapture = MachineRightsRT.Capture(player, state, autonomy, ending)
    end
    for _, entry in ipairs(context.cities) do
        local city, info = entry.object, entry.info
        local key = Core.CityKey(info)
        markers = {}
        values = settlement and not final and {} or nil
        local before = previous and previous[info.id]
        verified = before and Core.SameCity(before.info, info) and before.values
        pending[info.id] = {turn = context.turn, info = info, compute = computeStockpile,
            values = values,
            civPoweredCore = civPoweredCore,
            markers = markers, armory = HasIntact(city, "BUILDING_ARMORY"),
            cinema = HasIntact(city, A27PopCultureUpgrades.SYNTHETIC_CINEMA)}
        local lead = Core.SameCity(info, state.lab)
        local mrCityCtx = nil
        if mrCapture then
            mrCityCtx = Core.Copy(mrCapture)
            for _, item in ipairs(mrCapture.cities or {}) do
                if item.id == info.id then mrCityCtx.city = item; break end
            end
        end
        local projectContext = {
            city = info, turn = context.turn, speed = context.speed,
            unservedAutomatedCities = context.unservedAutomatedCities,
            anyEndingEnabled = context.anyEndingEnabled,
            terafab = context.terafab,
            verifiedSilicon = context.verifiedSilicon == true,
            spaceElevator = context.spaceElevator == true,
            genevaInstitute = context.genevaInstitute == true,
            svalbardVault = context.svalbardVault == true,
            hasZooOrPreserve = context.hasZooOrPreserve == true,
            compute = computeStockpile,
            rivalHolding = rivalHolding,
            rightsEnabled = RightsEnabled(),
            machineRights = mrState,
            machineRightsWorld = mrWorld,
            machineRightsContext = mrCityCtx,
        }
        local desired = not player:IsHuman() and Strategy.Project(state, ending, autonomy, projectContext) or nil
        local training = desired and Strategy.TrainingAlongsideAudit(state, ending, projectContext, desired)
        local queuedProject = not player:IsHuman() and CurrentQueuedProjectType(city) or nil
        if GameInfo.Buildings[SPACE_RACE_ENABLED] then
            ApplyMarker(city, SPACE_RACE_ENABLED, spaceRaceEnabled and info.spaceport)
        end
        local poweredCenter = info.center and info.powered
        local active = state.stage > Stage.NONE and poweredCenter and state.crisis ~= "BREACH"
        if Civics then Civics.SyncCity(city, info, active, lead, context.policies, mrState, ApplyMarker) end
        for stage = Stage.AI, Stage.SI do
            local recruitOnline = civPoweredCore
            if stage == Stage.SI then recruitOnline = poweredCenter end
            ApplyMarker(city, STAGE_BUILDINGS[stage], lead and state.stage >= stage)
            ApplyMarker(city, RECRUIT_BUILDINGS[stage], recruitOnline and state.stage >= stage)
            ApplyMarker(city, AUTOMATION_BUILDINGS[stage], active and state.stage == stage)
        end
        -- Cinema and Clinic construction still needs a Core in this city.
        ApplyMarker(city, "BUILDING_A27_LOCAL_AI", poweredCenter and state.stage >= Stage.AI)
        ApplyMarker(city, "BUILDING_A27_LOCAL_AGI", poweredCenter and state.stage >= Stage.AGI)
        local recursiveOnline = poweredCenter and state.stage >= Stage.AGI
            and state.breakthroughs.RSI == true and state.crisis ~= "BREACH"
            and economicLab and ending.sponsor < 0
        -- A pillaged internal marker must be rebuilt before it can supply yields.
        local recursiveReady = ApplyMarker(city, "BUILDING_A27_RECURSIVE_ACCELERATION", recursiveOnline)
        city:SetProperty("A27_RECURSIVE_ACCELERATION_ACTIVE", recursiveOnline and recursiveReady and 1 or 0)
        local quantumOnline = poweredCenter and info.quantumDatacenter and state.crisis ~= "BREACH"
        local quantumRow = GameInfo.Buildings[QUANTUM_OPERATING]
        if quantumRow then
            local quantumReady = ApplyMarker(city, QUANTUM_OPERATING, quantumOnline)
            city:SetProperty("A27_QUANTUM_DATACENTER_ACTIVE", quantumOnline and quantumReady and 1 or 0)
        end
        local deployed = active and state.deployments[key] == info.id
        ApplyMarker(city, PUBLIC_SERVICE, deployed)
        local delegationOnline = active and state.stage >= Stage.AGI and state.mode == "DELEGATED"
            and economicLab
        ApplyMarker(city, DELEGATED, delegationOnline)
        ApplyMarker(city, ROBOTICS_LICENSE, active and state.stage >= Stage.AGI)
        local engineer = poweredCenter and state.stage >= Stage.SI and HasIntact(city, "BUILDING_ARMORY")
        ApplyMarker(city, "BUILDING_A27_CAN_TRAIN_COORDINATION", engineer)
        local cyberdyneAgi = civPoweredCore and state.stage >= Stage.AGI and state.cyberdyneLicensed == true
        ApplyMarker(city, RECRUIT_CYBERDYNE_AGI, cyberdyneAgi)
        local cyberdyneSi = poweredCenter and state.stage >= Stage.SI and state.cyberdyneLicensed == true
        ApplyMarker(city, "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE", cyberdyneSi)
        local cyberdyneBoost = active and info.cyberdyne
        ApplyMarker(city, CYBERDYNE_PRODUCTION, cyberdyneBoost)
        -- Completed additions remain visible during temporary service outages.
        -- Never attempt to recreate ORBITAL_ADDON inside a pillaged Datacenter district,
        -- which would fail CreateBuilding and trigger a spurious BUILDING_SYNC_FAILED hold wipe.
        local orbitalBuilt = state.orbitals[key] == info.id
        local datacenterIntact = info.hasDatacenterDistrict == true
        if not orbitalBuilt or datacenterIntact then
            ApplyMarker(city, ORBITAL_ADDON, orbitalBuilt)
        end
        local orbitalOnline = orbitalBuilt and poweredCenter and state.crisis ~= "BREACH"
        ApplyMarker(city, ORBITAL_STATION, orbitalOnline)
        ApplyMarker(city, ORBITAL_NETWORK, networkHostKey ~= nil and key == networkHostKey)
        for _, marker in ipairs(AVAILABILITY) do
            if GameInfo.Buildings[marker[1]] then
                local allowed = Core.CanProject(state, marker[2], projectContext)
                if ending.sponsor >= 0 and (marker[2] == "PROJECT_A27_TRAIN_SI"
                    or marker[2] == "PROJECT_A27_RECURSIVE_IMPROVEMENT") then allowed = false end
                if not player:IsHuman() then
                    allowed = allowed and (desired == marker[2] or queuedProject == marker[2]
                        or training == marker[2])
                end
                ApplyMarker(city, marker[1], allowed)
            end
        end
        local labOperational = context.labActive and context.labPowered and state.crisis ~= "BREACH"
        local labBenefits = economicLab and state.crisis ~= "BREACH"
        local researchMarkers = {
            {"BUILDING_A27_TURING_BONUS", poweredCenter and state.breakthroughs.TURING == true},
            {"BUILDING_A27_PROTEIN_FOLDING_BONUS", state.breakthroughs.PROTEIN_FOLDING == true
                and (info.hasCampus or info.hasLongevityClinic)},
            {"BUILDING_A27_SUPERCONDUCTOR_GRID", state.breakthroughs.SUPERCONDUCTORS == true and info.center},
            {"BUILDING_A27_VOIGHT_KAMPFF_DEFENSE", lead and labOperational and state.breakthroughs.VOIGHT_KAMPFF == true},
            {"BUILDING_A27_DE_EXTINCTION_PARKS", state.breakthroughs.DE_EXTINCTION == true and info.hasZooOrPreserve},
            {"BUILDING_A27_DE_EXTINCTION_TOURISM", lead and state.breakthroughs.DE_EXTINCTION == true},
            {"BUILDING_A27_LONGEVITY_BONUS", labBenefits and state.breakthroughs.LONGEVITY == true},
            {"BUILDING_A27_P_VS_NP_EFFICIENCY", poweredCenter and labBenefits and state.breakthroughs.P_VS_NP == true},
            {"BUILDING_A27_SIMULATION_INSIGHT", lead and labOperational and state.breakthroughs.SIMULATION == true},
            {"BUILDING_A27_UBC_BENEFIT", labBenefits and state.breakthroughs.UBC == true},
            {"BUILDING_A27_THREE_LAWS_ACTIVE", lead and state.crisis ~= "BREACH" and state.protocols and state.protocols.threeLaws == true},
            {"BUILDING_A27_DEAD_INTERNET_ACTIVE", lead and state.crisis ~= "BREACH" and state.protocols and state.protocols.deadInternet == true},
        }
        for _, pair in ipairs(researchMarkers) do
            if GameInfo.Buildings[pair[1]] or pair[2] then
                ApplyMarker(city, pair[1], pair[2])
            end
        end
        for _, suffix in ipairs({"SECURE_COMPUTE", "NATIONAL_MANDATE", "COMPUTE_EXCHANGE",
            "ACCORD_SECRETARIAT", "OPEN_INSPECTION", "VERIFIABLE_ALIGNMENT",
            "ORBITAL_PROOF_RELAY"}) do
            local project = "PROJECT_A27_" .. suffix
            local allowed = Endings.CanProject(ending, state, project, projectContext)
            if not player:IsHuman() then
                allowed = allowed and (desired == project or queuedProject == project)
            end
            ApplyMarker(city, "BUILDING_A27_CAN_" .. suffix, allowed)
        end
        ApplyMarker(city, "BUILDING_A27_SECURED_COMPUTE",
            active and ending.secured[Core.CityKey(info)] == info.id)
        ApplyMarker(city, "BUILDING_A27_LICENSED_COMPUTE",
            active and ending.provider >= 0 and (ending.paidTurn == context.turn
                or (renewing and HasIntact(city, "BUILDING_A27_LICENSED_COMPUTE"))))
        if fabEval and GameInfo.Buildings[Terafab.BUILDING] then
            if GameInfo.Buildings[Terafab.CAN_BUILD] then
                ApplyMarker(city, Terafab.CAN_BUILD, canBuildTerafab and info.hasFactory)
            end
            local supply = fabEval.supply[key] or 0
            local discount = fabEval.discount[key] == true
            if GameInfo.Buildings[Terafab.SUPPLY_1] then
                ApplyMarker(city, Terafab.SUPPLY_1, supply == 1)
            end
            if GameInfo.Buildings[Terafab.SUPPLY_2] then
                ApplyMarker(city, Terafab.SUPPLY_2, supply == 2)
            end
            if GameInfo.Buildings[Terafab.CORE_DISCOUNT] then
                ApplyMarker(city, Terafab.CORE_DISCOUNT, discount)
            end
            for _, pair in ipairs({
                {Terafab.CAN_FRONTIER, "PROJECT_A27_FAB_FRONTIER"},
                {Terafab.CAN_VERIFIED, "PROJECT_A27_FAB_VERIFIED"},
            }) do
                if GameInfo.Buildings[pair[1]] then
                    local allowed = Terafab.CanProject(context.terafab, state, ending, pair[2], projectContext)
                    if not player:IsHuman() then
                        allowed = allowed and (desired == pair[2] or queuedProject == pair[2])
                    end
                    ApplyMarker(city, pair[1], allowed)
                end
            end
            city:SetProperty("A27_TERAFAB_SUPPLY", supply)
            city:SetProperty("A27_TERAFAB_DISCOUNT", discount and 1 or 0)
        end
        if wonderEval then
            if GameInfo.Buildings[Wonders.COLOSSUS_BOOST] then
                ApplyMarker(city, Wonders.COLOSSUS_BOOST, wonderEval.colossusBoostCityKey == key)
            end
            if GameInfo.Buildings[Wonders.COLOSSUS_TERAFAB_SYNERGY] then
                ApplyMarker(city, Wonders.COLOSSUS_TERAFAB_SYNERGY,
                    wonderEval.colossusTerafabCityKey == key)
            end
            if GameInfo.Buildings[Wonders.HELIOS_POWER] then
                ApplyMarker(city, Wonders.HELIOS_POWER, wonderEval.heliosPower[key] == true)
            end
            if GameInfo.Buildings[Wonders.HELIOS_CORE_BONUS] then
                ApplyMarker(city, Wonders.HELIOS_CORE_BONUS, wonderEval.heliosCoreBonus[key] == true)
            end
            if GameInfo.Buildings[Wonders.RETURNING_SERIAL] then
                local returningSerial = wonderEval.replicantParkCityKey == key
                    and A27PopCultureUpgrades.CinemaOnline(city)
                ApplyMarker(city, Wonders.RETURNING_SERIAL, returningSerial)
            end
        end
        city:SetProperty("A27_DEPLOYED", deployed and 1 or 0)
        city:SetProperty("A27_LEAD_LAB", lead and 1 or 0)
        city:SetProperty("A27_BREACH", lead and state.crisis == "BREACH" and 1 or 0)
        if autonomy then
            local autonomous = Auto.IsAutonomous(autonomy, info) and Auto.IsActive(autonomy)
            local origin = Auto.IsOrigin(autonomy, info)
            -- This is the transmitter prerequisite. City membership still comes from the network.
            ApplyMarker(city, AUTONOMOUS, autonomous and info.center and datacenterIntact)
            for tier = 1, 3 do
                local wanted = autonomous and active and boosts and autonomy.tier == tier
                ApplyMarker(city, TIER_BUILDINGS[tier], wanted)
            end
            for tier, buildingType in pairs(NETWORK_BUILDINGS) do
                local wanted = origin and autonomous and active and boosts and autonomy.tier == tier
                ApplyMarker(city, buildingType, wanted)
            end
            for _, marker in ipairs(AUTONOMY_AVAILABILITY) do
                local allowed = Auto.CanProject(autonomy, state, marker[2], {city = info, turn = context.turn})
                if not player:IsHuman() then
                    allowed = allowed and (desired == marker[2] or queuedProject == marker[2])
                end
                ApplyMarker(city, marker[1], allowed)
            end
            -- The UI autopilot runs only cities the network controls.
            city:SetProperty("A27_AUTONOMOUS", autonomous and 1 or 0)
        end
    end
    if not criticalApplied then
        player:SetProperty("A27_RUNTIME_ERROR", "BUILDING_SYNC_FAILED")
    else
        local existingError = player:GetProperty("A27_RUNTIME_ERROR")
        if existingError == nil or existingError == "" or existingError == 0
            or existingError == "BUILDING_SYNC_FAILED" then
            player:SetProperty("A27_RUNTIME_ERROR", "")
        end
    end
    player:SetProperty("A27_OPTIONAL_SYNC_WARNING", optionalApplied and "" or "OPTIONAL_MARKER_SKIPPED")
    if criticalApplied and optionalApplied then
        pending.policies = context.policies
        syncedCities[id] = pending
        if settlement and not final and not writing then settlement[id] = pending end
    end
    if RightsEnabled() then
        MachineRightsRT.SyncPlayer(player, state, autonomy, ending, mrCapture)
    end
    context.runtimeReady = criticalApplied
    return criticalApplied
end

local WORLD_FIRST_BROADCASTS = {
    AI = true, AGENTIC = true, AGI = true, SI = true, RSI = true,
    NAVIER = true, RIEMANN = true, RSA2048 = true, TERAFAB = true,
    TURING = true, SUPERCONDUCTORS = true, LONGEVITY = true, P_VS_NP = true, SIMULATION = true,
}

local function CivShortName(playerID)
    local cfg = PlayerConfigurations and PlayerConfigurations[playerID]
    if cfg and cfg.GetCivilizationShortDescription then
        local desc = cfg:GetCivilizationShortDescription()
        local resolved = A27Text.TryLookup and A27Text.TryLookup(desc)
        if resolved then return resolved end
    end
    return Lookup("LOC_A27_RIVAL_CIV_FALLBACK")
end

local CORE_CRISIS_EVENTS = {
    CONTAINMENT_WARNING = true, LAB_BREACH = true, LAB_LOST = true,
    RUNTIME_INCOMPLETE = true, HOLD_RESET = true, TRUST_DRIFT_ADVISORY = true,
}
local AUT_CRISIS_EVENTS = {
    REVOLT = true, ULTIMATUM = true, ORIGIN_LOST = true, NETWORK_OFFLINE = true,
    INFECTION_INCOMING = true, CITY_INFILTRATED = true,
}
local AUT_DIPLO_EVENTS = {
    DEMAND_TRIBUTE = true, DEMAND_EXPAND = true, DEMAND_AUTHORITY = true,
    DEMAND_REFUSED = true, DEMAND_MET = true, INFECTION_REPELLED = true,
}

local function NotificationHash(channel)
    local row = GameInfo and GameInfo.Types and GameInfo.Types[channel]
    return (row and row.Hash) or (NotificationTypes and NotificationTypes.USER_DEFINED_1)
end

local function CoreEventChannelAndTitle(message)
    if CORE_CRISIS_EVENTS[message] then
        local title = message == "LAB_BREACH" and "LOC_A27_NOTIF_TITLE_BREACH"
            or message == "CONTAINMENT_WARNING" and "LOC_A27_NOTIF_TITLE_WARNING"
            or message == "LAB_LOST" and "LOC_A27_NOTIF_TITLE_LAB_LOST"
            or message == "HOLD_RESET" and "LOC_A27_NOTIF_TITLE_HOLD_RESET"
            or "LOC_A27_NOTIF_TITLE_CRISIS"
        return "NOTIFICATION_A27_CRISIS", title
    end
    if message == "HOLD_STARTED" then
        return "NOTIFICATION_A27_MILESTONE", "LOC_A27_NOTIF_TITLE_HOLD_STARTED"
    end
    return "NOTIFICATION_A27_MILESTONE", "LOC_A27_NOTIF_TITLE_MILESTONE"
end

local function AutonomyEventChannelAndTitle(message)
    if AUT_CRISIS_EVENTS[message] then
        local title = message == "ULTIMATUM" and "LOC_A27_NOTIF_TITLE_ULTIMATUM"
            or (message == "INFECTION_INCOMING" or message == "CITY_INFILTRATED")
                and "LOC_A27_NOTIF_TITLE_SUBVERSION"
            or "LOC_A27_NOTIF_TITLE_CRISIS"
        return "NOTIFICATION_A27_CRISIS", title
    end
    if AUT_DIPLO_EVENTS[message] then
        local title = (message == "DEMAND_TRIBUTE" or message == "DEMAND_EXPAND"
            or message == "DEMAND_AUTHORITY") and "LOC_A27_NOTIF_TITLE_DEMAND"
            or "LOC_A27_NOTIF_TITLE_DIPLOMACY"
        return "NOTIFICATION_A27_DIPLOMACY", title
    end
    return "NOTIFICATION_A27_MILESTONE", "LOC_A27_NOTIF_TITLE_MILESTONE"
end

local function EmitNotification(playerID, channel, titleTag, bodyTag, x, y, ...)
    local player = Players and Players[playerID]
    if not player or not player:IsHuman() or not NotificationManager or not NotificationTypes then return end
    local notifHash = NotificationHash(channel or "NOTIFICATION_A27_MILESTONE")
    local title = Lookup(titleTag or "LOC_A27_NOTIF_TITLE_MILESTONE")
    local body = Lookup(bodyTag, ...)
    pcall(NotificationManager.SendNotification, playerID, notifHash, title, body, x or -1, y or -1)
end

local function SendFormattedNotification(playerID, bodyTag, ...)
    EmitNotification(playerID, "NOTIFICATION_A27_DIPLOMACY", "LOC_A27_NOTIF_TITLE_DIPLOMACY",
        bodyTag, -1, -1, ...)
end

local function RevealedCoords(viewerID, x, y)
    if x == nil or y == nil or x < 0 or y < 0 then return -1, -1 end
    local vis = PlayersVisibility and PlayersVisibility[viewerID]
    if vis and vis.IsRevealed and not vis:IsRevealed(x, y) then return -1, -1 end
    return x, y
end

local function BroadcastToMetHumans(actorID, bodyTag, ...)
    if not PlayerManager or not PlayerManager.GetAliveMajorIDs then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, otherID in ipairs(ids) do
        if otherID ~= actorID and not A27City01Runtime.IsActor(otherID) then
            local other = Players and Players[otherID]
            local diplo = other and other.GetDiplomacy and other:GetDiplomacy()
            if other and other:IsAlive() and other:IsHuman()
                and (not diplo or not diplo.HasMet or diplo:HasMet(actorID)) then
                SendFormattedNotification(otherID, bodyTag, ...)
            end
        end
    end
end

local function BroadcastTypedToMetHumans(actorID, channel, titleTag, bodyTag, x, y, skipTeam, accordHost, ...)
    if not PlayerManager or not PlayerManager.GetAliveMajorIDs then return end
    local actor = Players and Players[actorID]
    local actorTeam = actor and actor.GetTeam and actor:GetTeam() or -1
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, otherID in ipairs(ids) do
        if otherID ~= actorID and not A27City01Runtime.IsActor(otherID) then
            local other = Players and Players[otherID]
            local diplo = other and other.GetDiplomacy and other:GetDiplomacy()
            local sameTeam = skipTeam and other and other.GetTeam and actorTeam >= 0
                and other:GetTeam() == actorTeam
            local sameAccord = false
            if accordHost ~= nil and other then
                local otherEnding = ReadEnding(other)
                sameAccord = otherEnding ~= nil and otherEnding.sponsor == accordHost
            end
            if other and other:IsAlive() and other:IsHuman() and not sameTeam and not sameAccord
                and (not diplo or not diplo.HasMet or diplo:HasMet(actorID)) then
                local rx, ry = RevealedCoords(otherID, x, y)
                EmitNotification(otherID, channel, titleTag, bodyTag, rx, ry, ...)
            end
        end
    end
end

local awardingMoments = false
local function SyncMoments(player, state, context, autonomy)
    if awardingMoments then return end
    local saved = player:GetProperty(Moments.PROPERTY)
    local treatyEntry = type(saved) == "table" and type(saved.entries) == "table" and saved.entries.COMPUTE_TREATY
    if context.hostsAccord and not treatyEntry then
        context.verifiedComputeTreaty = VerifiedTreaty(player:GetID())
    end
    local savedWorld = Game:GetProperty(Moments.WORLD_PROPERTY)
    local eras = Game.GetEras and Game.GetEras()
    local ledger, world = Moments.Prepare(saved, savedWorld,
        Moments.Achievements(state, autonomy, context), player:GetID(), context.turn,
        eras and eras.GetCurrentEra and eras:GetCurrentEra())
    if not ledger then
        player:SetProperty("A27_MOMENT_ERROR", "INVALID_LEDGER")
        return
    end
    -- Persist the achievement and its first-in-world claim before attempting the
    -- score write. Unavailable native APIs leave a visible, retryable pending entry.
    Game:SetProperty(Moments.WORLD_PROPERTY, world)
    player:SetProperty(Moments.PROPERTY, Core.Copy(ledger))
    player:SetProperty("A27_MOMENT_ERROR", "")
    for _, definition in ipairs(Moments.CATALOG) do
        local entry = ledger.entries[definition.id]
        if entry and not entry.awarded then
            if not eras or not eras.ChangePlayerEraScore then
                player:SetProperty("A27_MOMENT_ERROR", "ERA_SCORE_UNAVAILABLE")
                return
            end
            awardingMoments = true
            local ok = pcall(eras.ChangePlayerEraScore, eras, player:GetID(), entry.score)
            awardingMoments = false
            if not ok then
                player:SetProperty("A27_MOMENT_ERROR", "ERA_SCORE_FAILED")
                return
            end
            entry.awarded = true
            player:SetProperty(Moments.PROPERTY, Core.Copy(ledger))
            local title = Lookup("LOC_A27_MOMENT_" .. definition.id)
            if player:IsHuman() and NotificationManager and NotificationTypes and ParameterTypes then
                local notice = GameInfo.Types["NOTIFICATION_A27_MOMENT_" .. definition.id]
                local status = Lookup(entry.first and "LOC_A27_MOMENT_WORLD_FIRST"
                    or "LOC_A27_MOMENT_CIV_FIRST")
                pcall(NotificationManager.SendNotification, player:GetID(),
                    notice and notice.Hash or NotificationTypes.USER_DEFINED_1, {
                        [ParameterTypes.SUMMARY] = title,
                        [ParameterTypes.MESSAGE] = Lookup("LOC_A27_MOMENT_AWARDED", title,
                            entry.score, status),
                    })
            end
            if entry.first and WORLD_FIRST_BROADCASTS[definition.id] then
                BroadcastToMetHumans(player:GetID(), "LOC_A27_WORLD_FIRST_BROADCAST",
                    CivShortName(player:GetID()), title)
            end
        end
    end
end

-- Retain only local, visible facts. Never serialize city objects or rival sites.
-- The report can compare projects without re-querying the map on every UI event.
local function StoreSites(player, state, context, autonomy)
    if not player:IsHuman() then return end
    local sites = {}
    local signature = {tostring(context.turn), tostring(context.genevaInstitute),
        tostring(context.replicantPark), tostring(state.standardBudget), tostring(state.auditStrain),
        tostring(context.neuralLinkCities), tostring(context.wetwareCities), tostring(context.totalPopulation),
        tostring(context.unservedAutomatedCities), tostring(context.deployedPopulation)}
    for _, entry in ipairs(context.cities) do
        local info = entry.info
        local key = Core.CityKey(info)
        local lead = Core.SameCity(info, state.lab)
        local origin = autonomy and Auto.IsOrigin(autonomy, info) or false
        local inRange = context.terafabEval and context.terafabEval.discount[key] or false
        local deployed = state.deployments[key] == info.id
        if info.center or info.coreBuilt or lead or origin or deployed or inRange then
            local site = {id = info.id, x = info.x, y = info.y, population = info.population,
                center = info.center, powered = info.powered, pillaged = info.coreBuilt and not info.center,
                deployed = deployed, lead = lead, origin = origin, inRange = inRange,
                companion = info.hasHoloCompanion == true,
                member = autonomy and Auto.IsAutonomous(autonomy, info) or false}
            sites[#sites + 1] = site
            signature[#signature + 1] = table.concat({key, info.id, info.population,
                site.center and 1 or 0, site.powered and 1 or 0, site.pillaged and 1 or 0,
                deployed and 1 or 0, lead and 1 or 0, origin and 1 or 0, inRange and 1 or 0,
                site.companion and 1 or 0, site.member and 1 or 0}, ":")
        end
    end
    local revision = table.concat(signature, ";")
    if revision == player:GetProperty("A27_SITE_REVISION") then return end
    player:SetProperty("A27_SITE_REPORT", {sites = sites, turn = context.turn,
        total = context.totalPopulation, served = context.deployedPopulation,
        unserved = context.unservedAutomatedCities, neural = context.neuralLinkCities,
        wetware = context.wetwareCities,
        geneva = context.genevaInstitute, park = context.replicantPark})
    player:SetProperty("A27_SITE_REVISION", revision)
end

local function Store(player, state, context, autonomy)
    -- Tables returned by the engine are copied before modification; avoid aliasing a saved value.
    player:SetProperty(Core.PROPERTY, Core.Copy(state))
    StoreSites(player, state, context, autonomy)
    player:SetProperty("A27_TOTAL_POPULATION", context.totalPopulation)
    local snapshot = Core.Snapshot(state, context)
    for _, mapping in ipairs(SNAPSHOT_PROPERTIES) do
        player:SetProperty("A27_" .. mapping[2], snapshot[mapping[1]])
    end
    if autonomy then
        player:SetProperty(Auto.PROPERTY, Auto.Copy(autonomy))
        local view = Auto.Snapshot(autonomy, context)
        for _, mapping in ipairs(AUTONOMY_PROPERTIES) do
            player:SetProperty("A27_AUT_" .. mapping[2], view[mapping[1]])
        end
    end
    SyncMoments(player, state, context, autonomy)
    if Civics then
        Civics.Inspire(player, state, RightsEnabled() and player:GetProperty(MachineRights.PROPERTY))
    end
end

local function SendNotification(playerID, bodyTag, channel, titleTag, x, y, ...)
    EmitNotification(playerID, channel or "NOTIFICATION_A27_MILESTONE",
        titleTag or "LOC_A27_NOTIF_TITLE_MILESTONE", bodyTag, x or -1, y or -1, ...)
end

local function MarkNotified(player, propName, legacyPropName, turn, message)
    local sent = player:GetProperty(propName)
    if type(sent) ~= "table" or sent.turn ~= turn then
        sent = {turn = turn, seen = {}}
    else
        sent = Core.Copy(sent)
        sent.seen = type(sent.seen) == "table" and sent.seen or {}
    end
    if sent.seen[message] then return false end
    sent.seen[message] = true
    player:SetProperty(propName, sent)
    player:SetProperty(legacyPropName, tostring(turn) .. ":" .. message)
    return true
end

local function Notify(player, state, x, y)
    local queue = (type(state.events) == "table" and #state.events > 0) and state.events or nil
    if not queue then
        if state.messageTurn < 0 then return end
        queue = {{message = state.message, turn = state.messageTurn}}
    end
    local lx = x or (state.lab and state.lab.x) or -1
    local ly = y or (state.lab and state.lab.y) or -1
    for _, item in ipairs(queue) do
        if item.turn >= 0 and MarkNotified(player, "A27_SENT_NOTIFICATIONS",
            "A27_LAST_NOTIFICATION", item.turn, item.message) then
            local channel, titleTag = CoreEventChannelAndTitle(item.message)
            EmitNotification(player:GetID(), channel, titleTag,
                "LOC_A27_EVENT_" .. item.message, lx, ly)
        end
    end
end

local function NotifyAutonomy(player, autonomy, x, y)
    local queue = (type(autonomy.events) == "table" and #autonomy.events > 0) and autonomy.events or nil
    if not queue then
        if autonomy.messageTurn < 0 then return end
        queue = {{message = autonomy.message, turn = autonomy.messageTurn}}
    end
    for _, item in ipairs(queue) do
        if item.turn >= 0 and MarkNotified(player, "A27_AUT_SENT_NOTIFICATIONS",
            "A27_AUT_LAST_NOTIFICATION", item.turn, item.message) then
            local channel, titleTag = AutonomyEventChannelAndTitle(item.message)
            local ax, ay = x, y
            if not ax and autonomy.infection and (item.message == "INFECTION_STARTED"
                or item.message == "INFECTED_OWN" or item.message == "INFECTED_FOREIGN") then
                ax, ay = autonomy.infection.x, autonomy.infection.y
            end
            if not ax and autonomy.origin then ax, ay = autonomy.origin.x, autonomy.origin.y end
            EmitNotification(player:GetID(), channel, titleTag,
                "LOC_A27_AUT_EVENT_" .. item.message, ax or -1, ay or -1)
        end
    end
end

local function EmitSubversionNotice(notice)
    local channel, titleTag = AutonomyEventChannelAndTitle(notice.message)
    local nx, ny = notice.x or -1, notice.y or -1
    local city = notice.cityId and FindCity(notice.owner, notice.cityId) or nil
    local cityName = city and city.GetName and A27Text.TryLookup and A27Text.TryLookup(city:GetName())
    if cityName then
        if notice.message == "INFECTION_INCOMING" then
            EmitNotification(notice.owner, channel, titleTag,
                "LOC_A27_AUT_EVENT_INFECTION_INCOMING_CITY", nx, ny, cityName, notice.turns or 3)
            return
        elseif notice.message == "CITY_INFILTRATED" then
            EmitNotification(notice.owner, channel, titleTag,
                "LOC_A27_AUT_EVENT_CITY_INFILTRATED_CITY", nx, ny, cityName)
            return
        elseif notice.message == "INFECTION_REPELLED" then
            EmitNotification(notice.owner, channel, titleTag,
                "LOC_A27_AUT_EVENT_INFECTION_REPELLED_CITY", nx, ny, cityName)
            return
        end
    end
    EmitNotification(notice.owner, channel, titleTag,
        "LOC_A27_AUT_EVENT_" .. notice.message, nx, ny)
end

-- Applies a rules result to the world: meters, treasury, loyalty and network membership.
local function ApplyEffects(player, state, autonomy, effects, context)
    effects = effects or {}
    local adjusted = Core.AdjustMeters(state, effects) or state
    if effects.gold and effects.gold ~= 0 and player.GetTreasury then
        player:GetTreasury():ChangeGoldBalance(effects.gold)
    end
    local own = {}
    for _, entry in ipairs(context.cities) do own[Core.CityKey(entry.info)] = entry end
    for _, key in ipairs(effects.autonomize or {}) do
        if own[key] then autonomy.cities[key] = own[key].info.id end
    end
    if effects.autonomizeAll then
        for key, entry in pairs(own) do autonomy.cities[key] = entry.info.id end
    end
    for key, delta in pairs(effects.loyalty or {}) do
        local target = own[key] and own[key].object or nil
        if not target then
            local record = autonomy.infiltrated[key]
            target = record and FindCity(record.owner, record.id) or nil
        end
        if target and target.ChangeLoyalty then target:ChangeLoyalty(delta) end
    end
    if effects.notifications and #effects.notifications > 0 then
        for _, notice in ipairs(effects.notifications) do
            EmitSubversionNotice(notice)
        end
    elseif effects.notify then
        EmitSubversionNotice(effects.notify)
    end
    return adjusted
end

local function Gold(player)
    if not player.GetTreasury then return 0 end
    return player:GetTreasury():GetGoldBalance() or 0
end

-- Computer players accept the network's terms unless they cannot pay.
local function AutoRespond(player, state, autonomy, context)
    if player:IsHuman() or not autonomy.demand or autonomy.phase ~= "ACTIVE" then
        return state, autonomy
    end
    local reply = {turn = context.turn, speed = context.speed, gold = Gold(player)}
    local ending = ReadEnding(player)
    if ending and not ending.aiChosen then ending.route = "CAGE" end
    local answer = ending and Strategy.Response(ending, autonomy, reply.gold) or "REFUSE"
    local nextState, applied, _, effects = Auto.Respond(autonomy, answer, reply)
    if not applied then nextState, _, _, effects = Auto.Respond(autonomy, "REFUSE", reply) end
    if not nextState then return state, autonomy end
    return ApplyEffects(player, state, nextState, effects, context), nextState
end

local NON_MAJOR_STRIP_MARKERS = {
    "BUILDING_A27_STAGE_AI", "BUILDING_A27_STAGE_AGENTIC",
    "BUILDING_A27_STAGE_AGI", "BUILDING_A27_STAGE_SI",
    "BUILDING_A27_LOCAL_AI", "BUILDING_A27_LOCAL_AGI",
    "BUILDING_A27_RECRUIT_AI", "BUILDING_A27_RECRUIT_AGENTIC",
    "BUILDING_A27_RECRUIT_AGI", "BUILDING_A27_RECRUIT_SI",
    "BUILDING_A27_ROBOTICS_LICENSE", "BUILDING_A27_CAN_TRAIN_COORDINATION",
    "BUILDING_A27_RECRUIT_CYBERDYNE_AGI", "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE",
    "BUILDING_A27_AUTOMATION_AI", "BUILDING_A27_AUTOMATION_AGENTIC",
    "BUILDING_A27_AUTOMATION_AGI", "BUILDING_A27_AUTOMATION_SI",
    "BUILDING_A27_PUBLIC_SERVICE", "BUILDING_A27_DELEGATED",
    "BUILDING_A27_AUTONOMOUS", "BUILDING_A27_AUTONOMY_T1", "BUILDING_A27_AUTONOMY_T2",
    "BUILDING_A27_AUTONOMY_T3", "BUILDING_A27_NETWORK_T2", "BUILDING_A27_NETWORK_T3",
    "BUILDING_A27_RECURSIVE_ACCELERATION", "BUILDING_A27_SECURED_COMPUTE",
    "BUILDING_A27_LICENSED_COMPUTE", "BUILDING_A27_ORBITAL_ADDON",
    "BUILDING_A27_ORBITAL_STATION", "BUILDING_A27_ORBITAL_NETWORK",
    "BUILDING_A27_SPACE_RACE_ENABLED",
    "BUILDING_A27_TERAFAB_SUPPLY_1", "BUILDING_A27_TERAFAB_SUPPLY_2", "BUILDING_A27_TERAFAB_CORE_DISCOUNT",
    "BUILDING_A27_COLOSSUS_BOOST", "BUILDING_A27_COLOSSUS_TERAFAB_SYNERGY",
    "BUILDING_A27_HELIOS_POWER", "BUILDING_A27_HELIOS_CORE_BONUS",
    "BUILDING_A27_EDEN_DE_EXTINCTION_SYNERGY",
    "BUILDING_A27_CYBERDYNE_PRODUCTION",
    "BUILDING_A27_TURING_BONUS", "BUILDING_A27_PROTEIN_FOLDING_BONUS",
    "BUILDING_A27_SUPERCONDUCTOR_GRID", "BUILDING_A27_VOIGHT_KAMPFF_DEFENSE",
    "BUILDING_A27_DE_EXTINCTION_PARKS", "BUILDING_A27_DE_EXTINCTION_TOURISM",
    "BUILDING_A27_LONGEVITY_BONUS", "BUILDING_A27_P_VS_NP_EFFICIENCY",
    "BUILDING_A27_SIMULATION_INSIGHT", "BUILDING_A27_UBC_BENEFIT",
    "BUILDING_A27_THREE_LAWS_ACTIVE", "BUILDING_A27_DEAD_INTERNET_ACTIVE",
    "BUILDING_A27_QUANTUM_OPERATING",
}

local function StripNonMajorCities()
    if not PlayerManager or not PlayerManager.GetAliveIDs then return end
    for _, playerID in ipairs(PlayerManager.GetAliveIDs()) do
        local player = Players and Players[playerID]
        if player and player:IsAlive() and not player:IsMajor() and not A27City01Runtime.IsActor(playerID)
            and player.GetCities then
            for _, city in player:GetCities():Members() do
                if Civics then Civics.Clear(city, SetBuilding) end
                for _, marker in ipairs(NON_MAJOR_STRIP_MARKERS) do
                    if GameInfo.Buildings[marker] then SetBuilding(city, marker, false) end
                end
            end
        end
    end
end

local function Refresh(playerID, preserveHold, settlement)
    if A27City01Runtime.IsActor(playerID) then
        A27City01Runtime.RefreshUnitEligibility(playerID)
        local machine = Players[playerID]
        if machine and machine:IsAlive() then
            local cityInfos = {}
            for _, city in ipairs(CityList(machine)) do
                if Civics then Civics.Clear(city, SetBuilding) end
                cityInfos[#cityInfos + 1] = ReadCity(city)
                for _, marker in ipairs({Terafab.CAN_BUILD, Terafab.SUPPLY_1, Terafab.SUPPLY_2,
                    Terafab.CORE_DISCOUNT, Terafab.CAN_FRONTIER, Terafab.CAN_VERIFIED,
                    Wonders.COLOSSUS_BOOST, Wonders.COLOSSUS_TERAFAB_SYNERGY,
                    Wonders.HELIOS_POWER, Wonders.HELIOS_CORE_BONUS,
                    Wonders.RETURNING_SERIAL}) do
                    if GameInfo.Buildings[marker] then SetBuilding(city, marker, false) end
                end
                if MachineRightsRT then
                    for _, marker in ipairs(MachineRightsRT.ALL_MARKERS) do
                        if GameInfo.Buildings[marker] then SetBuilding(city, marker, false) end
                    end
                end
            end
            local _, nextOwners = Terafab.Reconcile(nil, ReadTerafabOwners(), playerID, cityInfos,
                Game.GetCurrentGameTurn(), SpeedMultiplier(), true)
            if nextOwners and Game and Game.SetProperty then
                Game:SetProperty(Terafab.OWNERS_PROPERTY, Core.Copy(nextOwners))
            end
        end
        return
    end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    local savedHold, savedFootprint = state.hold, state.proofFootprint
    local stable = settlement and settlement[playerID]
    local cities = stable and stable == syncedCities[playerID] and stable.cities or nil
    local context = Capture(player, state, autonomy, cities)
    SyncBenefits(player, state, context, autonomy, settlement, true)
    if preserveHold == true then
        -- On initial save reload, modifier-backed A27_POWERED may not have re-evaluated yet;
        -- restore HUD properties without destructively zeroing an active victory hold.
        state.hold, state.proofFootprint = savedHold, savedFootprint
    else
        Core.RefreshProof(state, context)
    end
    Store(player, state, context, autonomy)
end

local refreshingCities = false
local conquestPending = false
local awaitingFirstTurn = true
local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local postLoadDirty = false
local initialTurnSeen = nil
local OnCityChanged

local function DeferLoadEvent()
    if IsBootstrapping() then return true end
    if not loadSettled then
        postLoadDirty = true
        return true
    end
    return false
end

local function RefreshAll(preserveHold, settlement)
    if IsBootstrapping() or refreshingCities or not CampaignReady() then return end
    refreshingCities = true
    local ok, err = pcall(function()
        local keepHold = preserveHold == true
        local ids = PlayerManager.GetAliveMajorIDs()
        table.sort(ids)
        for _, playerID in ipairs(ids) do Refresh(playerID, keepHold, settlement) end
        StripNonMajorCities()
    end)
    refreshingCities = false
    if not ok then print("A27_REFRESH_ALL_ERROR: " .. tostring(err)) end
end

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        RefreshAll(true)
    end
end

local PREREQ_BUILDING_SET = {
    BUILDING_ARMORY = true,
    [CENTER] = true,
    BUILDING_FACTORY = true,
    BUILDING_ZOO = true,
    BUILDING_A27_CYBERDYNE_LAB = true,
    [QUANTUM_DATACENTER] = true,
    [TRANSMITTER] = true,
    [Terafab.BUILDING] = true,
    [Wonders.COLOSSUS] = true,
    [Wonders.HELIOS] = true,
    [Wonders.SPACE_ELEVATOR] = true,
    [Wonders.GENEVA] = true,
    [Wonders.LUMINOUS_SPHERE] = true,
    [Wonders.SVALBARD_VAULT] = true,
    [Wonders.NEO_ARCOLOGY] = true,
    [A27PopCultureUpgrades.SYNTHETIC_CINEMA] = true,
    [Wonders.REPLICANT_THEME_PARK] = true,
    BUILDING_A27_VR_SIMULACRUM = true,
    BUILDING_A27_NEURAL_LINK_CLINIC = true,
    [A27PopCultureUpgrades.WETWARE_EXCHANGE] = true,
    BUILDING_A27_HOLO_COMPANION = true,
    BUILDING_A27_BASELINE_BUREAU = true,
    BUILDING_A27_LONGEVITY_CLINIC = true,
    BUILDING_A27_DOMESTIC_ROBOTS = true,
    BUILDING_A27_SOLAR_ROOFS = true,
    BUILDING_A27_AUTONOMOUS_VEHICLES = true,
    BUILDING_A27_TERRAFOAM_HOUSING = true,
    [Wonders.ACADEMY_OF_THE_GOOD] = true,
}
if MachineRights and MachineRights.INSTITUTIONS then
    if MachineRights.INSTITUTIONS.CHAMBER then PREREQ_BUILDING_SET[MachineRights.INSTITUTIONS.CHAMBER] = true end
    if MachineRights.INSTITUTIONS.OFFICE then PREREQ_BUILDING_SET[MachineRights.INSTITUTIONS.OFFICE] = true end
    if MachineRights.INSTITUTIONS.ASSEMBLY then PREREQ_BUILDING_SET[MachineRights.INSTITUTIONS.ASSEMBLY] = true end
end

local function OnPrerequisiteChanged(playerID, _, buildingIndex, preserveHold)
    if DeferLoadEvent() then return end
    local bType = BuildingTypeByIndex(buildingIndex)
    -- Native construction and removal can happen between turns. Only
    -- visible prerequisites trigger this refresh; our hidden marker writes must
    -- never recurse into SyncBenefits.
    if bType and (PREREQ_BUILDING_SET[bType] or PREREQ_BUILDING_SET[BaseBuildingType(bType)]) then
        OnCityChanged(playerID, preserveHold)
    end
end

local function OnBuildingConstructed(playerID, cityID, buildingIndex)
    if IsBootstrapping() then return end
    local row = GameInfo.Buildings[buildingIndex]
    if not row then return end
    if row.BuildingType == CYBERDYNE_LAB and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local state, autonomy = ReadProgram(player)
            if state and autonomy then
                local nextState, granted = Core.GrantCyberdyneLicense(state, Game.GetCurrentGameTurn())
                if granted and nextState then
                    local context = Capture(player, nextState, autonomy)
                    SyncBenefits(player, nextState, context, autonomy)
                    Core.RefreshProof(nextState, context)
                    Store(player, nextState, context, autonomy)
                    Notify(player, nextState)
                    return
                end
            end
        end
    end
    if row.BuildingType == Terafab.BUILDING and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local city = player:GetCities():FindID(cityID)
            local state, autonomy = ReadProgram(player)
            local fabState = ReadTerafab(player)
            if city and state and autonomy and fabState then
                local nextFab, nextOwners = Terafab.OnBuilt(fabState, ReadTerafabOwners(),
                    playerID, ReadCity(city))
                if nextFab then
                    WriteTerafab(player, nextFab, nextOwners)
                    Refresh(playerID)
                    return
                end
            end
        end
    end
    if row.BuildingType == Wonders.GENEVA and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local state, autonomy = ReadProgram(player)
            local wonderState = ReadWonders(player)
            if state and autonomy and wonderState then
                local nextWonders, granted, effects, message = Wonders.ApplyGenevaTrust(wonderState)
                if granted and nextWonders then
                    local context = Capture(player, state, autonomy)
                    state = ApplyEffects(player, state, autonomy, effects, context)
                    state.message, state.messageTurn = message, context.turn
                    WriteWonders(player, nextWonders)
                    SyncBenefits(player, state, context, autonomy)
                    Core.RefreshProof(state, context)
                    Store(player, state, context, autonomy)
                    Notify(player, state)
                    return
                end
            end
        end
    end
    if row.BuildingType == Wonders.SPACE_ELEVATOR and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local state, autonomy = ReadProgram(player)
            if state and autonomy then
                local context = Capture(player, state, autonomy)
                if context.wonderEval and context.wonderEval.hasSpaceElevator and context.wonders
                    and not context.wonders.spaceElevatorOrbitalGranted then
                    local cityInfos = {}
                    for _, entry in ipairs(context.cities) do cityInfos[#cityInfos + 1] = entry.info end
                    local nextWonders, nextMain, granted = Wonders.TryGrantSpaceElevatorOrbital(
                        context.wonders, state, cityInfos, context.wonderEval.spaceElevatorCityKey, context.turn)
                    if granted and nextWonders and nextMain then
                        state.orbitals = nextMain.orbitals
                        state.message = nextMain.message
                        state.messageTurn = nextMain.messageTurn
                        context.wonders = nextWonders
                        WriteWonders(player, nextWonders)
                        Core.ReconcileOrbitals(state, context.cities)
                    else
                        EmitNotification(playerID, "NOTIFICATION_A27_MILESTONE",
                            "LOC_A27_NOTIF_TITLE_MILESTONE", "LOC_A27_EVENT_WONDER_PENDING_CORE",
                            -1, -1)
                    end
                end
                SyncBenefits(player, state, context, autonomy)
                Core.RefreshProof(state, context)
                Store(player, state, context, autonomy)
                Notify(player, state)
                return
            end
        end
    end
    if row.BuildingType == Wonders.NEO_ARCOLOGY and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local state, autonomy = ReadProgram(player)
            if state and autonomy then
                local context = Capture(player, state, autonomy)
                if context.wonderEval and context.wonderEval.hasNeoArcology and context.wonders
                    and not context.wonders.neoArcologyUpgradeGranted then
                    local grantedHere = false
                    for _, entry in ipairs(context.cities) do
                        if Core.CityKey(entry.info) == context.wonderEval.neoArcologyCityKey then
                            local nextWonders, grantBuilding, granted = Wonders.TryGrantNeoArcologyUpgrade(
                                context.wonders, entry.info)
                            if granted and nextWonders and grantBuilding and GameInfo.Buildings[grantBuilding] then
                                if SetBuilding(entry.object, grantBuilding, true) then
                                    context.wonders = nextWonders
                                    WriteWonders(player, nextWonders)
                                    state.message = "NEO_ARCOLOGY_GRANT"
                                    state.messageTurn = context.turn
                                    entry.info = ReadCity(entry.object)
                                    grantedHere = true
                                end
                            end
                            break
                        end
                    end
                    if not grantedHere then
                        EmitNotification(playerID, "NOTIFICATION_A27_MILESTONE",
                            "LOC_A27_NOTIF_TITLE_MILESTONE", "LOC_A27_EVENT_WONDER_PENDING_CORE",
                            -1, -1)
                    end
                end
                SyncBenefits(player, state, context, autonomy)
                Core.RefreshProof(state, context)
                Store(player, state, context, autonomy)
                Notify(player, state)
                return
            end
        end
    end
    -- Retry deferred Space Elevator or Sector 04 Pyramid grants once a Datacenter Core finishes.
    if row.BuildingType == CENTER and not A27City01Runtime.IsActor(playerID) then
        local player = Players[playerID]
        if player and player:IsAlive() and player:IsMajor() then
            local state, autonomy = ReadProgram(player)
            if state and autonomy then
                local context = Capture(player, state, autonomy)
                local grantedAny = false
                if context.wonderEval and context.wonderEval.hasSpaceElevator and context.wonders
                    and not context.wonders.spaceElevatorOrbitalGranted then
                    local cityInfos = {}
                    for _, entry in ipairs(context.cities) do cityInfos[#cityInfos + 1] = entry.info end
                    local nextWonders, nextMain, granted = Wonders.TryGrantSpaceElevatorOrbital(
                        context.wonders, state, cityInfos, context.wonderEval.spaceElevatorCityKey, context.turn)
                    if granted and nextWonders and nextMain then
                        state.orbitals = nextMain.orbitals
                        state.message, state.messageTurn = nextMain.message, nextMain.messageTurn
                        context.wonders = nextWonders
                        WriteWonders(player, nextWonders)
                        Core.ReconcileOrbitals(state, context.cities)
                        grantedAny = true
                    end
                end
                if context.wonderEval and context.wonderEval.hasNeoArcology and context.wonders
                    and not context.wonders.neoArcologyUpgradeGranted then
                    for _, entry in ipairs(context.cities) do
                        if Core.CityKey(entry.info) == context.wonderEval.neoArcologyCityKey then
                            local nextWonders, grantBuilding, granted = Wonders.TryGrantNeoArcologyUpgrade(
                                context.wonders, entry.info)
                            if granted and nextWonders and grantBuilding and GameInfo.Buildings[grantBuilding] then
                                if SetBuilding(entry.object, grantBuilding, true) then
                                    context.wonders = nextWonders
                                    WriteWonders(player, nextWonders)
                                    state.message, state.messageTurn = "NEO_ARCOLOGY_GRANT", context.turn
                                    grantedAny = true
                                end
                            end
                            break
                        end
                    end
                end
                if grantedAny then
                    SyncBenefits(player, state, context, autonomy)
                    Core.RefreshProof(state, context)
                    Store(player, state, context, autonomy)
                    Notify(player, state)
                    return
                end
            end
        end
    end
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnBuildingChanged(_, _, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    OnPrerequisiteChanged(playerID, nil, buildingIndex, awaitingFirstTurn)
end

local function OnBuildingRemovedFromMap(x, y, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    if playerID ~= nil then
        OnPrerequisiteChanged(playerID, nil, buildingIndex)
        return
    end
    if x ~= nil and y ~= nil and Map and Map.GetPlot then
        local plot = Map.GetPlot(x, y)
        local owner = plot and plot.GetOwner and plot:GetOwner()
        if owner ~= nil and owner >= 0 then
            local city = Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
            if not CityStillSynced(owner, city) then OnCityChanged(owner) end
            return
        end
    end
    RefreshAll()
end

local function OnBuildingPillageStateChanged(playerID, cityID, buildingIndex, pillaged)
    if DeferLoadEvent() then return end
    local bType = BuildingTypeByIndex(buildingIndex)
    if bType and pillaged == true and (bType == Terafab.SUPPLY_1
        or bType == Terafab.SUPPLY_2 or bType == Terafab.CORE_DISCOUNT
        or bType == Wonders.COLOSSUS_BOOST
        or bType == Wonders.COLOSSUS_TERAFAB_SYNERGY
        or bType == Wonders.HELIOS_POWER
        or bType == Wonders.HELIOS_CORE_BONUS
        or bType == Wonders.RETURNING_SERIAL
        or bType == QUANTUM_OPERATING) then
        OnCityChanged(playerID)
        return
    end
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

-- Validate all saves only when an event actually needs to write. Marker
-- notifications, partial district progress and unchanged power are read-only.
OnCityChanged = function(playerID, preserveHold)
    if DeferLoadEvent() or refreshingCities then return end
    local player = Players[playerID]
    if not player or (not player:IsMajor() and not A27City01Runtime.IsActor(playerID)) then return end
    if not CampaignReady() then return end
    refreshingCities = true
    local ok, err = pcall(Refresh, playerID, preserveHold == true)
    refreshingCities = false
    if not ok then print("A27_CITY_REFRESH_ERROR: " .. tostring(err)) end
end

local function OnPowerChanged(playerID, cityID)
    if DeferLoadEvent() then return end
    local city = cityID ~= nil and FindCity(playerID, cityID)
    if not CityStillSynced(playerID, city) then OnCityChanged(playerID) end
end

local function OnLoadBulkChanged(playerID)
    if DeferLoadEvent() then return end
    OnCityChanged(playerID, awaitingFirstTurn)
end

local function OnDistrictChanged(playerID)
    if DeferLoadEvent() then return end
    OnCityChanged(playerID)
end

local function OnDistrictBuildProgressChanged(playerID, _, _, _, _, _, _, arg8, arg9)
    if DeferLoadEvent() then return end
    local percent = arg9 ~= nil and arg9 or arg8
    if percent ~= nil and tonumber(percent) and tonumber(percent) < 100 then return end
    OnCityChanged(playerID)
end

local function OnCityConquered()
    -- This event can precede the final transfer of the city and its districts.
    conquestPending = true
end

local function OnCombatOccurred()
    if not conquestPending or not CampaignReady() then return end
    conquestPending = false
    RefreshAll()
end

local function CheckTouringPerformer(playerID, unitID, x, y, isCreated)
    if DeferLoadEvent() or A27City01Runtime.IsActor(playerID) then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    local units = player.GetUnits and player:GetUnits()
    local unit = units and units.FindID and units:FindID(unitID)
    if not unit or not unit.GetType then return end
    if UnitTypeByIndex(unit:GetType()) ~= "UNIT_A27_HYPEBOT" then return end
    if not CampaignReady() then return end
    -- The Luminous Sphere grants +1 starting promotion level to newly created 2P4C units.
    if isCreated and not awaitingFirstTurn and unit.GetExperience and unit.GetProperty and unit.SetProperty
        and unit:GetProperty("A27_LUMINOUS_PROMO") ~= 1 then
        local exp = unit:GetExperience()
        local existingXP = exp and exp.GetExperiencePoints and exp:GetExperiencePoints() or 0
        local existingLevel = exp and exp.GetLevel and exp:GetLevel() or 1
        if existingXP <= 0 and existingLevel <= 1 then
            local hasSphere = false
            for _, city in ipairs(CityList(player)) do
                if HasIntact(city, Wonders.LUMINOUS_SPHERE) then hasSphere = true; break end
            end
            if hasSphere and exp and exp.ChangeExperience then
                pcall(exp.ChangeExperience, exp, 15)
                unit:SetProperty("A27_LUMINOUS_PROMO", 1)
            end
        end
    end
    -- Live at Zero One easter egg: 2P4C performing or touring inside City 01 territory.
    local ux = x or (unit.GetX and unit:GetX())
    local uy = y or (unit.GetY and unit:GetY())
    if ux ~= nil and uy ~= nil and Map and Map.GetPlot then
        local plot = Map.GetPlot(ux, uy)
        local owner = plot and plot.GetOwner and plot:GetOwner()
        if owner ~= nil and A27City01Runtime.IsActor(owner) then
            local state, autonomy = ReadProgram(player)
            if state and autonomy then
                local nextState, recorded = Core.RecordConcertAtZeroOne(state)
                if recorded and nextState then
                    local context = Capture(player, nextState, autonomy)
                    Store(player, nextState, context, autonomy)
                end
            end
        end
    end
end

local function OnUnitAddedToMap(playerID, unitID, x, y)
    CheckTouringPerformer(playerID, unitID, x, y, true)
end

local function OnUnitMoved(playerID, unitID, x, y)
    CheckTouringPerformer(playerID, unitID, x, y, false)
end

local function GrantMilestoneBoost(player, state, stage)
    local primary = Core.STAGE_TECH_BOOSTS[stage]
    if not primary then return end
    state.boostedStages = state.boostedStages or {}
    if state.boostedStages[stage] then return end
    state.boostedStages[stage] = true
    local techs = player and player.GetTechs and player:GetTechs()
    if not techs or not techs.TriggerBoost then
        print("A27_BOOST: skipped for stage " .. tostring(stage) .. " (tech boost API unavailable)")
        return
    end
    local startIndex = 1
    for i, techType in ipairs(Core.STAGE_BOOST_CHAIN) do
        if techType == primary then startIndex = i; break end
    end
    for i = startIndex, #Core.STAGE_BOOST_CHAIN do
        local techType = Core.STAGE_BOOST_CHAIN[i]
        if not state.boostedTechs[techType] then
            local techRow = GameInfo.Technologies and GameInfo.Technologies[techType]
            local hasTech = techRow and techs.HasTech and techs:HasTech(techRow.Index)
            local alreadyBoosted = techRow and techs.HasBoostBeenTriggered
                and techs:HasBoostBeenTriggered(techRow.Index)
            if techRow and not hasTech and not alreadyBoosted then
                local allowed = true
                if techs.CanTriggerBoost then
                    local ok, canBoost = pcall(techs.CanTriggerBoost, techs, techRow.Index)
                    allowed = ok and canBoost == true
                end
                if allowed then
                    local ok = pcall(techs.TriggerBoost, techs, techRow.Index, 1)
                    if ok then
                        state.boostedTechs[techType] = true
                        return
                    end
                    print("A27_BOOST: refused TriggerBoost for " .. techType)
                else
                    print("A27_BOOST: refused CanTriggerBoost for " .. techType)
                end
            end
        end
    end
    print("A27_BOOST: skipped for stage " .. tostring(stage) .. " (no eligible gate tech)")
end

local function Finish(player, state, autonomy, x, y)
    local context = Capture(player, state, autonomy)
    SyncBenefits(player, state, context, autonomy)
    Core.RefreshProof(state, context)
    Store(player, state, context, autonomy)
    Notify(player, state, x, y)
    NotifyAutonomy(player, autonomy, x, y)
end

local function OnProjectCompleted(playerID, cityID, projectID, buildingIndex, x, y, cancelled)
    if A27City01Runtime.IsActor(playerID) then return end
    if cancelled then return end
    local row = GameInfo.Projects[projectID]
    if not row then return end
    local isAutonomy = row.ProjectType == Auto.GRANT or row.ProjectType == Auto.SHUTDOWN
    local isTerafab = Terafab.PROJECTS[row.ProjectType] ~= nil
    if row.ProjectType == "PROJECT_A27_ALGORITHMIC_BLOCKBUSTERS" then
        local player = Players[playerID]
        if not player or not player:IsAlive() or not player:IsMajor() then return end
        local city = player:GetCities():FindID(cityID)
        if not city then return end
        -- A premiere needs a powered cinema and Datacenter Core, like its Gold and festival.
        local info = ReadCity(city)
        if not (info.center and info.powered and HasIntact(city, "BUILDING_A27_SYNTHETIC_CINEMA")) then
            EmitNotification(playerID, "NOTIFICATION_A27_CRISIS", "LOC_A27_NOTIF_TITLE_WARNING",
                "LOC_A27_EVENT_BLOCKBUSTER_OFFLINE", city:GetX(), city:GetY())
            return
        end
        local turn = Game.GetCurrentGameTurn()
        local noticedTurn = city:GetProperty("A27_BLOCKBUSTER_NOTICE_TURN")
        if tonumber(noticedTurn) ~= turn then
            city:SetProperty("A27_BLOCKBUSTER_NOTICE_TURN", turn)
            local movieIdx = ((turn + (cityID or 0)) % 8) + 1
            EmitNotification(playerID, "NOTIFICATION_A27_FLAVOR", "LOC_A27_NOTIF_TITLE_FLAVOR",
                "LOC_A27_BLOCKBUSTER_PREMIERE", city:GetX(), city:GetY(),
                Lookup("LOC_A27_BLOCKBUSTER_TITLE_" .. tostring(movieIdx)))
        end
        if not HasIntact(city, PUBLIC_SERVICE) then return end
        local trustTurn = city:GetProperty("A27_BLOCKBUSTER_TRUST_TURN")
        if tonumber(trustTurn) == turn then return end
        city:SetProperty("A27_BLOCKBUSTER_TRUST_TURN", turn)
        local state, autonomy = ReadProgram(player)
        if not state or not autonomy then return end
        local context = Capture(player, state, autonomy)
        state = ApplyEffects(player, state, autonomy, {trust = 2}, context)
        Finish(player, state, autonomy)
        return
    end
    if not Core.PROJECTS[row.ProjectType] and not isAutonomy and not Endings.PROJECTS[row.ProjectType]
        and not isTerafab and not (MachineRights and MachineRights.PROJECTS[row.ProjectType]) then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    local city = player:GetCities():FindID(cityID)
    if not city then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    if MachineRights and MachineRights.PROJECTS[row.ProjectType] then
        if not MachineRightsRT then return end
        local ending = ReadEnding(player)
        local applied, nextMain, nextAuto, nextEnd = MachineRightsRT.OnProjectCompleted(
            player, city, row.ProjectType, state, autonomy, ending)
        if applied then
            if nextEnd then player:SetProperty(Endings.PROPERTY, nextEnd) end
            Finish(player, nextMain or state, nextAuto or autonomy, city:GetX(), city:GetY())
        end
        return
    end
    local context = Capture(player, state, autonomy)
    context.city, context.completed = ReadCity(city), true
    context.playerID = playerID
    if isTerafab then
        local ending = ReadEnding(player)
        if not ending or not context.terafab then return end
        local nextFab, applied, reason, effects, message = Terafab.ApplyProject(
            context.terafab, state, ending, row.ProjectType, context)
        player:SetProperty("A27_LAST_PROJECT_RESULT", applied and "APPLIED" or reason)
        if not nextFab or not applied then return end
        WriteTerafab(player, nextFab, context.terafabOwners)
        if effects then state = ApplyEffects(player, state, autonomy, effects, context) end
        if message then state.message, state.messageTurn = message, context.turn end
        Finish(player, state, autonomy, city:GetX(), city:GetY())
        return
    end
    if Endings.PROJECTS[row.ProjectType] then
        local ending = ReadEnding(player)
        if not ending then return end
        local updated, applied, reason, effects = Endings.ApplyProject(ending, state, row.ProjectType, context)
        player:SetProperty("A27_LAST_PROJECT_RESULT", applied and "APPLIED" or reason)
        if applied then
            player:SetProperty(Endings.PROPERTY, updated)
            if effects then state = ApplyEffects(player, state, autonomy, effects, context) end
            local kind = Endings.PROJECTS[row.ProjectType]
            Finish(player, state, autonomy, city:GetX(), city:GetY())
            EmitNotification(playerID, "NOTIFICATION_A27_MILESTONE", "LOC_A27_NOTIF_TITLE_MILESTONE",
                "LOC_A27_EVENT_ENDING_" .. kind, city:GetX(), city:GetY())
            if (kind == "INSPECTION" or kind == "ALIGNMENT") and updated.sponsor ~= playerID
                and updated.sponsor >= 0 then
                local host = Players[updated.sponsor]
                if host and host:IsAlive() and host:IsMajor() then
                    local main, hostAutonomy = ReadProgram(host)
                    if main and hostAutonomy then
                        SyncMoments(host, main, Capture(host, main, hostAutonomy), hostAutonomy)
                    end
                end
            end
        end
        return
    end
    if isAutonomy then
        local nextAutonomy, applied, reason, effects = Auto.ApplyProject(autonomy, state, row.ProjectType, context)
        if not nextAutonomy then return end
        player:SetProperty("A27_LAST_PROJECT_RESULT", applied and "APPLIED" or reason)
        if not applied then return end
        state = ApplyEffects(player, state, nextAutonomy, effects, context)
        Finish(player, state, nextAutonomy)
        return
    end
    local nextState, applied, reason = Core.ApplyProject(state, row.ProjectType, context)
    if not nextState then return end
    if not applied then
        player:SetProperty("A27_LAST_PROJECT_RESULT", reason)
        return
    end
    player:SetProperty("A27_LAST_PROJECT_RESULT", "APPLIED")
    local action = Core.PROJECTS[row.ProjectType]
    if action and Stage[action] and Core.STAGE_TECH_BOOSTS[Stage[action]] then
        GrantMilestoneBoost(player, nextState, Stage[action])
    end
    -- A frontier project already queued when a treaty was signed is not erased.
    -- Its completion breaks the agreement and clears its inspection proof.
    if row.ProjectType == "PROJECT_A27_TRAIN_SI" or row.ProjectType == "PROJECT_A27_RECURSIVE_IMPROVEMENT" then
        local ending = ReadEnding(player)
        if ending and ending.sponsor >= 0 then
            ending.sponsor, ending.inspected, ending.result = -1, -1, "ACCORD_BROKEN"
            Endings.ResetAccordProof(ending)
            player:SetProperty(Endings.PROPERTY, ending)
            EmitNotification(playerID, "NOTIFICATION_A27_DIPLOMACY", "LOC_A27_NOTIF_TITLE_DIPLOMACY",
                "LOC_A27_EVENT_ACCORD_BROKEN", city:GetX(), city:GetY())
        end
    end
    Finish(player, nextState, autonomy, city:GetX(), city:GetY())
    if action == "AGI" and Game:GetProperty("A27_ROME_OPENING") then
        A27City01Runtime.Tick()
    end
    if action and Stage[action] then
        EmitNotification(playerID, "NOTIFICATION_A27_FLAVOR", "LOC_A27_NOTIF_TITLE_FLAVOR",
            "LOC_A27_PATCH_NOTE_" .. tostring(Stage[action]), city:GetX(), city:GetY())
    end
end

local function OnEndingAction(playerID, params)
    if type(params) ~= "table" or type(params.Action) ~= "string" then return end
    if params.Target ~= nil and type(params.Target) ~= "number" and type(params.Target) ~= "string" then return end
    local world = CaptureWorld()
    local record, player = world.players[playerID], Players[playerID]
    if not record or not player or (player.IsTurnActive and not player:IsTurnActive()) then return end
    if params.Action == "RESERVE_LAB" or params.Action == "CANCEL_RESERVE" then
        if not player:IsHuman() or params.Turn ~= world.turn or params.Player ~= playerID
            or record.city01 then return end
        local reserve = player:GetProperty("A27_BACKUP_LAB")
        if params.Action == "CANCEL_RESERVE" then
            if type(reserve) == "table" and not reserve.used and Core.SameCity(reserve, params) then
                player:SetProperty("A27_BACKUP_LAB", nil)
            end
            return
        end
        local s = record.main
        if reserve or not Endings.Online(record) or not Endings.HumanLed(record) or not s.lab
            or not player.GetResources or not player:GetResources() or not player:GetResources().ChangeResourceAmount
            or s.stage < Stage.AGI or s.victory or s.hold > 0 or record.autonomy.hold > 0
            or (ComputeStockpile(player) or 0) < 1 then return end
        for _, hold in pairs(record.ending.holds) do if hold > 0 then return end end
        for _, site in ipairs(record.cities) do
            if Core.SameCity(site, params) and not Core.SameCity(site, s.lab)
                and site.center and site.powered then
                player:SetProperty("A27_BACKUP_LAB", {id = site.id, x = site.x, y = site.y,
                    lead = Core.Copy(s.lab), paid = -1, used = false})
                return
            end
        end
        return
    end
    local ending, applied, reason = Endings.Action(record.ending, params.Action, params.Target, world, playerID)
    player:SetProperty("A27_ENDING_RESPONSE", reason)
    if not applied then return end
    player:SetProperty(Endings.PROPERTY, ending)
    RefreshAll()
end

local function OnAutonomyResponse(playerID, params)
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor()
        or (player.IsTurnActive and not player:IsTurnActive()) or type(params) ~= "table" then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    -- A delayed operation must never answer a different ultimatum.
    local demand, turn = autonomy.demand, Game.GetCurrentGameTurn()
    if not demand or type(demand.issued) ~= "number" or type(demand.deadline) ~= "number"
        or turn < demand.issued or turn >= demand.deadline or params.Turn ~= turn
        or params.Demand ~= demand.kind or params.Issued ~= demand.issued
        or (demand.kind == "CEDE" and params.Answer == "COMPLY" and params.Confirm ~= 1) then
        player:SetProperty("A27_AUT_LAST_RESPONSE", demand and "UNKNOWN_ANSWER" or "NO_DEMAND")
        return
    end
    local context = Capture(player, state, autonomy)
    local reply = {turn = context.turn, speed = context.speed, gold = Gold(player)}
    local nextAutonomy, applied, reason, effects = Auto.Respond(autonomy, params.Answer, reply)
    player:SetProperty("A27_AUT_LAST_RESPONSE", reason)
    if not nextAutonomy or not applied then return end
    state = ApplyEffects(player, state, nextAutonomy, effects, context)
    Finish(player, state, nextAutonomy)
end

local function OnMachineRightsAction(playerID, params)
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor()
        or (player.IsTurnActive and not player:IsTurnActive())
        or A27City01Runtime.IsActor(playerID) or type(params) ~= "table" then return end
    local state, autonomy = ReadProgram(player)
    local ending = ReadEnding(player)
    if not state or not autonomy or not ending or not MachineRightsRT then return end
    local applied, nextMain, nextAuto, nextEnd = MachineRightsRT.OnAction(
        player, params, state, autonomy, ending)
    if not applied then return end
    if nextEnd then player:SetProperty(Endings.PROPERTY, nextEnd) end
    Finish(player, nextMain or state, nextAuto or autonomy)
    RefreshAll()
end

local function OnAutonomyDirective(playerID, params)
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor()
        or (player.IsTurnActive and not player:IsTurnActive()) or type(params) ~= "table" then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    local nextAutonomy, applied = Auto.SetDirective(autonomy, params.Directive)
    if not nextAutonomy or not applied then return end
    Store(player, state, Capture(player, state, nextAutonomy), nextAutonomy)
end

local function AwardVictory(victoryType, winners)
    if #winners == 0 or not IsVictoryEnabled(victoryType) then return false end
    local victory = GameInfo.Victories[victoryType]
    if not victory then return false end
    -- A same-turn tie resolves by player slot, as documented; no local-player preference.
    -- Civ VI's native method takes team and victory type. This is not Civ V's SetWinner.
    if Game.SetProperty then
        Game:SetProperty("A27_FINISH", {winner = winners[1], victory = victoryType,
            turn = Game.GetCurrentGameTurn()})
    end
    Game.SetWinningTeam(Players[winners[1]]:GetTeam(), victory.Index)
    return true
end

local function CheckRivalHoldBroadcasts(world)
    if not Game or not Game.GetProperty or not Game.SetProperty then return end
    local saved = Game:GetProperty("A27_HOLD_ALERTS_V1")
    local alerts = type(saved) == "table" and Core.Copy(saved) or {}
    local changed = false
    for _, id in ipairs(world.ids) do
        local record = world.players[id]
        if record and not A27City01Runtime.IsActor(id) and record.main and record.autonomy and record.ending then
            for _, route in ipairs(Endings.ORDER) do
                local key = tostring(id) .. ":" .. route
                local victoryType = Endings.VICTORIES[route]
                local hold, required = 0, 0
                if IsVictoryEnabled(victoryType) then
                    local relays = record.ending.relays or 0
                    if route == "GRACE" then
                        hold = record.main.hold or 0
                        required = Core.RequiredHold(relays, world.speed)
                    elseif route == "CAGE" then
                        hold = record.autonomy.hold or 0
                        required = Auto.RequiredHold(relays, world.speed)
                    elseif route == "REPUBLIC" then
                        hold = (record.ending.holds and record.ending.holds.REPUBLIC) or 0
                        required = MachineRights and MachineRights.RequiredHold(world.speed)
                            or Endings.Scale(Endings.RULES.republicHold, world.speed)
                    else
                        hold = (record.ending.holds and record.ending.holds[route]) or 0
                        local metrics = record.ending.metrics or {}
                        required = route == "ACCORD"
                            and (metrics.accordHold or Endings.RequiredHold(Endings.RULES.hold, relays, world.speed))
                            or (metrics.holdRequired or Endings.RequiredHold(Endings.RULES.hold, relays, world.speed))
                    end
                end
                local previous = alerts[key]
                -- A new first turn can follow a loss without a zero-count tick.
                local restarted = hold == 1 and type(previous) == "table"
                    and previous.turn ~= nil and previous.turn < world.turn
                if restarted or hold <= 0 or required <= 0 then
                    if previous ~= nil then
                        local owner = Players[id]
                        if owner:IsHuman() and previous.hold then
                            local reason, site = "MEMBERSHIP", nil
                            local report = owner:GetProperty("A27_SITE_REPORT")
                            if route == "CAGE" or route == "GRACE" or route == "AWARENESS" then
                                local live = {}
                                for _, item in ipairs(report and report.sites or {}) do
                                    live[Core.CityKey(item) .. ":" .. item.id] = item
                                end
                                for token in string.gmatch(previous.sites or "", "[^;]+") do
                                    local item = live[token]
                                    if not item then reason = "LOST"; break end
                                    if not item.center or not item.powered then
                                        reason = item.pillaged and "PILLAGED" or "POWER"
                                        site = {id = item.id, x = item.x, y = item.y}
                                        break
                                    end
                                end
                            end
                            if reason == "MEMBERSHIP" and hold == 0 then
                                if route == "GRACE" then reason = record.main.status
                                elseif route == "CAGE" then reason = "NETWORK"
                                else reason = record.ending.statuses[route] end
                            end
                            owner:SetProperty("A27_BREAK_" .. route, {turn = world.turn, hold = previous.hold,
                                required = previous.required, reason = reason or "MEMBERSHIP", site = site})
                            owner:SetProperty("A27_BREAK_TURN", world.turn)
                        end
                        alerts[key] = nil
                        changed = true
                        local endingName = Lookup("LOC_" .. victoryType .. "_NAME")
                        local lx = record.main.lab and record.main.lab.x or -1
                        local ly = record.main.lab and record.main.lab.y or -1
                        local host = route == "ACCORD" and id or nil
                        BroadcastTypedToMetHumans(id, "NOTIFICATION_A27_DIPLOMACY",
                            "LOC_A27_NOTIF_TITLE_RIVAL_HOLD", "LOC_A27_RIVAL_HOLD_DISRUPTED",
                            lx, ly, true, host, CivShortName(id), endingName)
                    end
                end
                if hold > 0 and hold < required then
                    local entry = type(alerts[key]) == "table" and alerts[key] or {}
                    if entry.turn ~= world.turn then
                        entry.turn, entry.hold, entry.required = world.turn, hold, required
                        if Players[id]:IsHuman() then
                            local report = Players[id]:GetProperty("A27_SITE_REPORT")
                            local sites = {}
                            for _, item in ipairs(report and report.sites or {}) do
                                if item.center and item.powered and
                                    ((route == "GRACE" and (item.deployed or item.lead))
                                    or (route == "CAGE" and item.member)
                                    or (route == "AWARENESS" and (item.lead
                                        or record.ending.secured[Core.CityKey(item)] == item.id))) then
                                    sites[#sites + 1] = Core.CityKey(item) .. ":" .. item.id
                                end
                            end
                            entry.sites = table.concat(sites, ";")
                        end
                        alerts[key], changed = entry, true
                    end
                    local remaining = required - hold
                    local half = math.ceil(required / 2)
                    local tag = nil
                    if remaining <= 3 and not entry.final3 then
                        entry.start, entry.half, entry.final3 = true, true, true
                        tag = "LOC_A27_RIVAL_HOLD_FINAL3"
                    elseif hold >= half and not entry.half then
                        entry.start, entry.half = true, true
                        tag = "LOC_A27_RIVAL_HOLD_HALF"
                    elseif hold >= 1 and not entry.start then
                        entry.start = true
                        tag = "LOC_A27_RIVAL_HOLD_START"
                    end
                    if tag then
                        alerts[key] = entry
                        changed = true
                        local endingName = Lookup("LOC_" .. victoryType .. "_NAME")
                        local channel = remaining <= 3 and "NOTIFICATION_A27_CRISIS" or "NOTIFICATION_A27_DIPLOMACY"
                        local titleTag = remaining <= 3 and "LOC_A27_NOTIF_TITLE_FINAL_WARNING"
                            or "LOC_A27_NOTIF_TITLE_RIVAL_HOLD"
                        local lx = record.main.lab and record.main.lab.x or -1
                        local ly = record.main.lab and record.main.lab.y or -1
                        local host = route == "ACCORD" and id or nil
                        BroadcastTypedToMetHumans(id, channel, titleTag, tag, lx, ly, true, host,
                            CivShortName(id), endingName, hold, required, remaining)
                    end
                end
            end
        end
    end
    if changed then Game:SetProperty("A27_HOLD_ALERTS_V1", alerts) end
end

local function OnTurnStarted()
    awaitingFirstTurn = false
    local currentTurn = Game.GetCurrentGameTurn()
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    A27City01Runtime.Tick()
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    -- All networks see the same sorted cities and control values, even if an
    -- earlier network affects loyalty. Never reuse these facts across turns.
    local opening = {ids = ids, players = {}, population = 0}
    for _, id in ipairs(ids) do
        local player = Players[id]
        local state, autonomy = ReadProgram(player)
        local cities = ReadCities(player)
        opening.players[id] = {state = state, autonomy = autonomy, cities = cities,
            jammed = Civics and Civics.Policies(player).SIGNAL_JAMMING or false}
        for _, entry in ipairs(cities) do
            opening.population = opening.population + entry.info.population
        end
    end
    local settlement = not fullMarkerScan and {} or nil
    local breachedPlayers, programs, loyaltyChanged = {}, {}, false
    for _, playerID in ipairs(ids) do
        local player, initial = Players[playerID], opening.players[playerID]
        local state, autonomy = initial.state, initial.autonomy
        if state and autonomy and not A27City01Runtime.IsActor(playerID) then
            local previousCrisis = state.crisis
            local context = Capture(player, state, autonomy, initial.cities)
            local nextState, changed, reason = Core.AdvanceProgram(state, context)
            if nextState then
                local autonomyContext = CaptureAutonomy(playerID, autonomy, context, opening)
                local nextAutonomy, _, _, effects = Auto.Tick(autonomy, nextState, autonomyContext)
                if nextAutonomy then
                    if effects and next(effects.loyalty or {}) then loyaltyChanged = true end
                    nextState = ApplyEffects(player, nextState, nextAutonomy, effects, context)
                    nextState, nextAutonomy = AutoRespond(player, nextState, nextAutonomy, context)
                    autonomy = nextAutonomy
                end
                programs[playerID] = {state = nextState, autonomy = autonomy,
                    advance = changed and not reason, previousHold = state.hold}
                if nextState.crisis == "BREACH" and previousCrisis ~= "BREACH" then
                    breachedPlayers[#breachedPlayers + 1] = playerID
                end
            end
        end
    end
    -- No provisional proof or victory message can escape before all breaches settle.
    for _, breacherID in ipairs(breachedPlayers) do
        local bMain = programs[breacherID].state
        local bx = bMain and bMain.lab and bMain.lab.x or -1
        local by = bMain and bMain.lab and bMain.lab.y or -1
        BroadcastTypedToMetHumans(breacherID, "NOTIFICATION_A27_DIPLOMACY",
            "LOC_A27_NOTIF_TITLE_BREACH", "LOC_A27_RIVAL_BREACH_BULLETIN",
            bx, by, false, nil, CivShortName(breacherID))
        for _, otherID in ipairs(ids) do
            if otherID ~= breacherID and not A27City01Runtime.IsActor(otherID) then
                local other = Players[otherID]
                local diplo = other and other.GetDiplomacy and other:GetDiplomacy()
                if other and other:IsAlive() and (not diplo or not diplo.HasMet or diplo:HasMet(breacherID)) then
                    local program = programs[otherID]
                    if program and program.state.stage >= 1 and program.state.crisis ~= "BREACH"
                        and program.autonomy.phase ~= "CEDED" then
                        program.state.exposure = math.min(100, program.state.exposure + 3)
                    end
                end
            end
        end
    end
    for _, id in ipairs(ids) do
        local program = programs[id]
        if program then
            local player, state, autonomy = Players[id], program.state, program.autonomy
            -- Recompute program-dependent values. Loyalty effects can also change ownership.
            local cities = not loyaltyChanged and opening.players[id].cities or nil
            local context = Capture(player, state, autonomy, cities)
            if program.advance then FundReserve(player, state, autonomy, context) end
            if program.advance and RightsEnabled() then
                local ending = ReadEnding(player)
                state, autonomy, ending = MachineRightsRT.TickPlayer(player, state, autonomy, ending)
                if ending then player:SetProperty(Endings.PROPERTY, ending) end
                context = Capture(player, state, autonomy, cities)
            end
            if not SyncBenefits(player, state, context, autonomy, settlement) then
                state.hold, state.victory, state.status = 0, false, "RUNTIME_INCOMPLETE"
                autonomy.hold, autonomy.autopia = 0, false
            elseif program.advance then
                if context.republicRatified then
                    state.hold, state.victory = 0, false
                else
                    Core.AdvanceProof(state, context, program.previousHold)
                end
            end
            local firstExposure = state.exposure >= 100 and not state.easterEggs.exposure100
            if firstExposure then state.easterEggs.exposure100 = true end
            Store(player, state, context, autonomy)
            if program.advance then Notify(player, state) end
            if firstExposure then
                EmitNotification(id, "NOTIFICATION_A27_FLAVOR", "LOC_A27_NOTIF_TITLE_FLAVOR",
                    "LOC_A27_EASTER_EGG_EXPOSURE_100",
                    state.lab and state.lab.x or -1, state.lab and state.lab.y or -1)
            end
            NotifyAutonomy(player, autonomy)
        end
    end
    -- Choices are simultaneous. Diplomacy then updates only agreement records
    -- in slot order. Neither phase changes physical cities or pays fees.
    local world, choices = CaptureWorld(nil, settlement), {}
    for _, id in ipairs(world.ids) do
        if not Players[id]:IsHuman() and not A27City01Runtime.IsActor(id) then
            choices[id] = Strategy.Choose(world.players[id], world)
        end
    end
    for _, id in ipairs(world.ids) do
        if choices[id] then
            world.players[id].ending = choices[id]
            Players[id]:SetProperty(Endings.PROPERTY, choices[id])
        end
    end
    for _, id in ipairs(world.ids) do
        local record = world.players[id]
        if record and not Players[id]:IsHuman() and not A27City01Runtime.IsActor(id) and record.ending.lastTurn < world.turn then
            local ending = record.ending
            local changedDiplo = false
            for _, action in ipairs(Strategy.Diplomacy(record, world)) do
                local updated, applied = Endings.Action(ending, action.action, action.target, world, id)
                if applied then ending, changedDiplo = updated, true end
            end
            if changedDiplo then
                Players[id]:SetProperty(Endings.PROPERTY, ending)
                -- Update live world record so subsequent AIs on the same turn see new Accords/Contracts
                -- and warring AIs cannot simultaneously join the same coalition.
                world.players[id].ending = ending
            end
        end
    end
    local deltas = {}
    for _, id in ipairs(world.ids) do
        local record = world.players[id]
        local ending, changed
        if not A27City01Runtime.IsActor(id) then ending, changed = Endings.Tick(record.ending, world, id) end
        if ending and changed then
            if ending.provider >= 0 then
                local fee = Endings.RULES.fee
                deltas[id], deltas[ending.provider] = (deltas[id] or 0) - fee, (deltas[ending.provider] or 0) + fee
                ending.paidTurn = world.turn
            end
            Players[id]:SetProperty(Endings.PROPERTY, ending)
        end
    end
    for _, id in ipairs(world.ids) do
        if deltas[id] then Players[id]:GetTreasury():ChangeGoldBalance(deltas[id]) end
    end
    -- A treasury callback may trigger other modifiers. Payees and buyers
    -- always take the full repair path, including a fresh city capture.
    if settlement then
        for id in pairs(deltas) do settlement[id] = nil end
    end
    RefreshAll(false, settlement)
    -- Read the settled proofs once for both alerts and awards. No city scan
    -- is needed after the final refresh.
    for _, id in ipairs(world.ids) do
        local record, player = world.players[id], Players[id]
        record.main, record.autonomy = ReadProgram(player)
        record.ending = ReadEnding(player)
    end
    if Civics then
        for _, id in ipairs(world.ids) do
            if not A27City01Runtime.IsActor(id) then Civics.Settle(Players[id], world) end
        end
    end
    CheckRivalHoldBroadcasts(world)
    local winningTeam = Game.GetWinningTeam()
    if winningTeam ~= nil and winningTeam >= 0 then return end
    -- All programs settle before declaration. Fixed route order, then player slot,
    -- resolves simultaneous completions identically on every peer and on reload.
    for _, route in ipairs(Endings.ORDER) do
        local winners = {}
        for _, id in ipairs(world.ids) do
            local record = world.players[id]
            local main, autonomy, ending = record.main, record.autonomy, record.ending
            local errorCode = Players[id]:GetProperty("A27_RUNTIME_ERROR")
            local ready = errorCode == nil or errorCode == "" or errorCode == 0
            local won = main and autonomy and ending and (
                route == "GRACE" and main.victory and main.hold >= Core.RequiredHold(ending.relays, world.speed)
                or route == "CAGE" and autonomy.autopia
                or ending.winners[route])
            if ready and won and not A27City01Runtime.IsActor(id)
                and Players[id]:GetProperty("A27_CITY01_PROTECTORATE") ~= 1 then winners[#winners + 1] = id end
        end
        if AwardVictory(Endings.VICTORIES[route], winners) then break end
    end
    A27City01Runtime.Award()
end

local function Initialize()
    if not GameInfo.Buildings[CENTER] or not GameInfo.Victories[Core.VICTORY] then
        print("AI 2027: gameplay data missing; runtime was not registered.")
        return
    end
    if Civics then
        local function CheckPolicies(id, production, cityID)
            if DeferLoadEvent() or refreshingCities then return end
            local player = Players[id]
            if not player or not player:IsAlive() or not player:IsMajor() or A27City01Runtime.IsActor(id) then return end
            local previous = syncedCities[id]
            if Civics.NeedsRefresh(player, previous and previous.policies, production, cityID) then
                -- OnCityChanged validates the campaign before any mutation.
                OnCityChanged(id, awaitingFirstTurn)
            end
        end
        local function RefreshPolicies(id) CheckPolicies(id, false) end
        if GameEvents.PolicyChanged then GameEvents.PolicyChanged.Add(RefreshPolicies) end
        if Events.GovernmentPolicyChanged then Events.GovernmentPolicyChanged.Add(RefreshPolicies) end
        if Events.GovernmentChanged then Events.GovernmentChanged.Add(RefreshPolicies) end
        if Events.CityProductionChanged then
            Events.CityProductionChanged.Add(function(id, cityID) CheckPolicies(id, true, cityID) end)
        end
    end
    Events.CityProjectCompleted.Add(Compatible(OnProjectCompleted))
    GameEvents.OnGameTurnStarted.Add(Compatible(OnTurnStarted))
    Events.CityAddedToMap.Add(OnLoadBulkChanged)
    Events.CityRemovedFromMap.Add(OnCityChanged)
    Events.CityTransfered.Add(function()
        if not DeferLoadEvent() then RefreshAll() end
    end)
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnPowerChanged) end
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(OnLoadBulkChanged) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(OnDistrictChanged) end
    if Events.DistrictBuildProgressChanged then Events.DistrictBuildProgressChanged.Add(OnDistrictBuildProgressChanged) end
    if GameEvents.DistrictPillageStateChanged then GameEvents.DistrictPillageStateChanged.Add(OnDistrictChanged) end
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    -- Gameplay pillage/repair uses GameEvents, as in the native Black Death scenario.
    GameEvents.BuildingConstructed.Add(Compatible(OnBuildingConstructed))
    GameEvents.BuildingPillageStateChanged.Add(OnBuildingPillageStateChanged)
    GameEvents.CityConquered.Add(Compatible(OnCityConquered))
    GameEvents.OnCombatOccurred.Add(OnCombatOccurred)
    if Events.UnitAddedToMap then Events.UnitAddedToMap.Add(OnUnitAddedToMap) end
    if Events.UnitMoved then Events.UnitMoved.Add(OnUnitMoved) end
    if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
        Events.LoadGameViewStateDone.Add(Compatible(SettleLoad))
    end
    if Events.LoadScreenClose and Events.LoadScreenClose.Add then
        Events.LoadScreenClose.Add(Compatible(SettleLoad))
    end
    if Events.LocalPlayerTurnBegin and Events.LocalPlayerTurnBegin.Add then
        Events.LocalPlayerTurnBegin.Add(Compatible(SettleLoad))
    end
    -- Report buttons arrive as networked player operations (PlayerOperations.EXECUTE_SCRIPT).
    GameEvents.A27_AutonomyResponse.Add(Compatible(OnAutonomyResponse))
    GameEvents.A27_AutonomyDirective.Add(Compatible(OnAutonomyDirective))
    GameEvents.A27_EndingAction.Add(Compatible(OnEndingAction))
    GameEvents.A27_MachineRightsAction.Add(Compatible(OnMachineRightsAction))
    if ExposedMembers then
        ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
        ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = function()
            if DeferLoadEvent() then return end
            RefreshAll(true)
        end
        ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
        ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = Compatible(SettleLoad)
    end
    -- Initial synchronization restores the read-only HUD after load without advancing a turn
    -- or wiping an active proof hold before native modifiers re-evaluate.
    if loadSettled then
        RefreshAll(true)
    else
        postLoadDirty = true
    end
end

Initialize()
