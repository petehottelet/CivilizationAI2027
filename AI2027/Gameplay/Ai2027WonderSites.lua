-- Read-only lookup shared by the gameplay recorder and the map. Call AtPlot
-- only after checking the observer's current line of sight.
A27WonderSites = { PROPERTY = "A27_WONDER_SIGHTINGS_V1" }
local W = A27WonderSites

function W.Kind(id)
    local row = GameInfo.Buildings[id]
    if row and row.IsWonder and row.IsWonder ~= 0 and row.BuildingType:match("^BUILDING_A27_") then
        return row.BuildingType
    end
end

local function located(ids)
    for _, id in ipairs(ids or {}) do
        local kind = W.Kind(id)
        if kind then return kind, id end
    end
end

function W.AtPlot(plot)
    if plot:GetDistrictType() ~= GameInfo.Districts.DISTRICT_WONDER.Index then return nil, false end
    local native = plot.GetWonderType and plot:GetWonderType()
    if native and native >= 0 and plot.IsWonderComplete then
        return W.Kind(native), plot:IsWonderComplete()
    end

    -- A new district can have no plot wonder ID until reload. The city may
    -- still have a building at the plot or an entry in its production queue.
    local city = Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
    if not city then return end
    local index = plot:GetIndex()
    local buildings = city:GetBuildings()
    if buildings and buildings.GetBuildingsAtLocation then
        local kind, id = located(buildings:GetBuildingsAtLocation(index))
        if kind then return kind, buildings:HasBuilding(id) end
    end
    local queue = city:GetBuildQueue()
    if queue and queue.GetConstructionsAtLocation then
        local kind = located(queue:GetConstructionsAtLocation(index))
        if kind or (buildings and buildings.GetBuildingsAtLocation) then return kind, false end
    end
    -- No result means the engine has not supplied enough data to replace a
    -- sighting. A confirmed empty tile instead returns nil, false above.
end

return W
