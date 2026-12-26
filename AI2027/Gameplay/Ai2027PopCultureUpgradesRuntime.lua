-- Register after Domestic Robots and before FDVR Simulacrum so FDVR reads updated Amenities and Housing.
include("Ai2027PopCultureUpgrades")
local U = A27PopCultureUpgrades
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

local WATCHED = {
    [U.CENTER] = true,
    [U.VR_SIMULACRUM] = true,
    [U.DARK_FACTORIES] = true,
    [U.DARK_FACTORIES_SERVICE] = true,
    [U.TOKEN_ALLOWANCE] = true,
    [U.TOKEN_ALLOWANCE_SERVICE] = true,
    [U.WETWARE_EXCHANGE] = true,
    [U.WETWARE_EXCHANGE_SERVICE] = true,
    [U.HOLO_COMPANION] = true,
    [U.HOLO_COMPANION_SERVICE] = true,
    [U.FEED] = true,
    [U.FEED_SERVICE] = true,
    [U.SYNTHETIC_CINEMA] = true,
    [U.SYNTHETIC_CINEMA_SERVICE] = true,
    [U.SYNTHETIC_CINEMA_TOUR] = true,
    [U.BLOCKBUSTER_SURGE] = true,
    [U.BLOCKBUSTER_TOUR] = true,
    [U.LONGEVITY_CLINIC] = true,
    [U.LONGEVITY_CLINIC_SERVICE] = true,
    [U.NEURAL_LINK_CLINIC] = true,
    [U.NEURAL_LINK_SERVICE] = true,
    [U.SAN_JUNIPERO] = true,
    [U.SAN_JUNIPERO_SERVICE] = true,
    [U.SAN_JUNIPERO_TOUR] = true,
    [U.BASELINE_BUREAU] = true,
    [U.BASELINE_BUREAU_SERVICE] = true,
}

local function CurrentTurn()
    return Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
end

local function SpeedMultiplier()
    if not GameConfiguration or not GameConfiguration.GetGameSpeedType or not GameInfo.GameSpeeds then
        return 100
    end
    local row = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    return row and row.CostMultiplier or 100
end

-- A host can move to another city when its power or buildings change. Include
-- previous hosts because a removal event may follow the loss of the markers.
local tourBuildings = {
    U.SYNTHETIC_CINEMA, U.SYNTHETIC_CINEMA_SERVICE, U.SYNTHETIC_CINEMA_TOUR,
    U.SAN_JUNIPERO, U.SAN_JUNIPERO_SERVICE, U.SAN_JUNIPERO_TOUR,
    U.BLOCKBUSTER_SURGE, U.BLOCKBUSTER_TOUR,
}
local function AffectsTourism(city)
    if city:GetProperty("A27_SYNTHETIC_CINEMA_ACTIVE") == 1
        or city:GetProperty("A27_SAN_JUNIPERO_ACTIVE") == 1
        or city:GetProperty("A27_BLOCKBUSTER_ACTIVE") == 1 then return true end
    local buildings = city:GetBuildings()
    for _, name in ipairs(tourBuildings) do
        local row = GameInfo.Buildings[name]
        if row and buildings:HasBuilding(row.Index) then return true end
    end
    return false
end

local function RefreshPlayer(playerID, onlyCity)
    if IsBootstrapping() or syncing then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    syncing = true
    local ok = pcall(function()
        local turn = CurrentTurn()
        if onlyCity and not AffectsTourism(onlyCity) then
            U.SyncCity(onlyCity, turn, false)
            return
        end
        local cities = {}
        for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
        table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
        local assigned = {cinema = false, junipero = false, blockbuster = false}
        for _, city in ipairs(cities) do
            local hosts = {
                cinema = not assigned.cinema,
                junipero = not assigned.junipero,
                blockbuster = not assigned.blockbuster,
            }
            local _, activeMap = U.SyncCity(city, turn, not assigned.cinema, hosts)
            if activeMap then
                if not assigned.cinema and activeMap[U.SYNTHETIC_CINEMA] then assigned.cinema = true end
                if not assigned.junipero and activeMap[U.SAN_JUNIPERO] then assigned.junipero = true end
                if not assigned.blockbuster and activeMap[U.BLOCKBUSTER_SURGE] then assigned.blockbuster = true end
            end
        end
    end)
    syncing = false
    if not ok then print("A27_POP_CULTURE: sync error") end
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
    local currentTurn = CurrentTurn()
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    RefreshAll()
end

