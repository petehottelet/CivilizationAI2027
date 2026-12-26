-- UI context: runs the local player's autonomous cities through the same production,
-- purchase and tile requests the native city screens send. Gameplay decides which cities
-- are autonomous (city property A27_AUTONOMOUS); this script never changes that.
include("Ai2027Planner")
if not A27Core then include("Ai2027Core") end

local P = A27Planner
A27Autopilot = {planned = {}, failures = 0, budgets = {}, revision = 0}
local Autopilot = A27Autopilot
local YIELD_KEYS = {
    YIELD_FOOD = "FOOD", YIELD_PRODUCTION = "PRODUCTION", YIELD_GOLD = "GOLD",
    YIELD_SCIENCE = "SCIENCE", YIELD_CULTURE = "CULTURE", YIELD_FAITH = "FAITH",
}
local buildingYields = nil
local baseDistricts = nil
local baseBuildings = nil
-- The Datacenter district a Datacenter Core requires, by base type.
local COMPUTE_CHAIN = {DISTRICT_A27_DATACENTER = true}

local function BuildingYields()
    if buildingYields then return buildingYields end
    buildingYields = {}
    local function Add(row)
        local key = YIELD_KEYS[row.YieldType]
        if not key then return end
        local yields = buildingYields[row.BuildingType] or {}
        yields[key] = (yields[key] or 0) + (row.YieldChange or 0)
        buildingYields[row.BuildingType] = yields
    end
    for row in GameInfo.Building_YieldChanges() do Add(row) end
    if GameInfo.Building_YieldChangesBonusWithPower then
        for row in GameInfo.Building_YieldChangesBonusWithPower() do Add(row) end
    end
    return buildingYields
end

local function BaseDistrict(districtType)
    if not baseDistricts then
        baseDistricts = {}
        if GameInfo.DistrictReplaces then
            for row in GameInfo.DistrictReplaces() do
                baseDistricts[row.CivUniqueDistrictType] = row.ReplacesDistrictType
            end
        end
    end
    return baseDistricts[districtType] or districtType
end

local function BaseBuilding(buildingType)
    if not baseBuildings then
        baseBuildings = {}
        if GameInfo.BuildingReplaces then
            for row in GameInfo.BuildingReplaces() do
                baseBuildings[row.CivUniqueBuildingType] = row.ReplacesBuildingType
            end
        end
    end
    return baseBuildings[buildingType] or buildingType
end

local function HasBuilding(city, buildingType)
    local row = GameInfo.Buildings[buildingType]
    local buildings = city:GetBuildings()
    return row ~= nil and buildings:HasBuilding(row.Index)
        and (not buildings.IsPillaged or not buildings:IsPillaged(row.Index))
end

-- CityPower is available in this UI context. Without it, assume power is not a need.
local function Powered(city)
    local power = city.GetPower and city:GetPower()
    if not power or not power.IsFullyPowered then return true end
    return power:IsFullyPowered()
end

-- Solar Roofs supplies local power without fuel; conventional power plants need
-- the fuel they convert.
local function GeneratesPower(player, buildingType)
    if buildingType == "BUILDING_A27_SOLAR_ROOFS" then return true end
    local row = GameInfo.Buildings_XP2 and GameInfo.Buildings_XP2[buildingType]
    local fuel = row and row.ResourceTypeConvertedToPower
    local resource = fuel and GameInfo.Resources and GameInfo.Resources[fuel]
    if not resource or not player.GetResources then return false end
    local amt = player:GetResources():GetResourceAmount(resource.Index)
    return (tonumber(amt) or 0) > 0
end

-- Network sources, as gameplay counts them: a transmitter in an autonomous city with a
-- powered Compute Center.
local function OperationalDistrict(city, name)
    local row = GameInfo.Districts[name]
    if row ~= nil and city:GetDistricts():HasDistrict(row.Index, false, true) then
        return true
    end
    if GameInfo.DistrictReplaces then
        for rep in GameInfo.DistrictReplaces() do
            if rep.ReplacesDistrictType == name then
                local uRow = GameInfo.Districts[rep.CivUniqueDistrictType]
                if uRow ~= nil and city:GetDistricts():HasDistrict(uRow.Index, false, true) then
                    return true
                end
            end
        end
    end
    return false
end

