-- HIIV-1's local benefits and power checks are native governor modifiers.
-- Gameplay handles the one-time crew and the three domestic destinations.
local function active(city, key)
    -- Unset Civ properties can return no values, even when used as an argument.
    local value = city:GetProperty("A27_HIIV_" .. key)
    return (tonumber(value) or 0) > 0
end

local function crew(city)
    if city:GetProperty("A27_HIIV_CREW_GIVEN") then return end
    local population = city:GetPopulation()
    local previous = city:GetProperty("A27_HIIV_NODES")
    if population ~= previous then city:SetProperty("A27_HIIV_NODES", population) end
    if not previous or previous >= 6 or population < 6 or not active(city, "CREW") then return end
    local worker = GameInfo.Units.UNIT_A27_HUMANOID_WORKER
    if not worker then return end
    local owner, x, y = city:GetOwner(), city:GetX(), city:GetY()
    local unit
    if UnitManager.InitUnitValidPlot then
        unit = UnitManager.InitUnitValidPlot(owner, worker.Index, x, y, 2)
    else
        unit = Players[owner]:GetUnits():Create(worker.Index, x, y)
    end
    if unit then
        city:SetProperty("A27_HIIV_CREW_GIVEN", 1)
    else
        -- Retry on a later refresh if every legal tile is occupied.
        city:SetProperty("A27_HIIV_NODES", previous)
    end
end

local function recipients(cities, source)
    local targets = {}
    if not source then return targets end
    local id, owner = source:GetID(), source:GetOwner()
    local connected = {}
    for _, city in cities:Members() do
        local trade = city.GetTrade and city:GetTrade()
        local routes = trade and trade.GetOutgoingRoutes and trade:GetOutgoingRoutes() or {}
        for _, route in ipairs(routes) do
            local to = route.DestinationCityID
            if to and route.DestinationCityPlayer == owner then
                if city:GetID() == id then connected[to] = true end
                if to == id then connected[city:GetID()] = true end
            end
        end
    end
    local candidates = {}
    for _, city in cities:Members() do
        local dest, nodes = city:GetID(), city:GetPopulation()
        if dest ~= id and connected[dest] and nodes < 8 then
            candidates[#candidates + 1] = {id=dest, nodes=nodes}
        end
    end
    table.sort(candidates, function(a, b)
        if a.nodes ~= b.nodes then return a.nodes < b.nodes end
        return a.id < b.id
    end)
    for i = 1, math.min(3, #candidates) do targets[candidates[i].id] = true end
    return targets
end

local function deliver(city, wanted)
    local marker = GameInfo.Buildings.BUILDING_A27_HIIV_DELIVERY.Index
    local buildings = city:GetBuildings()
    local has = buildings:HasBuilding(marker)
    if has and (not wanted or (buildings.IsPillaged and buildings:IsPillaged(marker))) then
        buildings:RemoveBuilding(marker)
        has = false
    end
    if wanted and not has then city:GetBuildQueue():CreateBuilding(marker) end
end

local function update(owner, transfer)
    local config, player = PlayerConfigurations[owner], Players[owner]
    if not config or not player then return end
    local cities = player:GetCities()
    if config:GetCivilizationTypeName() ~= "CIVILIZATION_A27_CITY01" then
        if transfer then
            for _, city in cities:Members() do deliver(city, false) end
        end
        return
    end
    local source
    for _, city in cities:Members() do
        crew(city)
        if active(city, "CONVOY") then source = city end
    end
    local targets = recipients(cities, source)
    for _, city in cities:Members() do deliver(city, targets[city:GetID()]) end
end

local busy = false
local function refresh(owner, transfer)
    if busy or (ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING) then return end
    busy = true
    local ok, err = pcall(update, owner, transfer)
    busy = false
    if not ok then error(err) end
end

local function all(transfer)
    local ids = transfer and PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs()
        or PlayerManager.GetAliveMajorIDs()
    for _, id in ipairs(ids) do refresh(id, transfer) end
end

if Events.TurnBegin then Events.TurnBegin.Add(function() all(false) end) end
for _, name in ipairs({"CityPopulationChanged", "CityPowerChanged"}) do
    if Events[name] then Events[name].Add(function(id) refresh(id, false) end) end
end
for _, name in ipairs({"GovernorAssigned", "GovernorEstablished", "GovernorPromoted",
        "GovernorNeutralized", "TradeRouteAddedToMap", "TradeRouteRemovedFromMap",
        "CityRemovedFromMap", "DistrictPillaged", "LoadGameViewStateDone"}) do
    if Events[name] then Events[name].Add(function() all(false) end) end
end
if Events.CityTransfered then Events.CityTransfered.Add(function() all(true) end) end
