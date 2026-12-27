-- Single-player True Start Earth opening. Never enable the Awakening ruleset:
-- City 01 is an independent participant that appears at the first AGI.
include("Ai2027City01ModeRuntime")
local Setup = A27City01ModeRuntime.EmpireSetup
local PROPERTY = "A27_ROME_OPENING"
local CITY_COUNT = 5
local MODERN_TECHS = {
    "TECH_FLIGHT", "TECH_REPLACEABLE_PARTS", "TECH_STEEL", "TECH_REFINING",
    "TECH_ELECTRICITY", "TECH_RADIO", "TECH_CHEMISTRY", "TECH_COMBUSTION",
}

-- A coastal capital can exhaust the normal expansion radius. Prefer the nearest
-- legal alternative, without crowding other cities or the future machine capital.
local function WiderSite(player, capital, occupied, enclave, rejected)
    local best, distance = nil, math.huge
    for index = 0, Map.GetPlotCount() - 1 do
        local plot = Map.GetPlotByIndex(index)
        if plot and not rejected[index] and plot:GetOwner() < 0 and not plot:IsWater()
            and not plot:IsImpassable() and not plot:IsNaturalWonder() and plot:GetUnitCount() == 0 then
            local x, y = plot:GetX(), plot:GetY()
            local d = Map.GetPlotDistance(capital:GetX(), capital:GetY(), x, y)
            if d < distance and Map.GetPlotDistance(enclave.x, enclave.y, x, y)
                >= A27City01Mode.RULES.city01BufferDistance then
                local clear = true
                for _, city in ipairs(occupied) do
                    if Map.GetPlotDistance(city.x, city.y, x, y) < A27City01Mode.RULES.minCitySpacing then
                        clear = false
                        break
                    end
                end
                if clear and Setup.CanFound(player, x, y) then
                    best, distance = {index = index, x = x, y = y}, d
                end
            end
        end
    end
    return best
end

