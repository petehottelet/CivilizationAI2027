-- Gameplay only; registered after the program so public-service yields settle first.
include("Ai2027Simulacrum")
local S = A27Simulacrum
local syncing = false

local function RefreshPlayer(playerID)
    if syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local cities = {}
    for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
    table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
    for _, city in ipairs(cities) do S.SyncCity(city) end
    syncing = false
end

local function RefreshAll()
    if syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id) end
end

local function OnPrerequisiteChanged(playerID, _, buildingIndex)
    local row = GameInfo.Buildings[buildingIndex]
    -- The hidden bonus buildings themselves must never trigger a second calculation.
    if row and not S.IsMarker(row.BuildingType) then RefreshPlayer(playerID) end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID, cityID)
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

if GameInfo.Buildings[S.BUILDING] then
    GameEvents.OnGameTurnStarted.Add(RefreshAll)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingChanged)
    Events.CityAddedToMap.Add(RefreshPlayer)
    Events.CityRemovedFromMap.Add(RefreshPlayer)
    Events.CityTransfered.Add(RefreshAll)
    -- Luxury distribution, policies and improvements are re-read every turn and on load.
    RefreshAll()
end
