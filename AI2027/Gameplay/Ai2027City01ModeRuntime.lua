-- Gameplay-only runtime adapter for the City 01: Awakening game mode.
-- Loaded only when GAMEMODE_A27_CITY01 = 1. Idempotent across save/reload.
include("Ai2027Core")
include("Ai2027Autonomy")
include("Ai2027Endings")
include("Ai2027Text")
include("Ai2027City01Mode")

A27City01ModeRuntime = {}
local R = A27City01ModeRuntime
local M = A27City01Mode
local Core = A27Core
local Auto = A27Autonomy
local Endings = A27Endings

local NODE = "BUILDING_A27_CITY01_NODE"
local COLONY_VARIANTS = {
    "BUILDING_A27_CITY01_COLONY_CROWN",
    "BUILDING_A27_CITY01_COLONY_SPIRE",
    "BUILDING_A27_CITY01_COLONY_GATE",
    "BUILDING_A27_CITY01_COLONY_HALO",
}
local REACTOR = "BUILDING_A27_CITY01_REACTOR"
local WAR_FOUNDRY = "BUILDING_A27_CITY01_WAR_FOUNDRY"
local MODE_CORE = M.CORE_BUILDING
local ARC_LINE_IMPROVEMENT = "IMPROVEMENT_A27_ARC_LINE"
local ARC_LINE_WALL_BUILDINGS = {
    "BUILDING_A27_CITY01_WALLS",
    "BUILDING_A27_CITY01_CASTLE",
    "BUILDING_A27_CITY01_STAR_FORT",
}
local ARC_LINE_VALID_FEATURES = {
    FEATURE_VOLCANIC_SOIL = true,
    FEATURE_FLOODPLAINS = true,
    FEATURE_FLOODPLAINS_GRASSLAND = true,
    FEATURE_FLOODPLAINS_PLAINS = true,
}
local COMPUTE_CENTER = "BUILDING_A27_COMPUTE_CENTER"
local DATACENTER_DISTRICT = "DISTRICT_A27_DATACENTER"

local busy = false
local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local postLoadDirty = false
local initialTurnSeen = nil

-- Pre-indexed lookup caches built lazily once per session to avoid scanning
-- GameInfo SQLite tables inside recursive/per-city/per-tile loops during Bootstrap.
local techPrereqCache = nil
local civicPrereqCache = nil
local terrainNameCache = nil
local districtReplaceCache = nil
local resourceImpCache = nil
local buildingIndexCache = {}
local districtIndexCache = {}
local unitIndexCache = {}
local foodYieldIndexCache = nil

local function BuildingIndex(name)
    if name == nil then return nil end
    local idx = buildingIndexCache[name]
    if idx ~= nil then return idx or nil end
    local row = GameInfo and GameInfo.Buildings and GameInfo.Buildings[name]
    idx = row and row.Index or false
    buildingIndexCache[name] = idx
    return idx or nil
end

local function DistrictIndex(name)
    if name == nil then return nil end
    local idx = districtIndexCache[name]
    if idx ~= nil then return idx or nil end
    local row = GameInfo and GameInfo.Districts and GameInfo.Districts[name]
    idx = row and row.Index or false
    districtIndexCache[name] = idx
    return idx or nil
end

local function UnitIndex(name)
    if name == nil then return nil end
    local idx = unitIndexCache[name]
    if idx ~= nil then return idx or nil end
    local row = GameInfo and GameInfo.Units and GameInfo.Units[name]
    idx = row and row.Index or false
    unitIndexCache[name] = idx
    return idx or nil
end

local function FoodYieldIndex()
    if foodYieldIndexCache ~= nil then return foodYieldIndexCache end
    foodYieldIndexCache = (GameInfo and GameInfo.Yields and GameInfo.Yields.YIELD_FOOD
        and GameInfo.Yields.YIELD_FOOD.Index) or 0
    return foodYieldIndexCache
end

local function SafeNum(v)
    return tonumber(v) or 0
end

local function SetBootstrapping(active)
    if ExposedMembers then
        ExposedMembers.A27_BOOTSTRAPPING = active and true or nil
    end
    if Game and Game.SetProperty then
        Game:SetProperty("A27_BOOTSTRAPPING", active and 1 or 0)
    end
end

local function RunPostBootstrapRefreshes()
    local hooks = ExposedMembers and ExposedMembers.A27_POST_BOOTSTRAP
    if type(hooks) ~= "table" then return end
    for _, fn in ipairs(hooks) do
        if type(fn) == "function" then
            pcall(fn)
        end
    end
end

local function IsModeEnabled()
    if GameConfiguration and GameConfiguration.IsAnyMultiplayer
        and GameConfiguration.IsAnyMultiplayer() then return false end
    if Game and Game.GetProperty and Game:GetProperty(M.ACTIVE_PROPERTY) == 1 then
        return true
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, value = pcall(GameConfiguration.GetValue, M.CONFIG_ID)
        if ok and (value == true or value == 1 or value == "1") then
            return true
        end
    end
    return false
end
R.IsModeEnabled = IsModeEnabled

local function SelectedHero()
    if Game and Game.GetProperty then
        local savedHero = Game:GetProperty(M.HERO_PROPERTY)
        if type(savedHero) == "string" and M.HEROES[string.upper(savedHero)] then
            return string.upper(savedHero)
        end
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, value = pcall(GameConfiguration.GetValue, M.HERO_CONFIG_ID)
        if ok and value ~= nil then
            return M.NormalizeHero(value)
        end
    end
    return M.DEFAULT_HERO
end
R.SelectedHero = SelectedHero

local function Saved()
    if not Game or not Game.GetProperty then return M.NewState() end
    return M.Normalize(Game:GetProperty(M.PROPERTY))
end

local function Save(state)
    if Game and Game.SetProperty then
        Game:SetProperty(M.PROPERTY, state)
    end
end

local function Turn()
    return Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
end

