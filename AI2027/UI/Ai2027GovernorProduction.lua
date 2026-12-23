-- Native production adapter for supervised cities. Never issues purchase, policy,
-- research or network operations. Only this module submits a governor build.
A27GovernorProduction = {}
local R, G, P = A27GovernorProduction, A27Governor, A27GovernorPlanner
local Stage = A27Core.STAGES
local projects = {
    CAMPUS = "SCIENCE", THEATER = "CULTURE", COMMERCIAL_HUB = "GOLD", HARBOR = "GOLD",
    HOLY_SITE = "FAITH", INDUSTRIAL_ZONE = "PRODUCTION", ENCAMPMENT = "MILITARY",
}

function R.Empty(city)
    local queue = city:GetBuildQueue()
    -- Hashes can be signed. An unknown item, paused head or pending second item
    -- belongs to the player just as much as a recognized building does.
    return queue and queue:GetCurrentProductionTypeHash() == 0 and queue:GetSize() == 0
end

local function Forces(player, city)
    local id, nearby, threat = player:GetID(), 0, false
    local visibility = PlayersVisibility[id]
    for _, otherID in ipairs(PlayerManager.GetAliveIDs()) do
        if id == otherID or player:GetDiplomacy():IsAtWarWith(otherID) then
            for _, unit in Players[otherID]:GetUnits():Members() do
                local x, y = unit:GetX(), unit:GetY()
                if (id == otherID or (visibility and visibility:IsVisible(x, y)))
                    and Map.GetPlotDistance(x, y, city:GetX(), city:GetY()) <= 4
                    and unit:GetCombat() > 0 then
                    if id == otherID then nearby = nearby + 1 else threat = true end
                end
            end
        end
    end
    return threat, nearby
end

local function Context(player, city, mode, stage)
    local growth, power = city:GetGrowth(), city:GetPower()
    local treasury, citizens = player:GetTreasury(), city:GetCitizens()
    local favored, ignored = {}, {}
    for row in GameInfo.Yields() do
        local key = row.YieldType:sub(7)
        favored[key] = citizens:IsFavoredYield(row.Index)
        ignored[key] = citizens:IsDisfavoredYield(row.Index)
    end
    local threat, nearby = Forces(player, city)
    return {
        mode = mode, stage = stage, weights = P.Weights(mode, favored, ignored),
        room = growth:GetHousing() - city:GetPopulation(), food = growth:GetFoodSurplus(),
        amenities = growth:GetAmenities() - growth:GetAmenitiesNeeded(),
        powered = not power or power:IsFullyPowered(), threat = threat, nearby = nearby,
        deficit = treasury:GetGoldYield() < treasury:GetTotalMaintenance(),
        rate = math.max(1, city:GetYield(GameInfo.Yields.YIELD_PRODUCTION.Index)),
    }
end

local function Legal(city, params)
    return CityManager.CanStartOperation(city, CityOperationTypes.BUILD, params, true)
end

local function Build(key, hash)
    -- Append is safe if a human order arrives between the empty check and dispatch.
    return {[CityOperationTypes.PARAM_INSERT_MODE] = CityOperationTypes.VALUE_APPEND, [key] = hash}
end

local function Housing(row, plot)
    local appeal = plot:GetAppeal()
    for change in GameInfo.AppealHousingChanges() do
        if row.DistrictType == change.DistrictType and appeal >= change.MinimumValue then
            return (row.Housing or 0) + change.AppealChange
        end
    end
    return row.Housing or 0
end

local function Site(city, row, family, ctx, params)
    local targets = CityManager.GetOperationTargets(city, CityOperationTypes.BUILD, params)
    local plots = targets and targets[CityOperationResults.PLOTS]
    local best, bestID, score, homes
    local yield = family.yield and GameInfo.Yields["YIELD_" .. family.yield]
    for _, id in ipairs(plots or {}) do
        local plot = Map.GetPlotByIndex(id)
        if plot and plot:GetWorkerCount() == 0 and plot:GetResourceType() < 0
            and plot:GetImprovementType() < 0 then
            local adj = yield and plot:GetAdjacencyYield(city:GetOwner(), city:GetID(),
                row.Index, yield.Index) or 0
            local lost = 0
            for y in GameInfo.Yields() do lost = lost + plot:GetYield(y.Index) end
            local housing = family.housing and Housing(row, plot) or 0
            local value = P.Site(adj, lost, ctx.stage) + housing
            if not score or value > score or (value == score and id < bestID) then
                params[CityOperationTypes.PARAM_X] = plot:GetX()
                params[CityOperationTypes.PARAM_Y] = plot:GetY()
                if Legal(city, params) then best, bestID, score, homes = plot, id, value, housing end
            end
        end
    end
    if not best then return nil end
    params[CityOperationTypes.PARAM_X] = best:GetX()
    params[CityOperationTypes.PARAM_Y] = best:GetY()
    return score, homes
end

