-- The two game modes share one world-space perimeter. Nothing here writes to a plot.
local tiers = {
    "BUILDING_A27_CITY01_WALLS", "BUILDING_A27_CITY01_CASTLE", "BUILDING_A27_CITY01_STAR_FORT"
}
local directions = {
    DirectionTypes.DIRECTION_NORTHEAST, DirectionTypes.DIRECTION_EAST,
    DirectionTypes.DIRECTION_SOUTHEAST, DirectionTypes.DIRECTION_SOUTHWEST,
    DirectionTypes.DIRECTION_WEST, DirectionTypes.DIRECTION_NORTHWEST
}
-- Clockwise from north, in half-widths and half-radii. Opposite edges
-- use the same centered mesh. Each bay gets its own terrain sample.
local vertices = {{0,2}, {1,1}, {1,-1}, {0,-2}, {-1,-1}, {-1,1}}
local bays = 4
local live, watched = {}, {}
local suspended, warned = false, false

-- Ownership, not the purchasing city's identity, defines the outline. Otherwise
-- an adjacent colony without its own wall would cut a hole in the perimeter.
local function fortified(cities)
    for _, city in cities:Members() do
        local buildings = city:GetBuildings()
        for _, name in ipairs(tiers) do
            local row = GameInfo.Buildings[name]
            if row and buildings:HasBuilding(row.Index) then return true end
        end
    end
    return false
end

local function placeEdge(wanted, grid, plot, side, post)
    local cx, cy = UI.GridToWorld(plot:GetX(), plot:GetY())
    local a, b = vertices[side], vertices[side % 6 + 1]
    local x, y = cx + a[1] * grid.halfWidth, cy + a[2] * grid.halfRadius
    local dx = (b[1] - a[1]) * grid.halfWidth
    local dy = (b[2] - a[2]) * grid.halfRadius
    local axis = dx == 0 and "Vertical" or (dx * dy > 0 and "Rising" or "Falling")
    local key = plot:GetIndex() * 6 + side
    for i = 1, bays do
        local t = (i - 0.5) / bays
        wanted[key * bays + i] = {asset = axis, x = x + dx * t, y = y + dy * t}
    end
    -- Two adjoining edges share a vertex, including across the horizontal seam.
    -- Quantize the key only. Keep the actual world coordinates at full precision.
    for i = 0, 1 do
        local px, py = x + dx * i, y + dy * i
        local u = math.floor((px - grid.x0) / grid.halfWidth + 0.5)
        local v = math.floor((py - grid.y0) / grid.halfRadius + 0.5)
        local corner = (u % grid.columns) .. "," .. v
        if not wanted[corner] or post then
            wanted[corner] = {asset = post and "Keep" or "Pylon", x = px, y = py}
        end
    end
end

local function collect(wanted, visibility)
    local x0, y0 = UI.GridToWorld(0, 0)
    local east = UI.GridToWorld(1, 0)
    local _, north = UI.GridToWorld(0, 2)
    local width = Map.GetGridSize()
    local wraps = Map.GetAdjacentPlot(0, 0, DirectionTypes.DIRECTION_WEST) ~= nil
    local grid = {
        x0 = x0, y0 = y0, halfWidth = (east - x0) / 2, halfRadius = (north - y0) / 6,
        columns = 2 * width + (wraps and 0 or 2)
    }
    local posts = GameInfo.Improvements.IMPROVEMENT_A27_ARC_LINE
    local cityPlots = Map.GetCityPlots()
    for _, owner in ipairs(PlayerManager.GetAliveMajorIDs()) do
        local player = Players[owner]
        if player:GetProperty("A27_CITY01_MODE_PLAYER") == 1
            or PlayerConfigurations[owner]:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01" then
            local cities = player:GetCities()
            local perimeter = fortified(cities)
            for _, city in cities:Members() do
                for _, index in pairs(cityPlots:GetPurchasedPlots(city) or {}) do
                    local p = Map.GetPlotByIndex(index)
                    if p and p:GetOwner() == owner then
                        watched[index] = true
                        local x, y = p:GetX(), p:GetY()
                        local post = posts and p:GetImprovementType() == posts.Index
                        if (perimeter or post) and visibility:IsVisible(x, y) then
                            for side, dir in ipairs(directions) do
                                local neighbor = Map.GetAdjacentPlot(x, y, dir)
                                if not neighbor or neighbor:GetOwner() ~= owner then
                                    placeEdge(wanted, grid, p, side, post)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

local function refresh()
    local wanted = {}
    watched = {}
    if not suspended and UI.IsInGame() and UI.GetWorldRenderView() == WorldRenderView.VIEW_3D then
        local visibility = PlayerVisibilityManager.GetPlayerVisibility(Game.GetLocalObserver())
        if visibility then collect(wanted, visibility) end
    end
    -- Never clear other systems' instances (including disaster effects).
    for key, old in pairs(live) do
        if not wanted[key] or wanted[key].asset ~= old.asset then
            AssetPreview.Destroy(old.id)
            live[key] = nil
        end
    end
    for key, piece in pairs(wanted) do
        if not live[key] then
            local id = AssetPreview.Create("A27_ArcLine_" .. piece.asset, piece.x, piece.y)
            if id and id >= 0 then
                AssetPreview.SetInstanceAssetState(id, "Worked")
                piece.id = id
                live[key] = piece
            elseif not warned then
                print("Arc Line could not instantiate " .. piece.asset)
                warned = true
            end
        end
    end
end

-- Coalesce bootstrap, capture and visibility bursts until the UI sees the
-- final ownership snapshot. Always process losses as well as acquisitions.
local function changed()
    ContextPtr:RequestRefresh()
end

-- Only wall tiers affect the perimeter. Removals can omit the building ID.
local function buildingChanged(_, _, buildingIndex)
    local row = buildingIndex ~= nil and GameInfo.Buildings[buildingIndex]
    if not row or not row.BuildingType then changed(); return end
    for _, name in ipairs(tiers) do
        if row.BuildingType == name then changed(); return end
    end
end

local function visibilityChanged(x, y)
    if not next(watched) then return end
    local plot = Map.GetPlot(x, y)
    if plot and watched[plot:GetIndex()] then changed() end
end

local function pause()
    suspended = true
    refresh()
end

local function resume()
    suspended = false
    changed()
end

local hooks = {
    {Events.LoadScreenClose, resume}, {Events.LoadGameViewStateDone, changed},
    {Events.CityTileOwnershipChanged, changed}, {Events.CityTransfered, changed},
    {Events.CityRemovedFromMap, changed}, {Events.CityAddedToMap, changed},
    {Events.BuildingAddedToMap, buildingChanged}, {Events.BuildingRemovedFromMap, buildingChanged},
    {Events.ImprovementAddedToMap, changed}, {Events.ImprovementRemovedFromMap, changed},
    {Events.LocalPlayerTurnBegin, changed}, {Events.LocalPlayerChanged, changed},
    {Events.WorldRenderViewChanged, changed}, {Events.PlotVisibilityChanged, visibilityChanged},
    {Events.BeginWonderReveal, pause}, {Events.EndWonderReveal, resume}
}
ContextPtr:SetRefreshHandler(refresh)
ContextPtr:SetInitHandler(function()
    ContextPtr:SetHide(false)
    for _, hook in ipairs(hooks) do
        if hook[1] then hook[1].Add(hook[2]) end
    end
    changed()
end)
ContextPtr:SetShutdown(function()
    pause()
    for _, hook in ipairs(hooks) do
        if hook[1] then hook[1].Remove(hook[2]) end
    end
end)
