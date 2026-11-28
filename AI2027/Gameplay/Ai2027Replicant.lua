-- Gameplay only: a Replicant helps the city whose district it occupies.
-- Markers are rebuilt from current positions, never accumulated or saved as counts.
local M = {}
local UNIT = "UNIT_A27_REPLICANT"
local MARKERS = {
    amenities = "BUILDING_A27_REPLICANT_AMENITIES",
    construction = "BUILDING_A27_REPLICANT_CONSTRUCTION",
}
local ROLES = {
    DISTRICT_CITY_CENTER = "amenities",
    DISTRICT_NEIGHBORHOOD = "amenities",
    DISTRICT_ENTERTAINMENT_COMPLEX = "amenities",
    DISTRICT_WATER_ENTERTAINMENT_COMPLEX = "amenities",
    DISTRICT_INDUSTRIAL_ZONE = "construction",
}
local busy = false

function M.Role(districtType)
    local seen = {}
    while districtType and not seen[districtType] do
        if ROLES[districtType] then return ROLES[districtType] end
        seen[districtType] = true
        local replacement
        for row in GameInfo.DistrictReplaces() do
            if row.CivUniqueDistrictType == districtType then replacement = row.ReplacesDistrictType; break end
        end
        districtType = replacement
    end
end

local function SetMarker(city, marker, desired)
    local row = GameInfo.Buildings[marker]
    if not row then return end
    local buildings = city:GetBuildings()
    local present = buildings:HasBuilding(row.Index)
    if desired and not present then
        city:GetBuildQueue():CreateBuilding(row.Index)
    elseif present and not desired then
        buildings:RemoveBuilding(row.Index)
    end
end

function M.RefreshPlayer(playerID, removedUnitID)
    local player, unitInfo = Players[playerID], GameInfo.Units[UNIT]
    if not player or not unitInfo then return end
    local cities, assignments = player:GetCities(), {}
    for _, unit in player:GetUnits():Members() do
        if unit:GetType() == unitInfo.Index and unit:GetID() ~= removedUnitID then
            local district = CityManager.GetDistrictAt(unit:GetX(), unit:GetY())
            if district and district:GetOwner() == playerID then
                local city, row = district:GetCity(), GameInfo.Districts[district:GetType()]
                local plot = Map.GetPlot(unit:GetX(), unit:GetY())
                local role = row and M.Role(row.DistrictType)
                if city and plot and role then
                    local districts = city:GetDistricts()
                    local index = plot:GetIndex()
                    if districts:IsComplete(row.Index, index) and not districts:IsPillaged(row.Index, index) then
                        assignments[city:GetID()] = assignments[city:GetID()] or {}
                        assignments[city:GetID()][role] = true
                    end
                end
            end
        end
    end
    for _, city in cities:Members() do
        local roles = assignments[city:GetID()] or {}
        for _, role in ipairs({"amenities", "construction"}) do
            SetMarker(city, MARKERS[role], roles[role] == true)
        end
    end
end

function M.RefreshAll()
    if busy then return end
    busy = true
    local ids = {}
    for id, player in pairs(Players) do
        if player and player:GetCities() then ids[#ids + 1] = id end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do M.RefreshPlayer(id) end
    busy = false
end

local function OnUnitChanged(playerID)
    if busy then return end
    busy = true
    M.RefreshPlayer(playerID)
    busy = false
end

local function OnUnitRemoved(playerID, unitID)
    if busy then return end
    busy = true
    -- Removal can be signalled before the owner's unit collection drops the unit.
    M.RefreshPlayer(playerID, unitID)
    busy = false
end

function M.Initialize()
    Events.UnitMoved.Add(OnUnitChanged)
    Events.UnitAddedToMap.Add(OnUnitChanged)
    Events.UnitRemovedFromMap.Add(OnUnitRemoved)
    Events.CityTransfered.Add(M.RefreshAll)
    Events.CityAddedToMap.Add(M.RefreshAll)
    Events.CityRemovedFromMap.Add(M.RefreshAll)
    Events.DistrictAddedToMap.Add(M.RefreshAll)
    Events.DistrictRemovedFromMap.Add(M.RefreshAll)
    Events.DistrictBuildProgressChanged.Add(M.RefreshAll)
    Events.DistrictDamageChanged.Add(M.RefreshAll)
    GameEvents.DistrictPillageStateChanged.Add(M.RefreshAll)
    GameEvents.OnGameTurnStarted.Add(M.RefreshAll)
    M.RefreshAll()
end

A27Replicant = M
return M
