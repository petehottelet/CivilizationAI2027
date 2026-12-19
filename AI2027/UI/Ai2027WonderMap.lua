-- Strategic map markers use the same illustrated icons as the production menu.
include("InstanceManager")
include("Ai2027WonderSites")
local W = A27WonderSites
local pool = InstanceManager:new("WonderMarker", "Anchor", Controls.Markers)
-- Each observer keeps the wonders they have seen, in either map view.
local shown, remembered, memories = {}, {}, {}
local visibility, drawing

local function clear()
    pool:ResetInstances()
    shown, drawing = {}, false
end

local function restore(observer)
    local player = Players and Players[observer]
    local saved = player and player:GetProperty(W.PROPERTY)
    if not saved then return memories[observer] or {} end
    local known = {}
    for key, site in pairs(saved) do
        local index = tonumber(key)
        local plot = index and Map.GetPlotByIndex(index)
        if plot and W.Kind(site.kind) then
            known[index] = {x = plot:GetX(), y = plot:GetY(), icon = "ICON_" .. site.kind,
                            finished = site.finished}
        end
    end
    return known
end

local function draw(index, visible)
    if not drawing then return end
    local site, marker = remembered[index], shown[index]
    if not site then
        if marker then
            pool:ReleaseInstance(marker)
            shown[index] = nil
        end
        return
    end
    if not marker then
        marker = pool:GetInstance()
        shown[index] = marker
        local worldX, worldY = UI.GridToWorld(site.x, site.y)
        marker.Anchor:SetWorldPositionVal(worldX, worldY, 0)
    end
    marker.Art:SetIcon(site.icon, 256)
    marker.Art:SetAlpha(visible and (site.finished and 1 or 0.68) or 0.44)
    marker.Building:SetHide(site.finished)
    marker.Building:SetAlpha(visible and 1 or 0.44)
end

local function update(x, y)
    if not visibility or not x or not y then return end
    local plot = Map.GetPlot(x, y)
    if not plot then return end
    local index = plot:GetIndex()
    local visible = visibility:IsVisible(x, y)
    if visible then
        local kind, finished = W.AtPlot(plot)
        if finished ~= nil then
            remembered[index] = kind and {x = x, y = y, icon = "ICON_" .. kind, finished = finished}
        end
    elseif not visibility:IsRevealed(x, y) then
        remembered[index] = nil
    end
    draw(index, visible)
end

local function refreshKnown()
    for _, site in pairs(remembered) do update(site.x, site.y) end
end

local function redraw()
    clear()
    local observer = Game.GetLocalObserver()
    visibility = UI.IsInGame() and PlayerVisibilityManager.GetPlayerVisibility(observer) or nil
    if not visibility then return end
    if not memories[observer] then memories[observer] = restore(observer) end
    remembered = memories[observer]
    drawing = UI.GetWorldRenderView() == WorldRenderView.VIEW_2D
    refreshKnown()
    -- Districts include wonder sites before construction finishes.
    for _, player in ipairs(Game.GetPlayers()) do
        for _, district in player:GetDistricts():Members() do
            local x, y = district:GetX(), district:GetY()
            if visibility:IsVisible(x, y) and district:GetType() == GameInfo.Districts.DISTRICT_WONDER.Index then
                update(x, y)
            end
        end
    end
end

local function districtChanged(_, _, _, x, y, kind)
    if kind == GameInfo.Districts.DISTRICT_WONDER.Index then update(x, y) end
end

local function loaded()
    memories = {}
    redraw()
end

local function observerChanged()
    -- Another player may have spotted a site while this map was inactive.
    local observer = Game.GetLocalObserver()
    if observer ~= nil then memories[observer] = restore(observer) end
    redraw()
end

local hooks = {
    {Events.LoadScreenClose, loaded},
    {Events.LocalPlayerChanged, observerChanged},
    {Events.WorldRenderViewChanged, redraw},
    {Events.PlotVisibilityChanged, update},
    {Events.DistrictAddedToMap, districtChanged},
    {Events.DistrictBuildProgressChanged, districtChanged},
    {Events.DistrictRemovedFromMap, refreshKnown},
    {Events.WonderCompleted, update},
    {Events.BeginWonderReveal, clear},
    {Events.EndWonderReveal, redraw},
}
for _, hook in ipairs(hooks) do hook[1].Add(hook[2]) end
ContextPtr:SetInitHandler(function()
    ContextPtr:SetHide(false)
    redraw()
end)
ContextPtr:SetShutdown(function()
    clear()
    for _, hook in ipairs(hooks) do hook[1].Remove(hook[2]) end
end)