local function Cities(player)
    local list = {}
    if player and player.GetCities then
        local cities = player:GetCities()
        if cities and cities.Members then
            for _, city in cities:Members() do list[#list + 1] = city end
        end
    end
    table.sort(list, function(a, b) return a:GetID() < b:GetID() end)
    return list
end

local function Units(player)
    local list = {}
    if player and player.GetUnits then
        local units = player:GetUnits()
        if units and units.Members then
            for _, unit in units:Members() do list[#list + 1] = unit end
        end
    end
    return list
end

local function Info(city)
    return {id = city:GetID(), x = city:GetX(), y = city:GetY()}
end

local function Intact(city, name)
    local idx = BuildingIndex(name)
    if idx == nil or not city or not city.GetBuildings then return false end
    local buildings = city:GetBuildings()
    return buildings:HasBuilding(idx)
        and (not buildings.IsPillaged or not buildings:IsPillaged(idx))
end

local function SetBuilding(city, name, desired)
    local idx = BuildingIndex(name)
    if idx == nil or not city or not city.GetBuildings then return false end
    local buildings = city:GetBuildings()
    local has = buildings:HasBuilding(idx)
    if desired and has and buildings.IsPillaged and buildings:IsPillaged(idx) then
        pcall(buildings.RemoveBuilding, buildings, idx)
        has = false
    end
    if desired and not has then
        if name == NODE then
            local monumentIdx = BuildingIndex("BUILDING_MONUMENT")
            if monumentIdx ~= nil and buildings:HasBuilding(monumentIdx) then
                pcall(buildings.RemoveBuilding, buildings, monumentIdx)
            end
        end
        local queue = city:GetBuildQueue()
        if queue and queue.CreateBuilding then
            pcall(queue.CreateBuilding, queue, idx)
        end
    elseif not desired and has then
        pcall(buildings.RemoveBuilding, buildings, idx)
    end
    return buildings:HasBuilding(idx) == desired
        and (not desired or not buildings.IsPillaged or not buildings:IsPillaged(idx))
end

local function HasDistrict(city, districtType)
    local idx = DistrictIndex(districtType)
    if idx == nil or not city or not city.GetDistricts then return false end
    local districts = city:GetDistricts()
    if not districts then return false end
    if districts.HasDistrict then
        local ok, has = pcall(districts.HasDistrict, districts, idx)
        if ok and has == true then return true end
    end
    if districts.Members then
        for _, d in districts:Members() do
            if d and d.GetType and d:GetType() == idx then return true end
        end
    end
    return false
end

local function TerrainTypeName(plot)
    if not plot or not plot.GetTerrainType then return nil end
    local idx = plot:GetTerrainType()
    if not terrainNameCache then
        terrainNameCache = {}
    end
    local cached = terrainNameCache[idx]
    if cached ~= nil then return cached or nil end
    local row = GameInfo and GameInfo.Terrains and GameInfo.Terrains[idx]
    local name = row and row.TerrainType or false
    terrainNameCache[idx] = name
    return name or nil
end

local function GetTechPrereqs()
    if techPrereqCache then return techPrereqCache end
    techPrereqCache = {}
    if GameInfo and GameInfo.TechnologyPrereqs then
        pcall(function()
            for prereq in GameInfo.TechnologyPrereqs() do
                local t = prereq.Technology
                local p = prereq.PrereqTech
                if t and p then
                    local list = techPrereqCache[t]
                    if not list then list = {}; techPrereqCache[t] = list end
                    list[#list + 1] = p
                end
            end
        end)
    end
    return techPrereqCache
end

local function GrantTechRecursive(player, techs, techName, seen, prereqs)
    if seen[techName] then return end
    seen[techName] = true
    local row = GameInfo and GameInfo.Technologies and GameInfo.Technologies[techName]
    if not row then return end
    local deps = prereqs[techName]
    if deps then
        for i = 1, #deps do
            GrantTechRecursive(player, techs, deps[i], seen, prereqs)
        end
    end
    if techs and techs.SetTech then
        if not techs.HasTech or not techs:HasTech(row.Index) then
            pcall(techs.SetTech, techs, row.Index, true)
        end
    end
end

local function GrantTechs(player, techList)
    local techs = player and player.GetTechs and player:GetTechs()
    if not techs then return end
    local prereqs = GetTechPrereqs()
    local seen = {}
    for _, name in ipairs(techList) do
        GrantTechRecursive(player, techs, name, seen, prereqs)
    end
end

local function GetCivicPrereqs()
    if civicPrereqCache then return civicPrereqCache end
    civicPrereqCache = {}
    if GameInfo and GameInfo.CivicPrereqs then
        pcall(function()
            for prereq in GameInfo.CivicPrereqs() do
                local c = prereq.Civic
                local p = prereq.PrereqCivic
                if c and p then
                    local list = civicPrereqCache[c]
                    if not list then list = {}; civicPrereqCache[c] = list end
                    list[#list + 1] = p
                end
            end
        end)
    end
    return civicPrereqCache
end

local function GrantCivicRecursive(player, culture, civicName, seen, prereqs)
    if seen[civicName] then return end
    seen[civicName] = true
    local row = GameInfo and GameInfo.Civics and GameInfo.Civics[civicName]
    if not row then return end
    local deps = prereqs[civicName]
    if deps then
        for i = 1, #deps do
            GrantCivicRecursive(player, culture, deps[i], seen, prereqs)
        end
    end
    if culture and culture.SetCivic then
        if not culture.HasCivic or not culture:HasCivic(row.Index) then
            pcall(culture.SetCivic, culture, row.Index, true)
        end
    end
end

local function GrantCivics(player, civicList)
    local culture = player and player.GetCulture and player:GetCulture()
    if not culture then return end
    local prereqs = GetCivicPrereqs()
    local seen = {}
    for _, name in ipairs(civicList) do
        GrantCivicRecursive(player, culture, name, seen, prereqs)
    end
end

local function GrantMachineConsensusGovernment(player)
    local culture = player and player.GetCulture and player:GetCulture()
    if not culture then return false end
    local govCivic = GameInfo and GameInfo.Civics and GameInfo.Civics.CIVIC_A27_MACHINE_CONSENSUS
    if govCivic and culture.SetCivic and (not culture.HasCivic or not culture:HasCivic(govCivic.Index)) then
        pcall(culture.SetCivic, culture, govCivic.Index, true)
    end
    local govRow = GameInfo and GameInfo.Governments and GameInfo.Governments.GOVERNMENT_A27_MACHINE_CONSENSUS
    if not govRow then return false end
    if culture.UnlockGovernment then
        pcall(culture.UnlockGovernment, culture, govRow.Index)
    end
    if culture.SetCurrentGovernment then
        local ok = pcall(culture.SetCurrentGovernment, culture, govRow.Index)
        return ok
    end
    return false
end

local function GrantResource(player, resourceName, amount)
    local row = GameInfo and GameInfo.Resources and GameInfo.Resources[resourceName]
    local resources = row and player.GetResources and player:GetResources()
    if resources and resources.ChangeResourceAmount and amount and amount ~= 0 then
        pcall(resources.ChangeResourceAmount, resources, row.Index, amount)
    end
end

local function SpawnUnit(playerID, unitName, x, y, range)
    local idx = UnitIndex(unitName)
    if idx == nil or not UnitManager or not UnitManager.InitUnitValidPlot then return nil end
    local ok, unit = pcall(UnitManager.InitUnitValidPlot, playerID, idx, x, y, range or 2)
    return ok and unit or nil
end

local function SpawnNavalUnit(playerID, unitName, cx, cy)
    if not Map or not Map.GetPlot then return nil end
    for dx = -2, 2 do
        for dy = -2, 2 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot and plot:IsWater() and not plot:IsImpassable() then
                local dist = Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())
                if dist >= 1 and dist <= 2 then
                    return SpawnUnit(playerID, unitName, plot:GetX(), plot:GetY(), 1)
                end
            end
        end
    end
    return nil
end

local function ModernRoadIndex()
    if not GameInfo or not GameInfo.Routes then return nil end
    local modern = GameInfo.Routes.ROUTE_MODERN_ROAD
    if modern then return modern.Index end
    local industrial = GameInfo.Routes.ROUTE_INDUSTRIAL_ROAD
    if industrial then return industrial.Index end
    return nil
end

local function KillUnit(unit)
    if not unit then return end
    if UnitManager and UnitManager.Kill then
        pcall(UnitManager.Kill, unit)
    end
end

local function ClaimPlot(plot, playerID, cityID)
    if not plot or plot:GetOwner() >= 0 then return false end
    if WorldBuilder and WorldBuilder.CityManager then
        local okMgr, mgr = pcall(WorldBuilder.CityManager)
        if okMgr and mgr and mgr.SetPlotOwner then
            local ok = pcall(mgr.SetPlotOwner, mgr, plot:GetX(), plot:GetY(), playerID, cityID)
            if ok and plot:GetOwner() == playerID then return true end
        end
    end
    if plot.SetOwner then
        local ok = pcall(plot.SetOwner, plot, playerID, cityID)
        if ok and plot:GetOwner() == playerID then return true end
    end
    return false
end

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local raw = Game:GetProperty("A27_BOOTSTRAPPING")
        if raw == 1 or raw == true then return true end
    end
    return false
end

local function CityHasArcWall(city)
    local buildings = city and city.GetBuildings and city:GetBuildings()
    if not buildings or not GameInfo or not GameInfo.Buildings then return false end
    for _, bType in ipairs(ARC_LINE_WALL_BUILDINGS) do
        local row = GameInfo.Buildings[bType]
        if row and buildings:HasBuilding(row.Index) then return true end
    end
    return false
end

local function IsOuterLandFrontier(plot, playerID)
    if not plot or not Map or not Map.GetAdjacentPlot then return false end
    local px, py = plot:GetX(), plot:GetY()
    for dir = 0, 5 do
        local adj = Map.GetAdjacentPlot(px, py, dir)
        if adj and not adj:IsWater() and adj:GetOwner() ~= playerID then
            return true
        end
    end
    return false
end

local function CanPlaceArcLineOnPlot(plot, playerID, cx, cy)
    if not plot or plot:GetOwner() ~= playerID then return false end
    local px, py = plot:GetX(), plot:GetY()
    if (cx ~= nil and px == cx and py == cy) or (plot.IsCity and plot:IsCity()) then
        return false
    end
    if plot:IsWater()
        or (plot.IsImpassable and plot:IsImpassable())
        or (plot.IsMountain and plot:IsMountain())
        or (plot.IsNaturalWonder and plot:IsNaturalWonder())
        or (plot.GetDistrictType and plot:GetDistrictType() >= 0)
        or (plot.GetImprovementType and plot:GetImprovementType() >= 0)
        or (plot.GetResourceType and plot:GetResourceType() >= 0) then
        return false
    end
    local fIdx = plot.GetFeatureType and plot:GetFeatureType() or -1
    if fIdx >= 0 then
        local fRow = GameInfo and GameInfo.Features and GameInfo.Features[fIdx]
        if not fRow or ARC_LINE_VALID_FEATURES[fRow.FeatureType] ~= true then
            return false
        end
    end
    return true
end

local function PlotDistance(cx, cy, px, py)
    if Map and Map.GetPlotDistance then
        return Map.GetPlotDistance(cx, cy, px, py)
    end
    local dx, dy = px - cx, py - cy
    return math.floor((math.abs(dx) + math.abs(dy) + math.abs(dx + dy)) / 2)
end

local function PlaceOuterArcLine(city, playerID)
    if not city or not Map or not Map.GetPlot or not Map.GetAdjacentPlot then return 0, 0 end
    if not ImprovementBuilder or not ImprovementBuilder.SetImprovementType then return 0, 0 end
    local arcRow = GameInfo and GameInfo.Improvements and GameInfo.Improvements[ARC_LINE_IMPROVEMENT]
    if not arcRow then return 0, 0 end
    local arcIdx = arcRow.Index
    local noPlayer = NO_PLAYER or -1
    local cx, cy = city:GetX(), city:GetY()
    local placed, retracted = 0, 0
    for dx = -5, 5 do
        for dy = -5, 5 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot and plot:GetOwner() == playerID then
                local px, py = plot:GetX(), plot:GetY()
                local dist = PlotDistance(cx, cy, px, py)
                if dist >= 1 and dist <= 5 then
                    local imp = plot.GetImprovementType and plot:GetImprovementType() or -1
                    local frontier = dist >= 2 and IsOuterLandFrontier(plot, playerID)
                    if imp == arcIdx and not frontier then
                        pcall(ImprovementBuilder.SetImprovementType, plot, -1, noPlayer)
                        retracted = retracted + 1
                    elseif frontier and CanPlaceArcLineOnPlot(plot, playerID, cx, cy) then
                        pcall(ImprovementBuilder.SetImprovementType, plot, arcIdx, playerID)
                        placed = placed + 1
                    end
                end
            end
        end
    end
    return placed, retracted
end
R.PlaceOuterArcLine = PlaceOuterArcLine

local function FindPlayerCityByID(player, cityID)
    if not player then return nil end
    local citiesApi = player.GetCities and player:GetCities()
    if citiesApi and citiesApi.FindID and cityID ~= nil then
        local ok, found = pcall(citiesApi.FindID, citiesApi, cityID)
        if ok and found then return found end
    end
    for _, c in ipairs(Cities(player)) do
        if cityID == nil or (c.GetID and c:GetID() == cityID) then return c end
    end
    return nil
end

local function OnCityTileOwnershipChanged(owner, cityID)
    if busy or IsBootstrapping() or not IsModeEnabled() then return end
    if not loadSettled then
        postLoadDirty = true
        return
    end
    local state = Saved()
    if not state or not state.bootstrapped or owner ~= state.playerID then return end
    local player = Players and Players[owner]
    if not player or not player:IsAlive() then return end
    local city = FindPlayerCityByID(player, cityID)
    if city and CityHasArcWall(city) then
        PlaceOuterArcLine(city, owner)
    end
end
R.OnCityTileOwnershipChanged = OnCityTileOwnershipChanged

local function ExpandBorders(city, playerID, maxRing)
    if not Map or not Map.GetPlot then return end
    local cx, cy = city:GetX(), city:GetY()
    local cityID = city:GetID()
    local radius = maxRing or 1
    for dx = -radius, radius do
        for dy = -radius, radius do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot and not plot:IsWater() then
                local dist = Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())
                if dist >= 1 and dist <= radius and plot:GetOwner() < 0 then
                    ClaimPlot(plot, playerID, cityID)
                end
            end
        end
    end
end

local function OpenPlot(plot)
    return not plot:IsImpassable() and not plot:IsNaturalWonder()
        and (not plot.IsCity or not plot:IsCity())
        and (not plot.GetDistrictType or plot:GetDistrictType() < 0)
end

local function FindDistrictPlot(city, playerID, needWater, attempted, requireFlat)
    if not Map or not Map.GetPlot then return nil end
    local cx, cy = city:GetX(), city:GetY()
    local best, bestDist = nil, math.huge
    for dx = -2, 2 do
        for dy = -2, 2 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot then
                local dist = Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())
                local waterMatch = needWater and plot:IsWater() or (not needWater and not plot:IsWater())
                local flatOk = not requireFlat or not (plot.IsHills and plot:IsHills())
                if dist >= 1 and dist <= 2 and waterMatch and flatOk
                    and OpenPlot(plot) and not attempted[plot:GetIndex()]
                    and (plot:GetOwner() == playerID or plot:GetOwner() < 0) then
                    if dist < bestDist then
                        best, bestDist = plot, dist
                    end
                end
            end
        end
    end
    return best
end

local function BuildDistrictReplaceCache()
    if districtReplaceCache then return districtReplaceCache end
    districtReplaceCache = {}
    if not GameInfo or not GameInfo.DistrictReplaces or not GameInfo.CivilizationTraits then
        return districtReplaceCache
    end
    local traitsByCiv = {}
    pcall(function()
        for row in GameInfo.CivilizationTraits() do
            if row.CivilizationType and row.TraitType then
                local set = traitsByCiv[row.CivilizationType]
                if not set then set = {}; traitsByCiv[row.CivilizationType] = set end
                set[row.TraitType] = true
            end
        end
    end)
    local replaces = {}
    pcall(function()
        for row in GameInfo.DistrictReplaces() do
            if row.ReplacesDistrictType and row.CivUniqueDistrictType then
                local unique = GameInfo.Districts and GameInfo.Districts[row.CivUniqueDistrictType]
                if unique and unique.TraitType then
                    replaces[#replaces + 1] = {
                        base = row.ReplacesDistrictType,
                        unique = row.CivUniqueDistrictType,
                        trait = unique.TraitType,
                    }
                end
            end
        end
    end)
    for civType, traits in pairs(traitsByCiv) do
        local map = {}
        for i = 1, #replaces do
            local r = replaces[i]
            if traits[r.trait] then
                map[r.base] = r.unique
            end
        end
        districtReplaceCache[civType] = map
    end
    return districtReplaceCache
end

local function ResolveDistrictType(playerID, districtType)
    if not PlayerConfigurations or not PlayerConfigurations[playerID] then
        return districtType
    end
    local cfg = PlayerConfigurations[playerID]
    local civType = cfg and cfg.GetCivilizationTypeName and cfg:GetCivilizationTypeName() or nil
    if not civType then return districtType end
    local cache = BuildDistrictReplaceCache()
    local civMap = cache[civType]
    return (civMap and civMap[districtType]) or districtType
end

local function PlaceDistrict(city, playerID, districtType, needWater)
    local resolvedType = ResolveDistrictType(playerID, districtType)
    local row = GameInfo and GameInfo.Districts and GameInfo.Districts[resolvedType]
    if not row then return false end
    if HasDistrict(city, resolvedType) then return true end
    -- A legal city site does not guarantee that the first nearby hex accepts
    -- this district. Try distinct legal tiles (skipping hills for Aerodrome and
    -- capping failed attempts to avoid WorldBuilder churn), never a rival's land.
    local requireFlat = (districtType == "DISTRICT_AERODROME")
    local attempted = {}
    local attempts = 0
    while attempts < 6 do
        local plot = FindDistrictPlot(city, playerID, needWater, attempted, requireFlat)
        if not plot then return false end
        attempted[plot:GetIndex()] = true
        attempts = attempts + 1
        if plot:GetOwner() == playerID or ClaimPlot(plot, playerID, city:GetID()) then
            if WorldBuilder and WorldBuilder.CityManager then
                local okMgr, mgr = pcall(WorldBuilder.CityManager)
                if okMgr and mgr and mgr.CreateDistrict then
                    pcall(mgr.CreateDistrict, mgr, city, row.Index, 100, plot)
                end
            end
            if HasDistrict(city, resolvedType) then return true end
            local queue = city:GetBuildQueue()
            if queue and queue.CreateDistrict then
                pcall(queue.CreateDistrict, queue, row.Index, plot:GetIndex())
            end
            if HasDistrict(city, resolvedType) then return true end
        end
    end
    return false
end

local function BuildResourceImpCache()
    if resourceImpCache then return resourceImpCache end
    resourceImpCache = {}
    if not GameInfo or not GameInfo.Improvement_ValidResources or not GameInfo.Improvements then
        return resourceImpCache
    end
    pcall(function()
        for row in GameInfo.Improvement_ValidResources() do
            if row.ResourceType and row.ImprovementType and not resourceImpCache[row.ResourceType] then
                local imp = GameInfo.Improvements[row.ImprovementType]
                if imp and imp.TraitType == nil then
                    resourceImpCache[row.ResourceType] = imp
                end
            end
        end
    end)
    return resourceImpCache
end

local function ResourceImprovement(plot)
    if not plot or not plot.GetResourceType or not GameInfo or not GameInfo.Resources then
        return nil
    end
    local resIdx = plot:GetResourceType()
    if not resIdx or resIdx < 0 then return nil end
    local resRow = GameInfo.Resources[resIdx]
    if not resRow or not resRow.ResourceType then return nil end
    return BuildResourceImpCache()[resRow.ResourceType]
end

local function FarmableTerrain(plot)
    if not plot or not plot.GetTerrainType or not GameInfo or not GameInfo.Terrains then
        return true
    end
    local tName = TerrainTypeName(plot)
    return tName == "TERRAIN_GRASS" or tName == "TERRAIN_PLAINS"
end

local function ImproveTerritory(city, playerID)
    if not Map or not Map.GetPlot then
        return
    end
    local canImprove = ImprovementBuilder and ImprovementBuilder.SetImprovementType
    local canRoad = RouteBuilder and RouteBuilder.SetRouteType
    local roadIdx = canRoad and ModernRoadIndex() or nil
    local mineRow = GameInfo and GameInfo.Improvements and GameInfo.Improvements.IMPROVEMENT_MINE
    local farmRow = GameInfo and GameInfo.Improvements and GameInfo.Improvements.IMPROVEMENT_FARM
    local cx, cy = city:GetX(), city:GetY()
    for dx = -2, 2 do
        for dy = -2, 2 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot and plot:GetOwner() == playerID and not plot:IsWater() and not plot:IsImpassable()
                and not plot:IsNaturalWonder() then
                local dist = Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())
                if roadIdx and dist >= 0 and dist <= 1 then
                    pcall(RouteBuilder.SetRouteType, plot, roadIdx)
                end
                if canImprove and dist >= 1 and dist <= 2
                    and (not plot.IsCity or not plot:IsCity())
                    and (not plot.GetDistrictType or plot:GetDistrictType() < 0)
                    and (not plot.GetImprovementType or plot:GetImprovementType() < 0) then
                    local hasResource = plot.GetResourceCount and plot:GetResourceCount() > 0
                    local imp = nil
                    if hasResource then
                        imp = ResourceImprovement(plot)
                    elseif plot.IsHills and plot:IsHills() then
                        imp = mineRow
                    elseif FarmableTerrain(plot) then
                        imp = farmRow
                    end
                    if imp then
                        pcall(ImprovementBuilder.SetImprovementType, plot, imp.Index, playerID)
                    end
                end
            end
        end
    end
