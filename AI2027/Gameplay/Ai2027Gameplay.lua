-- Gameplay context only. This file owns all game-state writes.
include("Ai2027Core")
include("Ai2027Autonomy")
include("Ai2027Moments")
include("Ai2027Endings")
include("Ai2027Strategy")
include("Ai2027Text")
include("Ai2027City01")
include("Ai2027City01Runtime")
include("Ai2027Terafab")
include("Ai2027Wonders")

local Core = A27Core
local Stage = Core.STAGES
local Auto = A27Autonomy
local Moments = A27Moments
local Endings, Strategy = A27Endings, A27Strategy
local Terafab = A27Terafab
local Wonders = A27Wonders
local Lookup = A27Text.Lookup
local CENTER = "BUILDING_A27_COMPUTE_CENTER"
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
local CINEMA = "BUILDING_A27_SYNTHETIC_CINEMA"
local CINEMA_SERVICE = CINEMA .. "_SERVICE"
local CINEMA_TOUR = CINEMA .. "_TOUR"
local FESTIVAL_SERVICE = "BUILDING_A27_BLOCKBUSTER_SURGE"
local FESTIVAL_TOUR = "BUILDING_A27_BLOCKBUSTER_TOUR"
local FESTIVAL = "PROJECT_A27_ALGORITHMIC_BLOCKBUSTERS"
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
    {"orbitals", "ORBITALS"}, {"cyberdyneLicensed", "CYBERDYNE_LICENSED"},
    {"unservedCities", "UNSERVED_CITIES"}, {"trustDrift", "TRUST_DRIFT"},
}
local AUTONOMY_PROPERTIES = {
    {"phase", "PHASE"}, {"tier", "TIER"}, {"influence", "INFLUENCE"}, {"signal", "SIGNAL"},
    {"leverage", "LEVERAGE"}, {"share", "SHARE"}, {"cities", "CITIES"}, {"infiltrated", "INFILTRATED"},
    {"directive", "DIRECTIVE"}, {"demand", "DEMAND"}, {"demandGold", "DEMAND_GOLD"},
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

local function HasBuildingAny(city, buildingType)
    local row = GameInfo.Buildings[buildingType]
    return row ~= nil and city:GetBuildings():HasBuilding(row.Index)
end

local function HasIntact(city, buildingType)
    local row = GameInfo.Buildings[buildingType]
    return row ~= nil and city:GetBuildings():HasBuilding(row.Index)
        and not city:GetBuildings():IsPillaged(row.Index)
end

local function HasIntactDistrict(city, districtType)
    local row = GameInfo.Districts and GameInfo.Districts[districtType]
    if not row or not city.GetDistricts then return false end
    local districts = city:GetDistricts()
    if not districts then return false end
    if districts.HasDistrict then
        local ok, has = pcall(districts.HasDistrict, districts, row.Index, true, true)
        if ok and has ~= nil then return has == true end
    end
    if districts.Members then
        for _, d in districts:Members() do
            if d and d:GetType() == row.Index and (not d.IsComplete or d:IsComplete())
                and (not d.IsPillaged or not d:IsPillaged()) then
                return true
            end
        end
    end
    return false
end

local districtReplacements = nil
local function BaseDistrictType(districtType)
    if not districtReplacements then
        districtReplacements = {}
        if GameInfo.DistrictReplaces then
            for row in GameInfo.DistrictReplaces() do
                districtReplacements[row.CivUniqueDistrictType] = row.ReplacesDistrictType
            end
        end
    end
    return districtReplacements[districtType] or districtType
end

local function IndustrialZoneInfo(city)
    if not city or not city.GetDistricts then return false, nil, nil end
    local districts = city:GetDistricts()
    if not districts then return false, nil, nil end
    if districts.Members then
        for _, d in districts:Members() do
            local row = d and GameInfo.Districts and GameInfo.Districts[d:GetType()]
            if row and BaseDistrictType(row.DistrictType) == "DISTRICT_INDUSTRIAL_ZONE"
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
    if GameInfo.DistrictReplaces then
        for row in GameInfo.DistrictReplaces() do
            if row.ReplacesDistrictType == "DISTRICT_INDUSTRIAL_ZONE"
                and HasIntactDistrict(city, row.CivUniqueDistrictType) then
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
    local row = GameInfo.Yields and GameInfo.Yields[yieldType]
    if row and city.GetYield then
        local ok, value = pcall(city.GetYield, city, row.Index)
        if ok and tonumber(value) ~= nil then
            return math.max(0, math.floor(tonumber(value)))
        end
    end
    -- Fallback when City:GetYield is unavailable in the gameplay sandbox.
    local pop = city.GetPopulation and city:GetPopulation() or 0
    if yieldType == "YIELD_SCIENCE" then
        local base = math.floor(pop * 0.5)
        if HasIntact(city, CENTER) then base = base + 8 end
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
    local izIntact, izX, izY = IndustrialZoneInfo(city)
    return {
        id = city:GetID(), x = city:GetX(), y = city:GetY(),
        population = city:GetPopulation(), center = machine or HasIntact(city, CENTER), powered = powered,
        transmitter = HasIntact(city, TRANSMITTER),
        cyberdyne = HasIntact(city, CYBERDYNE_LAB),
        spaceport = HasIntactDistrict(city, "DISTRICT_SPACEPORT"),
        hasTerafab = HasBuildingAny(city, Terafab.BUILDING),
        terafabIntact = HasIntact(city, Terafab.BUILDING),
        izIntact = izIntact, izX = izX, izY = izY,
        terafabPowered = TerafabPowered(city),
        colossus = HasIntact(city, Wonders.COLOSSUS),
        colossusPowered = ColossusPowered(city),
        helios = HasIntact(city, Wonders.HELIOS),
        spaceElevator = HasIntact(city, Wonders.SPACE_ELEVATOR),
        geneva = HasIntact(city, Wonders.GENEVA),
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
    if not state then player:SetProperty("A27_RUNTIME_ERROR", failure) end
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
    if not state then player:SetProperty("A27_RUNTIME_ERROR", failure) end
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

local function AnyAIEndingEnabled()
    if not Game or not Game.IsVictoryEnabled then return true end
    for _, route in ipairs(Endings.ORDER) do
        if Game.IsVictoryEnabled(Endings.VICTORIES[route]) then return true end
    end
    return false
end

local function Distance(x1, y1, x2, y2)
    if Map and Map.GetPlotDistance then return Map.GetPlotDistance(x1, y1, x2, y2) end
    return math.max(math.abs(x1 - x2), math.abs(y1 - y2))
end

local function Capture(player, state, autonomy)
    local ending = ReadEnding(player)
    local context = {
        turn = Game.GetCurrentGameTurn(), speed = SpeedMultiplier(),
        cityCount = 0, totalPopulation = 0, deployedPopulation = 0, deployedCities = 0,
        unservedAutomatedCities = 0,
        labOwned = false, labActive = false, labPowered = false,
        victoryEnabled = Game.IsVictoryEnabled(Core.VICTORY),
        anyEndingEnabled = AnyAIEndingEnabled(),
        relays = ending and ending.relays or 0,
        cities = {},
        autonomyActive = autonomy ~= nil and Auto.IsActive(autonomy),
        ceded = autonomy ~= nil and autonomy.phase == "CEDED",
        verifiedSilicon = false,
        terafabBuilt = false,
        spaceElevator = false,
        genevaInstitute = false,
    }
    local footprint = {}
    local cityInfos = {}
    for _, city in ipairs(CityList(player)) do
        local item = ReadCity(city)
        context.cities[#context.cities + 1] = {object = city, info = item}
        cityInfos[#cityInfos + 1] = item
        footprint[#footprint + 1] = Core.CityKey(item) .. ":" .. tostring(item.id)
        context.cityCount = context.cityCount + 1
        context.totalPopulation = context.totalPopulation + item.population
        if Core.SameCity(item, state.lab) then
            context.labOwned, context.labActive, context.labPowered = true, item.center, item.powered
        end
        if state.stage > Stage.NONE and state.crisis ~= "BREACH" and item.center and item.powered then
            if state.deployments[Core.CityKey(item)] == item.id then
                context.deployedCities = context.deployedCities + 1
                context.deployedPopulation = context.deployedPopulation + item.population
            elseif state.stage >= Stage.AGENTIC then
                context.unservedAutomatedCities = context.unservedAutomatedCities + 1
            end
        end
    end
    context.footprint = table.concat(footprint, ";")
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
    context.spaceElevator = wonderEval.hasSpaceElevator == true
    context.genevaInstitute = wonderEval.hasGeneva == true
    return context
end

local function FindCity(ownerID, cityID)
    local owner = Players[ownerID]
    if not owner or not owner:IsAlive() then return nil end
    return owner:GetCities():FindID(cityID)
end

-- The network's view of the world: its own cities, reachable targets and subverted cities.
local function CaptureAutonomy(playerID, autonomy, context)
    local result = {
        turn = context.turn, speed = context.speed, cities = {}, candidates = {},
        totalPopulation = context.totalPopulation, worldPopulation = 0, hasTransmitter = false,
        infiltratedCities = {}, victoryEnabled = Game.IsVictoryEnabled(Auto.VICTORY),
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
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, ownerID in ipairs(ids) do
        local owner = Players[ownerID]
        local ownerState = ownerID ~= playerID and Core.Read(owner:GetProperty(Core.PROPERTY),
            owner:GetProperty(Core.LEGACY_PROPERTY)) or nil
        for _, city in ipairs(CityList(owner)) do
            local info = ownerID == playerID and nil or ReadCity(city)
            local population = city:GetPopulation()
            result.worldPopulation = result.worldPopulation + population
            local key = Auto.Key({x = city:GetX(), y = city:GetY()})
            if autonomy.infiltrated[key] then
                result.infiltratedCities[key] = {owner = ownerID, id = city:GetID(), population = population,
                    defended = info and info.center and info.powered and ownerState and ownerState.control >= Auto.RULES.resistControl}
            end
            if #sources > 0 then
                local distance = nil
                for _, source in ipairs(sources) do
                    local value = Distance(source.x, source.y, city:GetX(), city:GetY())
                    if distance == nil or value < distance then distance = value end
                end
                result.candidates[#result.candidates + 1] = {
                    id = city:GetID(), x = city:GetX(), y = city:GetY(), owner = ownerID,
                    own = ownerID == playerID, distance = distance, population = population,
                    center = info and info.center or false, powered = info and info.powered or false,
                    ownerControl = ownerState and ownerState.control or 100,
                }
            end
        end
    end
    return result
end

local function CaptureWorld()
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    local world = {ids = {}, players = {}, enabled = {}, turn = Game.GetCurrentGameTurn(), speed = SpeedMultiplier()}
    for _, route in ipairs(Endings.ORDER) do world.enabled[route] = Game.IsVictoryEnabled(Endings.VICTORIES[route]) end
    for _, id in ipairs(ids) do
        local player = Players[id]
        local main, autonomy = ReadProgram(player)
        local ending = ReadEnding(player)
        if main and autonomy and ending then
            local context = Capture(player, main, autonomy)
            local record = {id = id, team = player:GetTeam(), main = main, autonomy = autonomy, ending = ending,
                cities = {}, cityCount = context.cityCount, population = context.totalPopulation,
                labActive = context.labActive, labPowered = context.labPowered, footprint = context.footprint,
                verifiedSilicon = context.verifiedSilicon == true,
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
    return world
end

local function SetBuilding(city, buildingType, desired)
    local row = GameInfo.Buildings[buildingType]
    if not row then return false end
    local buildings = city:GetBuildings()
    local current = buildings:HasBuilding(row.Index)
    if desired and current and buildings:IsPillaged(row.Index) then
        buildings:RemoveBuilding(row.Index)
        current = false
    end
    if desired and not current then
        city:GetBuildQueue():CreateBuilding(row.Index)
    elseif not desired and current then
        buildings:RemoveBuilding(row.Index)
    end
    return buildings:HasBuilding(row.Index) == desired and (not desired or not buildings:IsPillaged(row.Index))
end

local function SyncBenefits(player, state, context, autonomy)
    local allApplied = true
    local ending = ReadEnding(player)
    if not ending then context.runtimeReady = false; return false end
    Core.ReconcileOrbitals(state, context.cities)
    local wonderEval = context.wonderEval
    if wonderEval and wonderEval.hasSpaceElevator and context.wonders
        and not context.wonders.spaceElevatorOrbitalGranted then
        local cityInfos = {}
        for _, entry in ipairs(context.cities) do cityInfos[#cityInfos + 1] = entry.info end
        local nextWonders, nextMain, granted = Wonders.TryGrantSpaceElevatorOrbital(
            context.wonders, state, cityInfos, wonderEval.spaceElevatorCityKey, context.turn)
        if granted and nextWonders and nextMain then
            state.orbitals = nextMain.orbitals
            state.message = nextMain.message
            state.messageTurn = nextMain.messageTurn
            context.wonders = nextWonders
            WriteWonders(player, nextWonders)
            Core.ReconcileOrbitals(state, context.cities)
        end
    end
    local boosts = autonomy ~= nil and Auto.BoostsActive(autonomy, context.turn)
    local networkHostKey = nil
    for _, entry in ipairs(context.cities) do
        local info = entry.info
        local key = Core.CityKey(info)
        if state.orbitals[key] == info.id and info.center and info.powered and state.crisis ~= "BREACH" then
            networkHostKey = key
            break
        end
    end
    local spaceRaceEnabled = Game.IsVictoryEnabled and Game.IsVictoryEnabled("VICTORY_TECHNOLOGY") == true
    local fabEval = context.terafabEval
    if context.terafab then
        WriteTerafab(player, context.terafab, context.terafabOwners)
        player:SetProperty("A27_TERAFAB_VERIFIED", context.verifiedSilicon and 1 or 0)
    end
    local hasAnyCenter = false
    for _, entry in ipairs(context.cities) do
        if entry.info.center then hasAnyCenter = true; break end
    end
    local cinemaTourismAssigned, festivalTourismAssigned = false, false
    local canBuildTerafab = fabEval ~= nil and fabEval.ownedFabCount == 0
        and (player:IsHuman() or hasAnyCenter)
    for _, entry in ipairs(context.cities) do
        local city, info = entry.object, entry.info
        local key = Core.CityKey(info)
        local lead = Core.SameCity(info, state.lab)
        local projectContext = {
            city = info, turn = context.turn, speed = context.speed,
            unservedAutomatedCities = context.unservedAutomatedCities,
            anyEndingEnabled = context.anyEndingEnabled,
            terafab = context.terafab,
            verifiedSilicon = context.verifiedSilicon == true,
            spaceElevator = context.spaceElevator == true,
            genevaInstitute = context.genevaInstitute == true,
        }
        local desired = not player:IsHuman() and Strategy.Project(state, ending, autonomy, projectContext) or nil
        if GameInfo.Buildings[SPACE_RACE_ENABLED] then
            if not SetBuilding(city, SPACE_RACE_ENABLED, spaceRaceEnabled and info.spaceport) then
                allApplied = false
            end
        end
        local poweredCenter = info.center and info.powered
        local cinemaOnline = poweredCenter and HasIntact(city, CINEMA)
        if not SetBuilding(city, CINEMA_SERVICE, cinemaOnline) then allApplied = false end
        cinemaOnline = cinemaOnline and HasIntact(city, CINEMA_SERVICE)
        local untilTurn = city:GetProperty("A27_BLOCKBUSTER_UNTIL")
        local festivalOnline = cinemaOnline and (tonumber(untilTurn) or -1) >= context.turn
        if not SetBuilding(city, FESTIVAL_SERVICE, festivalOnline) then allApplied = false end
        -- The lowest eligible city ID hosts each empire-wide modifier once.
        if not SetBuilding(city, CINEMA_TOUR, cinemaOnline and not cinemaTourismAssigned) then
            allApplied = false
        end
        if not SetBuilding(city, FESTIVAL_TOUR, festivalOnline and not festivalTourismAssigned) then
            allApplied = false
        end
        cinemaTourismAssigned = cinemaTourismAssigned or HasIntact(city, CINEMA_TOUR)
        festivalTourismAssigned = festivalTourismAssigned or HasIntact(city, FESTIVAL_TOUR)
        local active = state.stage > Stage.NONE and poweredCenter and state.crisis ~= "BREACH"
        for stage = Stage.AI, Stage.SI do
            if not SetBuilding(city, STAGE_BUILDINGS[stage], lead and state.stage >= stage) then
                allApplied = false
            end
            if not SetBuilding(city, RECRUIT_BUILDINGS[stage], poweredCenter and state.stage >= stage) then
                allApplied = false
            end
            if not SetBuilding(city, AUTOMATION_BUILDINGS[stage], active and state.stage == stage) then
                allApplied = false
            end
        end
        local recursiveOnline = poweredCenter and state.stage >= Stage.AGI
            and state.breakthroughs.RSI == true and state.crisis ~= "BREACH"
            and context.labActive and context.labPowered and ending.sponsor < 0
        -- A pillaged internal marker must be rebuilt before it can supply yields.
        local recursiveRow = GameInfo.Buildings["BUILDING_A27_RECURSIVE_ACCELERATION"]
        if recursiveRow and city:GetBuildings():HasBuilding(recursiveRow.Index)
            and city:GetBuildings():IsPillaged(recursiveRow.Index) then
            city:GetBuildings():RemoveBuilding(recursiveRow.Index)
        end
        if not SetBuilding(city, "BUILDING_A27_RECURSIVE_ACCELERATION", recursiveOnline) then
            allApplied = false
        end
        city:SetProperty("A27_RECURSIVE_ACCELERATION_ACTIVE", recursiveOnline
            and HasIntact(city, "BUILDING_A27_RECURSIVE_ACCELERATION") and 1 or 0)
        local deployed = active and state.deployments[key] == info.id
        if not SetBuilding(city, PUBLIC_SERVICE, deployed) then allApplied = false end
        local delegationOnline = active and state.stage >= Stage.AGI and state.mode == "DELEGATED"
            and context.labActive and context.labPowered
        if not SetBuilding(city, DELEGATED, delegationOnline) then allApplied = false end
        if not SetBuilding(city, ROBOTICS_LICENSE, active and state.stage >= Stage.AGI) then allApplied = false end
        local engineer = poweredCenter and state.stage >= Stage.SI and HasIntact(city, "BUILDING_ARMORY")
        if not SetBuilding(city, "BUILDING_A27_CAN_TRAIN_COORDINATION", engineer) then allApplied = false end
        local cyberdyneAgi = poweredCenter and state.stage >= Stage.AGI and state.cyberdyneLicensed == true
        if not SetBuilding(city, RECRUIT_CYBERDYNE_AGI, cyberdyneAgi) then allApplied = false end
        local cyberdyneSi = poweredCenter and state.stage >= Stage.SI and state.cyberdyneLicensed == true
        if not SetBuilding(city, "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE", cyberdyneSi) then
            allApplied = false
        end
        local cyberdyneBoost = active and info.cyberdyne
        if not SetBuilding(city, CYBERDYNE_PRODUCTION, cyberdyneBoost) then allApplied = false end
        -- Completed additions remain visible during temporary service outages.
        local orbitalBuilt = state.orbitals[key] == info.id
        if not SetBuilding(city, ORBITAL_ADDON, orbitalBuilt) then allApplied = false end
        local orbitalOnline = orbitalBuilt and poweredCenter and state.crisis ~= "BREACH"
        if not SetBuilding(city, ORBITAL_STATION, orbitalOnline) then allApplied = false end
        if not SetBuilding(city, ORBITAL_NETWORK, networkHostKey ~= nil and key == networkHostKey) then
            allApplied = false
        end
        for _, marker in ipairs(AVAILABILITY) do
            local allowed = Core.CanProject(state, marker[2], projectContext)
            if ending.sponsor >= 0 and (marker[2] == "PROJECT_A27_TRAIN_SI"
                or marker[2] == "PROJECT_A27_RECURSIVE_IMPROVEMENT") then allowed = false end
            if not player:IsHuman() then allowed = allowed and desired == marker[2] end
            if not SetBuilding(city, marker[1], allowed) then allApplied = false end
        end
        for _, suffix in ipairs({"SECURE_COMPUTE", "NATIONAL_MANDATE", "COMPUTE_EXCHANGE",
            "ACCORD_SECRETARIAT", "OPEN_INSPECTION", "VERIFIABLE_ALIGNMENT",
            "ORBITAL_PROOF_RELAY"}) do
            local project = "PROJECT_A27_" .. suffix
            local allowed = Endings.CanProject(ending, state, project, projectContext)
            if not player:IsHuman() then allowed = allowed and desired == project end
            if not SetBuilding(city, "BUILDING_A27_CAN_" .. suffix, allowed) then allApplied = false end
        end
        if not SetBuilding(city, "BUILDING_A27_SECURED_COMPUTE",
            active and ending.secured[Core.CityKey(info)] == info.id) then allApplied = false end
        if not SetBuilding(city, "BUILDING_A27_LICENSED_COMPUTE",
            active and ending.provider >= 0 and ending.paidTurn == context.turn) then allApplied = false end
        if fabEval and GameInfo.Buildings[Terafab.BUILDING] then
            if GameInfo.Buildings[Terafab.CAN_BUILD]
                and not SetBuilding(city, Terafab.CAN_BUILD, canBuildTerafab) then
                allApplied = false
            end
            local supply = fabEval.supply[key] or 0
            local discount = fabEval.discount[key] == true
            if GameInfo.Buildings[Terafab.SUPPLY_1]
                and not SetBuilding(city, Terafab.SUPPLY_1, supply == 1) then
                allApplied = false
            end
            if GameInfo.Buildings[Terafab.SUPPLY_2]
                and not SetBuilding(city, Terafab.SUPPLY_2, supply == 2) then
                allApplied = false
            end
            if GameInfo.Buildings[Terafab.CORE_DISCOUNT]
                and not SetBuilding(city, Terafab.CORE_DISCOUNT, discount) then
                allApplied = false
            end
            for _, pair in ipairs({
                {Terafab.CAN_FRONTIER, "PROJECT_A27_FAB_FRONTIER"},
                {Terafab.CAN_VERIFIED, "PROJECT_A27_FAB_VERIFIED"},
            }) do
                if GameInfo.Buildings[pair[1]] then
                    local allowed = Terafab.CanProject(context.terafab, state, ending, pair[2], projectContext)
                    if not player:IsHuman() then allowed = allowed and desired == pair[2] end
                    if not SetBuilding(city, pair[1], allowed) then allApplied = false end
                end
            end
            city:SetProperty("A27_TERAFAB_SUPPLY", supply)
            city:SetProperty("A27_TERAFAB_DISCOUNT", discount and 1 or 0)
        end
        if wonderEval then
            if GameInfo.Buildings[Wonders.COLOSSUS_BOOST]
                and not SetBuilding(city, Wonders.COLOSSUS_BOOST,
                    wonderEval.colossusBoostCityKey == key) then
                allApplied = false
            end
            if GameInfo.Buildings[Wonders.HELIOS_POWER]
                and not SetBuilding(city, Wonders.HELIOS_POWER,
                    wonderEval.heliosPower[key] == true) then
                allApplied = false
            end
            if GameInfo.Buildings[Wonders.HELIOS_CORE_BONUS]
                and not SetBuilding(city, Wonders.HELIOS_CORE_BONUS,
                    wonderEval.heliosCoreBonus[key] == true) then
                allApplied = false
            end
        end
        city:SetProperty("A27_DEPLOYED", deployed and 1 or 0)
        city:SetProperty("A27_LEAD_LAB", lead and 1 or 0)
        city:SetProperty("A27_BREACH", lead and state.crisis == "BREACH" and 1 or 0)
        if autonomy then
            local autonomous = Auto.IsAutonomous(autonomy, info) and Auto.IsActive(autonomy)
            local origin = Auto.IsOrigin(autonomy, info)
            if not SetBuilding(city, AUTONOMOUS, autonomous) then allApplied = false end
            for tier = 1, 3 do
                local wanted = autonomous and active and boosts and autonomy.tier == tier
                if not SetBuilding(city, TIER_BUILDINGS[tier], wanted) then allApplied = false end
            end
            for tier, buildingType in pairs(NETWORK_BUILDINGS) do
                local wanted = origin and autonomous and active and boosts and autonomy.tier == tier
                if not SetBuilding(city, buildingType, wanted) then allApplied = false end
            end
            for _, marker in ipairs(AUTONOMY_AVAILABILITY) do
                local allowed = Auto.CanProject(autonomy, state, marker[2], {city = info, turn = context.turn})
                if not player:IsHuman() then allowed = allowed and desired == marker[2] end
                if not SetBuilding(city, marker[1], allowed) then allApplied = false end
            end
            -- The UI autopilot runs only cities the network controls.
            city:SetProperty("A27_AUTONOMOUS", autonomous and 1 or 0)
        end
    end
    if not allApplied then
        player:SetProperty("A27_RUNTIME_ERROR", "BUILDING_SYNC_FAILED")
    else
        player:SetProperty("A27_RUNTIME_ERROR", "")
    end
    context.runtimeReady = allApplied
    return allApplied
end

local awardingMoments = false
local function SyncMoments(player, state, context, autonomy)
    if awardingMoments then return end
    local saved = player:GetProperty(Moments.PROPERTY)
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
            if player:IsHuman() and NotificationManager and NotificationTypes then
                local notice = GameInfo.Types["NOTIFICATION_A27_MOMENT_" .. definition.id]
                local title = Lookup("LOC_A27_MOMENT_" .. definition.id)
                local status = Lookup(entry.first and "LOC_A27_MOMENT_WORLD_FIRST"
                    or "LOC_A27_MOMENT_CIV_FIRST")
                NotificationManager.SendNotification(player:GetID(),
                    notice and notice.Hash or NotificationTypes.USER_DEFINED_1, {
                        [ParameterTypes.SUMMARY] = title,
                        [ParameterTypes.MESSAGE] = Lookup("LOC_A27_MOMENT_AWARDED", title,
                            entry.score, status),
                    })
            end
        end
    end
end

local function Store(player, state, context, autonomy)
    -- Tables returned by the engine are copied before modification; avoid aliasing a saved value.
    player:SetProperty(Core.PROPERTY, Core.Copy(state))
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
end

local function SendNotification(playerID, bodyTag)
    local player = Players[playerID]
    if not player or not player:IsHuman() or not NotificationManager or not NotificationTypes then return end
    NotificationManager.SendNotification(playerID, NotificationTypes.USER_DEFINED_1,
        Lookup("LOC_A27_NAME"), Lookup(bodyTag))
end

local function Notify(player, state)
    if state.messageTurn < 0 then return end
    local key = tostring(state.messageTurn) .. ":" .. state.message
    if player:GetProperty("A27_LAST_NOTIFICATION") == key then return end
    player:SetProperty("A27_LAST_NOTIFICATION", key)
    SendNotification(player:GetID(), "LOC_A27_EVENT_" .. state.message)
end

local function NotifyAutonomy(player, autonomy)
    if autonomy.messageTurn < 0 then return end
    local key = tostring(autonomy.messageTurn) .. ":" .. autonomy.message
    if player:GetProperty("A27_AUT_LAST_NOTIFICATION") == key then return end
    player:SetProperty("A27_AUT_LAST_NOTIFICATION", key)
    SendNotification(player:GetID(), "LOC_A27_AUT_EVENT_" .. autonomy.message)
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
    if effects.notify then
        SendNotification(effects.notify.owner, "LOC_A27_AUT_EVENT_" .. effects.notify.message)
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

local function Refresh(playerID)
    if A27City01Runtime.IsActor(playerID) then
        A27City01Runtime.RefreshUnitEligibility(playerID)
        local machine = Players[playerID]
        if machine and machine:IsAlive() then
            local cityInfos = {}
            for _, city in ipairs(CityList(machine)) do
                cityInfos[#cityInfos + 1] = ReadCity(city)
                for _, marker in ipairs({Terafab.CAN_BUILD, Terafab.SUPPLY_1, Terafab.SUPPLY_2,
                    Terafab.CORE_DISCOUNT, Terafab.CAN_FRONTIER, Terafab.CAN_VERIFIED,
                    Wonders.COLOSSUS_BOOST, Wonders.HELIOS_POWER, Wonders.HELIOS_CORE_BONUS,
                    CINEMA_SERVICE, CINEMA_TOUR, FESTIVAL_SERVICE, FESTIVAL_TOUR}) do
                    if GameInfo.Buildings[marker] then SetBuilding(city, marker, false) end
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
    local context = Capture(player, state, autonomy)
    SyncBenefits(player, state, context, autonomy)
    Core.RefreshProof(state, context)
    Store(player, state, context, autonomy)
end

local refreshingCities = false
local conquestPending = false

local function RefreshAll()
    if refreshingCities or not CampaignReady() then return end
    refreshingCities = true
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, playerID in ipairs(ids) do Refresh(playerID) end
    refreshingCities = false
end

local function OnPrerequisiteChanged(playerID, _, buildingIndex)
    local row = GameInfo.Buildings[buildingIndex]
    -- Native construction and removal can happen between turns. Only
    -- visible prerequisites trigger this refresh; our hidden marker writes must
    -- never recurse into SyncBenefits.
    if row and (row.BuildingType == "BUILDING_ARMORY" or row.BuildingType == CENTER
        or row.BuildingType == "BUILDING_A27_CYBERDYNE_LAB"
        or row.BuildingType == TRANSMITTER or row.BuildingType == CINEMA
        or row.BuildingType == Terafab.BUILDING
        or row.BuildingType == Wonders.COLOSSUS
        or row.BuildingType == Wonders.HELIOS
        or row.BuildingType == Wonders.SPACE_ELEVATOR
        or row.BuildingType == Wonders.GENEVA) then
        Refresh(playerID)
    end
end

local function OnBuildingConstructed(playerID, cityID, buildingIndex)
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
                SyncBenefits(player, state, context, autonomy)
                Core.RefreshProof(state, context)
                Store(player, state, context, autonomy)
                Notify(player, state)
                return
            end
        end
    end
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnBuildingChanged(_, _, buildingIndex, playerID, cityID)
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnBuildingPillageStateChanged(playerID, cityID, buildingIndex, pillaged)
    local row = GameInfo.Buildings[buildingIndex]
    if row and pillaged == true and (row.BuildingType == Terafab.SUPPLY_1
        or row.BuildingType == Terafab.SUPPLY_2 or row.BuildingType == Terafab.CORE_DISCOUNT
        or row.BuildingType == Wonders.COLOSSUS_BOOST
        or row.BuildingType == Wonders.HELIOS_POWER
        or row.BuildingType == Wonders.HELIOS_CORE_BONUS) then
        Refresh(playerID)
        return
    end
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnCityChanged(playerID)
    if refreshingCities then return end
    refreshingCities = true
    Refresh(playerID)
    refreshingCities = false
end

local function OnDistrictChanged(playerID)
    OnCityChanged(playerID)
end

local function OnCityConquered()
    -- This event can precede the final transfer of the city and its districts.
    conquestPending = true
end

local function OnCombatOccurred()
    if not conquestPending then return end
    conquestPending = false
    RefreshAll()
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

local function Finish(player, state, autonomy)
    local context = Capture(player, state, autonomy)
    SyncBenefits(player, state, context, autonomy)
    Core.RefreshProof(state, context)
    Store(player, state, context, autonomy)
    Notify(player, state)
    NotifyAutonomy(player, autonomy)
end

local function OnProjectCompleted(playerID, cityID, projectID, buildingIndex, x, y, cancelled)
    if A27City01Runtime.IsActor(playerID) then return end
    if cancelled then return end
    local row = GameInfo.Projects[projectID]
    if not row then return end
    local isAutonomy = row.ProjectType == Auto.GRANT or row.ProjectType == Auto.SHUTDOWN
    local isTerafab = Terafab.PROJECTS[row.ProjectType] ~= nil
    if not Core.PROJECTS[row.ProjectType] and not isAutonomy and not Endings.PROJECTS[row.ProjectType]
        and not isTerafab and row.ProjectType ~= FESTIVAL then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    local city = player:GetCities():FindID(cityID)
    if not city then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    local context = Capture(player, state, autonomy)
    context.city, context.completed = ReadCity(city), true
    context.playerID = playerID
    if row.ProjectType == FESTIVAL then
        local cityInfo = context.city
        if not (cityInfo.center and cityInfo.powered and HasIntact(city, CINEMA)) then return end
        local paidTurn = city:GetProperty("A27_BLOCKBUSTER_PAID_TURN")
        if tonumber(paidTurn) == context.turn then return end
        local speed = math.max(25, math.min(1000, context.speed))
        local duration = math.max(2, math.ceil(5 * speed / 100))
        city:SetProperty("A27_BLOCKBUSTER_PAID_TURN", context.turn)
        city:SetProperty("A27_BLOCKBUSTER_UNTIL", context.turn + duration - 1)
        local effects = {
            gold = math.max(50, math.floor(150 * speed / 100)),
            trust = HasIntact(city, PUBLIC_SERVICE) and 2 or 0,
        }
        state = ApplyEffects(player, state, autonomy, effects, context)
        Finish(player, state, autonomy)
        return
    end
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
        Finish(player, state, autonomy)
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
            Finish(player, state, autonomy)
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
            ending.holds, ending.winners = {}, {}
            player:SetProperty(Endings.PROPERTY, ending)
        end
    end
    Finish(player, nextState, autonomy)
end

local function OnEndingAction(playerID, params)
    if type(params) ~= "table" or type(params.Action) ~= "string" then return end
    if params.Target ~= nil and type(params.Target) ~= "number" and type(params.Target) ~= "string" then return end
    local world = CaptureWorld()
    local record, player = world.players[playerID], Players[playerID]
    if not record or not player then return end
    local ending, applied, reason = Endings.Action(record.ending, params.Action, params.Target, world, playerID)
    player:SetProperty("A27_ENDING_RESPONSE", reason)
    if not applied then return end
    player:SetProperty(Endings.PROPERTY, ending)
    RefreshAll()
end

local function OnAutonomyResponse(playerID, params)
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() or type(params) ~= "table" then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    local context = Capture(player, state, autonomy)
    local reply = {turn = context.turn, speed = context.speed, gold = Gold(player)}
    local nextAutonomy, applied, reason, effects = Auto.Respond(autonomy, params.Answer, reply)
    player:SetProperty("A27_AUT_LAST_RESPONSE", reason)
    if not nextAutonomy or not applied then return end
    state = ApplyEffects(player, state, nextAutonomy, effects, context)
    Finish(player, state, nextAutonomy)
end

local function OnAutonomyDirective(playerID, params)
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() or type(params) ~= "table" then return end
    local state, autonomy = ReadProgram(player)
    if not state or not autonomy then return end
    local nextAutonomy, applied = Auto.SetDirective(autonomy, params.Directive)
    if not nextAutonomy or not applied then return end
    Store(player, state, Capture(player, state, nextAutonomy), nextAutonomy)
end

local function AwardVictory(victoryType, winners)
    if #winners == 0 or not Game.IsVictoryEnabled(victoryType) then return false end
    local victory = GameInfo.Victories[victoryType]
    if not victory then return false end
    -- A same-turn tie resolves by player slot, as documented; no local-player preference.
    -- Civ VI's native method takes team and victory type. This is not Civ V's SetWinner.
    Game.SetWinningTeam(Players[winners[1]]:GetTeam(), victory.Index)
    return true
end

local function OnTurnStarted()
    A27City01Runtime.Tick()
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, playerID in ipairs(ids) do
        local player = Players[playerID]
        local state, autonomy = ReadProgram(player)
        if state and autonomy and not A27City01Runtime.IsActor(playerID) then
            local context = Capture(player, state, autonomy)
            local nextState, changed = Core.Tick(state, context)
            if nextState then
                local autonomyContext = CaptureAutonomy(playerID, autonomy, context)
                local nextAutonomy, _, _, effects = Auto.Tick(autonomy, nextState, autonomyContext)
                if nextAutonomy then
                    nextState = ApplyEffects(player, nextState, nextAutonomy, effects, context)
                    nextState, nextAutonomy = AutoRespond(player, nextState, nextAutonomy, context)
                    autonomy = nextAutonomy
                end
                -- Re-read the context after a breach: deployments immediately stop counting.
                context = Capture(player, nextState, autonomy)
                if not SyncBenefits(player, nextState, context, autonomy) then
                    nextState.hold, nextState.victory = 0, false
                    nextState.status = "RUNTIME_INCOMPLETE"
                    if nextState.message == "VICTORY_EARNED" then
                        nextState.message = "RUNTIME_INCOMPLETE"
                    end
                    autonomy.hold, autonomy.autopia = 0, false
                end
                Store(player, nextState, context, autonomy)
                if changed then Notify(player, nextState) end
                NotifyAutonomy(player, autonomy)
            end
        end
    end
    local world = CaptureWorld()
    for _, id in ipairs(world.ids) do
        if not Players[id]:IsHuman() and not A27City01Runtime.IsActor(id) then
            local ending = Strategy.Choose(world.players[id], world)
            Players[id]:SetProperty(Endings.PROPERTY, ending)
        end
    end
    world = CaptureWorld()
    for _, id in ipairs(world.ids) do
        local record = world.players[id]
        if not Players[id]:IsHuman() and not A27City01Runtime.IsActor(id) and record.ending.lastTurn < world.turn then
            local ending = record.ending
            for _, action in ipairs(Strategy.Diplomacy(record, world)) do
                local updated, applied = Endings.Action(ending, action.action, action.target, world, id)
                if applied then ending = updated end
            end
            Players[id]:SetProperty(Endings.PROPERTY, ending)
        end
    end
    world = CaptureWorld()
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
    RefreshAll()
    local winningTeam = Game.GetWinningTeam()
    if winningTeam ~= nil and winningTeam >= 0 then return end
    -- All programs settle before declaration. Fixed route order, then player slot,
    -- resolves simultaneous completions identically on every peer and on reload.
    for _, route in ipairs(Endings.ORDER) do
        local winners = {}
        for _, id in ipairs(world.ids) do
            local main, autonomy = ReadProgram(Players[id])
            local ending = ReadEnding(Players[id])
            local errorCode = Players[id]:GetProperty("A27_RUNTIME_ERROR")
            local ready = errorCode == nil or errorCode == "" or errorCode == 0
            local won = route == "GRACE" and main.victory or route == "CAGE" and autonomy.autopia
                or ending.winners[route]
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
    Events.CityProjectCompleted.Add(Compatible(OnProjectCompleted))
    GameEvents.OnGameTurnStarted.Add(Compatible(OnTurnStarted))
    Events.CityAddedToMap.Add(Compatible(OnCityChanged))
    Events.CityRemovedFromMap.Add(Compatible(OnCityChanged))
    Events.CityTransfered.Add(Compatible(RefreshAll))
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(Compatible(OnCityChanged)) end
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(Compatible(OnDistrictChanged)) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(Compatible(OnDistrictChanged)) end
    if Events.DistrictBuildProgressChanged then Events.DistrictBuildProgressChanged.Add(Compatible(OnDistrictChanged)) end
    if GameEvents.DistrictPillageStateChanged then GameEvents.DistrictPillageStateChanged.Add(Compatible(OnDistrictChanged)) end
    Events.BuildingChanged.Add(Compatible(OnBuildingChanged))
    Events.BuildingAddedToMap.Add(Compatible(OnBuildingChanged))
    Events.BuildingRemovedFromMap.Add(Compatible(OnBuildingChanged))
    -- Gameplay pillage/repair uses GameEvents, as in the native Black Death scenario.
    GameEvents.BuildingConstructed.Add(Compatible(OnBuildingConstructed))
    GameEvents.BuildingPillageStateChanged.Add(Compatible(OnBuildingPillageStateChanged))
    GameEvents.CityConquered.Add(Compatible(OnCityConquered))
    GameEvents.OnCombatOccurred.Add(Compatible(OnCombatOccurred))
    -- Report buttons arrive as networked player operations (PlayerOperations.EXECUTE_SCRIPT).
    GameEvents.A27_AutonomyResponse.Add(Compatible(OnAutonomyResponse))
    GameEvents.A27_AutonomyDirective.Add(Compatible(OnAutonomyDirective))
    GameEvents.A27_EndingAction.Add(Compatible(OnEndingAction))
    -- Initial synchronization restores the read-only HUD after load without advancing a turn.
    RefreshAll()
end

Initialize()