local function OnBuildingTrigger(playerID, _, buildingIndex)
    if DeferLoadEvent() then return end
    local row = GameInfo.Buildings[buildingIndex]
    if row and (WATCHED[row.BuildingType] or U.FACTORIES[row.BuildingType]) then RefreshPlayer(playerID) end
end

local function FindCity(playerID, cityID)
    local player = Players[playerID]
    local cities = player and cityID ~= nil and player:GetCities()
    return cities and cities.FindID and cities:FindID(cityID)
end

local function OnPowerChanged(playerID, cityID)
    if DeferLoadEvent() then return end
    RefreshPlayer(playerID, FindCity(playerID, cityID))
end

local function OnPopulationChanged(playerID, cityID)
    if DeferLoadEvent() then return end
    local city = FindCity(playerID, cityID)
    if city and city:GetProperty("A27_DARK_FACTORIES_ACTIVE") == 1 then
        RefreshPlayer(playerID, city)
    end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    OnBuildingTrigger(playerID, nil, buildingIndex)
end

local function OnBuildingRemovedFromMap(x, y, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    if playerID ~= nil then
        OnBuildingTrigger(playerID, nil, buildingIndex)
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

local function IsCity01Actor(playerID)
    local config = PlayerConfigurations and PlayerConfigurations[playerID]
    return config and config:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01" or false
end

local function OnProjectCompleted(playerID, cityID, projectID, _, _, _, cancelled)
    if cancelled or IsCity01Actor(playerID) then return end
    local row = GameInfo.Projects[projectID]
    if not row or row.ProjectType ~= U.BLOCKBUSTER_PROJECT then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return end
    local city = player:GetCities():FindID(cityID)
    if not city or not U.CinemaOnline(city) then return end
    local turn = CurrentTurn()
    local paidTurn = city:GetProperty("A27_BLOCKBUSTER_PAID_TURN")
    if paidTurn ~= nil and tonumber(paidTurn) == turn then return end
    city:SetProperty("A27_BLOCKBUSTER_PAID_TURN", turn)
    local speed = SpeedMultiplier()
    local duration = U.BlockbusterDuration(speed)
    city:SetProperty("A27_BLOCKBUSTER_UNTIL", turn + duration - 1)
    if player.GetTreasury then
        player:GetTreasury():ChangeGoldBalance(U.BlockbusterGold(speed))
    end
    RefreshPlayer(playerID)
end

if GameInfo.Buildings[U.WETWARE_EXCHANGE] then
    GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    GameEvents.BuildingConstructed.Add(OnBuildingTrigger)
    GameEvents.BuildingPillageStateChanged.Add(OnBuildingTrigger)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    local function OnPlayerMapEvent(playerID)
        if DeferLoadEvent() then return end
        RefreshPlayer(playerID)
    end
    Events.CityAddedToMap.Add(OnPlayerMapEvent)
    Events.CityRemovedFromMap.Add(OnPlayerMapEvent)
    Events.CityTransfered.Add(function()
        if DeferLoadEvent() then return end
        RefreshAll()
    end)
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnPowerChanged) end
    if Events.CityPopulationChanged then Events.CityPopulationChanged.Add(OnPopulationChanged) end
    if GameEvents.DistrictPillageStateChanged then GameEvents.DistrictPillageStateChanged.Add(OnPlayerMapEvent) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(OnPlayerMapEvent) end
    Events.CityProjectCompleted.Add(OnProjectCompleted)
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
