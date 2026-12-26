-- Register after the core program and before FDVR reads the city's amenity total.
include("Ai2027AutonomousVehicles")
local V = A27AutonomousVehicles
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

local function OnPrerequisiteChanged(playerID, _, buildingIndex)
    if DeferLoadEvent() then return end
    local row = GameInfo.Buildings[buildingIndex]
    if row and (row.BuildingType == V.BUILDING or row.BuildingType == V.CENTER
            or row.BuildingType == V.SERVICE) then
        RefreshPlayer(playerID)
    end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    OnPrerequisiteChanged(playerID, nil, buildingIndex)
end

local function OnBuildingRemovedFromMap(x, y, buildingIndex, playerID)
    if DeferLoadEvent() then return end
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
    GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    GameEvents.BuildingConstructed.Add(OnPrerequisiteChanged)
    GameEvents.BuildingPillageStateChanged.Add(OnPrerequisiteChanged)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    local function OnCityChanged(playerID)
        if DeferLoadEvent() then return end
        RefreshPlayer(playerID)
    end
    Events.CityAddedToMap.Add(OnCityChanged)
    Events.CityRemovedFromMap.Add(OnCityChanged)
    Events.CityTransfered.Add(function()
        if DeferLoadEvent() then return end
        RefreshAll()
    end)
    if Events.CityPowerChanged then
        Events.CityPowerChanged.Add(function(playerID, cityID)
            if DeferLoadEvent() then return end
            local player = Players[playerID]
            local cities = player and cityID ~= nil and player:GetCities()
            -- Older notifications may omit the city. Keep the owner fallback.
            local city = cities and cities.FindID and cities:FindID(cityID)
            RefreshPlayer(playerID, city)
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
    if loadSettled then RefreshAll() else postLoadDirty = true end
end
