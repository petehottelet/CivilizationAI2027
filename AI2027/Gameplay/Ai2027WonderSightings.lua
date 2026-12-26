-- Only gameplay writes these per-player records. Neither the local observer
-- nor the render view can influence what goes into the save.
include("Ai2027WonderSites")
local W = A27WonderSites
local observers, sightings, candidates = {}, {}, {}

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function track(plot)
    local index = plot:GetIndex()
    local site = {x = plot:GetX(), y = plot:GetY(), visible = {}}
    candidates[index] = site
    return site
end

local function observe(id, view, index, site, movement)
    local seen = sightings[id]
    if not view or not view.IsVisible or not view:IsVisible(site.x, site.y) then
        site.visible[id] = nil
        return false
    end
    if movement and site.visible[id] then return false end
    local plot = Map.GetPlotByIndex(index)
    if not plot then return false end
    local kind, finished = W.AtPlot(plot)
    if finished == nil then return false end
    site.visible[id] = true
    local key = tostring(index)
    local previous = seen[key]
    if kind then
        if previous and previous.kind == kind and previous.finished == finished then return false end
        seen[key] = {kind = kind, finished = finished}
    elseif previous then
        seen[key] = nil
    else
        return false
    end
    return true
end

-- A moving unit can reveal an unfinished wonder for just one step. Only
-- check indexed wonder locations for its owner, never the full map.
local function refreshPlayer(id, movement)
    if IsBootstrapping() or not sightings[id] then return end
    local view = PlayersVisibility and PlayersVisibility[id]
    local dirty = false
    for index, site in pairs(candidates) do
        if observe(id, view, index, site, movement) then dirty = true end
    end
    if dirty then Players[id]:SetProperty(W.PROPERTY, sightings[id]) end
end

local function refreshAll()
    if IsBootstrapping() then return end
    for _, id in ipairs(observers) do refreshPlayer(id) end
end

local function refreshPlot(x, y)
    if IsBootstrapping() then return end
    local plot = x and y and Map.GetPlot(x, y)
    if not plot then return end
    local site = track(plot)
    for _, id in ipairs(observers) do
        local view = PlayersVisibility and PlayersVisibility[id]
        if observe(id, view, plot:GetIndex(), site) then Players[id]:SetProperty(W.PROPERTY, sightings[id]) end
    end
end

local function districtChanged(_, _, _, x, y, kind)
    if kind == GameInfo.Districts.DISTRICT_WONDER.Index then refreshPlot(x, y) end
end

local function indexDistricts(districts, ownerView)
    if not districts or not districts.Members then return end
    for _, district in districts:Members() do
        local x, y = district:GetX(), district:GetY()
        -- If even the owner lacks sight, retain just the coordinates. Never
        -- ask about the kind of a district hidden from the indexing player.
        if not ownerView or not ownerView.IsVisible or not ownerView:IsVisible(x, y)
                or district:GetType() == GameInfo.Districts.DISTRICT_WONDER.Index then
            local plot = Map.GetPlot(x, y)
            if plot then track(plot) end
        end
    end
end

local function rebuild()
    if IsBootstrapping() then return end
    observers = PlayerManager.GetAliveMajorIDs()
    table.sort(observers)
    candidates, sightings = {}, {}
    for _, id in ipairs(observers) do
        local seen = Players[id]:GetProperty(W.PROPERTY) or {}
        sightings[id] = seen
        -- A remembered site can disappear in fog. Keep checking its location
        -- until this player sees the empty plot, even if its district is gone.
        for key in pairs(seen) do
            local index = tonumber(key)
            local plot = index and Map.GetPlotByIndex(index)
            if plot then track(plot) end
        end
    end
    -- The district index only supplies candidate coordinates. Wonder identity
    -- and completion always come from observe, after the visibility check.
    local owners = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or observers
    for _, id in ipairs(owners) do
        local player = Players[id]
        local view = PlayersVisibility and PlayersVisibility[id]
        local districts = player and player.GetDistricts and player:GetDistricts()
        if districts and districts.Members then
            indexDistricts(districts, view)
        elseif player and player.GetCities then
            for _, city in player:GetCities():Members() do
                indexDistricts(city:GetDistricts(), view)
            end
        end
    end
    refreshAll()
end

local function checkSight(id) refreshPlayer(id, true) end

-- PlotVisibilityChanged is local to the UI. Use synchronized gameplay events.
GameEvents.OnGameTurnStarted.Add(rebuild)
GameEvents.BuildingConstructed.Add(function(_, _, building)
    if W.Kind(building) then rebuild() end
end)
if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(districtChanged) end
if Events.DistrictBuildProgressChanged then Events.DistrictBuildProgressChanged.Add(districtChanged) end
if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(refreshAll) end
if Events.WonderCompleted then Events.WonderCompleted.Add(refreshPlot) end
if Events.CityTransfered then Events.CityTransfered.Add(refreshAll) end
if Events.CityAddedToMap then Events.CityAddedToMap.Add(checkSight) end
if Events.UnitMoved then Events.UnitMoved.Add(checkSight) end
if Events.UnitMoveComplete then Events.UnitMoveComplete.Add(checkSight) end
if Events.UnitAddedToMap then Events.UnitAddedToMap.Add(checkSight) end
if ExposedMembers then
    ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
    ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = rebuild
end
rebuild()
