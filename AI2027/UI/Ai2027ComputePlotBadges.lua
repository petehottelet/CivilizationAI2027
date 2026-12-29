-- Compute is strategic resource extraction, so the native yield lens omits it.
include("InstanceManager")

local pool = InstanceManager:new("ComputePlotBadge", "Anchor", Controls.Badges)
local datacenter = GameInfo.Districts.DISTRICT_A27_DATACENTER.Index
local tower = GameInfo.Districts.DISTRICT_A27_ANTHROCOMPUTE_TOWER.Index
local nano = GameInfo.Technologies.TECH_NANOTECHNOLOGY.Index

-- Ai2027Gameplay reconciles these buildings with stage, power, breaches,
-- operational upgrades and regional supply. Count the actual extraction
-- markers, never a second copy for the physical upgrade or the player's stage.
local markers = {
    A27_AUTOMATION_AGENTIC_COMPUTE = "BUILDING_A27_AUTOMATION_AGENTIC",
    A27_AUTOMATION_AGI_COMPUTE = "BUILDING_A27_AUTOMATION_AGI",
    A27_AUTOMATION_SI_COMPUTE = "BUILDING_A27_AUTOMATION_SI",
    A27_QUANTUM_COMPUTE = "BUILDING_A27_QUANTUM_OPERATING",
    A27_ORBITAL_STATION_COMPUTE = "BUILDING_A27_ORBITAL_STATION",
    A27_TERAFAB_SUPPLY_1_COMPUTE = "BUILDING_A27_TERAFAB_SUPPLY_1",
    A27_TERAFAB_SUPPLY_2_COMPUTE = "BUILDING_A27_TERAFAB_SUPPLY_2",
    A27_P_VS_NP_COMPUTE = "BUILDING_A27_P_VS_NP_EFFICIENCY",
}

-- Read the installed SQL amounts once. Adjacency grants Science/Production.
-- City 01's player trait, governor imports, wonders and Anthrocompute Centers all produce
-- independently of this plot and would overstate the district's contribution.
local amount = {}
for row in GameInfo.ModifierArguments() do
    if row.Name == "Amount" and row.ModifierId:sub(1, 4) == "A27_" then
        amount[row.ModifierId] = tonumber(row.Value)
    end
end

local function intact(buildings, name)
    local row = GameInfo.Buildings[name]
    return row and buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Index)
end

local function powered(city)
    -- Both properties use the same REQUIREMENT_CITY_IS_POWERED as extraction.
    -- On save load the native modifiers can take a frame to populate them.
    local value = city:GetProperty("A27_POWERED")
    if value == nil then value = city:GetProperty("A27_CITY01_POWERED") end
    if value ~= nil then return (tonumber(value) or 0) > 0 end
    local power = city:GetPower()
    return power and power:IsFullyPowered()
end

local function output(player, city, district)
    if district:IsPillaged() then return 0 end
    local total = district:GetType() == tower and amount.A27_ANTHROCOMPUTE_COMPUTE or 0
    local buildings = city:GetBuildings()
    if intact(buildings, "BUILDING_A27_COMPUTE_CENTER") and powered(city) then
        total = total + amount.A27_COMPUTE_CENTER_EXTRACT_COMPUTE
        if intact(buildings, "BUILDING_RESEARCH_LAB") then
            total = total + amount.A27_RESEARCH_LAB_COMPUTE
        end
        if player:GetTechs():HasTech(nano) then
            total = total + amount.A27_NANOTECH_COMPUTE
        end
    end
    for modifier, building in pairs(markers) do
        if intact(buildings, building) then total = total + amount[modifier] end
    end
    return total
end

local adjacency = UILens.CreateLensLayerHash("Adjacency_Bonus_Districts")
local empire = UILens.CreateLensLayerHash("Empire_Details")
local citizens = UILens.CreateLensLayerHash("Citizen_Management")
local cityYields = UILens.CreateLensLayerHash("City_Yields")
local yields = UILens.CreateLensLayerHash("Yield_Icons")
local watched = {}
local suspended = false