local function Districts(city, ctx, items, catalog)
    local queue, districts = city:GetBuildQueue(), city:GetDistricts()
    for row in GameInfo.Districts() do
        local name = row.DistrictType
        local base = catalog.base[name] or name
        local family = A27Planner.DISTRICTS[base]
        if family and base ~= A27Planner.ARRAY and not row.InternalOnly
            and queue:CanProduce(row.Hash, false, true) then
            local resume = queue:HasBeenPlaced(row.Hash)
            local params = Build(CityOperationTypes.PARAM_DISTRICT_TYPE, row.Hash)
            local score, homes = 0, 0
            if not resume then
                if districts:HasDistrict(row.Index) and not (family.housing and ctx.room <= 1) then
                    score = nil
                else
                    score, homes = Site(city, row, family, ctx, params)
                end
            end
            if score and Legal(city, params) then
                local yields = {}
                if family.yield then yields[family.yield] = family.fixed or math.max(1, 2 + score) end
                items[#items + 1] = {kind = "DISTRICT", name = name, base = base, params = params,
                    yields = yields, housing = homes and homes > 0 and homes or family.housing,
                    amenities = family.amenities,
                    turns = queue:GetTurnsLeft(name), resume = resume,
                    repair = districts:IsPillaged(row.Index), maintenance = row.Maintenance}
            end
        end
    end
end

local function LocalPower(player, name)
    if name == "BUILDING_A27_SOLAR_ROOFS" then return true end
    local spec = GameInfo.Buildings_XP2[name]
    local fuel = spec and spec.ResourceTypeConvertedToPower
    local resource = fuel and GameInfo.Resources[fuel]
    return resource and player:GetResources():GetResourceAmount(resource.Index) > 0
end

local function AllowedPlant(player, name)
    local spec = GameInfo.Buildings_XP2[name]
    return not spec or (not spec.NuclearReactor
        and (not spec.ResourceTypeConvertedToPower or LocalPower(player, name)))
end

local function DistrictLocation(city, districtType, base)
    for _, district in city:GetDistricts():Members() do
        local row = GameInfo.Districts[district:GetType()]
        if row and (base[row.DistrictType] or row.DistrictType) == districtType then
            return district:GetX(), district:GetY()
        end
    end
end