local function Transmitters(player)
    local result = {}
    for _, city in player:GetCities():Members() do
        local autonomous = city:GetProperty("A27_AUTONOMOUS")
        if tonumber(autonomous) == 1 and HasBuilding(city, P.TRANSMITTER)
            and OperationalDistrict(city, P.ARRAY)
            and OperationalDistrict(city, "DISTRICT_A27_DATACENTER")
            and HasBuilding(city, P.COMPUTE_CENTER) and Powered(city) then
            result[#result + 1] = city
        end
    end
    return result
end

local function Threatened(player, city)
    local diplomacy = player:GetDiplomacy()
    for _, otherID in ipairs(PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs()
        or PlayerManager.GetAliveMajorIDs()) do
        if otherID ~= player:GetID() and diplomacy:IsAtWarWith(otherID) then
            for _, unit in Players[otherID]:GetUnits():Members() do
                if unit:GetCombat() > 0
                    and Map.GetPlotDistance(unit:GetX(), unit:GetY(), city:GetX(), city:GetY()) <= 4 then
                    return true
                end
            end
        end
    end
    return false
end

local function HasFactory(city)
    local buildings = city:GetBuildings()
    for row in GameInfo.Buildings() do
        if BaseBuilding(row.BuildingType) == "BUILDING_FACTORY"
            and buildings:HasBuilding(row.Index)
            and (not buildings.IsPillaged or not buildings:IsPillaged(row.Index)) then
            return true
        end
    end
    return false
end

local function IndustrialZoneCoords(city)
    local districts = city.GetDistricts and city:GetDistricts()
    if districts and districts.Members then
        for _, d in districts:Members() do
            local row = d and GameInfo.Districts and GameInfo.Districts[d:GetType()]
            if row and BaseDistrict(row.DistrictType) == "DISTRICT_INDUSTRIAL_ZONE"
                and (not d.IsComplete or d:IsComplete())
                and (not d.IsPillaged or not d:IsPillaged()) then
                return d.GetX and d:GetX() or city:GetX(), d.GetY and d:GetY() or city:GetY()
            end
        end
    end
    return city:GetX(), city:GetY()
end

local function PoweredCoresInRange(player, city)
    local izX, izY = IndustrialZoneCoords(city)
    local count = 0
    for _, other in player:GetCities():Members() do
        if HasBuilding(other, P.COMPUTE_CENTER) and Powered(other)
            and Map.GetPlotDistance(izX, izY, other:GetX(), other:GetY()) <= 6 then
            count = count + 1
        end
    end
    return count
end

local function Needs(player, city, transmitters)
    local growth = city:GetGrowth()
    local distance = nil
    for _, other in ipairs(transmitters or {}) do
        if other:GetID() ~= city:GetID() then
            local value = Map.GetPlotDistance(city:GetX(), city:GetY(), other:GetX(), other:GetY())
            if distance == nil or value < distance then distance = value end
        end
    end
    local hasFactory = HasFactory(city)
    return {
        housingRoom = growth:GetHousing() - city:GetPopulation(),
        amenityBalance = growth:GetAmenities() - growth:GetAmenitiesNeeded(),
        threatened = Threatened(player, city),
        hasComputeCenter = HasBuilding(city, P.COMPUTE_CENTER), powered = Powered(city),
        networkTransmitters = #(transmitters or {}), transmitterDistance = distance,
        hasFactory = hasFactory,
        terafabCoresInRange = hasFactory and PoweredCoresInRange(player, city) or 0,
    }
end

local function BestDistrictPlot(player, city, row, yieldType)
    local parameters = {[CityOperationTypes.PARAM_DISTRICT_TYPE] = row.Hash}
    local results = CityManager.GetOperationTargets(city, CityOperationTypes.BUILD, parameters)
    local plots = results and results[CityOperationResults.PLOTS]
    if not plots then return nil, 0 end
    local yieldRow = yieldType and GameInfo.Yields["YIELD_" .. yieldType]
    local best, bestBonus = nil, -1
    for _, plotID in ipairs(plots) do
        local plot = Map.GetPlotByIndex(plotID)
        local bonus = 0
        if plot and yieldRow then
            bonus = plot:GetAdjacencyYield(player:GetID(), city:GetID(), row.Index, yieldRow.Index) or 0
        end
        if plot and bonus > bestBonus then best, bestBonus = plot, bonus end
    end
    return best, math.max(0, bestBonus)
end

local function BuildParams(item, current)
    local insertMode = (current ~= nil and CityOperationTypes.VALUE_PREPEND ~= nil)
        and CityOperationTypes.VALUE_PREPEND or CityOperationTypes.VALUE_REPLACE_AT
    local parameters = {
        [CityOperationTypes.PARAM_INSERT_MODE] = insertMode,
        [CityOperationTypes.PARAM_QUEUE_DESTINATION_LOCATION] = 0,
    }
    if item.kind == "BUILDING" then
        parameters[CityOperationTypes.PARAM_BUILDING_TYPE] = item.hash
    elseif item.kind == "DISTRICT" then
        parameters[CityOperationTypes.PARAM_DISTRICT_TYPE] = item.hash
        if item.plot then
            parameters[CityOperationTypes.PARAM_X] = item.plot:GetX()
            parameters[CityOperationTypes.PARAM_Y] = item.plot:GetY()
        end
    elseif item.kind == "PROJECT" then
        parameters[CityOperationTypes.PARAM_PROJECT_TYPE] = item.hash
    else
        parameters[CityOperationTypes.PARAM_UNIT_TYPE] = item.hash
    end
    return parameters
end

local function CanBuildItem(city, item)
    if not CityManager or not CityManager.CanStartOperation then return true end
    local ok, allowed = pcall(CityManager.CanStartOperation, city, CityOperationTypes.BUILD,
        BuildParams(item, nil))
    return ok and allowed == true
end

local function Candidates(player, city, needs)
    local queue, items = city:GetBuildQueue(), {}
    local yields = BuildingYields()
    for row in GameInfo.Buildings() do
        local skipTerafab = row.BuildingType == P.TERAFAB
            and (not needs.hasFactory or (needs.terafabCoresInRange or 0) < 1)
        if not skipTerafab and not row.InternalOnly and not row.IsWonder and not row.MustPurchase
            and not row.RequiresPlacement and queue:CanProduce(row.Hash, true) then
            local item = {kind = "BUILDING", name = row.BuildingType, hash = row.Hash,
                yields = yields[row.BuildingType] or {}, housing = row.Housing or 0,
                amenities = row.Entertainment or 0, defense = (row.OuterDefenseHitPoints or 0) > 0,
                computeChain = COMPUTE_CHAIN[BaseBuilding(row.BuildingType)] == true,
                generatesPower = GeneratesPower(player, row.BuildingType),
                turns = queue:GetTurnsLeft(row.Hash)}
            if CanBuildItem(city, item) then items[#items + 1] = item end
        end
    end
    local districts = city:GetDistricts()
    for row in GameInfo.Districts() do
        local family = P.DISTRICTS[BaseDistrict(row.DistrictType)]
        -- A paused or pillaged Array keeps its existing tile. The native
        -- production operation takes only the district hash in that case.
        local resume = row.DistrictType == P.ARRAY and queue.HasBeenPlaced
            and queue:HasBeenPlaced(row.Hash) and not OperationalDistrict(city, P.ARRAY)
        if family and not row.InternalOnly and (resume or not districts:HasDistrict(row.Index))
            and queue:CanProduce(row.Hash, not resume) then
            local plot, adjacency = nil, 0
            if not resume then
                plot, adjacency = BestDistrictPlot(player, city, row, family.fixed and nil or family.yield)
            end
            if resume or plot then
                local item = {kind = "DISTRICT", name = row.DistrictType, hash = row.Hash, plot = plot,
                    yields = {}, housing = family.housing or 0, amenities = family.amenities or 0,
                    computeChain = COMPUTE_CHAIN[BaseDistrict(row.DistrictType)] == true,
                    turns = queue:GetTurnsLeft(row.Hash)}
                if family.yield then
                    item.yields[family.yield] = family.fixed or (2 + adjacency * 1.5)
                end
                if CanBuildItem(city, item) then items[#items + 1] = item end
            end
        end
    end
    for row in GameInfo.Projects() do
        local bonus = P.PROJECTS[row.ProjectType]
        if bonus and queue:CanProduce(row.Hash, true) then
            local item = {kind = "PROJECT", name = row.ProjectType, hash = row.Hash, bonus = bonus,
                turns = queue:GetTurnsLeft(row.Hash)}
            if CanBuildItem(city, item) then items[#items + 1] = item end
        end
    end
    if needs.threatened or Autopilot.directive == "MILITARY" then
        for row in GameInfo.Units() do
            if row.Domain == "DOMAIN_LAND" and row.FormationClass == "FORMATION_CLASS_LAND_COMBAT"
                and (row.Combat or 0) > 0 and queue:CanProduce(row.Hash, true) then
                local item = {kind = "UNIT", name = row.UnitType, hash = row.Hash,
                    combat = math.max(row.Combat or 0, row.RangedCombat or 0),
                    robot = string.find(row.UnitType, "UNIT_A27_", 1, true) == 1,
                    turns = queue:GetTurnsLeft(row.Hash)}
                if CanBuildItem(city, item) then items[#items + 1] = item end
            end
        end
    end
    return items
end

local function CurrentName(queue)
    local hash = queue:GetCurrentProductionTypeHash()
    if not hash or hash == 0 then return nil end
    for _, tableName in ipairs({"Buildings", "Districts", "Projects", "Units"}) do
        local row = GameInfo[tableName][hash]
        if row then return row.BuildingType or row.DistrictType or row.ProjectType or row.UnitType end
    end
    return nil
end

local function Order(city, item, current, budget)
    local parameters = BuildParams(item, current)
    if CityManager.CanStartOperation
        and not CityManager.CanStartOperation(city, CityOperationTypes.BUILD, parameters) then
        return false
    end
    CityManager.RequestOperation(city, CityOperationTypes.BUILD, parameters)
    budget.orders = budget.orders + 1
    return true
end

local function Purchase(player, city, item, budget)
    if item.kind ~= "BUILDING" and item.kind ~= "UNIT" then return false end
    local goldIndex = GameInfo.Yields["YIELD_GOLD"].Index
    local parameters = {[CityCommandTypes.PARAM_YIELD_TYPE] = goldIndex}
    local cost
    if item.kind == "BUILDING" then
        parameters[CityCommandTypes.PARAM_BUILDING_TYPE] = item.hash
        cost = city:GetGold():GetPurchaseCost(goldIndex, item.hash)
    else
        parameters[CityCommandTypes.PARAM_UNIT_TYPE] = item.hash
        parameters[CityCommandTypes.PARAM_MILITARY_FORMATION_TYPE] = MilitaryFormationTypes.STANDARD_MILITARY_FORMATION
        cost = city:GetGold():GetPurchaseCost(goldIndex, item.hash, MilitaryFormationTypes.STANDARD_MILITARY_FORMATION)
    end
    local availableGold = budget and budget.gold or player:GetTreasury():GetGoldBalance()
    if P.ShouldPurchase(cost, availableGold) and cost <= budget.limit - budget.spent
        and CityManager.CanStartCommand(city, CityCommandTypes.PURCHASE, parameters) then
        CityManager.RequestCommand(city, CityCommandTypes.PURCHASE, parameters)
        if budget and cost and cost > 0 then
            budget.gold = math.max(0, budget.gold - cost)
            budget.spent = budget.spent + cost
            budget.purchases = budget.purchases + 1
        end
        return true
    end
    return false
end

local function BuyTile(player, city, budget)
    local plotParam = UI.GetInterfaceModeParameter
        and UI.GetInterfaceModeParameter(CityCommandTypes.PARAM_PLOT_PURCHASE)
    if plotParam == nil then plotParam = 1 end
    local parameters = {[CityCommandTypes.PARAM_PLOT_PURCHASE] = plotParam}
    local results = CityManager.GetCommandTargets(city, CityCommandTypes.PURCHASE, parameters)
    local plots = results and results[CityCommandResults.PLOTS]
    if not plots then return end
    local options = {}
    for _, plotID in ipairs(plots) do
        local plot = Map.GetPlotByIndex(plotID)
        if plot then
            local option = {plot = plot, yields = 0, cost = city:GetGold():GetPlotPurchaseCost(plotID)}
            for row in GameInfo.Yields() do option.yields = option.yields + (plot:GetYield(row.Index) or 0) end
            local resource = GameInfo.Resources[plot:GetResourceType()]
            if resource then
                option.luxury = resource.ResourceClassType == "RESOURCECLASS_LUXURY"
                option.strategic = resource.ResourceClassType == "RESOURCECLASS_STRATEGIC"
                option.bonus = resource.ResourceClassType == "RESOURCECLASS_BONUS"
            end
            options[#options + 1] = option
        end
    end
    local availableGold = budget and budget.gold or player:GetTreasury():GetGoldBalance()
    local choice = P.ChoosePlot(options, availableGold)
    if not choice or choice.cost > budget.limit - budget.spent then return end
    parameters[CityCommandTypes.PARAM_X] = choice.plot:GetX()
    parameters[CityCommandTypes.PARAM_Y] = choice.plot:GetY()
    if CityManager.CanStartCommand(city, CityCommandTypes.PURCHASE, parameters) then
        CityManager.RequestCommand(city, CityCommandTypes.PURCHASE, parameters)
        if budget and choice.cost and choice.cost > 0 then
            budget.gold = math.max(0, budget.gold - choice.cost)
            budget.spent = budget.spent + choice.cost
            budget.purchases = budget.purchases + 1
        end
    end
end

local function RunCity(player, city, transmitters, budget)
    local queue = city:GetBuildQueue()
    local current = CurrentName(queue)
    local key = tostring(player:GetID()) .. ":" .. tostring(city:GetID())
    if P.PROTECTED[current] then
        budget.protected = budget.protected + 1
        return
    end
    if P.KeepCurrent(current, Autopilot.planned[key]) then return end
    local needs = Needs(player, city, transmitters)
    local choice = P.Choose(Candidates(player, city, needs), needs, Autopilot.directive)
    if not choice then return end
    -- Requests are asynchronous. A completion can arrive before either the queue
    -- or treasury reflects a previous request, including from a different city.
    local last = budget.requests[key]
    if last and last.current == current and last.name == choice.name then return end
    local before, orders = budget.spent, budget.orders
    local bought = false
    if choice.kind == "UNIT" and not budget.bought[key] then
        bought = Purchase(player, city, choice, budget)
    end
    if not bought and current ~= choice.name then Order(city, choice, current, budget) end
    if not budget.bought[key] then
        if choice.kind ~= "UNIT" then Purchase(player, city, choice, budget) end
        BuyTile(player, city, budget)
    end
    if budget.spent > before then budget.bought[key] = true end
    if budget.orders == orders and budget.spent == before then return end
    Autopilot.planned[key] = choice.name
    budget.requests[key] = {current = current, name = choice.name}
    local reason = P.NetworkBonus(choice, needs) > 0 and "NETWORK" or Autopilot.directive
    local recent = budget.recent
    recent[#recent + 1] = {city = city:GetID(), name = choice.name,
        cost = budget.spent - before, reason = reason}
    if #recent > 3 then table.remove(recent, 1) end
end

function Autopilot.Run()
    if Autopilot.running then return end
    local playerID = Game.GetLocalPlayer()
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() or not player:IsTurnActive() then return end
    -- Check the campaign before issuing any local city orders, even before HUD synchronization.
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        local other = Players[id]
        if not A27Core.Read(other:GetProperty(A27Core.PROPERTY), other:GetProperty(A27Core.LEGACY_PROPERTY)) then
            return
        end
    end
    local state = A27Core.Read(player:GetProperty(A27Core.PROPERTY), player:GetProperty(A27Core.LEGACY_PROPERTY))
    if not state or player:GetProperty("A27_SAVE_BLOCKED") == 1 then return end
    local rawDirective = player:GetProperty("A27_AUT_DIRECTIVE")
    Autopilot.directive = (type(rawDirective) == "string" and rawDirective ~= "") and rawDirective or "BALANCED"
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or -1
    local treasury = player.GetTreasury and player:GetTreasury():GetGoldBalance() or 0
    local budget = Autopilot.budgets[playerID]
    if not budget or budget.turn ~= turn then
        budget = {playerID = playerID, turn = turn, opening = treasury,
            limit = P.PurchaseBudget(treasury), reserve = P.Reserve(treasury),
            orders = 0, purchases = 0, spent = 0, bought = {}, requests = {}, recent = {}}
        Autopilot.budgets[playerID] = budget
    end
    budget.gold = math.max(0, math.min(treasury, budget.opening - budget.spent))
    local previous = budget.orders + budget.purchases
    local protected = budget.protected
    budget.protected = 0
    local found, transmitters = pcall(Transmitters, player)
    if not found then transmitters = {} end
    for _, city in player:GetCities():Members() do
        local autonomous = city:GetProperty("A27_AUTONOMOUS")
        if (tonumber(autonomous) or 0) == 1 then
            Autopilot.running = true
            local ok, failure = pcall(RunCity, player, city, transmitters, budget)
            Autopilot.running = false
            if not ok and Autopilot.failures < 5 then
                Autopilot.failures = Autopilot.failures + 1
                print("AI 2027 autopilot: " .. tostring(failure))
            end
        end
    end
    if previous ~= budget.orders + budget.purchases or protected ~= budget.protected
        or Autopilot.lastSummary ~= budget then
        Autopilot.revision = Autopilot.revision + 1
        Autopilot.lastSummary = budget
    end
end

function Autopilot.OnProductionCompleted(playerID)
    if playerID == Game.GetLocalPlayer() then Autopilot.Run() end
end

function Autopilot.Shutdown()
    if Events and Events.LocalPlayerTurnBegin then Events.LocalPlayerTurnBegin.Remove(Autopilot.Run) end
    if Events and Events.CityProductionCompleted then
        Events.CityProductionCompleted.Remove(Autopilot.OnProductionCompleted)
    end
end

Events.LocalPlayerTurnBegin.Add(Autopilot.Run)
Events.CityProductionCompleted.Add(Autopilot.OnProductionCompleted)
