-- Gameplay only; registered after the program so public-service yields settle first.
include("Ai2027Simulacrum")
local S = A27Simulacrum
local syncing = false

local function RefreshPlayer(playerID)
    if syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local ok = pcall(function()
        local cities = {}
        for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
        table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
        for _, city in ipairs(cities) do S.SyncCity(city) end
    end)
    syncing = false
    if not ok then print("A27_SIMULACRUM: sync error") end
end

local function RefreshAll()
    if syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id) end
end

local function IsRelevantBuilding(row)
    if not row or S.IsMarker(row.BuildingType) then return false end
    if row.BuildingType == S.BUILDING or row.BuildingType == S.CENTER then return true end
    return (tonumber(row.Housing) or 0) ~= 0 or (tonumber(row.Entertainment) or 0) ~= 0
end

local function OnPrerequisiteChanged(playerID, _, buildingIndex)
    local row = GameInfo.Buildings[buildingIndex]
    -- Ignore our own markers and unrelated zero-housing/zero-amenity marker churn.
    if IsRelevantBuilding(row) then RefreshPlayer(playerID) end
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
        if owner ~= nil and owner >= 0 then RefreshPlayer(owner); return end
    end
    RefreshAll()
end

if GameInfo.Buildings[S.BUILDING] then
    GameEvents.OnGameTurnStarted.Add(RefreshAll)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    Events.CityAddedToMap.Add(RefreshPlayer)
    Events.CityRemovedFromMap.Add(RefreshPlayer)
    Events.CityTransfered.Add(RefreshAll)
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(RefreshPlayer) end
    -- Luxury distribution, policies and improvements are re-read every turn and on load.
    RefreshAll()
end
