-- Gameplay only; registered after the program so public-service yields settle first.
include("Ai2027Simulacrum")
local S = A27Simulacrum
local syncing = false

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function RefreshPlayer(playerID, cityID)
    if IsBootstrapping() or syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local ok = pcall(function()
        local cities = {}
        for _, city in player:GetCities():Members() do
            if cityID == nil or city:GetID() == cityID then cities[#cities + 1] = city end
        end
        table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
        for _, city in ipairs(cities) do S.SyncCity(city) end
    end)
    syncing = false
    if not ok then print("A27_SIMULACRUM: sync error") end
end

local function RefreshAll()
    if IsBootstrapping() or syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id) end
end

local function IsRelevantBuilding(row)
    if not row or S.IsMarker(row.BuildingType) then return false end
    if row.BuildingType == S.BUILDING or row.BuildingType == S.CENTER then return true end
    return (tonumber(row.Housing) or 0) ~= 0 or (tonumber(row.Entertainment) or 0) ~= 0
end

local function OnPrerequisiteChanged(playerID, cityID, buildingIndex)
    local row = GameInfo.Buildings[buildingIndex]
    -- Ignore our own markers and unrelated zero-housing/zero-amenity marker churn.
    if IsRelevantBuilding(row) then RefreshPlayer(playerID, cityID) end
end

-- Map events can arrive for every hidden marker on the board. Resolve the
-- affected city once. BuildingAddedToMap passes progress as its fifth field.
local function OnMapBuilding(x, y, buildingIndex, playerID)
    local row = buildingIndex ~= nil and GameInfo.Buildings[buildingIndex]
    if row and not IsRelevantBuilding(row) then return end
    if x ~= nil and y ~= nil and Map and Map.GetPlot then
        local plot = Map.GetPlot(x, y)
        local city = plot and Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
        if city and city.GetOwner then
            RefreshPlayer(city:GetOwner(), city:GetID())
            return
        end
        playerID = playerID or (plot and plot.GetOwner and plot:GetOwner())
    end
    if playerID and playerID >= 0 then RefreshPlayer(playerID) else RefreshAll() end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID, cityID)
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnCityEvent(playerID)
    RefreshPlayer(playerID)
end

if GameInfo.Buildings[S.BUILDING] then
    GameEvents.OnGameTurnStarted.Add(RefreshAll)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnMapBuilding)
    Events.BuildingRemovedFromMap.Add(OnMapBuilding)
    Events.CityAddedToMap.Add(OnCityEvent)
    Events.CityRemovedFromMap.Add(OnCityEvent)
    Events.CityTransfered.Add(RefreshAll)
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnCityEvent) end
    if ExposedMembers then
        ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
        ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = RefreshAll
    end
    -- Luxury distribution, policies and improvements are re-read every turn and on load.
    RefreshAll()
end
