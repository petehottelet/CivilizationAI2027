-- Native GameplayScript adapter for the Protein Farm district.
include("Ai2027ProteinFarm")
local P = A27ProteinFarm
local syncing = false

local function RefreshCity(playerID, cityID)
    if syncing or playerID == nil or cityID == nil then return end
    syncing = true
    P.SyncCity(playerID, cityID)
    syncing = false
end

local function RefreshPlayer(playerID)
    if syncing or playerID == nil then return end
    local player = Players[playerID]
    if not player then return end
    syncing = true
    P.PrunePlayerLedger(playerID)
    if player:IsAlive() and player:IsMajor() and player.GetCities then
        local cities = {}
        for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
        table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
        for _, city in ipairs(cities) do P.SyncCity(playerID, city:GetID()) end
    end
    syncing = false
end

local function RefreshAll()
    if syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id) end
end

local function OnDistrictChanged(playerID, _, cityID)
    if playerID ~= nil then
        local player = Players[playerID]
        local cities = player and player.GetCities and player:GetCities()
        if cityID ~= nil and cities and cities:FindID(cityID) then
            RefreshCity(playerID, cityID)
        else
            RefreshPlayer(playerID)
        end
    else
        RefreshAll()
    end
end

local function OnDistrictPillageChanged(playerID, districtID)
    if playerID ~= nil then
        RefreshPlayer(playerID)
    else
        RefreshAll()
    end
end

local function OnCoreBuildingEvent(playerID, cityID, buildingIndex)
    local row = GameInfo.Buildings and GameInfo.Buildings[buildingIndex]
    if row and row.BuildingType == P.CORE then
        if cityID ~= nil then
            RefreshCity(playerID, cityID)
        else
            RefreshPlayer(playerID)
        end
    end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID, cityID)
    OnCoreBuildingEvent(playerID, cityID, buildingIndex)
end

local function OnCityRemoved(playerID, cityID)
    if syncing then return end
    syncing = true
    if playerID ~= nil and cityID ~= nil then
        P.DeleteCityState(playerID, cityID)
    end
    if playerID ~= nil then P.PrunePlayerLedger(playerID) end
    syncing = false
end

local function OnCityConquered(newPlayerID, oldPlayerID)
    if oldPlayerID ~= nil then RefreshPlayer(oldPlayerID) end
    if newPlayerID ~= nil then RefreshPlayer(newPlayerID) end
end

local function OnCityPowerChanged(playerID, cityID)
    if playerID ~= nil and cityID ~= nil then
        RefreshCity(playerID, cityID)
    elseif playerID ~= nil then
        RefreshPlayer(playerID)
    end
end

if GameInfo.Districts and GameInfo.Districts[P.DISTRICT]
        and GameInfo.Buildings and GameInfo.Buildings[P.CORE] then
    GameEvents.OnGameTurnStarted.Add(RefreshAll)
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(OnDistrictChanged) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(OnDistrictChanged) end
    if Events.DistrictBuildProgressChanged then
        Events.DistrictBuildProgressChanged.Add(OnDistrictChanged)
    end
    if GameEvents.DistrictPillageStateChanged then
        GameEvents.DistrictPillageStateChanged.Add(OnDistrictPillageChanged)
    end
    if Events.DistrictPillaged then Events.DistrictPillaged.Add(OnDistrictChanged) end
    GameEvents.BuildingConstructed.Add(OnCoreBuildingEvent)
    GameEvents.BuildingPillageStateChanged.Add(OnCoreBuildingEvent)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingChanged)
    Events.CityAddedToMap.Add(RefreshPlayer)
    Events.CityRemovedFromMap.Add(OnCityRemoved)
    Events.CityTransfered.Add(RefreshAll)
    if GameEvents.CityConquered then GameEvents.CityConquered.Add(OnCityConquered) end
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnCityPowerChanged) end
    RefreshAll()
end
