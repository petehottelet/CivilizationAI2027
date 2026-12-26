-- Register after the core program and before FDVR reads the city's amenity total.
include("Ai2027AutonomousVehicles")
local V = A27AutonomousVehicles
local syncing = false

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function RefreshPlayer(playerID, onlyCity)
    if IsBootstrapping() or syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local ok = pcall(function()
        if onlyCity then V.SyncCity(onlyCity); return end
        local cities = {}
        for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
        table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
        for _, city in ipairs(cities) do V.SyncCity(city) end
    end)
    syncing = false
    if not ok then print("A27_AUTONOMOUS_VEHICLES: sync error") end
end

local function RefreshAll()
    if IsBootstrapping() or syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id) end
end

local function OnPrerequisiteChanged(playerID, _, buildingIndex)
    local row = GameInfo.Buildings[buildingIndex]
    if row and (row.BuildingType == V.BUILDING or row.BuildingType == V.CENTER
            or row.BuildingType == V.SERVICE) then
        RefreshPlayer(playerID)
    end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID)
    OnPrerequisiteChanged(playerID, nil, buildingIndex)
end

local function OnBuildingRemovedFromMap(x, y, buildingIndex, playerID)
    if playerID ~= nil then
        OnPrerequisiteChanged(playerID, nil, buildingIndex)
        return
    end
    if x ~= nil and y ~= nil and Map and Map.GetPlot then
        local plot = Map.GetPlot(x, y)
        local owner = plot and plot.GetOwner and plot:GetOwner()
        if owner ~= nil and owner >= 0 then
            local city = Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
            RefreshPlayer(owner, city and city.GetOwner and city:GetOwner() == owner and city or nil)
            return
        end
    end
    RefreshAll()
end

if GameInfo.Buildings[V.BUILDING] then
    GameEvents.OnGameTurnStarted.Add(RefreshAll)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    local function OnCityChanged(playerID) RefreshPlayer(playerID) end
    Events.CityAddedToMap.Add(OnCityChanged)
    Events.CityRemovedFromMap.Add(OnCityChanged)
    Events.CityTransfered.Add(RefreshAll)
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnCityChanged) end
    if ExposedMembers then
        ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
        ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = RefreshAll
    end
    RefreshAll()
end
