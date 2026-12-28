-- City 01 paint belongs to the owner of a visible, completed map wonder.
-- The game's WonderMovie handles construction, reveals and the original surface.
include("Ai2027WonderSites")
local sites = A27WonderSites
local skins = {
    BUILDING_A27_HELIOS_FUSION = "A27_MW_helios_fusion",
    BUILDING_A27_COLOSSUS = "A27_MW_colossus",
    BUILDING_A27_SPACE_ELEVATOR = "A27_MW_space_elevator",
    BUILDING_A27_SVALBARD_VAULT = "A27_MW_svalbard_vault",
    BUILDING_A27_ACADEMY_OF_THE_GOOD = "A27_MW_academy_of_the_good"
}
local live, watched = {}, {}
local suspended, warned = false, false

local function machine(owner)
    local cfg = owner and owner >= 0 and PlayerConfigurations and PlayerConfigurations[owner]
    return cfg and cfg.GetCivilizationTypeName
        and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local function collect(wanted, visibility)
    local wonder = GameInfo.Districts.DISTRICT_WONDER.Index
    for _, player in ipairs(Game.GetPlayers()) do
        for _, district in player:GetDistricts():Members() do
            if district:GetType() == wonder then
                local x, y = district:GetX(), district:GetY()
                local plot = Map.GetPlot(x, y)
                local index = plot and plot:GetIndex()
                if index then watched[index] = true end
                -- During capture the district may still be on the former owner's list.
                if index and visibility:IsVisible(x, y) then
                    local projected = machine(plot:GetOwner())
                    local kind, complete = sites.AtPlot(plot)
                    -- Only the Academy needs a standard frame. The two frames
                    -- are mutually exclusive, including on a change of owner.
                    if complete and complete ~= 0 and skins[kind]
                        and (projected or kind == "BUILDING_A27_ACADEMY_OF_THE_GOOD") then
                        wanted[index] = {asset = skins[kind], x = x, y = y,
                            state = projected and "Worked" or "Unworked"}
                    end
                end
            end
        end
    end
end

local function refresh()
    local wanted = {}
    watched = {}
    if not suspended and UI.IsInGame() and UI.GetWorldRenderView() == WorldRenderView.VIEW_3D
        and AssetPreview and AssetPreview.Create and AssetPreview.SetInstanceAssetState
        and AssetPreview.Destroy then
        local observer = Game.GetLocalObserver()
        local visibility = observer and PlayerVisibilityManager.GetPlayerVisibility(observer)
        if visibility then collect(wanted, visibility) end
    end
    -- Destroy only handles created here. Other systems may draw on this same tile.
    for index, instance in pairs(live) do
        if not wanted[index] or instance.asset ~= wanted[index].asset
            or instance.state ~= wanted[index].state then
            AssetPreview.Destroy(instance.id)
            live[index] = nil
        end
    end
    for index, site in pairs(wanted) do
        if not live[index] then
            local x, y = UI.GridToWorld(site.x, site.y)
            local id = AssetPreview.Create(site.asset, x, y)
            if id and id >= 0 then
                AssetPreview.SetInstanceAssetState(id, site.state)
                site.id = id
                live[index] = site
            elseif not warned then
                print("City 01 wonder skin unavailable for " .. site.asset)
                warned = true
            end
        end
    end
end

local function changed()
    ContextPtr:RequestRefresh()
end

local function visibilityChanged(x, y)
    if not next(watched) then return end
    local plot = Map.GetPlot(x, y)
    if plot and watched[plot:GetIndex()] then changed() end
end

local function buildingChanged(_, _, building)
    local row = building and GameInfo.Buildings[building]
    if not row or skins[row.BuildingType] then changed() end
end

local function districtChanged(_, _, _, _, _, kind)
    if not kind or kind == GameInfo.Districts.DISTRICT_WONDER.Index then changed() end
end

local function pause()
    suspended = true
    refresh()
end

local function resume()
    suspended = false
    changed()
end

local function reset()
    pause()
    resume()
end

local hooks = {
    {Events.LoadScreenClose, reset}, {Events.LoadGameViewStateDone, reset},
    {Events.LocalPlayerChanged, reset}, {Events.LocalPlayerTurnBegin, changed},
    {Events.WorldRenderViewChanged, changed}, {Events.PlotVisibilityChanged, visibilityChanged},
    {Events.WonderCompleted, changed}, {Events.CityTransfered, changed},
    {Events.CityTileOwnershipChanged, changed}, {Events.CityRemovedFromMap, changed},
    {Events.BuildingAddedToMap, buildingChanged}, {Events.BuildingRemovedFromMap, buildingChanged},
    {Events.DistrictAddedToMap, districtChanged}, {Events.DistrictBuildProgressChanged, districtChanged},
    {Events.DistrictRemovedFromMap, changed},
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