local function FoundSatellite(player, capital, occupied, enclave)
    local rejected = {}
    for attempt = 1, 8 do
        -- Rank fertile sites in the home region first. The global fallback
        -- still permits five cities when mountains or islands block expansion.
        local site = Setup.FindExpansion(player, capital, occupied, enclave, rejected, 6)
            or WiderSite(player, capital, occupied, enclave, rejected)
        if not site then return false end
        local city = player:GetCities():Create(site.x, site.y)
        if city then
            occupied[#occupied + 1] = {x = city:GetX(), y = city:GetY()}
            return true
        end
        rejected[site.index] = true
    end
    return false
end

local function EnsurePopulation(city, rank)
    local pop = rank == 1 and 16 or 15 - rank
    if city:GetPopulation() < pop then city:ChangePopulation(pop - city:GetPopulation()) end
end

local function Develop(city, id, rank)
    EnsurePopulation(city, rank)
    Setup.ExpandBorders(city, id, 2)
    for _, name in ipairs({"MONUMENT", "GRANARY", "SEWER", "WALLS", "CASTLE", "STAR_FORT"}) do
        Setup.SetBuilding(city, "BUILDING_" .. name, true)
    end
    local function District(kind, buildings)
        if Setup.PlaceDistrict(city, id, "DISTRICT_" .. kind, kind == "HARBOR") then
            for _, name in ipairs(buildings) do Setup.SetBuilding(city, "BUILDING_" .. name, true) end
            return true
        end
    end
    District("CAMPUS", {"LIBRARY", "UNIVERSITY", "RESEARCH_LAB"})
    District("INDUSTRIAL_ZONE", {"WORKSHOP", "FACTORY", "FOSSIL_FUEL_POWER_PLANT"})
    if not District("HARBOR", {"LIGHTHOUSE", "SHIPYARD"}) then
        District("COMMERCIAL_HUB", {"MARKET", "BANK", "STOCK_EXCHANGE"})
    end
    if rank == 1 or rank % 2 == 0 then
        District("ENTERTAINMENT_COMPLEX", {"ARENA", "ZOO"})
    else
        District("THEATER", {"AMPHITHEATER", "MUSEUM_ART"})
    end
    Setup.ImproveTerritory(city, id)
    if rank > 1 then
        A27City01Deployment.SpawnNear(id, "UNIT_INFANTRY", city:GetX(), city:GetY())
    end
end

local function SetOpeningBalances(player)
    local treasury = player:GetTreasury()
    local gold = 5000 - treasury:GetGoldBalance()
    if gold ~= 0 then treasury:ChangeGoldBalance(gold) end
    -- GovernorPoints counts both spent and available titles.
    local governors = player:GetGovernors()
    local delta = CITY_COUNT - governors:GetGovernorPoints()
    if delta ~= 0 then governors:ChangeGovernorPoints(delta) end
end

local function FoundCapital(player)
    -- A Modern start can supply multiple settlers. Their unit IDs do not
    -- identify the civilization's actual start on True Start Earth.
    local plot = player.GetStartingPlot and player:GetStartingPlot()
    if plot and #Setup.Cities(player) == 0 and plot:GetOwner() < 0
        and Setup.CanFound(player, plot:GetX(), plot:GetY()) then
        local city = player:GetCities():Create(plot:GetX(), plot:GetY())
        if city then return city end
    end
    return Setup.EnsureInitialCity(player)
end

local function Establish(ids, machineSeat)
    -- All full majors receive Modern units, including the reserved leader.
    -- Remove only its initial units, before selecting the future capital tile.
    if machineSeat then
        local machine = Players[machineSeat]
        for _, unit in ipairs(Setup.Units(machine)) do UnitManager.Kill(unit) end
        if #Setup.Units(machine) > 0 then return nil, "MACHINE_UNITS" end
    end
    local capitals = {}
    for _, id in ipairs(ids) do
        local player = Players[id]
        Setup.GrantTechs(player, MODERN_TECHS)
        capitals[id] = FoundCapital(player)
        if not capitals[id] then return nil, "CAPITAL" end
    end
    local occupied = Setup.AllCitiesOnMap()
    local enclave = Setup.ReserveEnclave(Players[0], occupied)
    if not enclave then return nil, "ENCLAVE" end

    -- Found one satellite per empire per pass, before expanding any borders.
    for round = 2, CITY_COUNT do
        for _, id in ipairs(ids) do
            local player = Players[id]
            if #Setup.Cities(player) < round and not FoundSatellite(player, capitals[id], occupied, enclave) then
                return nil, "SATELLITE"
            end
        end
    end
    local romanCities = {}
    for _, id in ipairs(ids) do
        local player = Players[id]
        local cities = Setup.Cities(player)
        if #cities ~= CITY_COUNT then return nil, "COUNT" end
        Setup.RemoveStartingSettlers(player)
        for rank, city in ipairs(cities) do
            Develop(city, id, rank)
            if id == 0 then romanCities[rank] = city:GetID() end
        end
        Setup.GrantResource(player, "RESOURCE_COAL", 30)
        Setup.GrantResource(player, "RESOURCE_OIL", 50)
        SetOpeningBalances(player)
    end
    return {status = "READY", turn = Game.GetCurrentGameTurn(), cities = romanCities, pendingUpkeep = 1,
        machineSeat = machineSeat, enclave = {x = enclave.x, y = enclave.y}}
end

-- The engine charges upkeep, feeds cities and awards era titles after setup.
-- The automatic appointments can finish before the native opening economy runs.
-- Earlier saves have no pending marker. Never normalize an ongoing campaign.
local function SettleRome(playerID, params)
    local opening = Game:GetProperty(PROPERTY)
    if playerID ~= 0 or type(params) ~= "table" or not opening or opening.pendingUpkeep ~= 1
        or opening.status ~= "READY" or params.Turn ~= opening.turn
        or Game.GetCurrentGameTurn() ~= opening.turn then return end
    local player = Players[0]
    if not player or not player:IsHuman() or not player:IsTurnActive() then return end
    -- Recheck the native state here. An early or duplicated operation must
    -- leave the one-shot marker intact until both opening changes have posted.
    local titles = player:GetGovernors():GetGovernorPoints()
    local gold = player:GetTreasury():GetGoldBalance()
    if titles < CITY_COUNT + 3 or gold == 5000 then return end
    local cities = player:GetCities()
    -- Consume the marker before population events can call back into gameplay.
    opening.pendingUpkeep = 0
    Game:SetProperty(PROPERTY, opening)
    for rank, id in ipairs(opening.cities) do
        local city = cities:FindID(id)
        if city and city:GetOwner() == 0 then EnsurePopulation(city, rank) end
    end
    SetOpeningBalances(player)
    print("[AI 2027] Rome opening settled after upkeep on turn " .. tostring(opening.turn)
        .. ", prior gold " .. tostring(gold) .. ", prior titles " .. tostring(titles))
end

local function Start()
    if Game:GetProperty(PROPERTY) ~= nil then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    if not Players[0] or not Players[0]:IsHuman() then return end
    table.sort(ids)
    local machineSeat
    if #ids == 10 then
        local machine = Players[9]
        local config = PlayerConfigurations and PlayerConfigurations[9]
        if ids[10] ~= 9 or not machine or machine:IsHuman() or not machine:IsMajor()
            or not config or config:GetCivilizationTypeName() ~= "CIVILIZATION_A27_CITY01"
            or config:GetLeaderTypeName() ~= "LEADER_A27_CITY01"
            or #Setup.Cities(machine) > 0 then return end
        machineSeat = table.remove(ids)
    end
    if #ids ~= 9 then return end
    for _, id in ipairs(ids) do
        local player = Players[id]
        if not player or not player:GetTreasury() or not player:GetGovernors()
            or (#Setup.Cities(player) == 0 and #Setup.Units(player) == 0) then return end
    end

    -- Record the attempt first. Nested events and reloads must never reissue grants.
    Game:SetProperty(PROPERTY, {status = "STARTING"})
    Setup.SetBootstrapping(true)
    local ok, opening, reason = pcall(Establish, ids, machineSeat)
    Setup.SetBootstrapping(false)
    if not ok or not opening then
        Game:SetProperty(PROPERTY, {status = "FAILED", reason = ok and reason or "NATIVE_API"})
        print("[AI 2027] Rome start failed: " .. (ok and reason or "line " ..
            (tostring(opening):match(":(%d+):") or "unknown")))
        NotificationManager.SendNotification(0, NotificationTypes.USER_DEFINED_1,
            A27Text.Lookup("LOC_A27_PLAY_ROME"), A27Text.Lookup("LOC_A27_ROME_START_FAILED"))
        return
    end
    Game:SetProperty(PROPERTY, opening)
    Setup.Refresh()
end

local enabled = GameConfiguration.GetValue("A27_ROME_START")
if (enabled == true or enabled == 1 or enabled == "1") and not A27City01ModeRuntime.IsModeEnabled()
    and not (GameConfiguration.IsAnyMultiplayer and GameConfiguration.IsAnyMultiplayer()) then
    GameEvents.A27SettleRomeOpening.Add(SettleRome)
    Start()
    if not Game:GetProperty(PROPERTY) then GameEvents.OnGameTurnStarted.Add(Start) end
end