local function draw(index, value, alongsideBonus, visible)
    local badge = pool:GetInstance()
    local x, y = UI.GridToWorld(index)
    -- DistrictPlotIconManager puts its adjacency pill at y - 17. Stack
    -- immediately below that anchor in screen pixels, independent of zoom.
    badge.Anchor:SetWorldPositionVal(x, alongsideBonus and y - 17 or y, 0)
    badge.Pill:SetOffsetY(alongsideBonus and 35 or 20)
    badge.Pill:SetAlpha((value == 0 or not visible) and 0.68 or 1)
    badge.Amount:SetText(string.format("+%d", value))
end

local function visit(player, district, visibility, alongsideBonus)
    local kind = district:GetType()
    if kind ~= datacenter and kind ~= tower then return end
    local x, y = district:GetX(), district:GetY()
    local plot = Map.GetPlot(x, y)
    if not plot then return end
    local index = plot:GetIndex()
    watched[index] = true
    if not visibility:IsRevealed(x, y) or not district:IsComplete()
        or plot:GetOwner() ~= player:GetID() then return end
    local city = district:GetCity()
    if city then
        draw(index, output(player, city, district), alongsideBonus, visibility:IsVisible(x, y))
    end
end

local function refresh()
    pool:ResetInstances()
    watched = {}
    if suspended or not UI.IsInGame() then return end
    local alongsideBonus = UILens.IsLayerOn(adjacency) or UILens.IsLayerOn(empire)
    local show = UserConfiguration.ShowMapYield() or UI.GetHeadSelectedCity() ~= nil
        or alongsideBonus or UILens.IsLayerOn(citizens) or UILens.IsLayerOn(cityYields)
        or UILens.IsLayerOn(yields) or UI.GetInterfaceMode() == InterfaceModeTypes.DISTRICT_PLACEMENT
    if not show then return end

    local observer = Game.GetLocalObserver()
    local visibility = observer and PlayerVisibilityManager.GetPlayerVisibility(observer)
    if not visibility then return end
    for _, player in ipairs(Game.GetPlayers()) do
        for _, district in player:GetDistricts():Members() do
            visit(player, district, visibility, alongsideBonus)
        end
    end
end

-- The yield hotkey changes the lens before writing the option. Coalesce
-- both notifications and all same-frame district/building changes.
local function changed()
    ContextPtr:RequestRefresh()
end

-- Ignore unrelated service markers, but keep the coordinate-only removal path.
local sources = {BUILDING_A27_COMPUTE_CENTER = true, BUILDING_RESEARCH_LAB = true}
for _, name in pairs(markers) do sources[name] = true end

local function buildingChanged(_, _, buildingIndex)
    local row = buildingIndex ~= nil and GameInfo.Buildings[buildingIndex]
    if not row or not row.BuildingType or sources[row.BuildingType] then changed() end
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
    {Events.LoadGameViewStateDone, resume}, {Events.LoadScreenClose, resume},
    {Events.LocalPlayerChanged, changed}, {Events.WorldRenderViewChanged, changed},
    {Events.UserOptionChanged, changed}, {Events.UserOptionsActivated, changed},
    {Events.CitySelectionChanged, changed}, {Events.InterfaceModeChanged, changed},
    {Events.LensLayerOn, changed}, {Events.LensLayerOff, changed},
    {Events.PlotVisibilityChanged, visibilityChanged},
    {Events.DistrictAddedToMap, changed}, {Events.DistrictRemovedFromMap, changed},
    {Events.DistrictBuildProgressChanged, changed}, {Events.DistrictPillaged, changed},
    {Events.BuildingAddedToMap, buildingChanged}, {Events.BuildingRemovedFromMap, buildingChanged},
    {Events.BuildingChanged, buildingChanged}, {Events.CityPowerChanged, changed},
    {Events.ResearchCompleted, changed}, {Events.CityTransfered, changed},
    {Events.CityRemovedFromMap, changed}, {Events.TurnBegin, changed},
    {Events.LocalPlayerTurnBegin, changed},
    {Events.BeginWonderReveal, pause}, {Events.EndWonderReveal, resume},
}
ContextPtr:SetRefreshHandler(refresh)
ContextPtr:SetInitHandler(function()
    -- Follow the native map's bulk hide/show and stay below the HUD and menus.
    local world = ContextPtr:LookUpControl("/InGame/WorldViewControls")
    if world then ContextPtr:ChangeParent(world) end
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
