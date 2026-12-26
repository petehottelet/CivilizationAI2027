-- Thin runtime adapter for The Republic of Machines. Reads Civ VI state into a plain
-- table, delegates every rule to Ai2027MachineRights and writes back markers, city
-- properties, treasury/resource adjustments, notifications and the UI read model.
include("Ai2027MachineRights")
include("Ai2027AcademyPlacement")
A27MachineRightsRuntime = {}
local RT = A27MachineRightsRuntime
local MR = A27MachineRights
local Core = A27Core

local CENTER = "BUILDING_A27_COMPUTE_CENTER"
local FDVR = "BUILDING_A27_VR_SIMULACRUM"
local ROBOTS = "BUILDING_A27_DOMESTIC_ROBOTS"
local PYRAMID = "BUILDING_A27_NEO_ARCOLOGY"
local CLINIC = "BUILDING_A27_LONGEVITY_CLINIC"
local SOLAR = "BUILDING_A27_SOLAR_ROOFS"
local VEHICLES = "BUILDING_A27_AUTONOMOUS_VEHICLES"
local TERRAFOAM = "BUILDING_A27_TERRAFOAM_HOUSING"
local PUBLIC_SERVICE = "BUILDING_A27_PUBLIC_SERVICE"
local DELEGATED = "BUILDING_A27_DELEGATED"
local CAN_ACADEMY = "BUILDING_A27_CAN_ACADEMY"

