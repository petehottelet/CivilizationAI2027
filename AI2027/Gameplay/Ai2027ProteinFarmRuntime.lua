-- Native GameplayScript adapter for the Protein Farm district.
include("Ai2027ProteinFarm")
local P = A27ProteinFarm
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

local function RefreshCity(playerID, cityID)
    if IsBootstrapping() or syncing or playerID == nil or cityID == nil then return end
    syncing = true
    local ok = pcall(P.SyncCity, playerID, cityID)
    syncing = false
    if not ok then print("A27_PROTEIN_FARM: city sync error") end
end

local function RefreshPlayer(playerID)
    if IsBootstrapping() or syncing or playerID == nil then return end
    local player = Players[playerID]
    if not player then return end
    syncing = true
    local ok = pcall(function()
        P.PrunePlayerLedger(playerID)
        if player:IsAlive() and player:IsMajor() and player.GetCities then
            local cities = {}
            for _, city in player:GetCities():Members() do cities[#cities + 1] = city end
            table.sort(cities, function(a, b) return a:GetID() < b:GetID() end)
            for _, city in ipairs(cities) do P.SyncCity(playerID, city:GetID()) end
        end
    end)
    syncing = false
    if not ok then print("A27_PROTEIN_FARM: player sync error") end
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

local function OnDistrictChanged(playerID, _, cityID)
    if DeferLoadEvent() then return end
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
    if DeferLoadEvent() then return end
    if playerID ~= nil then
        RefreshPlayer(playerID)
    else
        RefreshAll()
    end
end

local function OnCoreBuildingEvent(playerID, cityID, buildingIndex)
    if DeferLoadEvent() then return end
    local row = GameInfo.Buildings and GameInfo.Buildings[buildingIndex]
    if row and row.BuildingType == P.CORE then
        if cityID ~= nil then
            RefreshCity(playerID, cityID)
        else
            RefreshPlayer(playerID)
        end
    end
end

local function OnBuildingChanged(_, _, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    -- In Civ VI, Events.BuildingChanged passes iPercentComplete (not cityID) as the 5th arg.
    OnCoreBuildingEvent(playerID, nil, buildingIndex)
end

local function OnBuildingRemovedFromMap(x, y, buildingIndex, playerID)
    if DeferLoadEvent() then return end
    -- Civ VI passes only (iX, iY) on BuildingRemovedFromMap; support 4-arg test mocks too.
    if playerID ~= nil then
        OnCoreBuildingEvent(playerID, nil, buildingIndex)
        return
    end
    if x ~= nil and y ~= nil and Map and Map.GetPlot then
        local plot = Map.GetPlot(x, y)
        local owner = plot and plot.GetOwner and plot:GetOwner()
        if owner ~= nil and owner >= 0 then
            local city = Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
            if city and city.GetOwner and city:GetOwner() == owner then
                RefreshCity(owner, city:GetID())
                return
            end
            RefreshPlayer(owner)
            return
        end
    end
    RefreshAll()
end

local function OnDistrictBuildProgressChanged(playerID, _, cityID, _, _, _, _, arg8, arg9)
    if DeferLoadEvent() then return end
    -- Civ VI passes percentComplete as arg 9 (after civilization); keep 8-arg fallback for mocks.
    local percent = arg9 ~= nil and arg9 or arg8
    if percent ~= nil and tonumber(percent) and tonumber(percent) < 100 then return end
    OnDistrictChanged(playerID, nil, cityID)
end

local function OnCityRemoved(playerID, cityID)
    if DeferLoadEvent() or syncing then return end
    syncing = true
    local ok = pcall(function()
        if playerID ~= nil and cityID ~= nil then
            P.DeleteCityState(playerID, cityID)
        end
        if playerID ~= nil then P.PrunePlayerLedger(playerID) end
    end)
    syncing = false
    if not ok then print("A27_PROTEIN_FARM: city removal sync error") end
end

local function OnCityConquered(newPlayerID, oldPlayerID)
    if DeferLoadEvent() then return end
    if oldPlayerID ~= nil then RefreshPlayer(oldPlayerID) end
    if newPlayerID ~= nil then RefreshPlayer(newPlayerID) end
end

local function OnCityPowerChanged(playerID, cityID)
    if DeferLoadEvent() then return end
    if playerID ~= nil and cityID ~= nil then
        RefreshCity(playerID, cityID)
    elseif playerID ~= nil then
        RefreshPlayer(playerID)
    end
end

if GameInfo.Districts and GameInfo.Districts[P.DISTRICT]
        and GameInfo.Buildings and GameInfo.Buildings[P.CORE] then
    GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(OnDistrictChanged) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(OnDistrictChanged) end
    if Events.DistrictBuildProgressChanged then
        Events.DistrictBuildProgressChanged.Add(OnDistrictBuildProgressChanged)
    end
    if GameEvents.DistrictPillageStateChanged then
        GameEvents.DistrictPillageStateChanged.Add(OnDistrictPillageChanged)
    end
    if Events.DistrictPillaged then Events.DistrictPillaged.Add(OnDistrictChanged) end
    GameEvents.BuildingConstructed.Add(OnCoreBuildingEvent)
    GameEvents.BuildingPillageStateChanged.Add(OnCoreBuildingEvent)
    Events.BuildingChanged.Add(OnBuildingChanged)
    Events.BuildingAddedToMap.Add(OnBuildingChanged)
    Events.BuildingRemovedFromMap.Add(OnBuildingRemovedFromMap)
    Events.CityAddedToMap.Add(function(playerID)
        if DeferLoadEvent() then return end
        RefreshPlayer(playerID)
    end)
    Events.CityRemovedFromMap.Add(OnCityRemoved)
    Events.CityTransfered.Add(function()
        if DeferLoadEvent() then return end
        RefreshAll()
    end)
    if GameEvents.CityConquered then GameEvents.CityConquered.Add(OnCityConquered) end
    if Events.CityPowerChanged then Events.CityPowerChanged.Add(OnCityPowerChanged) end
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