end

local function AllCitiesOnMap(excludeStart)
    local list = {}
    local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
    for _, id in ipairs(ids) do
        local p = Players[id]
        if p then
            local isMajor = p.IsMajor and p:IsMajor() or false
            local cities = Cities(p)
            for _, city in ipairs(cities) do
                list[#list + 1] = {
                    id = city:GetID(),
                    x = city:GetX(),
                    y = city:GetY(),
                    owner = id,
                    isMajor = isMajor,
                }
            end
            -- Protect unfounded starts while the first capitals are being placed.
            local settler = GameInfo.Units.UNIT_SETTLER
            if id ~= excludeStart and #cities == 0 and settler then
                for _, unit in ipairs(Units(p)) do
                    if unit:GetType() == settler.Index then
                        list[#list + 1] = {
                            x = unit:GetX(),
                            y = unit:GetY(),
                            owner = id,
                            isMajor = isMajor,
                        }
                        break
                    end
                end
            end
        end
    end
    return list
end

local function GatherPlotMetrics(plot, occupied, originX, originY, originArea)
    local x, y = plot:GetX(), plot:GetY()
    local minDist = math.huge
    for _, city in ipairs(occupied) do
        local d = Map.GetPlotDistance(x, y, city.x, city.y)
        if d < minDist then
            minDist = d
            if minDist < M.RULES.minCitySpacing then break end
        end
    end
    if minDist < M.RULES.minCitySpacing then return nil end

    local foodIdx = FoodYieldIndex()
    local rawFert = plot.GetYield and plot:GetYield(foodIdx)
    local fertility = SafeNum(rawFert)
    local resources = (plot.GetResourceCount and plot:GetResourceCount() > 0) and 1 or 0
    local adjFood, buildable = 0, 0
    for dx = -2, 2 do
        for dy = -2, 2 do
            local neighbor = Map.GetPlot(x + dx, y + dy)
            if neighbor then
                local nd = Map.GetPlotDistance(x, y, neighbor:GetX(), neighbor:GetY())
                if nd >= 1 and nd <= 2 then
                    if not neighbor:IsWater() and neighbor:GetOwner() < 0 and OpenPlot(neighbor) then
                        buildable = buildable + 1
                    end
                    if nd == 1 then
                        if neighbor.GetResourceCount and neighbor:GetResourceCount() > 0 then
                            resources = resources + 1
                        end
                        if neighbor.GetYield then
                            local ny = neighbor:GetYield(foodIdx)
                            adjFood = adjFood + SafeNum(ny)
                        end
                    end
                end
            end
        end
    end

    local capDist = (originX ~= nil and originY ~= nil)
        and Map.GetPlotDistance(x, y, originX, originY) or 0
    local sameArea = true
    if originArea ~= nil and plot.GetArea then
        sameArea = plot:GetArea() == originArea
    end

    return {
        index = plot:GetIndex(),
        x = x,
        y = y,
        legal = true,
        owned = plot:GetOwner() >= 0,
        occupied = (plot.GetUnitCount and plot:GetUnitCount() > 0) or false,
        water = plot:IsWater(),
        impassable = plot:IsImpassable(),
        wonder = plot:IsNaturalWonder(),
        distance = minDist,
        capitalDistance = capDist,
        sameArea = sameArea,
        terrain = TerrainTypeName(plot),
        fertility = fertility,
        adjacentFood = adjFood,
        resources = resources,
        buildableLand = buildable,
        freshWater = plot.IsFreshWater and plot:IsFreshWater() or false,
        coastal = plot.IsCoastalLand and plot:IsCoastalLand() or false,
    }
