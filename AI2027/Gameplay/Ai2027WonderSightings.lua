-- Only gameplay writes these per-player records. Neither the local observer
-- nor the render view can influence what goes into the save.
include("Ai2027WonderSites")
local W = A27WonderSites
local observers, sightings, candidates = {}, {}, {}
local wonderDistrictIdx = GameInfo and GameInfo.Districts and GameInfo.Districts.DISTRICT_WONDER
    and GameInfo.Districts.DISTRICT_WONDER.Index or nil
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
    if DeferLoadEvent() then return end
    local plot = x and y and Map.GetPlot(x, y)
    if not plot then return end
    local site = track(plot)
    for _, id in ipairs(observers) do
        local view = PlayersVisibility and PlayersVisibility[id]
        if observe(id, view, plot:GetIndex(), site) then Players[id]:SetProperty(W.PROPERTY, sightings[id]) end
    end
end

local function districtChanged(_, _, _, x, y, kind)
    if DeferLoadEvent() then return end
    local wIdx = wonderDistrictIdx or (GameInfo.Districts and GameInfo.Districts.DISTRICT_WONDER
        and GameInfo.Districts.DISTRICT_WONDER.Index)
    if wIdx ~= nil and kind == wIdx then refreshPlot(x, y) end
end

local function indexDistricts(districts, ownerView)
    if not districts or not districts.Members then return end
    local wIdx = wonderDistrictIdx or (GameInfo.Districts and GameInfo.Districts.DISTRICT_WONDER
        and GameInfo.Districts.DISTRICT_WONDER.Index)
    for _, district in districts:Members() do
        local x, y = district:GetX(), district:GetY()
        -- If even the owner lacks sight, retain just the coordinates. Never
        -- ask about the kind of a district hidden from the indexing player.
        if not ownerView or not ownerView.IsVisible or not ownerView:IsVisible(x, y)
                or (wIdx ~= nil and district:GetType() == wIdx) then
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

local function checkSight(id)
    if DeferLoadEvent() then return end
    refreshPlayer(id, true)
end

local function onDeferredRefreshAll()
    if DeferLoadEvent() then return end
    refreshAll()
end

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        rebuild()
    end
end

local function onTurnStarted()
    local currentTurn = Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    rebuild()
end

-- PlotVisibilityChanged is local to the UI. Use synchronized gameplay events.
GameEvents.OnGameTurnStarted.Add(onTurnStarted)
GameEvents.BuildingConstructed.Add(function(_, _, building)
    if DeferLoadEvent() then return end
    if W.Kind(building) then rebuild() end
end)
if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(districtChanged) end
if Events.DistrictBuildProgressChanged then Events.DistrictBuildProgressChanged.Add(districtChanged) end
if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(onDeferredRefreshAll) end
if Events.WonderCompleted then Events.WonderCompleted.Add(refreshPlot) end
if Events.CityTransfered then Events.CityTransfered.Add(onDeferredRefreshAll) end
if Events.CityAddedToMap then Events.CityAddedToMap.Add(checkSight) end
if Events.UnitMoved then Events.UnitMoved.Add(checkSight) end
if Events.UnitMoveComplete then Events.UnitMoveComplete.Add(checkSight) end
if Events.UnitAddedToMap then Events.UnitAddedToMap.Add(checkSight) end
if hasLoadLifecycle then
    if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
        Events.LoadGameViewStateDone.Add(SettleLoad)
    end
    if Events.LoadScreenClose and Events.LoadScreenClose.Add then
        Events.LoadScreenClose.Add(SettleLoad)
    end
    if Events.LocalPlayerTurnBegin and Events.LocalPlayerTurnBegin.Add then
        Events.LocalPlayerTurnBegin.Add(SettleLoad)
    end
end
if ExposedMembers then
    ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
    ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = function()
        if DeferLoadEvent() then return end
        rebuild()
    end
    ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
    ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
end
if loadSettled then rebuild() else postLoadDirty = true end