-- Count additional cities that could use this regional building. A second copy of
-- the same building covering an already served city is not a second benefit.
local function RegionalReach(player, city, row, base, requests)
    local range = row.RegionalRange or 0
    if range <= 0 then return 0 end
    local x, y = DistrictLocation(city, row.PrereqDistrict, base)
    if not x then return 0 end
    local targets, sources = {}, {}
    for _, other in player:GetCities():Members() do
        if other:GetID() ~= city:GetID() then
            if Map.GetPlotDistance(x, y, other:GetX(), other:GetY()) <= range then
                targets[#targets + 1] = other
            end
            local buildings = other:GetBuildings()
            -- Earlier cities in this batch may still have an empty native queue.
            local current = other:GetBuildQueue():GetCurrentProductionTypeHash()
            local pending = current == 0 and requests and requests[other:GetID()]
            if (buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Hash))
                or current == row.Hash or (pending and pending.name == row.BuildingType) then
                local sx, sy = DistrictLocation(other, row.PrereqDistrict, base)
                if sx then sources[#sources + 1] = {x = sx, y = sy} end
            end
        end
    end
    local count = 0
    for _, target in ipairs(targets) do
        local covered = false
        for _, source in ipairs(sources) do
            if Map.GetPlotDistance(source.x, source.y, target:GetX(), target:GetY()) <= range then
                covered = true
                break
            end
        end
        if not covered then count = count + 1 end
    end
    return count
end

local catalog
local function Catalog()
    if catalog then return catalog end
    local base, children, requires, buildings = {}, {}, {}, {}
    for row in GameInfo.DistrictReplaces() do
        base[row.CivUniqueDistrictType] = row.ReplacesDistrictType
    end
    for row in GameInfo.BuildingReplaces() do
        base[row.CivUniqueBuildingType] = row.ReplacesBuildingType
    end
    for row in GameInfo.BuildingPrereqs() do
        local name = row.Building
        requires[name] = requires[name] or {}
        table.insert(requires[name], row.PrereqBuilding)
    end
    for row in GameInfo.Buildings() do
        local name = row.BuildingType
        if not row.InternalOnly and not row.IsWonder and not row.MustPurchase
            and not row.RequiresPlacement and name ~= A27Planner.TRANSMITTER then
            buildings[#buildings + 1] = row
            for _, parent in ipairs(requires[name] or {row.PrereqDistrict}) do
                children[parent] = children[parent] or {}
                table.insert(children[parent], row)
            end
        end
    end
    catalog = {base = base, children = children, buildings = buildings}
    return catalog
end

local function Building(player, city, ctx, row, params)
    local name, queue = row.BuildingType, city:GetBuildQueue()
    local yields = {}
    for y in GameInfo.Yields() do
        yields[y.YieldType:sub(7)] = city:GetBuildingPotentialYield(row.Hash, y.YieldType, ctx.powered)
    end
    local turns = params and queue:GetTurnsLeft(row.Hash)
        or math.ceil(queue:GetBuildingCost(row.Index) / ctx.rate)
    return {name = name, base = catalog.base[name] or name, kind = "BUILDING", params = params,
        yields = yields, turns = turns, housing = row.Housing, amenities = row.Entertainment,
        defense = (row.OuterDefenseHitPoints or 0) > 0, maintenance = row.Maintenance,
        power = LocalPower(player, name), repair = city:GetBuildings():IsPillaged(row.Hash),
        neighbors = ctx.stage == Stage.SI and RegionalReach(player, city, row, catalog.base, ctx.requests) or 0}
end

local function Expand(item, player, city, ctx, depth)
    if depth <= 0 then return end
    for _, row in ipairs(catalog.children[item.base] or {}) do
        local tech = row.PrereqTech and GameInfo.Technologies[row.PrereqTech]
        local civic = row.PrereqCivic and GameInfo.Civics[row.PrereqCivic]
        if not row.TraitType and not row.EnabledByReligion and AllowedPlant(player, row.BuildingType)
            and not city:GetBuildings():HasBuilding(row.Index)
            and (not tech or player:GetTechs():HasTech(tech.Index))
            and (not civic or player:GetCulture():HasCivic(civic.Index)) then
            local child = Building(player, city, ctx, row)
            item.children = item.children or {}
            table.insert(item.children, child)
            Expand(child, player, city, ctx, depth - 1)
        end
    end
end

local function Units(city, ctx, items)
    -- Do not fill the map with units in peacetime or keep building into a full garrison.
    if ctx.nearby >= (ctx.threat and 4 or 2) or (not ctx.threat and ctx.mode ~= "MILITARY") then return end
    local queue = city:GetBuildQueue()
    for row in GameInfo.Units() do
        if row.Domain == "DOMAIN_LAND" and row.FormationClass == "FORMATION_CLASS_LAND_COMBAT"
            and not row.MustPurchase and (row.Combat or 0) > 0 then
            local unit = {UnitType = row.Hash,
                MilitaryFormationType = MilitaryFormationTypes.STANDARD_MILITARY_FORMATION}
            local params = Build(CityOperationTypes.PARAM_UNIT_TYPE, row.Hash)
            if queue:CanProduce(unit, false, true) and Legal(city, params) then
                items[#items + 1] = {kind = "UNIT", name = row.UnitType, params = params,
                    combat = math.max(row.Combat, row.RangedCombat or 0),
                    turns = queue:GetTurnsLeft(row.Hash), maintenance = row.Maintenance}
            end
        end
    end
end

function R.Plan(player, city, mode, stage, requests)
    local ctx, queue, items = Context(player, city, mode, stage), city:GetBuildQueue(), {}
    ctx.requests = requests
    local data = Catalog()
    for _, row in ipairs(data.buildings) do
        if queue:CanProduce(row.Hash, false, true) and AllowedPlant(player, row.BuildingType) then
            local params = Build(CityOperationTypes.PARAM_BUILDING_TYPE, row.Hash)
            if Legal(city, params) then
                items[#items + 1] = Building(player, city, ctx, row, params)
            end
        end
    end
    Districts(city, ctx, items, data)
    for _, item in ipairs(items) do Expand(item, player, city, ctx, stage - Stage.AGENTIC) end
    Units(city, ctx, items)
    local choice, reason = P.Choose(items, ctx)
    if choice then return choice, reason end

    -- A mature city can keep contributing without volunteering for policy changes,
    -- victory projects, nuclear weapons or an unwanted transfer of power.
    local fallback = {}
    for district, yield in pairs(projects) do
        local row = GameInfo.Projects["PROJECT_ENHANCE_DISTRICT_" .. district]
        if row and (district ~= "INDUSTRIAL_ZONE" or not ctx.powered or mode == "INDUSTRY")
            and queue:CanProduce(row.Hash, false, true) then
            local params = Build(CityOperationTypes.PARAM_PROJECT_TYPE, row.Hash)
            if Legal(city, params) then
                fallback[#fallback + 1] = {name = row.ProjectType, kind = "PROJECT",
                    params = params, turns = queue:GetTurnsLeft(row.ProjectType),
                    power = district == "INDUSTRIAL_ZONE", yields = {[yield] = 1}}
            end
        end
    end
    return P.Choose(fallback, ctx)
end

function R.Submit(player, city, mode, stage, requests)
    if not R.Empty(city) then return nil, "QUEUE" end
    local choice, reason = R.Plan(player, city, mode, stage, requests)
    if not choice or not Legal(city, choice.params) then return nil, "NONE" end
    if city:GetOwner() ~= Game.GetLocalPlayer() or not player:IsTurnActive()
        or G.Network(city) or G.Read(city) ~= mode or not R.Empty(city) then return nil, "QUEUE" end
    CityManager.RequestOperation(city, CityOperationTypes.BUILD, choice.params)
    return choice.name, reason
end

return R