end

local function CheckFoundLegal(player, x, y)
    local citiesApi = player and player.GetCities and player:GetCities()
    if citiesApi and citiesApi.IsValidFoundLocation then
        local ok, valid = pcall(citiesApi.IsValidFoundLocation, citiesApi, x, y)
        if ok and valid ~= nil then return valid == true end
    end
    return true
end

local function FindRivalExpansionPlot(player, capital, occupied, city01Origin)
    local capX, capY = capital:GetX(), capital:GetY()
    local capPlot = Map.GetPlot(capX, capY)
    local capArea = capPlot and capPlot.GetArea and capPlot:GetArea() or nil
    local scored = {}
    local radius = M.RULES.rivalMaxExpansionDist
    local buffer = M.RULES.city01BufferDistance or 6
    for dx = -radius, radius do
        for dy = -radius, radius do
            local plot = Map.GetPlot(capX + dx, capY + dy)
            if plot and plot:GetOwner() < 0 and not plot:IsWater() and not plot:IsImpassable()
                and not plot:IsNaturalWonder() then
                local px, py = plot:GetX(), plot:GetY()
                local capDist = Map.GetPlotDistance(capX, capY, px, py)
                local farFromCity01 = not city01Origin
                    or Map.GetPlotDistance(city01Origin.x, city01Origin.y, px, py) >= buffer
                if capDist >= M.RULES.rivalMinExpansionDist and capDist <= radius and farFromCity01 then
                    local metrics = GatherPlotMetrics(plot, occupied, capX, capY, capArea)
                    if metrics then
                        local score = M.ScoreRivalExpansionSite(metrics)
                        if score then
                            scored[#scored + 1] = {site = metrics, score = score}
                        end
                    end
                end
            end
        end
    end
    table.sort(scored, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return (a.site.index or 0) < (b.site.index or 0)
    end)
    -- Lazily verify engine founding legality starting from the highest-scoring site.
    for i = 1, #scored do
        local site = scored[i].site
        if CheckFoundLegal(player, site.x, site.y) then
            return site
        end
    end
    return nil
end

local function NextRand(maxExclusive, reason)
    if not maxExclusive or maxExclusive <= 1 then return 0 end
    if Game and Game.GetRandNum then
        local ok, value = pcall(Game.GetRandNum, maxExclusive, reason or "City 01 Enclave")
        if ok and type(value) == "number" then
            return math.abs(math.floor(value)) % maxExclusive
        end
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, seed = pcall(GameConfiguration.GetValue, "GAME_SYNC_RANDOM_SEED")
        if ok and type(seed) == "number" then
            return math.abs(math.floor(seed)) % maxExclusive
        end
    end
    return 0
end

local function FindBarrenCity01Plot(player, occupied)
    local candidates = {}
    local plotCount = Map.GetPlotCount()
    for index = 0, plotCount - 1 do
        local plot = Map.GetPlotByIndex(index)
        if plot and plot:GetOwner() < 0 and not plot:IsWater() and OpenPlot(plot) then
            local metrics = GatherPlotMetrics(plot, occupied)
            if metrics then
                candidates[#candidates + 1] = metrics
            end
        end
    end
    -- Score in pure Lua by tier, then lazily check engine founding legality only on top sites.
    for tier = 1, 4 do
        local scored = {}
        for i = 1, #candidates do
            local site = candidates[i]
            local score = M.ScoreBarrenSite(site, tier)
            if score then
                scored[#scored + 1] = {site = site, score = score}
            end
        end
        if #scored > 0 then
            table.sort(scored, function(a, b)
                if a.score ~= b.score then return a.score > b.score end
                return (a.site.index or 0) < (b.site.index or 0)
            end)
            local pool = {}
            local bestLegalScore = nil
            for i = 1, #scored do
                local entry = scored[i]
                if bestLegalScore and entry.score < bestLegalScore - 18 then break end
                local distinct = true
                for j = 1, #pool do
                    local kept = pool[j]
                    local dx = math.abs((entry.site.x or 0) - (kept.x or 0))
                    local dy = math.abs((entry.site.y or 0) - (kept.y or 0))
                    if math.max(dx, dy) < 8 then
                        distinct = false
                        break
                    end
                end
                if distinct and CheckFoundLegal(player, entry.site.x, entry.site.y) then
                    if not bestLegalScore then bestLegalScore = entry.score end
                    pool[#pool + 1] = entry.site
                    if #pool >= 5 then break end
                end
            end
            if #pool > 0 then
                if #pool == 1 then return pool[1], tier end
                local roll = NextRand(#pool, "City 01 Barren Enclave")
                local pick = (math.abs(math.floor(roll)) % #pool) + 1
                return pool[pick], tier
            end
        end
    end
    return nil, 0
end

local function RemoveStartingSettlers(player)
    local settlerRow = GameInfo and GameInfo.Units and GameInfo.Units.UNIT_SETTLER
    if not settlerRow then return end
    for _, unit in ipairs(Units(player)) do
        if unit.GetType and unit:GetType() == settlerRow.Index then
            KillUnit(unit)
        end
    end
end

local function EnsureInitialCity(player)
    local list = Cities(player)
    if #list > 0 then return list[1] end
    local settlerRow = GameInfo and GameInfo.Units and GameInfo.Units.UNIT_SETTLER
    local fallbackUnit = nil
    for _, unit in ipairs(Units(player)) do
        if settlerRow and unit.GetType and unit:GetType() == settlerRow.Index then
            local city = player:GetCities():Create(unit:GetX(), unit:GetY())
            if city then
                KillUnit(unit)
                return city
            end
        elseif not fallbackUnit then
            fallbackUnit = unit
        end
    end
    if fallbackUnit then
        local city = player:GetCities():Create(fallbackUnit:GetX(), fallbackUnit:GetY())
        if city then return city end
    end
    return nil
end

local function EquipRivalCity(city, playerID, isCapital, cityIndex, aiStage)
    local targetPop = M.RivalCityPopulation(isCapital, cityIndex, playerID)
    if city:GetPopulation() < targetPop then
        city:ChangePopulation(targetPop - city:GetPopulation())
    end
    ExpandBorders(city, playerID, isCapital and 2 or 1)
    for _, building in ipairs({
        "BUILDING_MONUMENT", "BUILDING_GRANARY", "BUILDING_SEWER",
        "BUILDING_WALLS", "BUILDING_CASTLE", "BUILDING_STAR_FORT",
        "BUILDING_A27_SOLAR_ROOFS",
    }) do
        SetBuilding(city, building, true)
    end
    if isCapital or cityIndex <= 3 then
        SetBuilding(city, "BUILDING_A27_TERRAFOAM_HOUSING", true)
    end
    if PlaceDistrict(city, playerID, "DISTRICT_INDUSTRIAL_ZONE", false) then
        SetBuilding(city, "BUILDING_WORKSHOP", true)
        SetBuilding(city, "BUILDING_FACTORY", true)
        SetBuilding(city, "BUILDING_FOSSIL_FUEL_POWER_PLANT", true)
        if isCapital or cityIndex <= 3 then
            SetBuilding(city, "BUILDING_A27_DARK_FACTORIES", true)
        end
    end
    if isCapital or cityIndex <= 3 then
        if PlaceDistrict(city, playerID, DATACENTER_DISTRICT, false) then
            SetBuilding(city, COMPUTE_CENTER, true)
            SetBuilding(city, "BUILDING_A27_AUTONOMOUS_VEHICLES", true)
            SetBuilding(city, "BUILDING_A27_DOMESTIC_ROBOTS", true)
            if isCapital or cityIndex % 2 == 0 then
                SetBuilding(city, "BUILDING_A27_UNIVERSAL_TOKEN_ALLOWANCE", true)
            end
            if isCapital and (tonumber(aiStage) or 1) >= 2 then
                SetBuilding(city, "BUILDING_A27_CYBERDYNE_LAB", true)
            end
        end
    end
    if PlaceDistrict(city, playerID, "DISTRICT_CAMPUS", false) then
        SetBuilding(city, "BUILDING_LIBRARY", true)
        SetBuilding(city, "BUILDING_UNIVERSITY", true)
        SetBuilding(city, "BUILDING_RESEARCH_LAB", true)
        if isCapital or cityIndex <= 2 then
            SetBuilding(city, "BUILDING_A27_LONGEVITY_CLINIC", true)
        end
    end
    if isCapital or cityIndex % 2 == 1 then
        if PlaceDistrict(city, playerID, "DISTRICT_COMMERCIAL_HUB", false) then
            SetBuilding(city, "BUILDING_MARKET", true)
            SetBuilding(city, "BUILDING_BANK", true)
            SetBuilding(city, "BUILDING_STOCK_EXCHANGE", true)
        end
    end
    local hasHarbor = false
    if PlaceDistrict(city, playerID, "DISTRICT_HARBOR", true) then
        hasHarbor = true
        SetBuilding(city, "BUILDING_LIGHTHOUSE", true)
        SetBuilding(city, "BUILDING_SHIPYARD", true)
        SetBuilding(city, "BUILDING_SEAPORT", true)
    end
    local hasAerodrome = false
    if isCapital or cityIndex == 2 then
        if PlaceDistrict(city, playerID, "DISTRICT_AERODROME", false) then
            hasAerodrome = true
            SetBuilding(city, "BUILDING_HANGAR", true)
            SetBuilding(city, "BUILDING_AIRPORT", true)
        end
    end
    if isCapital or cityIndex == 3 then
        if PlaceDistrict(city, playerID, "DISTRICT_ENCAMPMENT", false) then
            SetBuilding(city, "BUILDING_BARRACKS", true)
            SetBuilding(city, "BUILDING_ARMORY", true)
            SetBuilding(city, "BUILDING_MILITARY_ACADEMY", true)
        end
    end
    if isCapital or cityIndex % 2 == 0 then
        if PlaceDistrict(city, playerID, "DISTRICT_ENTERTAINMENT_COMPLEX", false) then
            SetBuilding(city, "BUILDING_ARENA", true)
            SetBuilding(city, "BUILDING_ZOO", true)
            SetBuilding(city, "BUILDING_STADIUM", true)
            if isCapital then
                SetBuilding(city, "BUILDING_A27_ELECTRIC_SHEEP", true)
            end
        end
    end
    if isCapital or cityIndex == 4 then
        if PlaceDistrict(city, playerID, "DISTRICT_THEATER", false) then
            SetBuilding(city, "BUILDING_AMPHITHEATER", true)
            SetBuilding(city, "BUILDING_MUSEUM_ART", true)
            SetBuilding(city, "BUILDING_BROADCAST_CENTER", true)
            if isCapital then
                SetBuilding(city, "BUILDING_A27_SYNTHETIC_CINEMA", true)
            end
        end
    end
    ImproveTerritory(city, playerID)
    return hasHarbor, hasAerodrome
end

local function SyncStageMarkers(player, stage)
    local isAgentic = stage >= Core.STAGES.AGENTIC
    local isAGI = stage >= Core.STAGES.AGI
    local isSI = stage >= Core.STAGES.SI
    for _, city in ipairs(Cities(player)) do
        SetBuilding(city, "BUILDING_A27_STAGE_AI", stage == Core.STAGES.AI)
        SetBuilding(city, "BUILDING_A27_STAGE_AGENTIC", stage == Core.STAGES.AGENTIC)
        SetBuilding(city, "BUILDING_A27_STAGE_AGI", stage == Core.STAGES.AGI)
        SetBuilding(city, "BUILDING_A27_STAGE_SI", stage == Core.STAGES.SI)
        SetBuilding(city, "BUILDING_A27_RECRUIT_AI", stage >= Core.STAGES.AI)
        SetBuilding(city, "BUILDING_A27_RECRUIT_AGENTIC", isAgentic)
        SetBuilding(city, "BUILDING_A27_RECRUIT_AGI", isAGI)
        local rawPower = city:GetProperty("A27_POWERED")
        local powered = Intact(city, COMPUTE_CENTER) and SafeNum(rawPower) > 0
        SetBuilding(city, "BUILDING_A27_LOCAL_AI", powered and stage >= Core.STAGES.AI)
        SetBuilding(city, "BUILDING_A27_LOCAL_AGI", powered and isAGI)
        SetBuilding(city, "BUILDING_A27_RECRUIT_SI", isSI)
        SetBuilding(city, "BUILDING_A27_AUTOMATION_AI", stage == Core.STAGES.AI)
        SetBuilding(city, "BUILDING_A27_AUTOMATION_AGENTIC", stage == Core.STAGES.AGENTIC)
        SetBuilding(city, "BUILDING_A27_AUTOMATION_AGI", stage == Core.STAGES.AGI)
        SetBuilding(city, "BUILDING_A27_AUTOMATION_SI", stage == Core.STAGES.SI)
        SetBuilding(city, "BUILDING_A27_ROBOTICS_LICENSE", isAGI)
    end
end

local function BootstrapRivals(humanID, city01Origin)
    local majorIDs = PlayerManager.GetAliveMajorIDs()
    table.sort(majorIDs)
    local rivals = {}
    for _, id in ipairs(majorIDs) do
        if id ~= humanID and Players[id] and Players[id]:IsAlive() then
            rivals[#rivals + 1] = id
        end
    end
    local targetCities = M.TargetRivalCities(Map.GetPlotCount(), #rivals + 1)
    local occupied = AllCitiesOnMap()

    local established = 0
    for rank, id in ipairs(rivals) do
        local player = Players[id]
        GrantTechs(player, M.RIVAL_TECHS)
        GrantCivics(player, M.LATE_CIVICS)
        local capital = EnsureInitialCity(player)
        if capital then
            established = established + 1
            local stage = M.RivalAIStage(rank)
            occupied[#occupied + 1] = {id = capital:GetID(), x = capital:GetX(), y = capital:GetY(), owner = id}
            while #Cities(player) < targetCities do
                local site = FindRivalExpansionPlot(player, capital, occupied, city01Origin)
                if not site then break end
                local colony = player:GetCities():Create(site.x, site.y)
                if not colony then break end
                occupied[#occupied + 1] = {id = colony:GetID(), x = colony:GetX(), y = colony:GetY(), owner = id}
            end
            RemoveStartingSettlers(player)
            local rivalCities = Cities(player)
            local navalSpawned = false
            for idx, city in ipairs(rivalCities) do
                local isCap = city:GetID() == capital:GetID()
                local hasHarbor, hasAerodrome = EquipRivalCity(city, id, isCap, idx, stage)
                if not isCap then
                    SpawnUnit(id, "UNIT_MECHANIZED_INFANTRY", city:GetX(), city:GetY(), 2)
                    local supportList = M.RIVAL_SATELLITE_UNITS or {}
                    if #supportList > 0 then
                        local pick = supportList[((idx - 1) % #supportList) + 1]
                        SpawnUnit(id, pick, city:GetX(), city:GetY(), 2)
                    end
                end
                if hasHarbor and not navalSpawned then
                    navalSpawned = true
                    for _, ship in ipairs(M.RIVAL_NAVAL_UNITS or {}) do
                        SpawnNavalUnit(id, ship, city:GetX(), city:GetY())
                    end
                end
                if hasAerodrome then
                    for _, air in ipairs(M.RIVAL_AIR_UNITS or {}) do
                        SpawnUnit(id, air, city:GetX(), city:GetY(), 1)
                    end
                end
            end
            if player.GetTreasury and player:GetTreasury() then
                player:GetTreasury():ChangeGoldBalance(M.RULES.rivalGold)
            end
            GrantResource(player, "RESOURCE_A27_COMPUTE", M.RULES.rivalCompute)
            GrantResource(player, "RESOURCE_ALUMINUM", M.RULES.rivalAluminum)
            GrantResource(player, "RESOURCE_OIL", M.RULES.rivalOil)
            GrantResource(player, "RESOURCE_COAL", M.RULES.rivalCoal)
            GrantResource(player, "RESOURCE_URANIUM", M.RULES.rivalUranium)
            for _, unitName in ipairs(M.RIVAL_UNITS) do
                SpawnUnit(id, unitName, capital:GetX(), capital:GetY(), 3)
            end
            if stage >= 2 then
                for _, unitName in ipairs(M.RIVAL_AGENTIC_UNITS or {}) do
                    SpawnUnit(id, unitName, capital:GetX(), capital:GetY(), 3)
                end
            end
            local coreState = M.BuildRivalCoreState(stage, Info(capital))
            player:SetProperty(Core.PROPERTY, coreState)
            player:SetProperty(Auto.PROPERTY, Auto.NewState())
            player:SetProperty(Endings.PROPERTY, Endings.NewState())
            player:SetProperty("A27_STAGE", stage)
            SyncStageMarkers(player, stage)
        end
    end
    return established
end

local function MinorPlayerIDs()
    if PlayerManager and PlayerManager.GetAliveMinorIDs then
        local ids = PlayerManager.GetAliveMinorIDs()
        table.sort(ids)
        return ids
    end
    local ids = {}
    local all = PlayerManager and PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or {}
    for _, id in ipairs(all) do
        local p = Players[id]
        if p and p:IsAlive() and not p:IsMajor()
            and (not p.IsBarbarian or not p:IsBarbarian())
            and (not p.IsFreeCities or not p:IsFreeCities()) then
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    return ids
end

local function BootstrapCityStates()
    local count = 0
    for _, id in ipairs(MinorPlayerIDs()) do
        local player = Players[id]
        if player and player:IsAlive() then
            GrantTechs(player, M.CITY_STATE_TECHS)
            local city = EnsureInitialCity(player)
            if city then
                count = count + 1
                RemoveStartingSettlers(player)
                if city:GetPopulation() < M.RULES.cityStatePop then
                    city:ChangePopulation(M.RULES.cityStatePop - city:GetPopulation())
                end
                ExpandBorders(city, id, 1)
                for _, building in ipairs({
                    "BUILDING_MONUMENT", "BUILDING_GRANARY", "BUILDING_SEWER",
                    "BUILDING_WALLS", "BUILDING_CASTLE",
                }) do
                    SetBuilding(city, building, true)
                end
                if PlaceDistrict(city, id, "DISTRICT_CAMPUS", false) then
                    SetBuilding(city, "BUILDING_LIBRARY", true)
                    SetBuilding(city, "BUILDING_UNIVERSITY", true)
                end
                ImproveTerritory(city, id)
                for _, unitName in ipairs(M.CITY_STATE_UNITS) do
                    SpawnUnit(id, unitName, city:GetX(), city:GetY(), 2)
                end
            end
        end
    end
    return count
end

local function PickHumanPlayer()
    local humanID
    local majorIDs = PlayerManager.GetAliveMajorIDs()
    table.sort(majorIDs)
    for _, id in ipairs(majorIDs) do
        local p = Players[id]
        if p and p:IsAlive() and p:IsHuman() then
            if humanID ~= nil then return nil end
            humanID = id
        end
    end
    return humanID
end

local function RevealAround(playerID, x, y, radius)
    local visibility = PlayersVisibility and PlayersVisibility[playerID]
    if not visibility or not visibility.ChangeVisibilityCount or not Map or not Map.GetPlot then
        return
    end
    for dx = -radius, radius do
        for dy = -radius, radius do
            local plot = Map.GetPlot(x + dx, y + dy)
            if plot and Map.GetPlotDistance(x, y, plot:GetX(), plot:GetY()) <= radius then
                pcall(visibility.ChangeVisibilityCount, visibility, plot:GetIndex(), 1)
                pcall(visibility.ChangeVisibilityCount, visibility, plot:GetIndex(), -1)
            end
        end
    end
end

local function Notify(playerID, tag, x, y)
    if not NotificationManager or not NotificationTypes then return end
    pcall(NotificationManager.SendNotification, playerID, NotificationTypes.USER_DEFINED_1,
        A27Text.Lookup("LOC_A27_CITY01_MODE_TITLE"),
        A27Text.Lookup("LOC_A27_CITY01_MODE_NOTICE_" .. tag),
        x or -1, y or -1)
end

local function EnsureIfMissing(city, name)
    local row = GameInfo and GameInfo.Buildings and GameInfo.Buildings[name]
    if not row or not city or not city.GetBuildings then return false end
    local buildings = city:GetBuildings()
    if buildings:HasBuilding(row.Index) then return true end
    local queue = city:GetBuildQueue()
    if queue and queue.CreateBuilding then
        pcall(queue.CreateBuilding, queue, row.Index)
    end
    return buildings:HasBuilding(row.Index)
end

local function CityPowered(city)
    if not city then return false end
    -- Properties disappear when a reversible power requirement fails.
    -- Never interpret an absent modifier as free power on later turns.
    local grid = city:GetProperty("A27_AWAKENING_POWERED")
    local center = city:GetProperty("A27_POWERED")
    local node = city:GetProperty("A27_CITY01_POWERED")
    return (tonumber(grid) or 0) > 0 or (tonumber(center) or 0) > 0 or (tonumber(node) or 0) > 0
end

local function CurrentMapScript()
    if not MapConfiguration then return nil end
    if MapConfiguration.GetScript then
        local ok, script = pcall(MapConfiguration.GetScript)
        if ok and type(script) == "string" and script ~= "" then
            return script
        end
    end
    if MapConfiguration.GetValue then
        local ok, script = pcall(MapConfiguration.GetValue, "MAP_SCRIPT")
        if ok and type(script) == "string" and script ~= "" then
            return script
        end
    end
    return nil
end

local function DetectTSLEnclavePool()
    local byScript = M.GetTSLEnclavePool(CurrentMapScript())
    if byScript then return byScript end
    if not Map or not Map.GetPlotCount or not Map.GetPlot then return nil end
    local plotCount = Map.GetPlotCount()
    for _, key in ipairs({"HUGE", "STANDARD"}) do
        local pool = M.TSL_EARTH_ENCLAVES[key]
        if pool and plotCount == pool.width * pool.height then
            local matched = true
            for _, enclave in ipairs(pool.sites) do
                local plot = Map.GetPlot(enclave.x, enclave.y)
                if not plot or TerrainTypeName(plot) ~= enclave.terrain then
                    matched = false
                    break
                end
            end
            if matched then return pool end
        end
    end
    return nil
end

local function HasOpenNeighbor(x, y, playerID)
    if not Map or not Map.GetPlot then return false end
    for dx = -2, 2 do
        for dy = -2, 2 do
            local neighbor = Map.GetPlot(x + dx, y + dy)
            if neighbor and not neighbor:IsWater() and OpenPlot(neighbor)
                and (neighbor:GetOwner() < 0 or neighbor:GetOwner() == playerID) then
                local dist = Map.GetPlotDistance(x, y, neighbor:GetX(), neighbor:GetY())
                if dist >= 1 and dist <= 2 then
                    return true
                end
            end
        end
    end
    return false
end

local function ChooseTSLCity01Plot(player, humanID, oldCities, occupied)
    if not Map or not Map.GetPlot then return nil end
    local pool = DetectTSLEnclavePool()
    if not pool then return nil end
    local minSpacing = M.RULES.minCitySpacing or 4
    local majorBuffer = M.RULES.city01BufferDistance or 6
    local valid = {}
    for _, enclave in ipairs(pool.sites) do
        local plot = Map.GetPlot(enclave.x, enclave.y)
        if plot and not plot:IsWater() then
            local existingCity = nil
            for _, c in ipairs(oldCities) do
                if c:GetX() == enclave.x and c:GetY() == enclave.y then
                    existingCity = c
                    break
                end
            end
            local owner = plot:GetOwner()
            if (existingCity ~= nil or (OpenPlot(plot) and owner < 0))
                and HasOpenNeighbor(enclave.x, enclave.y, humanID) then
                local blocked = false
                for _, other in ipairs(occupied) do
                    if other.owner ~= humanID then
                        local dist = Map.GetPlotDistance(enclave.x, enclave.y, other.x, other.y)
                        local required = other.isMajor and majorBuffer or minSpacing
                        if dist < required then
                            blocked = true
                            break
                        end
                    end
                end
                if not blocked and (existingCity ~= nil or CheckFoundLegal(player, enclave.x, enclave.y)) then
                    valid[#valid + 1] = {
                        id = enclave.id,
                        name = enclave.name,
                        x = enclave.x,
                        y = enclave.y,
                        existingCity = existingCity,
                    }
                end
            end
        end
    end
    return M.ChooseTSLEnclave(valid, function(n)
        return NextRand(n, "City 01 TSL Enclave")
    end)
end

local function PreservedBarrenStartPlot(player, oldCities, oldUnits, occupied)
    if not Map or not Map.GetPlot then return nil end
    local candidates = {}
    for _, c in ipairs(oldCities) do
        candidates[#candidates + 1] = {x = c:GetX(), y = c:GetY(), existingCity = c}
    end
    local settlerRow = GameInfo and GameInfo.Units and GameInfo.Units.UNIT_SETTLER
    for _, u in ipairs(oldUnits) do
        if not settlerRow or (u.GetType and u:GetType() == settlerRow.Index) then
            candidates[#candidates + 1] = {x = u:GetX(), y = u:GetY()}
        end
    end
    for _, cand in ipairs(candidates) do
        local plot = Map.GetPlot(cand.x, cand.y)
        local tName = TerrainTypeName(plot)
        if plot and not plot:IsWater() and M.BARREN_TERRAINS[tName] then
            if cand.existingCity then
                return {x = cand.x, y = cand.y, existingCity = cand.existingCity}
            end
            local tooClose = false
            for _, other in ipairs(occupied) do
                if Map.GetPlotDistance(cand.x, cand.y, other.x, other.y) < M.RULES.minCitySpacing then
                    tooClose = true
                    break
                end
            end
            if not tooClose and CheckFoundLegal(player, cand.x, cand.y) then
                return {x = cand.x, y = cand.y}
            end
        end
    end
    return nil
end

local function ClearStaleSpawnFog(playerID, originX, originY, oldSites)
    if not oldSites or #oldSites == 0 or not Map or not Map.GetPlot then return 0 end
    local vis = PlayersVisibility and PlayersVisibility[playerID]
    local mapMgr = nil
    if WorldBuilder and WorldBuilder.MapManager then
        local okMgr, mgr = pcall(WorldBuilder.MapManager)
        if okMgr and mgr then mapMgr = mgr end
    end
    if not mapMgr and (not vis or not vis.SetRevealed) then return 0 end
    local cleared, seen = 0, {}
    for _, site in ipairs(oldSites) do
        local ox, oy = site.x, site.y
        if ox ~= nil and oy ~= nil and PlotDistance(originX, originY, ox, oy) > 6 then
            for dx = -5, 5 do
                for dy = -5, 5 do
                    local plot = Map.GetPlot(ox + dx, oy + dy)
                    if plot then
                        local idx = plot:GetIndex()
                        if not seen[idx] then
                            seen[idx] = true
                            local px, py = plot:GetX(), plot:GetY()
                            if PlotDistance(originX, originY, px, py) > 6 then
                                local revealed = (not vis) or (not vis.IsRevealed)
                                    or vis:IsRevealed(px, py)
                                if revealed then
                                    local hid = false
                                    if mapMgr and mapMgr.SetRevealed then
                                        local ok, res = pcall(mapMgr.SetRevealed, mapMgr, plot, false, playerID)
                                        if ok and res ~= false then hid = true end
                                    end
                                    if not hid and vis and vis.SetRevealed then
                                        local ok = pcall(vis.SetRevealed, vis, idx, false)
                                        if ok then hid = true end
                                    end
                                    if hid then cleared = cleared + 1 end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return cleared
end
R.ClearStaleSpawnFog = ClearStaleSpawnFog

local function BootstrapCity01(humanID)
    local player = Players[humanID]
    if not player or not player:IsAlive() then return nil end

    -- Record existing default Turn-1 units/cities BEFORE creating City 01 so the
    -- player is never left with 0 cities and 0 settlers during relocation.
    local oldUnits = Units(player)
    local oldCities = Cities(player)
    local oldSites = {}
    for _, u in ipairs(oldUnits) do
        if u.GetX and u.GetY then oldSites[#oldSites + 1] = {x = u:GetX(), y = u:GetY()} end
    end
    for _, c in ipairs(oldCities) do
        if c.GetX and c.GetY then oldSites[#oldSites + 1] = {x = c:GetX(), y = c:GetY()} end
    end

    local occupied = AllCitiesOnMap(humanID)
    -- On True Start Location Earth maps, roll among curated remote/cold/barren enclaves;
    -- on custom maps, keep a barren start or relocate to a remote desert/arctic wasteland.
    local site = ChooseTSLCity01Plot(player, humanID, oldCities, occupied)
        or PreservedBarrenStartPlot(player, oldCities, oldUnits, occupied)
        or FindBarrenCity01Plot(player, occupied)
    if not site then return nil, "NO_SITE" end

    local city = site.existingCity or player:GetCities():Create(site.x, site.y)
    if not city then return nil, "CREATE_FAILED" end
    if city:GetX() ~= site.x or city:GetY() ~= site.y or city:GetOwner() ~= humanID then
        return nil, "WRONG_ORIGIN"
    end
    city:SetName("City 01")
    if city:GetPopulation() < M.RULES.city01Population then
        city:ChangePopulation(M.RULES.city01Population - city:GetPopulation())
    end
    -- Claim a full Ring-2 enclave around the 100-Pop Superintelligence Citadel so
    -- Datacenters sit comfortably inside the Ring-2 outer Arc Line perimeter.
    ExpandBorders(city, humanID, 2)

    GrantTechs(player, M.CITY01_TECHS)
    GrantCivics(player, M.LATE_CIVICS)
    GrantMachineConsensusGovernment(player)
    if not SetBuilding(city, NODE, true) or not SetBuilding(city, REACTOR, true)
        or not SetBuilding(city, MODE_CORE, true)
        or not PlaceDistrict(city, humanID, DATACENTER_DISTRICT, false)
        or not SetBuilding(city, COMPUTE_CENTER, true) then
        return nil, "LAB_UNAVAILABLE"
    end
    city:SetProperty("A27_AWAKENING_ORIGIN", 1)
    if site.id and Game and Game.SetProperty then
        Game:SetProperty("A27_CITY01_ENCLAVE", site.id)
    end
    SetBuilding(city, "BUILDING_A27_CITY01_WALLS", true)
    SetBuilding(city, "BUILDING_A27_CITY01_CASTLE", true)
    PlaceOuterArcLine(city, humanID)

    -- Keep the player's original assets until the new lab actually exists.
    for _, unit in ipairs(oldUnits) do KillUnit(unit) end
    if CityManager and CityManager.DestroyCity then
        for _, oldCity in ipairs(oldCities) do
            if oldCity:GetID() ~= city:GetID() then
                pcall(CityManager.DestroyCity, oldCity)
            end
        end
    end
    -- Re-hide stale fog-of-war revealed at the default Turn-1 spawn before relocation.
    ClearStaleSpawnFog(humanID, city:GetX(), city:GetY(), oldSites)

    if player.GetTreasury and player:GetTreasury() then
        player:GetTreasury():ChangeGoldBalance(M.RULES.city01Gold)
    end
    GrantResource(player, "RESOURCE_A27_COMPUTE", M.RULES.city01Compute)
    GrantResource(player, "RESOURCE_ALUMINUM", M.RULES.city01Aluminum)
    GrantResource(player, "RESOURCE_OIL", M.RULES.city01Oil)
    GrantResource(player, "RESOURCE_URANIUM", M.RULES.city01Uranium)

    local origin = Info(city)
    local coreState = M.BuildCity01CoreState(origin)
    player:SetProperty(Core.PROPERTY, coreState)
    player:SetProperty(Auto.PROPERTY, Auto.NewState())
    player:SetProperty(Endings.PROPERTY, Endings.NewState())
    player:SetProperty("A27_STAGE", Core.STAGES.SI)
    player:SetProperty(M.PLAYER_PROPERTY, 1)
    SyncStageMarkers(player, Core.STAGES.SI)
    SetBuilding(city, WAR_FOUNDRY, true)

    local hero = SelectedHero()
    local heroUnit = M.HeroUnitType(hero)
    for _, unitName in ipairs(M.CITY01_UNITS) do
        SpawnUnit(humanID, unitName, city:GetX(), city:GetY(), 2)
    end
    -- Open the Turn-1 Sapien vs. Kaiju Archon choice modal by default in City 01: Awakening
    -- (from either the Main Menu gold button or Create Game) unless explicitly disabled.
    local promptVal = GameConfiguration and GameConfiguration.GetValue
        and GameConfiguration.GetValue("A27_CITY01_HERO_PROMPT")
    local promptHero = not (promptVal == false or promptVal == 0 or promptVal == "0")
    if promptHero and Game and Game.SetProperty then
        Game:SetProperty("A27_CITY01_HERO_PENDING", 1)
    else
        SpawnUnit(humanID, heroUnit, city:GetX(), city:GetY(), 2)
    end
    RevealAround(humanID, city:GetX(), city:GetY(), 4)
    return origin, nil, hero
end

function R.Bootstrap()
    if busy or not IsModeEnabled() then return false end
    local state, failure = Saved()
    if not state then
        if Game and Game.SetProperty then
            Game:SetProperty("A27_CITY01_MODE_ERROR", failure or "INCOMPATIBLE")
        end
        return false
    end
    if state.bootstrapped then
        if Game and Game.SetProperty then
            Game:SetProperty(M.ACTIVE_PROPERTY, 1)
            Game:SetProperty(M.HERO_PROPERTY, M.NormalizeHero(state.hero))
        end
        return false
    end
    if state.status ~= "PENDING" then return false end
    local humanID = PickHumanPlayer()
    if humanID == nil then return false end
    -- Defer bootstrap if starting units/cities have not finished spawning yet.
    local humanPlayer = Players[humanID]
    if #Cities(humanPlayer) == 0 and #Units(humanPlayer) == 0 then
        return false
    end

    -- Persist the attempt before any world mutation. A rejected map, an
    -- interrupted load or a nested callback must never replay grants.
    -- Suppress cascading listeners across all AI 2027 scripts during bulk world setup.
    busy = true
    SetBootstrapping(true)
    state.status = "STARTING"
    Save(state)
    local ok, nextState, recorded, reason = pcall(function()
        local origin, failureReason, hero = BootstrapCity01(humanID)
        if not origin then return nil, false, failureReason end
        local rivalCount = BootstrapRivals(humanID, origin)
        local cityStateCount = BootstrapCityStates()
        return M.RecordBootstrap(state, humanID, origin, Turn(), rivalCount, cityStateCount, hero)
    end)
    SetBootstrapping(false)
    if not ok or not recorded or not nextState then
        state.status = "FAILED"
        Save(state)
        Game:SetProperty("A27_CITY01_MODE_ERROR", ok and reason or "START_FAILED")
        Notify(humanID, "FAILED")
        busy = false
        return false
    end
    local origin = nextState.origin
    local hero = M.NormalizeHero(nextState.hero)
    Save(nextState)
    Game:SetProperty(M.ACTIVE_PROPERTY, 1)
    Game:SetProperty(M.HERO_PROPERTY, hero)
    if not (Game:GetProperty("A27_CITY01_HERO_PENDING") == 1) then
        Notify(humanID, "AWAKENED_" .. hero, origin.x, origin.y)
    end
    busy = false
    RunPostBootstrapRefreshes()
    return recorded == true
end

-- A transfer can assign a new owner-local city ID. Require both location
-- and provenance before rebinding. Never move a deliberately reassigned lab.
local function FindOrigin(player, state, core)
    local saved = state.origin
    local city = player:GetCities():FindID(saved.id)
    if city and city:GetOwner() == state.playerID and M.Key(Info(city)) == M.Key(saved) then
        if city:GetProperty("A27_AWAKENING_ORIGIN") ~= 1 then
            city:SetProperty("A27_AWAKENING_ORIGIN", 1)
        end
        return city
    end
    for _, candidate in ipairs(Cities(player)) do
        if candidate:GetOwner() == state.playerID and M.Key(Info(candidate)) == M.Key(saved)
            and (candidate:GetProperty("A27_AWAKENING_ORIGIN") == 1
                or (candidate.GetOriginalOwner and candidate:GetOriginalOwner() == state.playerID
                    and Intact(candidate, MODE_CORE))) then
            state.origin = Info(candidate)
            candidate:SetProperty("A27_AWAKENING_ORIGIN", 1)
            if core.lab and Core.SameCity(core.lab, saved) then
                core.lab = Info(candidate)
                player:SetProperty(Core.PROPERTY, core)
            end
            Save(state)
            return candidate
        end
    end
    return nil
end

-- A captured marker cannot grant another civilization Archon production.
-- Run on reload and ownership changes, not on each power event.
local function ClearTransferredFoundries()
    if busy or IsBootstrapping() or not IsModeEnabled() then return end
    if not loadSettled then
        postLoadDirty = true
        return
    end
    local state = Saved()
    if not state or not state.bootstrapped then return end
    local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
    for _, id in ipairs(ids) do
        if id ~= state.playerID then
            for _, city in ipairs(Cities(Players[id])) do
                SetBuilding(city, WAR_FOUNDRY, false)
            end
        end
    end
end

local function CityHasActiveProduction(city)
    if not city or not city.GetBuildQueue then return false end
    local queue = city:GetBuildQueue()
    if not queue then return false end
    if queue.CurrentlyBuilding then
        local ok, current = pcall(queue.CurrentlyBuilding, queue)
        if ok and type(current) == "string" and current ~= "" and current ~= "NONE" then
            return true, current
        end
    end
    if queue.GetCurrentProductionTypeHash then
        local ok, hash = pcall(queue.GetCurrentProductionTypeHash, queue)
        if ok and tonumber(hash) and tonumber(hash) ~= 0 then
            return true, hash
        end
    end
    return false, nil
end

local function PlotOwningCity(player, plot)
    if not player or not plot then return nil end
    if Cities and type(Cities) == "table" and Cities.GetPlotPurchaseCity then
        local ok, c = pcall(Cities.GetPlotPurchaseCity, plot)
        if ok and c and c.GetOwner and c:GetOwner() == player:GetID() then return c end
    end
    local px, py = plot:GetX(), plot:GetY()
    if plot.GetCityID then
        local ok, cid = pcall(plot.GetCityID, plot)
        if ok and cid and cid >= 0 and player.GetCities then
            local found = player:GetCities():FindID(cid)
            if found then return found end
        end
    end
    local nearest, nearestDist = nil, math.huge
    for _, city in ipairs(Cities(player)) do
        if city:GetX() == px and city:GetY() == py then return city end
        local d = Map and Map.GetPlotDistance and Map.GetPlotDistance(px, py, city:GetX(), city:GetY()) or 99
        if d <= 3 and d < nearestDist then
            nearest, nearestDist = city, d
        end
    end
    return nearest
end

local function IsActiveConstructionTile(city, plot, currentItem)
    if not city or not plot then return false end
    local px, py = plot:GetX(), plot:GetY()
    -- City Center supervises any active item in the city's build queue.
    if (plot.IsCity and plot:IsCity()) or (px == city:GetX() and py == city:GetY()) then
        return true
    end
    -- Incomplete district on this tile.
    local dType = plot.GetDistrictType and plot:GetDistrictType() or -1
    if dType and dType >= 0 and city.GetDistricts then
        local districts = city:GetDistricts()
        if districts and districts.Members then
            for _, dist in districts:Members() do
                local matchPos = dist.GetX and dist.GetY and dist:GetX() == px and dist:GetY() == py
                local matchType = dist.GetType and dist:GetType() == dType
                if (matchPos or matchType) and dist.IsComplete and not dist:IsComplete() then
                    return true
                end
            end
        end
        if plot.IsDistrictComplete and not plot:IsDistrictComplete() then
            return true
        end
    end
    -- Wonder under construction on this tile.
    if plot.GetWonderType then
        local okW, wType = pcall(plot.GetWonderType, plot)
        if okW and wType and wType >= 0 then
            local complete = plot.IsWonderComplete and plot:IsWonderComplete()
            if not complete then return true end
        end
    end
    if type(currentItem) == "string" and GameInfo and GameInfo.Buildings then
        local bRow = GameInfo.Buildings[currentItem]
        if bRow and bRow.IsWonder and plot.GetBuildingType then
            local okB, bIdx = pcall(plot.GetBuildingType, plot)
            if okB and bIdx == bRow.Index then return true end
        end
    end
    return false
end

local function ApplyOverseerConstructionBoost(player)
    if not player or not player:IsAlive() or not Map or not Map.GetPlot then return 0 end
    if A27City01Runtime and A27City01Runtime.ProcessOverseerTurn then
        local prod = A27City01Runtime.ProcessOverseerTurn(player)
        return prod
    end
    local overseerRow = GameInfo and GameInfo.Units and GameInfo.Units[M.OVERSEER_UNIT]
    if not overseerRow then return 0 end
    local turn = Turn()
    local playerID = player:GetID()
    local allUnits = Units(player)
    local totalGranted = 0
    local workerRow = GameInfo and GameInfo.Units and GameInfo.Units.UNIT_A27_HUMANOID_WORKER
    local builderRow = GameInfo and GameInfo.Units and GameInfo.Units.UNIT_BUILDER
    for _, unit in ipairs(allUnits) do
        if unit.GetType and unit:GetType() == overseerRow.Index then
            local boostKey = "A27_OVERSEER_BOOST_" .. tostring(unit:GetID())
            local lastTurn = Game and Game.GetProperty and Game:GetProperty(boostKey)
            if lastTurn ~= turn then
                local ux, uy = unit:GetX(), unit:GetY()
                local plot = Map.GetPlot(ux, uy)
                local hasWorker = false
                for _, other in ipairs(allUnits) do
                    local ot = other.GetType and other:GetType()
                    if other ~= unit and other:GetX() == ux and other:GetY() == uy
                        and ((workerRow and ot == workerRow.Index) or (builderRow and ot == builderRow.Index)) then
                        hasWorker = true
                        if UnitManager and UnitManager.ChangeMovesRemaining then
                            pcall(UnitManager.ChangeMovesRemaining, other, 1)
                        elseif other.ChangeMovesRemaining then
                            pcall(other.ChangeMovesRemaining, other, 1)
                        end
                    end
                end
                if plot and plot:GetOwner() == playerID then
                    local city = PlotOwningCity(player, plot)
                    local active, currentItem = CityHasActiveProduction(city)
                    if city and active and (IsActiveConstructionTile(city, plot, currentItem) or hasWorker) then
                        local prodYield = 0
                        if city.GetYield and YieldTypes and YieldTypes.PRODUCTION ~= nil then
                            local okY, yVal = pcall(city.GetYield, city, YieldTypes.PRODUCTION)
                            if okY and tonumber(yVal) then prodYield = tonumber(yVal) end
                        end
                        local bonus = M.OverseerProductionBonus(prodYield)
                        local queue = city:GetBuildQueue()
                        if queue and queue.AddProgress then
                            pcall(queue.AddProgress, queue, bonus)
                            if Game and Game.SetProperty then
                                Game:SetProperty(boostKey, turn)
                            end
                            totalGranted = totalGranted + bonus
                            if Game and Game.AddWorldViewText then
                                pcall(
                                    Game.AddWorldViewText,
                                    0,
                                    "+" .. tostring(bonus) .. " [ICON_Production] Overseer",
                                    plot:GetX(),
                                    plot:GetY(),
                                    0
                                )
                            end
                        end
                    end
                end
            end
        end
    end
    return totalGranted
end
R.ApplyOverseerConstructionBoost = ApplyOverseerConstructionBoost

function R.Reconcile()
    if busy or IsBootstrapping() or not IsModeEnabled() then return end
    local state = Saved()
    if not state then return end
    if not state.bootstrapped then
        R.Bootstrap()
        state = Saved()
        if not state or not state.bootstrapped then return end
        if not loadSettled then
            postLoadDirty = true
            return
        end
    elseif not loadSettled then
        postLoadDirty = true
        return
    end
    local player = Players[state.playerID]
    if not player or not player:IsAlive() then return end
    local coreState = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    if not coreState then return end

    busy = true
    local originCity = FindOrigin(player, state, coreState)
    local originOwned = originCity ~= nil
    if originOwned then
        EnsureIfMissing(originCity, NODE)
        EnsureIfMissing(originCity, REACTOR)
        EnsureIfMissing(originCity, MODE_CORE)
        for _, variant in ipairs(COLONY_VARIANTS) do SetBuilding(originCity, variant, false) end
    end
    local originPowered = originOwned and Intact(originCity, NODE) and Intact(originCity, REACTOR)
        and Intact(originCity, MODE_CORE) and CityPowered(originCity)
    local foundryUnlocked = false
    for _, city in ipairs(Cities(player)) do
        if originOwned and city ~= originCity then
            EnsureIfMissing(city, NODE)
            local hasColony = false
            local buildings = city:GetBuildings()
            for _, variant in ipairs(COLONY_VARIANTS) do
                local row = GameInfo.Buildings[variant]
                if row and buildings and buildings:HasBuilding(row.Index) then
                    hasColony = true
                    break
                end
            end
            if not hasColony then
                local seqKey = "A27_CITY01_COLONY_SEQ_" .. tostring(state.playerID)
                local rawSeq = Game and Game.GetProperty and Game:GetProperty(seqKey)
                local seq = SafeNum(rawSeq)
                seq = seq + 1
                if Game and Game.SetProperty then Game:SetProperty(seqKey, seq) end
                EnsureIfMissing(city, COLONY_VARIANTS[((seq - 1) % #COLONY_VARIANTS) + 1])
            end
        end
        local allowed = M.WarFoundryAllowed(state, coreState, originOwned, originPowered, CityPowered(city))
        if SetBuilding(city, WAR_FOUNDRY, allowed) and allowed then foundryUnlocked = true end
        if CityHasArcWall(city) then PlaceOuterArcLine(city, state.playerID) end
    end
    ApplyOverseerConstructionBoost(player)
    if foundryUnlocked and not state.siNotified then
        state.siNotified = true
        Save(state)
        Notify(state.playerID, "SI", state.origin.x, state.origin.y)
    end
    busy = false
end

function R.ChooseHero(playerID, params)
    if busy or not IsModeEnabled() then return false end
    if not Game or not Game.GetProperty or Game:GetProperty("A27_CITY01_HERO_PENDING") ~= 1 then
        return false
    end
    local state = Saved()
    if not state or not state.bootstrapped or playerID ~= state.playerID then return false end
    local player = Players[playerID]
    if not player or not player:IsAlive() then return false end
    local coreState = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
    local originCity = coreState and FindOrigin(player, state, coreState) or Cities(player)[1]
    if not originCity then return false end

    local hero = M.NormalizeHero(params and params.Hero)
    local heroUnit = M.HeroUnitType(hero)
    SpawnUnit(playerID, heroUnit, originCity:GetX(), originCity:GetY(), 2)
    Game:SetProperty("A27_CITY01_HERO_PENDING", 0)
    Game:SetProperty(M.HERO_PROPERTY, hero)
    state.hero = hero
    Save(state)
    Notify(playerID, "AWAKENED_" .. hero, originCity:GetX(), originCity:GetY())
    return true
end

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        ClearTransferredFoundries()
        R.Reconcile()
    end
end

local function OnTurnStarted()
    local currentTurn = Turn()
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    R.Reconcile()
end

local function Initialize()
    if not IsModeEnabled() then return end
    if GameEvents and GameEvents.A27ChooseCity01Hero then
        GameEvents.A27ChooseCity01Hero.Add(R.ChooseHero)
    end
    if GameEvents and GameEvents.OnGameTurnStarted then
        GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    end
    if Events then
        if Events.CityProjectCompleted then Events.CityProjectCompleted.Add(R.Reconcile) end
        if Events.CityAddedToMap then Events.CityAddedToMap.Add(R.Reconcile) end
        if Events.CityTransfered then
            Events.CityTransfered.Add(ClearTransferredFoundries)
            Events.CityTransfered.Add(R.Reconcile)
        end
        if Events.CityPowerChanged then Events.CityPowerChanged.Add(R.Reconcile) end
        if Events.CityTileOwnershipChanged then
            Events.CityTileOwnershipChanged.Add(OnCityTileOwnershipChanged)
        end
        if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
            Events.LoadGameViewStateDone.Add(SettleLoad)
        end
        if Events.LoadScreenClose and Events.LoadScreenClose.Add then
            Events.LoadScreenClose.Add(SettleLoad)
        end
        if Events.LocalPlayerTurnBegin and Events.LocalPlayerTurnBegin.Add then
            Events.LocalPlayerTurnBegin.Add(SettleLoad)
        end
    end
    if GameEvents and GameEvents.BuildingPillageStateChanged then
        GameEvents.BuildingPillageStateChanged.Add(R.Reconcile)
    end
    if ExposedMembers then
        ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
        ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
    end
    ClearTransferredFoundries()
    R.Reconcile()
end

Initialize()
return R