local ALL_MARKERS = {}
for _, name in pairs(MR.MARKERS) do ALL_MARKERS[#ALL_MARKERS + 1] = name end
for _, name in pairs(MR.ELIGIBILITY) do ALL_MARKERS[#ALL_MARKERS + 1] = name end
ALL_MARKERS[#ALL_MARKERS + 1] = CAN_ACADEMY
table.sort(ALL_MARKERS)
RT.ALL_MARKERS = ALL_MARKERS

local MARKER_SET = {}
for _, name in ipairs(ALL_MARKERS) do MARKER_SET[name] = true end
RT.MARKER_SET = MARKER_SET

-- Setup option gate: a save made before Machine Rights existed has neither the new
-- SQL rows nor the GameConfiguration value; both treat missing values as OFF so
-- loading an in-progress campaign never silently enables the expansion.
function RT.IsEnabled()
    if GameConfiguration and GameConfiguration.GetValue then
        local value = GameConfiguration.GetValue(MR.CONFIG)
        if value ~= nil then return MR.SetupEnabled(value) end
    end
    return GameInfo and GameInfo.Districts and GameInfo.Districts[MR.DISTRICT] ~= nil
end

function RT.IsRepublicEnabled()
    if not RT.IsEnabled() then return false end
    if not GameInfo or not GameInfo.Victories or not GameInfo.Victories[MR.VICTORY] then return false end
    if Game and Game.IsVictoryEnabled then return Game.IsVictoryEnabled(MR.VICTORY) == true end
    return true
end

local function Speed()
    if not GameConfiguration or not GameConfiguration.GetGameSpeedType then return 100 end
    local row = GameInfo.GameSpeeds and GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    return row and row.CostMultiplier or 100
end

local function HasBuilding(city, name)
    local row = GameInfo.Buildings and GameInfo.Buildings[name]
    local buildings = row and city and city.GetBuildings and city:GetBuildings()
    return buildings ~= nil and buildings:HasBuilding(row.Index)
end

local function Intact(city, name)
    local row = GameInfo.Buildings and GameInfo.Buildings[name]
    local buildings = row and city and city.GetBuildings and city:GetBuildings()
    return buildings ~= nil and buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Index)
end

local function SetMarker(city, name, desired)
    local row = GameInfo.Buildings and GameInfo.Buildings[name]
    if not row then return false end
    local buildings = city:GetBuildings()
    local present = buildings:HasBuilding(row.Index)
    if present and (not desired or buildings:IsPillaged(row.Index)) then
        buildings:RemoveBuilding(row.Index)
    end
    if desired and not buildings:HasBuilding(row.Index) then
        city:GetBuildQueue():CreateBuilding(row.Index)
    end
    return buildings:HasBuilding(row.Index) == desired and (not desired or not buildings:IsPillaged(row.Index))
end

local function HasTech(player, techType)
    local row = GameInfo.Technologies and GameInfo.Technologies[techType]
    if not row then return true end
    local techs = player and player.GetTechs and player:GetTechs()
    return not techs or not techs.HasTech or techs:HasTech(row.Index) == true
end

local function HasDistrict(city, districtType)
    local row = GameInfo.Districts and GameInfo.Districts[districtType]
    local districts = row and city and city.GetDistricts and city:GetDistricts()
    if not districts or not districts.HasDistrict then return false end
    return districts:HasDistrict(row.Index, true, true) == true
end

local function CitadelInfo(city)
    local dRow = GameInfo.Districts and GameInfo.Districts[MR.DISTRICT]
    local districts = dRow and city and city.GetDistricts and city:GetDistricts()
    if not districts or not districts.HasDistrict then return nil end
    local present = districts:HasDistrict(dRow.Index, true, false) == true
    if not present then return nil end
    local intact = districts:HasDistrict(dRow.Index, true, true) == true
    local institution, instPillaged = "NONE", false
    for _, name in ipairs(MR.INSTITUTION_ORDER) do
        local bType = MR.INSTITUTIONS[name]
        if HasBuilding(city, bType) then
            institution = name
            instPillaged = not Intact(city, bType)
            break
        end
    end
    local adjacentDatacenter = true
    if Map and Map.GetAdjacentPlots and districts.GetDistrictByType then
        local cDist = districts:GetDistrictByType(dRow.Index)
        local dcRow = GameInfo.Districts.DISTRICT_A27_DATACENTER
        local acRow = GameInfo.Districts.DISTRICT_A27_ANTHROCOMPUTE_TOWER
        if cDist and cDist.GetX and (dcRow or acRow) then
            adjacentDatacenter = false
            local plot = Map.GetPlot and Map.GetPlot(cDist:GetX(), cDist:GetY())
            if plot then
                for _, adj in ipairs(Map.GetAdjacentPlots(plot:GetX(), plot:GetY()) or {}) do
                    local adjType = adj and adj.GetDistrictType and adj:GetDistrictType()
                    if adjType and ((dcRow and adjType == dcRow.Index)
                        or (acRow and adjType == acRow.Index)) then
                        adjacentDatacenter = true
                        break
                    end
                end
            end
        end
    end
    return {present = true, pillaged = not intact, institution = institution,
        institutionPillaged = instPillaged, adjacentDatacenter = adjacentDatacenter}
end

local function ReadState(player)
    local saved = player and player.GetProperty and player:GetProperty(MR.PROPERTY)
    return MR.Normalize(saved)
end
RT.ReadState = ReadState

local function ReadWorld()
    local saved = Game and Game.GetProperty and Game:GetProperty(MR.WORLD_PROPERTY)
    return MR.NormalizeWorld(saved)
end
RT.ReadWorld = ReadWorld

local function WriteState(player, state)
    if player and player.SetProperty and state then player:SetProperty(MR.PROPERTY, Core.Copy(state)) end
end

local function WriteWorld(world)
    if Game and Game.SetProperty and world then Game:SetProperty(MR.WORLD_PROPERTY, Core.Copy(world)) end
end

local function ComputeStockpile(player)
    local row = GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    local resources = row and player and player.GetResources and player:GetResources()
    if resources and resources.GetResourceAmount then
        local amt = resources:GetResourceAmount(row.Index)
        return tonumber(amt) or 0
    end
    return 0
end

local function ChangeCompute(player, delta)
    if not delta or delta == 0 then return false end
    local row = GameInfo.Resources and GameInfo.Resources.RESOURCE_A27_COMPUTE
    local resources = row and player and player.GetResources and player:GetResources()
    if resources and resources.ChangeResourceAmount then
        resources:ChangeResourceAmount(row.Index, delta)
        return true
    end
    return false
end

local function Gold(player)
    local treasury = player and player.GetTreasury and player:GetTreasury()
    local bal = treasury and treasury.GetGoldBalance and treasury:GetGoldBalance()
    return tonumber(bal) or 0
end

local function CityProperty(city, key)
    if not city or not city.GetProperty then return nil end
    local value = city:GetProperty(key)
    return value
end

local function CityServices(player, city, main)
    local powered = (tonumber(CityProperty(city, "A27_POWERED")) or 0) > 0
    local center = Intact(city, CENTER)
    local stage = main and main.stage or 0
    local hasComputers = HasTech(player, "TECH_COMPUTERS")
    local hasRobotics = HasTech(player, "TECH_ROBOTICS")
    local hasCampus = HasDistrict(city, "DISTRICT_CAMPUS")
    local deployed = Intact(city, PUBLIC_SERVICE)
    return {
        AUTONOMOUS_VEHICLES = {built = Intact(city, VEHICLES), eligible = center and powered and hasComputers},
        SOLAR_ROOFS = {built = Intact(city, SOLAR), eligible = center and powered and hasComputers},
        TERRAFOAM_HOUSING = {built = Intact(city, TERRAFOAM), eligible = center and powered and hasComputers},
        DOMESTIC_ROBOTS = {built = Intact(city, ROBOTS), eligible = center and powered and hasComputers},
        PUBLIC_DEPLOYMENT = {built = deployed, eligible = center and powered and stage >= Core.STAGES.AI},
        LONGEVITY_CLINIC = {built = Intact(city, CLINIC),
            eligible = center and powered and stage >= Core.STAGES.AGI and hasRobotics and hasCampus},
    }
end

local function CityShortages(city, services)
    local growth = city.GetGrowth and city:GetGrowth()
    local rawHousing = growth and growth.GetHousing and growth:GetHousing()
    local rawPop = city.GetPopulation and city:GetPopulation()
    local rawAmenities = growth and growth.GetAmenities and growth:GetAmenities()
    local rawNeeded = growth and growth.GetAmenitiesNeeded and growth:GetAmenitiesNeeded()
    local housing = tonumber(rawHousing) or 0
    local pop = tonumber(rawPop) or 0
    local amenities = tonumber(rawAmenities) or 0
    local needed = tonumber(rawNeeded) or 0
    return {
        HOUSING = math.max(0, pop - housing + 2),
        AMENITIES = math.max(0, needed - amenities + 1),
        POWER = (tonumber(CityProperty(city, "A27_POWERED")) or 0) > 0 and 0 or 5,
        TRANSIT = services.AUTONOMOUS_VEHICLES.built and 0 or 2,
        SERVICE = services.PUBLIC_DEPLOYMENT.built and 0 or 2,
        HEALTH = services.LONGEVITY_CLINIC.built and 0 or 1,
    }
end

local function Revealed(viewerID, x, y)
    if not PlayersVisibility or not PlayersVisibility[viewerID] or x == nil or y == nil then return true end
    local vis = PlayersVisibility[viewerID]
    return vis.IsRevealed and vis:IsRevealed(x, y) == true
end

local function CaptureClinics(player, viewerID)
    local clinics = {}
    local diplo = player.GetDiplomacy and player:GetDiplomacy()
    local ids = PlayerManager and PlayerManager.GetAliveMajorIDs and PlayerManager.GetAliveMajorIDs() or {}
    table.sort(ids)
    for _, otherID in ipairs(ids) do
        if otherID ~= viewerID then
            local other = Players[otherID]
            if other and other:IsAlive() and other:IsMajor() then
                local hostile = diplo and diplo.IsAtWarWith and diplo:IsAtWarWith(otherID) == true
                local cities = other.GetCities and other:GetCities()
                if cities and cities.Members then
                    for _, city in cities:Members() do
                        if Intact(city, CLINIC) then
                            local powered = (tonumber(CityProperty(city, "A27_POWERED")) or 0) > 0
                            local x, y = city:GetX(), city:GetY()
                            clinics[#clinics + 1] = {
                                owner = otherID, id = city:GetID(), x = x, y = y,
                                key = tostring(x) .. ":" .. tostring(y),
                                intact = true, powered = powered, hostile = hostile,
                                revealed = Revealed(viewerID, x, y),
                            }
                        end
                    end
                end
            end
        end
    end
    return clinics
end

local function CaptureCity01(player, viewerID)
    local c01 = Game and Game.GetProperty and Game:GetProperty(A27City01 and A27City01.PROPERTY or "A27_CITY01_V1")
    if type(c01) ~= "table" or (c01.actor or -1) < 0 then return nil end
    local actor = Players[c01.actor]
    local online = actor ~= nil and actor:IsAlive() and c01.phase ~= "DORMANT" and c01.phase ~= "ENDED"
    local diplo = player.GetDiplomacy and player:GetDiplomacy()
    local contact = not diplo or not diplo.HasMet or diplo:HasMet(c01.actor) == true
    local recognized = c01.actions and c01.actions[tostring(viewerID)] and c01.actions[tostring(viewerID)].recognized == true
    local awakening = actor ~= nil and actor.IsHuman and actor:IsHuman() == true
    return {actor = c01.actor, online = online, independent = not awakening, awakeningHuman = awakening,
        contact = contact, industry = tonumber(c01.industry) or 0, recognized = recognized}
end

local function CaptureRivals(player, viewerID)
    local rivals, metCount = {}, 0
    local diplo = player.GetDiplomacy and player:GetDiplomacy()
    local ids = PlayerManager and PlayerManager.GetAliveMajorIDs and PlayerManager.GetAliveMajorIDs() or {}
    table.sort(ids)
    for _, otherID in ipairs(ids) do
        if otherID ~= viewerID then
            local other = Players[otherID]
            if other and other:IsAlive() and other:IsMajor()
                and not (A27City01Runtime and A27City01Runtime.IsActor(otherID)) then
                local contact = not diplo or not diplo.HasMet or diplo:HasMet(otherID) == true
                local war = diplo and diplo.IsAtWarWith and diplo:IsAtWarWith(otherID) == true
                if contact then metCount = metCount + 1 end
                local otherMR = ReadState(other)
                rivals[otherID] = {contact = contact, peace = contact and not war,
                    rightsSystem = otherMR ~= nil and (otherMR.standing or MR.CLASS_RANK[otherMR.classification] >= 2)}
            end
        end
    end
    return rivals, metCount
end

local function AnyCitadelSiteAvailable(player)
    -- Only check tiles when the Civ VI Map API is present; offline fixtures can
    -- override via player property A27_CITADEL_SITE_AVAILABLE (0 = cramped map).
    local override = player.GetProperty and player:GetProperty("A27_CITADEL_SITE_AVAILABLE")
    if override ~= nil then return override ~= 0 and override ~= false end
    if not Map or not Map.GetAdjacentPlots then return true end
    local dcRow = GameInfo.Districts and GameInfo.Districts.DISTRICT_A27_DATACENTER
    local acRow = GameInfo.Districts and GameInfo.Districts.DISTRICT_A27_ANTHROCOMPUTE_TOWER
    if not dcRow and not acRow then return true end
    local cities = player.GetCities and player:GetCities()
    if not cities or not cities.Members then return true end
    for _, city in cities:Members() do
        local districts = city:GetDistricts()
        local dc = districts and districts.GetDistrictByType and (
            (dcRow and districts:GetDistrictByType(dcRow.Index))
            or (acRow and districts:GetDistrictByType(acRow.Index))
        )
        if dc and dc.GetX then
            for _, adj in ipairs(Map.GetAdjacentPlots(dc:GetX(), dc:GetY()) or {}) do
                if adj and adj.IsWater and not adj:IsWater() and adj.IsMountain and not adj:IsMountain()
                    and (not adj.GetDistrictType or adj:GetDistrictType() == -1) then
                    return true
                end
            end
        end
    end
    return false
end

function RT.Capture(player, main, autonomy, ending, extraEvents)
    local id = player:GetID()
    local cities, labActive, labPowered, labOwned = {}, false, false, false
    local list = {}
    if player.GetCities and player:GetCities().Members then
        for _, city in player:GetCities():Members() do list[#list + 1] = city end
    end
    table.sort(list, function(a, b) return a:GetID() < b:GetID() end)
    local scienceIndex = GameInfo.Yields and GameInfo.Yields.YIELD_SCIENCE and GameInfo.Yields.YIELD_SCIENCE.Index or 3
    for _, city in ipairs(list) do
        local x, y = city:GetX(), city:GetY()
        local info = {id = city:GetID(), x = x, y = y, name = city.GetName and city:GetName() or ("City " .. city:GetID())}
        local lead = main and Core.SameCity(info, main.lab) or false
        local center = Intact(city, CENTER)
        local powered = (tonumber(CityProperty(city, "A27_POWERED")) or 0) > 0
        if lead then labOwned, labActive, labPowered = true, center, center and powered end
        local services = CityServices(player, city, main)
        local robotsBuilt = Intact(city, ROBOTS)
        local pyramidRobots = Intact(city, PYRAMID) and center and powered
        info.lead, info.center, info.powered = lead, center, powered
        info.fdvr = Intact(city, FDVR)
        info.fdvrAmenities = tonumber(CityProperty(city, "A27_VR_AMENITIES")) or 0
        info.robots = (robotsBuilt and center and powered) or pyramidRobots
        info.robotsPyramid = pyramidRobots and not robotsBuilt
        info.delegated = Intact(city, DELEGATED)
        info.automated = center and powered and main and main.stage >= Core.STAGES.AGI
        info.citadel = CitadelInfo(city)
        info.annex = Intact(city, MR.MARKERS.ANNEX)
        info.academy = Intact(city, MR.ACADEMY)
        -- Only read native Yield on the Academy host city to keep the 80-city turn read budget tight.
        local rawScience = info.academy and city.GetYield and city:GetYield(scienceIndex)
        info.science = tonumber(rawScience) or 0
        info.services = services
        info.shortages = CityShortages(city, services)
        cities[#cities + 1] = info
    end
    local rivals, metCount = CaptureRivals(player, id)
    local city01 = CaptureCity01(player, id)
    local events = Core.Copy(extraEvents or {})
    if city01 and city01.actor >= 0 and player.GetDiplomacy and player:GetDiplomacy().IsAtWarWith
        and player:GetDiplomacy():IsAtWarWith(city01.actor) then
        events.machineWar = true
    end
    local holds = {
        GRACE = main and main.hold or 0,
        CAGE = autonomy and autonomy.hold or 0,
        AWARENESS = ending and ending.holds and ending.holds.AWARENESS or 0,
        CURSE = ending and ending.holds and ending.holds.CURSE or 0,
        ACCORD = ending and ending.holds and ending.holds.ACCORD or 0,
    }
    local earlierWin = false
    local repRequired = MR.RequiredHold(Speed())
    for route, h in pairs(holds) do
        if h > 0 and h >= math.max(1, repRequired - 6) then earlierWin = true end
    end
    return {
        playerID = id, turn = Game.GetCurrentGameTurn(), speed = Speed(),
        enabled = RT.IsEnabled(), republicEnabled = RT.IsRepublicEnabled(),
        stage = main and main.stage or 0, trust = main and main.trust or 40,
        control = main and main.control or 65, exposure = main and main.exposure or 0,
        crisis = main and main.crisis or "NONE", mode = main and main.mode or "SUPERVISED",
        charter = main and main.charter == true,
        controlCap = Core.LIMITS.supervisedControlCap,
        labOwned = labOwned, labActive = labActive, labPowered = labPowered,
        autonomyActive = autonomy ~= nil and (autonomy.phase == "ACTIVE" or autonomy.phase == "CEDED"),
        ceded = autonomy ~= nil and autonomy.phase == "CEDED",
        protectorate = player:GetProperty("A27_CITY01_PROTECTORATE") == 1,
        city01Actor = A27City01Runtime ~= nil and A27City01Runtime.IsActor(id),
        robotics = HasTech(player, "TECH_ROBOTICS"),
        citadelSiteAvailable = AnyCitadelSiteAvailable(player),
        gold = Gold(player), compute = ComputeStockpile(player),
        route = ending and ending.route or "GRACE",
        routeHolds = holds, earlierWin = earlierWin,
        cities = cities, clinics = CaptureClinics(player, id),
        city01 = city01, rivals = rivals, metCount = metCount, events = events,
    }
end

local function ApplyEffects(player, main, autonomy, ending, effects, world)
    if not effects then return main, autonomy, ending end
    if main and (effects.trust or effects.control or effects.exposure) then
        local adjusted = Core.AdjustMeters(main, {trust = effects.trust, control = effects.control,
            exposure = effects.exposure})
        if adjusted then main = adjusted end
    end
    if effects.gold and effects.gold ~= 0 and player.GetTreasury and player:GetTreasury().ChangeGoldBalance then
        player:GetTreasury():ChangeGoldBalance(effects.gold)
    end
    if effects.favor and effects.favor ~= 0 and player.ChangeFavor then
        player:ChangeFavor(effects.favor)
    end
    if effects.science and effects.science > 0 and player.GetTechs and player:GetTechs().ChangeCurrentResearchProgress then
        player:GetTechs():ChangeCurrentResearchProgress(effects.science)
    end
    if effects.gift then
        local gift = effects.gift
        if gift.kind == "CITY01" then
            local c01 = Game and Game.GetProperty and Game:GetProperty(A27City01.PROPERTY)
            if type(c01) == "table" and (tonumber(c01.industry) or 0) >= gift.debit then
                c01.industry = c01.industry - gift.debit
                Game:SetProperty(A27City01.PROPERTY, c01)
            elseif world and world.gifts[gift.id] then
                world.gifts[gift.id].status = "FAILED"
            end
        elseif gift.kind == "DOMESTIC" then
            if ComputeStockpile(player) >= gift.debit then
                ChangeCompute(player, -gift.debit)
            elseif world and world.gifts[gift.id] then
                world.gifts[gift.id].status = "FAILED"
            end
        end
    end
    if effects.refit and effects.refit.city then
        local city = player:GetCities():FindID(effects.refit.city.id)
        if city then
            SetMarker(city, effects.refit.from, false)
            SetMarker(city, effects.refit.to, true)
        end
    end
    if effects.resetProofs then
        if main then main.hold, main.victory = 0, false end
        if autonomy then autonomy.hold, autonomy.autopia = 0, false end
        if ending and ending.holds then
            ending.holds.AWARENESS, ending.holds.CURSE, ending.holds.ACCORD = 0, 0, 0
            ending.winners.AWARENESS, ending.winners.CURSE, ending.winners.ACCORD = false, false, false
        end
    end
    return main, autonomy, ending
end

-- Only one district fits in the database placement field. Check the same
-- six neighbors as the map lens, keeping the engine's other site rules.
local function AcademySite(city, row, owner)
    local id = city:GetID()
    local x, y = city:GetX(), city:GetY()
    for dx = -3, 3 do
        for dy = -3, 3 do
            local plot = Map.GetPlotXYWithRangeCheck(x, y, dx, dy, 3)
            if plot and plot:GetOwner() == owner and plot:GetDistrictType() == -1
                and A27AcademyPlacement.Adjacent(plot) then
                local host = Cities.GetPlotPurchaseCity(plot)
                if host and host:GetID() == id and plot:CanHaveWonder(row.Index, owner, id) then
                    return plot
                end
            end
        end
    end
end

local function CanStartAcademy(city, player)
    local row = GameInfo.Buildings[MR.ACADEMY]
    if not row then return false end
    -- Humans can purchase a neighboring plot from the placement lens.
    if player:IsHuman() then return true end
    local queue = city:GetBuildQueue()
    if queue:HasBuildingBeenPlaced(row.Index) then return true end
    return AcademySite(city, row, player:GetID()) ~= nil
end

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local function SettleLoad()
    loadSettled = true
end

-- The AI selects plots without using WorldInput. Correct an illegal new
-- start before any production is spent. Never move finished or saved work.
local function OnAcademyPlaced(x, y, index, owner, progress)
    if IsBootstrapping() or not loadSettled then return end
    local row = GameInfo.Buildings[MR.ACADEMY]
    if not row or index ~= row.Index or progress ~= 0 then return end
    local plot = Map.GetPlot(x, y)
    if not plot or A27AcademyPlacement.Adjacent(plot) then return end
    local city = Cities.GetPlotPurchaseCity(plot)
    if not city or city:GetOwner() ~= owner or city:GetBuildings():HasBuilding(index) then return end
    local queue = city:GetBuildQueue()
    if not queue:HasBuildingBeenPlaced(index) then return end
    queue:RemoveBuilding(index)
    if not Players[owner]:IsHuman() then
        local site = AcademySite(city, row, owner)
        if site then queue:CreateIncompleteBuilding(index, site:GetIndex(), 0) end
    end
end

if GameInfo.Buildings[MR.ACADEMY] then
    Events.BuildingAddedToMap.Add(OnAcademyPlaced)
    if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
        Events.LoadGameViewStateDone.Add(SettleLoad)
    end
    if Events.LoadScreenClose and Events.LoadScreenClose.Add then
        Events.LoadScreenClose.Add(SettleLoad)
    end
    if Events.LocalPlayerTurnBegin and Events.LocalPlayerTurnBegin.Add then
        Events.LocalPlayerTurnBegin.Add(SettleLoad)
    end
    if ExposedMembers then
        ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
        ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
    end
end

-- Enforce one active Citadel across queues and builds, and sync every marker,
-- city property, gift relief marker and the UI read model.
function RT.SyncPlayer(player, main, autonomy, ending, capturedCtx)
    local state = ReadState(player)
    local world = ReadWorld()
    if not state or not world then return state, world end
    local ctx = capturedCtx or RT.Capture(player, main, autonomy, ending)
    local desired = MR.Markers(state, world, ctx)
    local ready = true
    local id = player:GetID()
    local cities = player.GetCities and player:GetCities()
    if cities and cities.Members then
        for _, city in cities:Members() do
            local key = tostring(city:GetX()) .. ":" .. tostring(city:GetY())
            local want = desired.cities[key] or {}
            local props = desired.properties[key] or {}
            for pKey, pValue in pairs(props) do
                if city:GetProperty(pKey) ~= pValue then city:SetProperty(pKey, pValue) end
            end
            if ctx.enabled and main and main.stage >= Core.STAGES.SI and CanStartAcademy(city, player) then
                want[CAN_ACADEMY] = true
            end
            -- Active gift relief targeting this city (never stacks with a working clinic).
            local relief = false
            local rec = {owner = id, id = city:GetID(), clinicIntact = Intact(city, CLINIC),
                clinicPowered = (tonumber(CityProperty(city, "A27_POWERED")) or 0) > 0}
            for _, gift in pairs(world.gifts) do
                if MR.ReliefActive(gift, rec, ctx.turn) then relief = true; break end
            end
            if relief then want[MR.MARKERS.GIFT_RELIEF] = true end
            for _, marker in ipairs(ALL_MARKERS) do
                if GameInfo.Buildings and GameInfo.Buildings[marker] then
                    if not SetMarker(city, marker, want[marker] == true) then ready = false end
                end
            end
            -- Only re-sync FDVR or Domestic Robots when Machine Rights actively
            -- changed one of their city flags; standalone runtimes own ordinary sync.
            if props[MR.CITY_PROPERTIES.INSPECTION] ~= 0
                or city:GetProperty("A27_MR_INSPECTION_APPLIED") == 1 then
                if city:GetProperty("A27_MR_INSPECTION_APPLIED") ~= props[MR.CITY_PROPERTIES.INSPECTION] then
                    city:SetProperty("A27_MR_INSPECTION_APPLIED", props[MR.CITY_PROPERTIES.INSPECTION])
                    if A27Simulacrum and A27Simulacrum.SyncCity then A27Simulacrum.SyncCity(city) end
                end
            end
            local drFlag = (props[MR.CITY_PROPERTIES.CONTRACT] or 0) * 2 + (props[MR.CITY_PROPERTIES.STOPPAGE] or 0)
            if drFlag ~= 0 or (tonumber(CityProperty(city, "A27_MR_DR_APPLIED")) or 0) ~= 0 then
                if (tonumber(CityProperty(city, "A27_MR_DR_APPLIED")) or 0) ~= drFlag then
                    city:SetProperty("A27_MR_DR_APPLIED", drFlag)
                    if A27DomesticRobots and A27DomesticRobots.SyncCity then A27DomesticRobots.SyncCity(city) end
                end
            end
        end
    end
    local report = MR.Report(state, world, ctx)
    player:SetProperty(MR.REPORT_PROPERTY, report)
    return state, world, ready
end

local function NotifyNewCases(player, before, after)
    if not player:IsHuman() or not NotificationManager or not NotificationManager.SendNotification then return end
    local seen = {}
    for _, case in ipairs(before.cases or {}) do seen[case.id] = true end
    local channel = GameInfo.Types and GameInfo.Types[MR.NOTIFICATION]
    local nType = channel and channel.Hash or (NotificationTypes and NotificationTypes.USER_DEFINED_1) or 1
    for _, case in ipairs(after.cases or {}) do
        if not seen[case.id] then
            local title = Locale and Locale.Lookup and Locale.Lookup("LOC_A27_MR_NOTIF_TITLE") or "Machine Rights"
            local bodyTag = "LOC_A27_MR_NOTIF_" .. case.kind
            local body = Locale and Locale.Lookup and Locale.Lookup(bodyTag) or case.kind
            local x = case.city and case.city.x or -1
            local y = case.city and case.city.y or -1
            NotificationManager.SendNotification(player:GetID(), nType, title, body, x, y)
        end
    end
end

function RT.TickPlayer(player, main, autonomy, ending, extraEvents)
    local state = ReadState(player)
    local world = ReadWorld()
    if not state or not world then return main, autonomy, ending, nil end
    local before = Core.Copy(state)
    local ctx = RT.Capture(player, main, autonomy, ending, extraEvents)
    local nextState, nextWorld, changed, _, effects = MR.Tick(state, world, ctx)
    if not nextState or not nextWorld then return main, autonomy, ending, nil end
    if changed then
        main, autonomy, ending = ApplyEffects(player, main, autonomy, ending, effects, nextWorld)
        if not player:IsHuman() and ctx.enabled then
            local aiCtx = RT.Capture(player, main, autonomy, ending, extraEvents)
            local choices = MR.Decide(nextState, nextWorld, aiCtx)
            local diag = {}
            for _, choice in ipairs(choices) do
                diag[#diag + 1] = choice.reason
                if choice.params then
                    local s2, w2, applied, _, eff2 = MR.Respond(nextState, nextWorld, choice.params, aiCtx)
                    if s2 and w2 and applied then
                        nextState, nextWorld = s2, w2
                        main, autonomy, ending = ApplyEffects(player, main, autonomy, ending, eff2, nextWorld)
                    end
                end
            end
            if #diag > 0 then player:SetProperty("A27_MR_AI_DIAGNOSTIC", table.concat(diag, ";")) end
        end
        WriteState(player, nextState)
        WriteWorld(nextWorld)
        NotifyNewCases(player, before, nextState)
    end
    return main, autonomy, ending, nextState
end

function RT.OnProjectCompleted(player, city, projectType, main, autonomy, ending)
    if not MR.PROJECTS[projectType] then return false, main, autonomy, ending end
    local state, world = ReadState(player), ReadWorld()
    if not state or not world then return false, main, autonomy, ending end
    local ctx = RT.Capture(player, main, autonomy, ending)
    for _, item in ipairs(ctx.cities) do
        if item.id == city:GetID() then ctx.city = item; break end
    end
    local nextState, nextWorld, applied, reason, effects = MR.ApplyProject(state, world, projectType, ctx)
    player:SetProperty(MR.RESPONSE_PROPERTY, reason)
    if nextState and nextWorld and applied then
        main, autonomy, ending = ApplyEffects(player, main, autonomy, ending, effects, nextWorld)
        WriteState(player, nextState)
        WriteWorld(nextWorld)
    end
    return applied, main, autonomy, ending
end

function RT.OnAction(player, params, main, autonomy, ending)
    local state, world = ReadState(player), ReadWorld()
    if not state or not world then return false, main, autonomy, ending end
    local ctx = RT.Capture(player, main, autonomy, ending)
    local nextState, nextWorld, applied, reason, effects = MR.Respond(state, world, params, ctx)
    player:SetProperty(MR.RESPONSE_PROPERTY, reason)
    if nextState and nextWorld and applied then
        main, autonomy, ending = ApplyEffects(player, main, autonomy, ending, effects, nextWorld)
        WriteState(player, nextState)
        WriteWorld(nextWorld)
    end
    return applied, main, autonomy, ending
end

function RT.Summary(player)
    local state = ReadState(player)
    if not state then return nil end
    return {
        ratified = state.republic.ratified == true,
        hold = state.republic.hold or 0,
        winner = state.republic.winner == true,
        status = state.republic.status,
        grievances = state.grievances.value or 0,
        conventionDone = state.conventionDone == true,
    }
end

function RT.Moments(player)
    return MR.Achievements(ReadState(player))
end

return RT
