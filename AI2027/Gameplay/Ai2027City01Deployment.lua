-- Shared by the Awakening and ordinary gameplay script contexts.
A27City01Deployment = {}
local D = A27City01Deployment
local MISSING = "A27_CITY01_OPENING_MISSING"

local COLONY_VARIANTS = {
    "BUILDING_A27_CITY01_COLONY_CROWN",
    "BUILDING_A27_CITY01_COLONY_SPIRE",
    "BUILDING_A27_CITY01_COLONY_GATE",
    "BUILDING_A27_CITY01_COLONY_HALO",
}

-- Keep the original four labels as the first sign set on each skyline.
-- Look for an explicit sign marker before a legacy unsuffixed marker.
local COLONY_MARKERS, BASE_MARKERS = {}, {}
for _, base in ipairs(COLONY_VARIANTS) do
    for i = 1, 4 do
        local marker = base .. "_H" .. i
        COLONY_MARKERS[#COLONY_MARKERS + 1] = marker
        BASE_MARKERS[marker] = base
    end
    COLONY_MARKERS[#COLONY_MARKERS + 1] = base
    BASE_MARKERS[base] = base
end
local DISPLAY = "A27_CITY01_COLONY_MARKER"

local function SyncSeed()
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, seed = pcall(GameConfiguration.GetValue, "GAME_SYNC_RANDOM_SEED")
        if ok and type(seed) == "number" then return math.floor(seed) end
    end
    return 0
end

local function Projection(city, base, seed)
    -- The plot never changes on a transfer. Mix both coordinates with the
    -- synchronized seed independently of founding order or the gameplay RNG.
    local v = (seed % 32749 + city:GetX() * 1031 + city:GetY() * 2029) % 32749
    local index = ((v * (v + 1777) + 104729) % 32749) % 5
    if index == 0 then return base end
    local marker = base .. "_H" .. index
    return GameInfo.Buildings[marker] and marker or base
end

local CAPITAL_STAGES = {
    "BUILDING_A27_CITY01_STAGE_1",
    "BUILDING_A27_CITY01_STAGE_2",
    "BUILDING_A27_CITY01_STAGE_3",
}

local function SetCapitalStage(city, setBuilding, stage)
    for i, marker in ipairs(CAPITAL_STAGES) do
        if i ~= stage then setBuilding(city, marker, false) end
    end
    if stage then setBuilding(city, CAPITAL_STAGES[stage], true) end
end

-- Only the original City 01 calls this. Awakening and the emergent city
-- start fully grown. Custom games pass their current growth stage.
function D.ClearColonyVariants(city, setBuilding, stage)
    for _, marker in ipairs(COLONY_MARKERS) do
        if GameInfo.Buildings[marker] then setBuilding(city, marker, false) end
    end
    if city:GetProperty(DISPLAY) then city:SetProperty(DISPLAY, nil) end
    SetCapitalStage(city, setBuilding, stage or 3)
end

-- The property distinguishes a saved first sign set from a pre-hologram city.
-- It also restores the assignment if a transfer stripped the hidden building.
function D.EnsureColonyVariant(city, playerID, setBuilding)
    SetCapitalStage(city, setBuilding, nil)
    local buildings = city:GetBuildings()
    local saved = city:GetProperty(DISPLAY)
    local selected
    if BASE_MARKERS[saved] and GameInfo.Buildings[saved] then selected = saved end
    local existing = {}
    for _, marker in ipairs(COLONY_MARKERS) do
        local row = GameInfo.Buildings[marker]
        if row and buildings:HasBuilding(row.Index) then
            existing[#existing + 1] = marker
            if not selected then
                if BASE_MARKERS[marker] == marker then
                    selected = Projection(city, marker, SyncSeed())
                else
                    selected = marker
                end
            end
        end
    end
    local key, seq
    if not selected then
        -- Only a newly assigned skyline advances the four-city sequence.
        key = "A27_CITY01_COLONY_SEQ_" .. tostring(playerID)
        local prior = Game:GetProperty(key)
        local seed = SyncSeed()
        seq = tonumber(prior) or seed % #COLONY_VARIANTS
        selected = Projection(city, COLONY_VARIANTS[seq % #COLONY_VARIANTS + 1], seed)
    end
    local row = GameInfo.Buildings[selected]
    if not row then return false end
    if not buildings:HasBuilding(row.Index)
        or (buildings.IsPillaged and buildings:IsPillaged(row.Index)) then
        if not setBuilding(city, selected, true) then return false end
    end
    -- Keep the previous skyline if the replacement cannot be created yet.
    for _, marker in ipairs(existing) do
        if marker ~= selected then setBuilding(city, marker, false) end
    end
    if saved ~= selected then city:SetProperty(DISPLAY, selected) end
    if key then Game:SetProperty(key, seq + 1) end
    return true
end

local function AtPlot(units, index, x, y)
    for _, unit in units:Members() do
        if unit:GetType() == index and unit:GetX() == x and unit:GetY() == y then
            return unit
        end
    end
end

-- Black Death and Civ Royale use the numeric index with PlayerUnits:Create.
-- Australia's UnitManager.InitUnit takes the unit type string instead.
function D.CreateAt(playerID, name, x, y)
    local row = GameInfo.Units[name]
    if not row or row.Index == nil then return nil end
    local units = Players[playerID]:GetUnits()
    if units.Create then
        local ok, unit = pcall(units.Create, units, row.Index, x, y)
        if ok and unit then return unit end
        -- Never issue a second grant if the first call mutated the map.
        unit = AtPlot(units, row.Index, x, y)
        if unit then return unit end
    end
    if UnitManager and UnitManager.InitUnit then
        local ok, unit = pcall(UnitManager.InitUnit, playerID, name, x, y)
        if ok and unit then return unit end
        return AtPlot(units, row.Index, x, y)
    end
end

local function OpenLand(plot, playerID)
    local owner = plot:GetOwner()
    if owner ~= -1 and owner ~= playerID then return false end
    if plot:IsWater() or plot:IsImpassable() or (plot.IsCity and plot:IsCity())
        or (plot.IsMountain and plot:IsMountain())
        or (plot.IsNaturalWonder and plot:IsNaturalWonder())
        or (plot.GetDistrictType and (plot:GetDistrictType() or -1) >= 0) then
        return false
    end
    -- Arc Line improvements can host units. Use the native plot directly,
    -- without relying on a desktop Lua global table in the gameplay context.
    return not (plot.IsUnit and plot:IsUnit())
        and not (plot.GetUnitCount and (plot:GetUnitCount() or 0) > 0)
end

function D.SpawnNear(playerID, name, cx, cy, opening)
    if not GameInfo.Units[name] or not Map or not Map.GetPlot then return nil end
    local rings = {{}, {}, {}}
    for dx = -3, 3 do
        for dy = -3, 3 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot then
                local ring = rings[Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())]
                if ring and OpenLand(plot, playerID) then ring[#ring + 1] = plot end
            end
        end
    end
    -- Keep the last adjacent hex for the player's choice on crowded starts.
    local reserved = opening and #rings[1] > 0 and table.remove(rings[1])
    for _, ring in ipairs(rings) do
        for _, plot in ipairs(ring) do
            local unit = D.CreateAt(playerID, name, plot:GetX(), plot:GetY())
            if unit then return unit end
        end
    end
    if reserved then return D.CreateAt(playerID, name, reserved:GetX(), reserved:GetY()) end
end

local function Describe(name, unit)
    if not unit then return name .. " failed" end
    return name .. "@(" .. unit:GetX() .. "," .. unit:GetY() .. ")"
end

-- Only failed grants are retried. Never infer a missing grant from a later
-- combat loss, a spent worker or an Overseer on its recharge cooldown.
function D.Opening(playerID, x, y, roster, retryRoster)
    local player = Players[playerID]
    local pending = roster or player:GetProperty(MISSING)
    if type(pending) ~= "table" or #pending == 0 then return end
    -- Drop discontinued grants from older saves without removing any deployed units.
    if retryRoster and not roster then
        local allowed, retained = {}, {}
        for _, name in ipairs(retryRoster) do allowed[name] = true end
        for _, name in ipairs(pending) do
            if allowed[name] then retained[#retained + 1] = name end
        end
        if #retained < #pending then
            player:SetProperty(MISSING, #retained > 0 and retained or nil)
            pending = retained
        end
    end
    local missing, results = {}, {}
    for _, name in ipairs(pending) do
        local unit = D.SpawnNear(playerID, name, x, y, true)
        if not unit then missing[#missing + 1] = name end
        results[#results + 1] = Describe(name, unit)
    end
    if roster or #missing < #pending then
        player:SetProperty(MISSING, #missing > 0 and missing or nil)
        print("[A27City01] opening " .. (#pending - #missing) .. "/" .. #pending
            .. " " .. table.concat(results, " "))
    end
    return #missing == 0
end

function D.Choose(playerID, hero, name, x, y)
    local unit = D.SpawnNear(playerID, name, x, y)
    print("[A27City01] Archon " .. hero .. " " .. Describe(name, unit))
    if not unit then return false end
    -- Publish the identity before clearing pending. A property-change listener
    -- can run before the UI unit collection has received the new unit.
    Game:SetProperty("A27_CITY01_MODE_HERO", hero)
    Game:SetProperty("A27_CITY01_HERO_UNIT_ID", unit:GetID())
    Game:SetProperty("A27_CITY01_HERO_CHOSEN", 1)
    Game:SetProperty("A27_CITY01_HERO_PENDING", 0)
    return true
end

-- TERRA-3. Keep the site flags independent of assignment. The governor
-- requirements grant and revoke the bonuses, including during reassignment.
local function Enabled(value)
    return value == true or value == 1
end

-- City district collections in Gameplay can expose lookup by type without
-- the UI iterator. Never include a neighboring city's districts.
local function CityDistricts(city)
    local api = city:GetDistricts()
    if api and api.Members then
        local iter, state, first = api:Members()
        if iter then return iter, state, first end
    end
    local found = {}
    if api and api.GetDistrictByType then
        for row in GameInfo.Districts() do
            local d = api:GetDistrictByType(row.Index)
            if d and d.GetType then found[#found + 1] = d end
        end
    else
        local owner = Players[city:GetOwner()]
        local all = owner and owner.GetDistricts and owner:GetDistricts()
        if all and all.Members then
            for _, d in all:Members() do
                local plot = Map.GetPlot(d:GetX(), d:GetY())
                local host = plot and Cities.GetPlotPurchaseCity(plot)
                if host and host:GetOwner() == city:GetOwner() and host:GetID() == city:GetID() then
                    found[#found + 1] = d
                end
            end
        end
    end
    return ipairs(found)
end

local function Complete(city, d)
    if d.IsComplete then return d:IsComplete() end
    local districts = city:GetDistricts()
    return districts.HasDistrict and districts:HasDistrict(d:GetType(), false, false)
end

local function WonderSite(city, queue, wonder)
    -- A wonder's district can exist before the plot exposes its building ID.
    -- Multiple unfinished wonders can coexist, so match the active item.
    local district = GameInfo.Districts.DISTRICT_WONDER
    if not district then return end
    for dx = -3, 3 do
        for dy = -3, 3 do
            local plot = Map.GetPlotXYWithRangeCheck(city:GetX(), city:GetY(), dx, dy, 3)
            if plot and plot:GetDistrictType() == district.Index then
                local owner = Cities.GetPlotPurchaseCity(plot)
                if owner and owner:GetOwner() == city:GetOwner() and owner:GetID() == city:GetID() then
                    if plot.GetWonderType and plot:GetWonderType() == wonder.Index then
                        return plot
                    end
                    if queue.GetConstructionsAtLocation then
                        for _, id in ipairs(queue:GetConstructionsAtLocation(plot:GetIndex()) or {}) do
                            local row = GameInfo.Buildings[id]
                            if row and row.Index == wonder.Index then return plot end
                        end
                    end
                end
            end
        end
    end
end

local function SiteBonuses(city, queue)
    local current = queue.GetCurrentProductionTypeHash and queue:GetCurrentProductionTypeHash()
    if not current or current == 0 then
        current = queue.CurrentlyBuilding and queue:CurrentlyBuilding()
    end
    if not current or current == 0 then return 0, false end
    local district, building = GameInfo.Districts[current], GameInfo.Buildings[current]
    local wonder = building and Enabled(building.IsWonder)
    local site
    if wonder then
        site = WonderSite(city, queue, building)
    elseif district then
        for _, d in CityDistricts(city) do
            if d:GetType() == district.Index and not Complete(city, d) then
                site = d
                break
            end
        end
    end
    if not site then return 0, false end

    local count = 0
    for _, d in CityDistricts(city) do
        local row = GameInfo.Districts[d:GetType()]
        if row and row.DistrictType ~= "DISTRICT_WONDER" and Complete(city, d)
                and Map.GetPlotDistance(site:GetX(), site:GetY(), d:GetX(), d:GetY()) == 1 then
            if wonder then return 0, true end
            if row.DistrictType ~= "DISTRICT_CITY_CENTER" and Enabled(row.RequiresPopulation) then
                count = count + 1
                if count == 2 then break end
            end
        end
    end
    return count, false
end

local function SetSiteFlag(buildings, queue, name, active)
    local index = GameInfo.Buildings[name].Index
    if buildings:HasBuilding(index) == active then return end
    if active then queue:CreateBuilding(index) else buildings:RemoveBuilding(index) end
end

local function RefreshSite(city)
    local queue, buildings = city:GetBuildQueue(), city:GetBuildings()
    if not queue or not buildings then return end
    local neighbors, wonder = SiteBonuses(city, queue)
    SetSiteFlag(buildings, queue, "BUILDING_A27_TERRA_NEIGHBOR_1", neighbors >= 1)
    SetSiteFlag(buildings, queue, "BUILDING_A27_TERRA_NEIGHBOR_2", neighbors == 2)
    SetSiteFlag(buildings, queue, "BUILDING_A27_TERRA_WONDER_SITE", wonder)
end

-- This helper file also loads in Awakening. Subscribe only in the common
-- gameplay script, which runs for both scenarios and ordinary City 01 games.
if A27City01 and Events and GameInfo and GameInfo.Buildings
        and GameInfo.Buildings.BUILDING_A27_TERRA_WONDER_SITE then
    local updating = false
    local function MachineCities(id)
        local config = PlayerConfigurations[id]
        if config and config:GetCivilizationTypeName() == A27City01.CIV and Players[id] then
            return Players[id]:GetCities()
        end
    end
    local function CityChanged(id, cityID)
        if updating then return end
        local cities = MachineCities(id)
        local city = cities and cities:FindID(cityID)
        if city then
            updating = true
            RefreshSite(city)
            updating = false
        end
    end
    local function DistrictChanged(id, _, cityID)
        CityChanged(id, cityID)
    end
    local function RefreshCities(id)
        if updating then return end
        local cities = MachineCities(id)
        if cities then
            updating = true
            for _, city in cities:Members() do RefreshSite(city) end
            updating = false
        end
    end
    if Events.CityProductionChanged then Events.CityProductionChanged.Add(CityChanged) end
    if Events.CityProductionCompleted then Events.CityProductionCompleted.Add(CityChanged) end
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(DistrictChanged) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(DistrictChanged) end
    if Events.DistrictBuildProgressChanged then Events.DistrictBuildProgressChanged.Add(DistrictChanged) end
    if Events.TurnBegin then
        Events.TurnBegin.Add(function()
            for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do RefreshCities(id) end
        end)
    end
end

-- Machine governors. Only the common gameplay context subscribes. Promotion
-- properties come and go with establishment, so neither the UI nor the local
-- player determines benefits. Transient building amounts are reconciled from
-- current facts. Turn rewards and serial production use saved game properties.
if A27City01 and Events and GameInfo and GameInfo.Buildings
        and GameInfo.Buildings.BUILDING_A27_GOV_SERIAL then
    local prefix = "A27_GOV_"
    local function Machine(id)
        local cfg = PlayerConfigurations[id]
        if cfg and cfg:GetCivilizationTypeName() == A27City01.CIV then return Players[id] end
    end
    local function Active(city, key)
        local value = city:GetProperty(prefix .. key)
        return (tonumber(value) or 0) > 0
    end
    local function Marker(city, key, enabled)
        SetSiteFlag(city:GetBuildings(), city:GetBuildQueue(),
            "BUILDING_A27_GOV_" .. key, enabled == true)
    end
    local bits = {1, 2, 4, 8, 16, 32, 64}
    local function Amount(city, key, n, high)
        for _, bit in ipairs(bits) do
            if bit > high then break end
            Marker(city, key .. "_" .. bit, math.floor(n / bit) % 2 == 1)
        end
    end
    local function Distance(a, b)
        return Map.GetPlotDistance(a:GetX(), a:GetY(), b:GetX(), b:GetY())
    end
    local function SameCity(a, b)
        return a and b and a:GetOwner() == b:GetOwner() and a:GetID() == b:GetID()
    end
    local function Intact(city, d)
        return Complete(city, d) and not (d.IsPillaged and d:IsPillaged())
    end
    local function Works(city, kind)
        local row, b = GameInfo.Buildings[kind], city:GetBuildings()
        return row and b:HasBuilding(row.Index) and not (b.IsPillaged and b:IsPillaged(row.Index))
    end
    local robots
    local function MilitaryRobot(row)
        if not row then return false end
        if not robots then
            robots = {}
            for t in GameInfo.TypeTags() do
                if t.Tag == "CLASS_A27_ROBOT" then robots[t.Type] = true end
            end
        end
        return robots[row.UnitType] and math.max(row.Combat or 0, row.RangedCombat or 0,
            row.Bombard or 0) > 0
    end

    -- FORGE. The previous eligible completion is tied to this owner and city.
    -- An empty queue between two copies does not count as a different build.
    local function Eligible(row)
        return MilitaryRobot(row) and (row.MaxPlayerInstances or -1) < 0
            and (row.MaxWorldInstances or -1) < 0 and not Enabled(row.FoundCity)
            and not row.TraitType
    end
    local function Production(city)
        local q = city:GetBuildQueue()
        local h = q.GetCurrentProductionTypeHash and q:GetCurrentProductionTypeHash()
        if not h or h == 0 then h = q.CurrentlyBuilding and q:CurrentlyBuilding() end
        if h and h ~= 0 and h ~= -1 and h ~= "" and h ~= "NONE" then return h end
    end
    local function Series(city, completed)
        local name = prefix .. "MODEL"
        local previous = city:GetProperty(name)
        local model = previous
        local current = Production(city)
        if not Active(city, "FORGE_SERIAL") then
            model = nil
        elseif completed ~= nil then
            local row = GameInfo.Units[completed]
            model = Eligible(row) and (city:GetOwner() .. "/" .. row.UnitType) or nil
        end
        local row = current and GameInfo.Units[current]
        if current and (not Eligible(row) or model ~= city:GetOwner() .. "/" .. row.UnitType) then
            model = nil
        end
        if previous ~= model then city:SetProperty(name, model) end
        Marker(city, "SERIAL", current ~= nil and model ~= nil)
    end
    local function Catchment(city)
        local plots = Map.GetCityPlots and Map.GetCityPlots()
        if plots and plots.GetPurchasedPlots then return plots:GetPurchasedPlots(city) end
        local result = {}
        for dx = -3, 3 do
            for dy = -3, 3 do
                local plot = Map.GetPlotXYWithRangeCheck(city:GetX(), city:GetY(), dx, dy, 3)
                if plot and SameCity(city, Cities.GetPlotPurchaseCity(plot)) then
                    result[#result + 1] = plot:GetIndex()
                end
            end
        end
        return result
    end
    local function Salvage(city)
        if not Active(city, "FORGE_SALVAGE") then return 0 end
        local count = 0
        for _, index in ipairs(Catchment(city)) do
            local plot = Map.GetPlotByIndex(index)
            local imp = GameInfo.Improvements[plot:GetImprovementType()]
            if imp and (imp.ImprovementType == "IMPROVEMENT_MINE"
                    or imp.ImprovementType == "IMPROVEMENT_QUARRY")
                    and plot:GetWorkerCount() > 0 and not plot:IsImprovementPillaged()
                    and (not Cities.GetPlotWorkingCity or SameCity(city, Cities.GetPlotWorkingCity(index))) then
                count = count + 1
                if count == 6 then break end
            end
        end
        return count
    end

    -- HEURIST. Count the host's operating sources, never the empire's total
    -- and never the extra points supplied by this promotion itself.
    local research = {
        DISTRICT_A27_DATACENTER = true, DISTRICT_A27_ANTHROCOMPUTE_TOWER = true,
        DISTRICT_CAMPUS = true,
    }
    local function ScientistPoints(city, districts)
        local n = 0
        for row in GameInfo.District_GreatPersonPoints() do
            if row.GreatPersonClassType == "GREAT_PERSON_CLASS_SCIENTIST"
                    and districts[row.DistrictType] then n = n + row.PointsPerTurn end
        end
        for row in GameInfo.Building_GreatPersonPoints() do
            if row.GreatPersonClassType == "GREAT_PERSON_CLASS_SCIENTIST"
                    and not row.BuildingType:find("^BUILDING_A27_GOV_")
                    and Works(city, row.BuildingType) then n = n + row.PointsPerTurn end
        end
        return math.min(127, n)
    end
    local function DistrictBenefits(city)
        local peer = Active(city, "HEURIST_PEER")
        local questions = Active(city, "HEURIST_QUESTIONS")
        local immersion = Active(city, "SYNTH_VR")
        local districts, workers = {}, 0
        if peer or questions or immersion then
            for _, d in CityDistricts(city) do
                local row = GameInfo.Districts[d:GetType()]
                if row and Intact(city, d) then
                    districts[row.DistrictType] = true
                    if peer and research[row.DistrictType] then
                        workers = workers + Map.GetPlot(d:GetX(), d:GetY()):GetWorkerCount()
                    end
                end
            end
        end
        Amount(city, "PEER", math.min(4, workers), 4)
        Amount(city, "SCIENCE", questions and ScientistPoints(city, districts) or 0, 64)
        Marker(city, "VR", immersion and (districts.DISTRICT_ENTERTAINMENT_COMPLEX
            or districts.DISTRICT_WATER_ENTERTAINMENT_COMPLEX))
    end
    local function Project(id, cityID, projectID, _, _, _, cancelled)
        local player, row = Machine(id), GameInfo.Projects[projectID]
        if not player or Enabled(cancelled) or not row or not research[row.PrereqDistrict] then return end
        local city = player:GetCities():FindID(cityID)
        if not city or not Active(city, "HEURIST_PARALLEL") then return end
        local q = city:GetBuildQueue()
        local cost = q.GetProjectCost and q:GetProjectCost(row.Index) or row.Cost
        local techs = player:GetTechs()
        if cost and cost > 0 then techs:ChangeCurrentResearchProgress(math.min(60, math.floor(cost / 5))) end
    end

    -- AEGIS. Toggle the defensive ability as units cross city boundaries.
    -- The combat requirement separately disallows its use when attacking.
    local function Walls(city)
        for _, d in CityDistricts(city) do
            if d:GetType() == GameInfo.Districts.DISTRICT_CITY_CENTER.Index
                    and d.GetMaxDamage and d.GetDamage and DefenseTypes then
                local outer = DefenseTypes.DISTRICT_OUTER
                return d, d:GetMaxDamage(outer), d:GetDamage(outer)
            end
        end
        return nil, 0, 0
    end
    local function Watch(unit, city)
        local key = prefix .. "WATCHING"
        local was = unit:GetProperty(key) == 1
        local on = false
        if city and Distance(unit, city) <= 2 then
            local plot = Map.GetPlot(unit:GetX(), unit:GetY())
            on = plot and SameCity(city, Cities.GetPlotPurchaseCity(plot)) or false
        end
        if on ~= was and unit:GetAbility() then
            unit:GetAbility():ChangeAbilityCount("ABILITY_A27_AEGIS_WATCH", on and 1 or -1)
            unit:SetProperty(key, on and 1 or nil)
        end
    end
    local function Moved(id, unitID)
        local player = Machine(id)
        local unit = player and player:GetUnits():FindID(unitID)
        if not unit then return end
        local plot = Map.GetPlot(unit:GetX(), unit:GetY())
        local city = plot and Cities.GetPlotPurchaseCity(plot)
        if city and city:GetOwner() == id and Active(city, "AEGIS_WATCH") then
            local _, maximum, damage = Walls(city)
            if maximum > damage then return Watch(unit, city) end
        end
        Watch(unit, nil)
    end
    local function Defense(player, city, tick)
        local defended, heal
        if city then
            local wall, maximum, damage = Walls(city)
            if maximum > damage then
                defended = city
                local key = prefix .. "REPAIRED"
                if tick and damage * 2 > maximum and Active(city, "AEGIS_REDOUBT")
                        and tick >= (player:GetProperty(key) or -10) + 10 then
                    local amount = math.floor(maximum / 4)
                    if wall.ChangeDamage then
                        wall:ChangeDamage(DefenseTypes.DISTRICT_OUTER, -amount)
                    elseif wall.SetDamage then
                        wall:SetDamage(DefenseTypes.DISTRICT_OUTER, damage - amount)
                    end
                    if wall:GetDamage(DefenseTypes.DISTRICT_OUTER) < damage then
                        player:SetProperty(key, tick)
                    end
                end
            end
            heal = tick and Active(city, "AEGIS_TRIAGE")
        end
        if city or player:GetProperty(prefix .. "WATCH_ACTIVE") == 1 then
            for _, unit in player:GetUnits():Members() do
                Watch(unit, defended)
                if heal and Distance(unit, city) <= 2 and MilitaryRobot(GameInfo.Units[unit:GetType()])
                        and unit:GetDamage() > 0 then
                    unit:ChangeDamage(-math.min(15, unit:GetDamage()))
                end
            end
            if (player:GetProperty(prefix .. "WATCH_ACTIVE") == 1) ~= (city ~= nil) then
                player:SetProperty(prefix .. "WATCH_ACTIVE", city and 1 or nil)
            end
        end
    end
    -- LEDGER. Each foreign route can be converted only once. Domestic
    -- connections are undirected, but a second hop never qualifies.
    local function Trade(city, hub, connected)
        local trade = city.GetTrade and city:GetTrade()
        local foreign = 0
        for _, route in ipairs(trade and trade.GetOutgoingRoutes and trade:GetOutgoingRoutes() or {}) do
            if route.DestinationCityPlayer ~= city:GetOwner() then
                foreign = foreign + 1
            elseif hub then
                if city:GetID() == hub then connected[route.DestinationCityID] = true end
                if route.DestinationCityID == hub then connected[city:GetID()] = true end
            end
        end
        Amount(city, "ROUTES", Active(city, "LEDGER_CONVERT") and math.min(4, foreign) or 0, 4)
    end
    local balances, spent = {}, {}
    local function Treasury(id, yieldID, balance)
        if yieldID ~= GameInfo.Yields.YIELD_GOLD.Index or not Machine(id) then return end
        spent[id] = math.max(0, (balances[id] or balance) - balance)
        balances[id] = balance
    end
    local function Purchase(id, cityID, _, _, category, item)
        local player = Machine(id)
        if not player then return end
        local treasury = player:GetTreasury()
        local gold = treasury:GetGoldBalance()
        -- TreasuryChanged can precede or follow CityMadePurchase. Check the
        -- debit so Faith purchases never receive a Credit rebate.
        local paid = math.max(0, (balances[id] or gold) - gold, spent[id] or 0)
        balances[id], spent[id] = gold, 0
        local city = player:GetCities():FindID(cityID)
        if paid <= 0 or not city or not Active(city, "LEDGER_REFUND") then return end
        if EventSubTypes and (category == EventSubTypes.PLOT or category == EventSubTypes.DISTRICT) then
            return
        end
        local row = GameInfo.Units[item] or GameInfo.Buildings[item]
        if not row or Enabled(row.IsWonder) or Enabled(row.InternalOnly) then return end
        local wallet = city.GetGold and city:GetGold()
        if wallet and wallet.GetPurchaseCost then
            local quote = wallet:GetPurchaseCost(GameInfo.Yields.YIELD_GOLD.Index, row.Hash)
            if quote and quote > 0 and quote ~= paid then return end
        end
        local turn, key = Game.GetCurrentGameTurn(), prefix .. "REBATE"
        local used = player:GetProperty(key .. "_TURN") == turn and player:GetProperty(key) or 0
        local refund = math.min(120 - used, math.floor(paid * 15 / 100))
        if refund <= 0 then return end
        player:SetProperty(key .. "_TURN", turn)
        player:SetProperty(key, used + refund)
        treasury:ChangeGoldBalance(refund)
        balances[id], spent[id] = treasury:GetGoldBalance(), 0
    end

    -- SMYTHE. A city-state is never modified to pay the visiting player.
    -- Foreign posting effects are attached to the envoy owner's capital.
    local function Envoy(player)
        local manager = player.GetGovernors and player:GetGovernors()
        local row = GameInfo.Governors.GOVERNOR_A27_NEXUS
        if manager and manager.GetGovernor then return manager:GetGovernor(row.Hash) end
        if manager and manager.GetGovernorList then
            local _, list = manager:GetGovernorList()
            for _, governor in ipairs(list or {}) do
                if governor.GetType and governor:GetType() == row.Index then return governor end
            end
        end
    end

    -- The assignment event supplies the city first, then the governor owner.
    -- Persist it per player so simultaneous City 01 players never share posts.
    local function Posting(owner, cityID, id, kind, remove)
        local player = id and Machine(id)
        local row = GameInfo.Governors.GOVERNOR_A27_NEXUS
        if not player or (kind ~= row.Index and kind ~= row.Hash) then return end
        if remove and (player:GetProperty(prefix .. "HOST") ~= owner
                or player:GetProperty(prefix .. "HOST_CITY") ~= cityID) then return end
        local abroad = not remove and owner and owner >= 0 and owner ~= id
        player:SetProperty(prefix .. "HOST", abroad and owner or nil)
        player:SetProperty(prefix .. "HOST_CITY", abroad and cityID or nil)
    end

    local function ForeignPost(player)
        local governor = Envoy(player)
        local host
        if governor and governor.IsEstablished and governor.GetAssignedCity then
            if governor:IsEstablished() then host = governor:GetAssignedCity() end
        else
            local owner = player:GetProperty(prefix .. "HOST")
            local cityID = player:GetProperty(prefix .. "HOST_CITY")
            local posted = owner and Players[owner]
            local cities = posted and posted:GetCities()
            host = cities and cityID and cities:FindID(cityID)
            -- Promotion properties are active only once establishment completes.
            if host and not Active(host, "NEXUS_HOME") then host = nil end
        end
        if not host or host:GetOwner() == player:GetID() then return false, false, false end
        local minor = Players[host:GetOwner()]
        local influence = minor and minor.GetInfluence and minor:GetInfluence()
        local suzerain = influence and influence.GetSuzerain and influence:GetSuzerain() == player:GetID()
        local function Has(key, property)
            local row = GameInfo.GovernorPromotions["GOVERNOR_PROMOTION_A27_NEXUS_" .. key]
            if governor and governor.HasPromotion then return governor:HasPromotion(row.Hash) end
            return Active(host, property)
        end
        return Has("BROADCAST", "NEXUS_AGENT"), suzerain and Has("EXCHANGE", "NEXUS_LISTENING"),
            suzerain and Has("FIREWALL", "NEXUS_RECOGNITION")
    end
    local function Prisoners(player, proxy)
        local diplomacy = player.GetDiplomacy and player:GetDiplomacy()
        if not diplomacy or not diplomacy.GetNumSpiesCaptured then return end
        local current = diplomacy:GetNumSpiesCaptured()
        local key, turn = prefix .. "CAPTIVES", Game.GetCurrentGameTurn()
        local prior = player:GetProperty(key)
        if current == prior then return end
        player:SetProperty(key, current)
        if proxy and prior and current > prior and turn >= (player:GetProperty(key .. "_PAID") or -10) + 10 then
            player:SetProperty(key .. "_PAID", turn)
            player:GetInfluence():ChangeTokensToGive(1)
        end
    end

    -- SYNTH. Order equidistant neighbors by city ID for deterministic saves.
    local function Broadcast(source, cities)
        local nearby, share, channel = {}, 0, false
        if source then
            channel = Active(source, "SYNTH_CHANNEL")
            local happy = GameInfo.Happinesses.HAPPINESS_ECSTATIC
            if Active(source, "SYNTH_SIMULCAST") and source:GetGrowth():GetHappiness() == happy.Index then
                share = math.min(12, math.max(0, math.floor(source:GetYield(GameInfo.Yields.YIELD_CULTURE.Index) / 10)))
            end
            for _, city in ipairs(cities) do
                local distance = Distance(source, city)
                if distance > 0 and distance <= 6 then
                    nearby[#nearby + 1] = {id = city:GetID(), distance = distance}
                end
            end
            table.sort(nearby, function(a, b)
                if a.distance == b.distance then return a.id < b.id end
                return a.distance < b.distance
            end)
        end
        local rank = {}
        for i, pair in ipairs(nearby) do rank[pair.id] = i end
        for _, city in ipairs(cities) do
            local i = rank[city:GetID()]
            Marker(city, "CHANNEL", channel and i ~= nil)
            Amount(city, "SIGNAL", i and i <= 3 and share or 0, 8)
        end
    end

    local function Reconcile(player, tick)
        local api = player:GetCities()
        local cities, connected = {}, {}
        local hub, defender, source, proxy
        local offense, listening, recognition = ForeignPost(player)
        local capital = api.GetCapitalCity and api:GetCapitalCity()
        for _, city in api:Members() do
            cities[#cities + 1] = city
            if Active(city, "AEGIS_WATCH") then defender = city end
            if Active(city, "LEDGER_NETWORK") then hub = city:GetID() end
            if Active(city, "SYNTH_CHANNEL") or Active(city, "SYNTH_SIMULCAST") then source = city end
            if Active(city, "NEXUS_PROXY") then proxy = true end
            local home = Active(city, "NEXUS_HOME")
            local cap = SameCity(capital, city)
            Marker(city, "COVER", home)
            Marker(city, "COUNTERSPY", home and Active(city, "NEXUS_AGENT"))
            Marker(city, "OFFENSE", cap and offense)
            Marker(city, "LISTENING", cap and listening)
            Marker(city, "RECOGNITION", cap and recognition)
            Series(city)
            Amount(city, "MINE", Salvage(city), 4)
            DistrictBenefits(city)
        end
        for _, city in ipairs(cities) do Trade(city, hub, connected) end
        for _, city in ipairs(cities) do Marker(city, "CONNECTED", connected[city:GetID()]) end
        Prisoners(player, proxy)
        Broadcast(source, cities)
        Defense(player, defender, tick)
    end

    local busy = false
    local function Update(fn, ...)
        if busy then return end
        busy = true
        local ok, err = pcall(fn, ...)
        busy = false
        if not ok then error(err) end
    end
    local function Refresh(id, start)
        if busy then return end
        local player = Machine(id)
        if not player then return end
        local tick
        if start == true then
            local turn = Game.GetCurrentGameTurn()
            if player:GetProperty(prefix .. "TURN") ~= turn then
                player:SetProperty(prefix .. "TURN", turn)
                tick = turn
            end
            balances[id], spent[id] = player:GetTreasury():GetGoldBalance(), 0
        end
        Update(Reconcile, player, tick)
    end
    local function Changed(id) Refresh(id, false) end
    local function All()
        for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do Changed(id) end
    end
    -- A captured city may retain internal buildings even after losing its
    -- governor. Clear their effects for the new owner before rebuilding links.
    local function Transfer()
        if busy then return end
        local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
        local indices = {}
        for row in GameInfo.Buildings() do
            if row.BuildingType:find("^BUILDING_A27_GOV_") then
                indices[#indices + 1] = row.Index
            end
        end
        for _, id in ipairs(ids) do
            local player = Players[id]
            if player and not Machine(id) then
                for _, city in player:GetCities():Members() do
                    local buildings = city:GetBuildings()
                    for _, i in ipairs(indices) do
                        if buildings:HasBuilding(i) then buildings:RemoveBuilding(i) end
                    end
                    if city:GetProperty(prefix .. "MODEL") then city:SetProperty(prefix .. "MODEL", nil) end
                end
            end
        end
        All()
    end
    local function On(event, fn)
        if event and event.Add then event.Add(fn) end
    end
    On(Events.TurnBegin, function()
        for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do Refresh(id, true) end
    end)
    On(Events.CityProductionCompleted, function(id, cityID, kind, item, cancelled)
        if busy or Enabled(cancelled) then return end
        local player = Machine(id)
        local city = player and player:GetCities():FindID(cityID)
        if city then
            Update(Series, city, kind == 0 and item or -1)
            Update(DistrictBenefits, city)
        end
    end)
    On(Events.CityProjectCompleted, Project)
    On(Events.CityProductionChanged, function(id, cityID)
        if busy then return end
        local player = Machine(id)
        local city = player and player:GetCities():FindID(cityID)
        if city then Update(Series, city) end
    end)
    On(Events.TreasuryChanged, Treasury)
    On(Events.CityMadePurchase, Purchase)
    On(Events.SpyMissionCompleted, All)
    On(Events.UnitMoved, Moved)
    On(Events.UnitMoveComplete, Moved)
    On(Events.UnitAddedToMap, Moved)
    On(Events.DistrictDamageChanged, Changed)
    On(Events.CityPowerChanged, Changed)
    On(Events.CityWorkerChanged, Changed)
    On(Events.GovernorAssigned, function(...) Posting(...); All() end)
    On(Events.GovernorEjected, function(owner, cityID, id, kind)
        Posting(owner, cityID, id, kind, true)
        All()
    end)
    On(Events.GovernorNeutralized, All)
    On(Events.GovernorPromoted, Changed)
    On(Events.GovernorEstablished, All)
    On(Events.TradeRouteAddedToMap, Changed)
    On(Events.TradeRouteRemovedFromMap, Changed)
    On(Events.TradeRouteActivityChanged, Changed)
    On(Events.CityTransfered, Transfer)
    On(Events.DistrictPillaged, Changed)
    On(Events.CityFocusChanged, Changed)
    if GameEvents then
        On(GameEvents.DistrictPillageStateChanged, Changed)
        On(GameEvents.BuildingPillageStateChanged, Changed)
    end
end
