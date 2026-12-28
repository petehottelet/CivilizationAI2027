-- GRID-6. Promotion modifiers expose establishment and the native powered
-- requirement to gameplay. No local UI state participates in dispatch.
local bits = {1, 2, 4}
local renewable = {}
for _, name in ipairs({"SOLAR_FARM", "WIND_FARM", "OFFSHORE_WIND_FARM", "GEOTHERMAL_PLANT"}) do
    local row = GameInfo.Improvements["IMPROVEMENT_" .. name]
    if row then renewable[row.Index] = true end
end

local function active(city, key)
    -- Unset Civ properties can return no values, even when used as an argument.
    local value = city:GetProperty("A27_GRID_" .. key)
    return (tonumber(value) or 0) > 0
end

local function bonus(city)
    if not active(city, "PEAK") then return 0 end
    local count = 0
    local function visit(plot)
        if plot and plot:GetOwner() == city:GetOwner()
                and renewable[plot:GetImprovementType()] and not plot:IsImprovementPillaged() then
            count = count + 1
        end
    end
    local plots = Map.GetCityPlots and Map.GetCityPlots()
    if plots and plots.GetPurchasedPlots then
        for _, id in ipairs(plots:GetPurchasedPlots(city)) do
            visit(Map.GetPlotByIndex(id))
            if count >= 3 then return 3 end
        end
    else
        for x = -3, 3 do
            for y = -3, 3 do
                local plot = Map.GetPlotXYWithRangeCheck(city:GetX(), city:GetY(), x, y, 3)
                local owner = plot and Cities.GetPlotPurchaseCity(plot)
                if owner and owner:GetOwner() == city:GetOwner() and owner:GetID() == city:GetID() then
                    visit(plot)
                    if count >= 3 then return 3 end
                end
            end
        end
    end
    return count
end

-- Only update changed bits. Repeated power events and save reloads cannot
-- stack benefits. These buildings have no cost, UI or independent yields.
local function supply(city, amount)
    local buildings = city:GetBuildings()
    for _, bit in ipairs(bits) do
        local idx = GameInfo.Buildings["BUILDING_A27_GRID_" .. bit].Index
        local want = math.floor(amount / bit) % 2 == 1
        local has = buildings:HasBuilding(idx)
        if has and (not want or (buildings.IsPillaged and buildings:IsPillaged(idx))) then
            buildings:RemoveBuilding(idx)
            has = false
        end
        if want and not has then city:GetBuildQueue():CreateBuilding(idx) end
    end
end

local function dispatch(playerID)
    local config = PlayerConfigurations[playerID]
    if not config or config:GetCivilizationTypeName() ~= "CIVILIZATION_A27_CITY01" then return end
    local player = Players[playerID]
    if not player then return end
    local cities = player:GetCities()
    local source
    for _, city in cities:Members() do
        if active(city, "START") then source = city break end
    end
    if not source and not player:GetProperty("A27_GRID_DISPATCHING") then return end
    local targets = {}
    if source then
        supply(source, bonus(source))
        if active(source, "ONLINE") then
            local range = active(source, "LINES") and 9 or 6
            local capacity = active(source, "FEED") and 5 or 3
            local links = active(source, "SPLIT") and 2 or 1
            local candidates = {}
            for _, city in cities:Members() do
                local distance = Map.GetPlotDistance(source:GetX(), source:GetY(), city:GetX(), city:GetY())
                if distance > 0 and distance <= range then
                    -- Keep a restored city on its line. Otherwise the very act of
                    -- powering the city would disqualify it on the next refresh.
                    local needs = not active(city, "ONLINE") or city:GetProperty("A27_GRID_LINK")
                    if needs then
                        candidates[#candidates + 1] = {id=city:GetID(), distance=distance}
                    end
                end
            end
            table.sort(candidates, function(a, b)
                if a.distance ~= b.distance then return a.distance < b.distance end
                return a.id < b.id
            end)
            for i = 1, math.min(links, #candidates) do
                targets[candidates[i].id] = capacity
            end
        end
    end
    for _, city in cities:Members() do
        local amount = targets[city:GetID()]
        if not source or source:GetID() ~= city:GetID() then supply(city, amount or 0) end
        if amount ~= city:GetProperty("A27_GRID_LINK") then city:SetProperty("A27_GRID_LINK", amount) end
    end
    local enabled = source and 1 or nil
    if player:GetProperty("A27_GRID_DISPATCHING") ~= enabled then
        player:SetProperty("A27_GRID_DISPATCHING", enabled)
    end
end

local busy = false
local function refresh(playerID)
    if busy or (ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING) then return end
    busy = true
    local ok, err = pcall(dispatch, playerID)
    busy = false
    if not ok then error(err) end
end

local function refreshAll()
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do refresh(id) end
end

-- Conquest and loyalty flips can change both the city ID and owner.
-- Strip inherited electrical equipment even if the new owner has no governors.
local function transfer()
    if busy or (ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING) then return end
    local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
    for _, id in ipairs(ids) do
        local cfg = PlayerConfigurations[id]
        if Players[id] and (not cfg or cfg:GetCivilizationTypeName() ~= "CIVILIZATION_A27_CITY01") then
            for _, city in Players[id]:GetCities():Members() do
                supply(city, 0)
                if city:GetProperty("A27_GRID_LINK") then city:SetProperty("A27_GRID_LINK", nil) end
            end
        end
    end
    refreshAll()
end

local function watch(event, fn)
    if event then event.Add(fn) end
end
watch(Events.TurnBegin, refreshAll)
watch(Events.GovernorAssigned, refreshAll)
watch(Events.GovernorEstablished, refreshAll)
watch(Events.GovernorPromoted, refreshAll)
watch(Events.GovernorNeutralized, refreshAll)
watch(Events.CityPowerChanged, refresh)
watch(Events.CityTransfered, transfer)
watch(Events.CityRemovedFromMap, refreshAll)
local function tileChanged(x, y)
    local plot = Map.GetPlot(x, y)
    if plot and plot:GetOwner() >= 0 then refresh(plot:GetOwner()) end
end
watch(Events.ImprovementAddedToMap, tileChanged)
watch(Events.ImprovementRemovedFromMap, tileChanged)
watch(Events.ImprovementChanged, tileChanged)
watch(Events.LoadGameViewStateDone, refreshAll)
