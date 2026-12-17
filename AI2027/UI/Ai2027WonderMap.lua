-- Strategic map markers use the same illustrated icons as the production menu.
include("InstanceManager")
local pool = InstanceManager:new("WonderMarker", "Anchor", Controls.Markers)
local shown, remembered = {}, {}
local observer, visibility

local function clear()
    pool:ResetInstances()
    shown, visibility = {}, nil
end

local function wonderIcon(id)
    local row = GameInfo.Buildings[id]
    if row and row.IsWonder and row.BuildingType:match("^BUILDING_A27_") then
        return "ICON_" .. row.BuildingType
    end
end

local function locatedIcon(ids)
    for _, id in ipairs(ids) do
        local icon = wonderIcon(id)
        if icon then return icon, id end
    end
end

local function siteIcon(plot)
    if plot:GetDistrictType() ~= GameInfo.Districts.DISTRICT_WONDER.Index then return end
    -- The game can leave a new district's plot ID unset until a reload.
    -- Use the city's building or production queue in that interval.
    local native = plot:GetWonderType()
    if native >= 0 then return wonderIcon(native), plot:IsWonderComplete() end
    local city = Cities.GetPlotPurchaseCity(plot)
    if not city then return end
    local buildings = city:GetBuildings()
    local icon, id = locatedIcon(buildings:GetBuildingsAtLocation(plot:GetIndex()))
    if icon then return icon, buildings:HasBuilding(id) end
    icon = locatedIcon(city:GetBuildQueue():GetConstructionsAtLocation(plot:GetIndex()))
    return icon, false
end

local function update(x, y)
    if not visibility or not x or not y then return end
    local plot = Map.GetPlot(x, y)
    if not plot then return end
    local index = plot:GetIndex()
    local visible = visibility:IsVisible(x, y)
    -- Do not query the live wonder or its construction progress through fog.
    if visible then
        local icon, finished = siteIcon(plot)
        remembered[index] = icon and { x = x, y = y, icon = icon, finished = finished }
    elseif not visibility:IsRevealed(x, y) then
        remembered[index] = nil
    end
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
        local worldX, worldY = UI.GridToWorld(x, y)
        marker.Anchor:SetWorldPositionVal(worldX, worldY, 0)
    end
    marker.Art:SetIcon(site.icon, 256)
    marker.Art:SetAlpha(visible and (site.finished and 1 or 0.68) or 0.44)
    marker.Building:SetHide(site.finished)
    marker.Building:SetAlpha(visible and 1 or 0.44)
end

local function refreshKnown()
    if not visibility then return end
    for _, site in pairs(remembered) do update(site.x, site.y) end
end

local function redraw()
    clear()
    local current = Game.GetLocalObserver()
    if observer ~= current then
        remembered, observer = {}, current
    end
    if UI.GetWorldRenderView() ~= WorldRenderView.VIEW_2D or not UI.IsInGame() then return end
    visibility = PlayerVisibilityManager.GetPlayerVisibility(observer)
    if not visibility then return end
    refreshKnown()
    -- Districts include wonder sites before construction finishes.
    for _, player in ipairs(Game.GetPlayers()) do
        for _, district in player:GetDistricts():Members() do
            if district:GetType() == GameInfo.Districts.DISTRICT_WONDER.Index then
                update(district:GetX(), district:GetY())
            end
        end
    end
end

local function districtChanged(_, _, _, x, y, kind)
    if visibility and kind == GameInfo.Districts.DISTRICT_WONDER.Index then update(x, y) end
end

local function playerChanged()
    remembered = {}
    redraw()
end

local hooks = {
    {Events.LoadScreenClose, redraw},
    {Events.LocalPlayerChanged, playerChanged},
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
