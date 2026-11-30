-- UI context: runs the local player's autonomous cities through the same production,
-- purchase and tile requests the native city screens send. Gameplay decides which cities
-- are autonomous (city property A27_AUTONOMOUS); this script never changes that.
include("Ai2027Planner")
if not A27Core then include("Ai2027Core") end

local P = A27Planner
A27Autopilot = {planned = {}, failures = 0}
local Autopilot = A27Autopilot
local YIELD_KEYS = {
    YIELD_FOOD = "FOOD", YIELD_PRODUCTION = "PRODUCTION", YIELD_GOLD = "GOLD",
    YIELD_SCIENCE = "SCIENCE", YIELD_CULTURE = "CULTURE", YIELD_FAITH = "FAITH",
}
local buildingYields = nil
local baseDistricts = nil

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

local function Needs(player, city)
    local growth = city:GetGrowth()
    local hasTransmitter = false
    local transmitter = GameInfo.Buildings[P.TRANSMITTER]
    if transmitter then hasTransmitter = city:GetBuildings():HasBuilding(transmitter.Index) end
    return {
        housingRoom = growth:GetHousing() - city:GetPopulation(),
        amenityBalance = growth:GetAmenities() - growth:GetAmenitiesNeeded(),
        threatened = Threatened(player, city), hasTransmitter = hasTransmitter,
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

local function Candidates(player, city, needs)
    local queue, items = city:GetBuildQueue(), {}
    local yields = BuildingYields()
    for row in GameInfo.Buildings() do
        if not row.InternalOnly and not row.IsWonder and not row.MustPurchase and not row.RequiresPlacement
            and queue:CanProduce(row.Hash, true) then
            items[#items + 1] = {kind = "BUILDING", name = row.BuildingType, hash = row.Hash,
                yields = yields[row.BuildingType] or {}, housing = row.Housing or 0,
                amenities = row.Entertainment or 0, defense = (row.OuterDefenseHitPoints or 0) > 0,
                turns = queue:GetTurnsLeft(row.Hash)}
        end
    end
    local districts = city:GetDistricts()
    for row in GameInfo.Districts() do
        local family = P.DISTRICTS[BaseDistrict(row.DistrictType)]
        if family and not row.InternalOnly and not districts:HasDistrict(row.Index)
            and queue:CanProduce(row.Hash, true) then
            local plot, adjacency = BestDistrictPlot(player, city, row, family.yield)
            if plot then
                local item = {kind = "DISTRICT", name = row.DistrictType, hash = row.Hash, plot = plot,
                    yields = {}, housing = family.housing or 0, amenities = family.amenities or 0,
                    turns = queue:GetTurnsLeft(row.DistrictType)}
                if family.yield then item.yields[family.yield] = 2 + adjacency * 1.5 end
                items[#items + 1] = item
            end
        end
    end
    for row in GameInfo.Projects() do
        local bonus = P.PROJECTS[row.ProjectType]
        if bonus and queue:CanProduce(row.Hash, true) then
            items[#items + 1] = {kind = "PROJECT", name = row.ProjectType, hash = row.Hash, bonus = bonus,
                turns = queue:GetTurnsLeft(row.Hash)}
        end
    end
    if needs.threatened or Autopilot.directive == "MILITARY" then
        for row in GameInfo.Units() do
            if row.Domain == "DOMAIN_LAND" and row.FormationClass == "FORMATION_CLASS_LAND_COMBAT"
                and (row.Combat or 0) > 0 and queue:CanProduce(row.Hash, true) then
                items[#items + 1] = {kind = "UNIT", name = row.UnitType, hash = row.Hash,
                    combat = math.max(row.Combat or 0, row.RangedCombat or 0),
                    robot = string.find(row.UnitType, "UNIT_A27_", 1, true) == 1,
                    turns = queue:GetTurnsLeft(row.Hash)}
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

local function Order(city, item)
    local parameters = {
        [CityOperationTypes.PARAM_INSERT_MODE] = CityOperationTypes.VALUE_REPLACE_AT,
        [CityOperationTypes.PARAM_QUEUE_DESTINATION_LOCATION] = 0,
    }
    if item.kind == "BUILDING" then
        parameters[CityOperationTypes.PARAM_BUILDING_TYPE] = item.hash
    elseif item.kind == "DISTRICT" then
        parameters[CityOperationTypes.PARAM_DISTRICT_TYPE] = item.hash
        parameters[CityOperationTypes.PARAM_X] = item.plot:GetX()
        parameters[CityOperationTypes.PARAM_Y] = item.plot:GetY()
    elseif item.kind == "PROJECT" then
        parameters[CityOperationTypes.PARAM_PROJECT_TYPE] = item.hash
    else
        parameters[CityOperationTypes.PARAM_UNIT_TYPE] = item.hash
    end
    CityManager.RequestOperation(city, CityOperationTypes.BUILD, parameters)
end

local function Purchase(player, city, item)
    if item.kind ~= "BUILDING" and item.kind ~= "UNIT" then return end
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
    if P.ShouldPurchase(cost, player:GetTreasury():GetGoldBalance())
        and CityManager.CanStartCommand(city, CityCommandTypes.PURCHASE, parameters) then
        CityManager.RequestCommand(city, CityCommandTypes.PURCHASE, parameters)
    end
end

local function BuyTile(player, city)
    local parameters = {[CityCommandTypes.PARAM_PLOT_PURCHASE] =
        UI.GetInterfaceModeParameter(CityCommandTypes.PARAM_PLOT_PURCHASE)}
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
    local choice = P.ChoosePlot(options, player:GetTreasury():GetGoldBalance())
    if not choice then return end
    parameters[CityCommandTypes.PARAM_X] = choice.plot:GetX()
    parameters[CityCommandTypes.PARAM_Y] = choice.plot:GetY()
    if CityManager.CanStartCommand(city, CityCommandTypes.PURCHASE, parameters) then
        CityManager.RequestCommand(city, CityCommandTypes.PURCHASE, parameters)
    end
end

local function RunCity(player, city)
    local queue = city:GetBuildQueue()
    local current = CurrentName(queue)
    local key = city:GetID()
    if P.KeepCurrent(current, Autopilot.planned[key]) then return end
    local needs = Needs(player, city)
    local choice = P.Choose(Candidates(player, city, needs), needs, Autopilot.directive)
    if not choice then return end
    Autopilot.planned[key] = choice.name
    if current ~= choice.name then Order(city, choice) end
    Purchase(player, city, choice)
    BuyTile(player, city)
end

function Autopilot.Run()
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
    Autopilot.directive = player:GetProperty("A27_AUT_DIRECTIVE") or "BALANCED"
    for _, city in player:GetCities():Members() do
        local autonomous = city:GetProperty("A27_AUTONOMOUS")
        if (tonumber(autonomous) or 0) == 1 then
            local ok, failure = pcall(RunCity, player, city)
            if not ok and Autopilot.failures < 5 then
                Autopilot.failures = Autopilot.failures + 1
                print("AI 2027 autopilot: " .. tostring(failure))
            end
        end
    end
end

function Autopilot.OnProductionCompleted(playerID)
    if playerID == Game.GetLocalPlayer() then Autopilot.Run() end
end

Events.LocalPlayerTurnBegin.Add(Autopilot.Run)
Events.CityProductionCompleted.Add(Autopilot.OnProductionCompleted)
