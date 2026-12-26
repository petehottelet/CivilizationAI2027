-- Gameplay only; registered after the program so public-service yields settle first.
include("Ai2027Simulacrum")
local S = A27Simulacrum
local syncing = false
local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local postLoadDirty = false
local initialTurnSeen = nil

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function DeferLoadEvent()
    if IsBootstrapping() then return true end
    if not loadSettled then
        postLoadDirty = true
        return true
    end
    return false
end

local function RefreshPlayer(playerID, cityID)
    if IsBootstrapping() or syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local ok = pcall(function()
        local owned = player:GetCities()
        if cityID ~= nil and owned.FindID then
            local city = owned:FindID(cityID)
            if city then S.SyncCity(city); return end
        end
        local cities = {}
        for _, city in owned:Members() do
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

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        RefreshAll()
    end
end

local function OnTurnStarted()
    local currentTurn = Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    RefreshAll()
end

local function OnPrerequisiteChanged(playerID, cityID, buildingIndex)
    if DeferLoadEvent() then return end
    local row = GameInfo.Buildings[buildingIndex]
    -- Ignore our own markers and unrelated zero-housing/zero-amenity marker churn.
    if IsRelevantBuilding(row) then RefreshPlayer(playerID, cityID) end
end

-- Map events can arrive for every hidden marker on the board. Resolve the
-- affected city once. BuildingAddedToMap passes progress as its fifth field.
local function OnMapBuilding(x, y, buildingIndex, playerID)
    if DeferLoadEvent() then return end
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
    if DeferLoadEvent() then return end
    OnPrerequisiteChanged(playerID, cityID, buildingIndex)
end

local function OnCityEvent(playerID)
    if DeferLoadEvent() then return end
    RefreshPlayer(playerID)
end

if GameInfo.Buildings[S.BUILDING] then
    GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnMapBuilding)
    Events.BuildingRemovedFromMap.Add(OnMapBuilding)
    Events.CityAddedToMap.Add(OnCityEvent)
    Events.CityRemovedFromMap.Add(OnCityEvent)
    Events.CityTransfered.Add(function()
        if DeferLoadEvent() then return end
        RefreshAll()
    end)
    if Events.CityPowerChanged then
        Events.CityPowerChanged.Add(function(playerID, cityID)
            if DeferLoadEvent() then return end
            RefreshPlayer(playerID, cityID)
        end)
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
    if ExposedMembers then
        ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
        ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = function()
            if DeferLoadEvent() then return end
            RefreshAll()
        end
        ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
        ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
    end
    -- Luxury distribution, policies and improvements are re-read every turn and on load.
    if loadSettled then RefreshAll() else postLoadDirty = true end
end
