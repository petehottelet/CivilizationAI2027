-- Gameplay-only bridge for the independent machine polity. Never reuses a living,
-- eliminated, human, barbarian or Free Cities player. No UI-side state writes.
A27City01Runtime = {}
local R, M, Core, E = A27City01Runtime, A27City01, A27Core, A27Endings
local NODE, REACTOR = "BUILDING_A27_CITY01_NODE", "BUILDING_A27_CITY01_REACTOR"
local DIPLOMACY = "BUILDING_A27_CITY01_DIPLOMACY"
local busy = false
local function CampaignReady()
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        local player = Players[id]
        if not Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY)) then
            return false
        end
    end
    return true
end
local function Saved() return M.Normalize(Game:GetProperty(M.PROPERTY)) end
local function Save(state) Game:SetProperty(M.PROPERTY, state) end
local function Turn() return Game.GetCurrentGameTurn() end
local function Speed()
    local row = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    return row and row.CostMultiplier or 100
end
local function Cities(player)
    local list = {}
    if player then for _, city in player:GetCities():Members() do list[#list + 1] = city end end
    table.sort(list, function(a, b) return a:GetID() < b:GetID() end)
    return list
end
local function Info(city) return {id = city:GetID(), x = city:GetX(), y = city:GetY()} end
local function Intact(city, name)
    local row = GameInfo.Buildings[name]
    return row and city:GetBuildings():HasBuilding(row.Index) and not city:GetBuildings():IsPillaged(row.Index)
end
local function Building(city, name, desired)
    local row = GameInfo.Buildings[name]
    if not row then return false end
    local has = city:GetBuildings():HasBuilding(row.Index)
    if desired and not has then city:GetBuildQueue():CreateBuilding(row.Index)
    elseif not desired and has then city:GetBuildings():RemoveBuilding(row.Index) end
    return city:GetBuildings():HasBuilding(row.Index) == desired
end
local function Yield(city, name)
    local row = GameInfo.Yields[name]
    if row and city.GetYield then
        local ok, value = pcall(city.GetYield, city, row.Index)
        if ok and tonumber(value) ~= nil then return math.max(0, tonumber(value)) end
    end
    if name == "YIELD_SCIENCE" and R.Powered(city) then return 20 end
    return 0
end
local function Gold(player) return player:GetTreasury():GetGoldBalance() end
local function Aluminum(player)
    local row = GameInfo.Resources.RESOURCE_ALUMINUM
    return row and player:GetResources():GetResourceAmount(row.Index) or 0
end
local function ArmyType(state, units)
    return state.stage == 4 and units % 3 == 0 and "UNIT_A27_ADAPTIVE_SIEGE"
        or units % 2 == 0 and "UNIT_A27_SUPPRESSOR" or "UNIT_A27_VANGUARD"
end
local function War(player, id)
    return player:GetDiplomacy():IsAtWarWith(id)
end
function R.IsActor(id)
    local config = PlayerConfigurations and PlayerConfigurations[id]
    return config and config:GetCivilizationTypeName() == M.CIV or false
end
function R.IsNode(city) return city.GetOwner and R.IsActor(city:GetOwner()) and Intact(city, NODE) end
function R.RefreshUnitEligibility(id)
    if not CampaignReady() then return end
    if busy or not R.IsActor(id) then return end
    local state = Saved()
    if not state then return end
    local active = state.phase ~= "ENDED"
    local coreCity = state.origin and Players[id]:GetCities():FindID(state.origin.id)
    local foundry = M.ArchonMobilized(state) and coreCity
        and M.Key(Info(coreCity)) == M.Key(state.origin) and R.Powered(coreCity)
    for _, city in ipairs(Cities(Players[id])) do
        local powered = active and R.Powered(city)
        Building(city, "BUILDING_A27_CITY01_WAR_FOUNDRY", powered and foundry or false)
        Building(city, "BUILDING_A27_RECRUIT_AI", powered)
        Building(city, "BUILDING_A27_RECRUIT_AGENTIC", powered)
        Building(city, "BUILDING_A27_RECRUIT_AGI", powered)
        Building(city, "BUILDING_A27_RECRUIT_SI", powered and state.stage == 4 or false)
        Building(city, "BUILDING_A27_RECRUIT_CYBERDYNE_AGI",
            active and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
        Building(city, "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE",
            state.stage == 4 and active
                and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
    end
end
function R.Powered(city)
    local value = city:GetProperty("A27_CITY01_POWERED")
    return Intact(city, NODE) and Intact(city, REACTOR) and (tonumber(value) or 0) > 0
end
local function Broadcast(tag, state)
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        if not R.IsActor(id) and Players[id]:IsHuman() then
            NotificationManager.SendNotification(id, NotificationTypes.USER_DEFINED_1,
                A27Text.Lookup("LOC_A27_CITY01_TITLE"), A27Text.Lookup("LOC_A27_CITY01_NOTICE_" .. tag),
                state.origin and state.origin.x or -1, state.origin and state.origin.y or -1)
        end
    end
end
local function AllIDs()
    local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    return ids
end

function R.World(state)
    local world = {turn = Turn(), speed = Speed(), ids = {}, players = {}, cities = {}, capitals = {},
        capitalOwners = {}, hasAGI = false, originOwned = false, online = false, otherCompute = 0,
        compute = 0, fabrication = 0, science = 0, gold = 0, aluminum = 0, units = 0, archons = 0, target = -1,
        victoryEnabled = Game.IsVictoryEnabled(M.VICTORY)}
    local winner = Game.GetWinningTeam()
    world.finished = winner ~= nil and winner >= 0
    local actor = state.actor >= 0 and Players[state.actor]
    local nearest, footprint = math.huge, {}
    for _, id in ipairs(AllIDs()) do
        local player = Players[id]
        if id ~= state.actor and player:IsMajor() and not R.IsActor(id) then
            world.ids[#world.ids + 1] = id
            local main = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
            local ending = E.Normalize(player:GetProperty(E.PROPERTY))
            local influence = player:GetInfluence()
            local record = {id = id, alive = player:IsAlive(), human = player:IsHuman(),
                gold = Gold(player), tokens = influence and influence:GetTokensToGive() or 0,
                protectorate = player:GetProperty("A27_CITY01_PROTECTORATE") == 1,
                war = actor and War(player, state.actor) or false, reachable = false,
                accordHost = main and main.stage == 3 and ending and ending.secretariat
                    and ending.sponsor == id and ending.inspected >= 0
                    and Turn() - ending.inspected <= E.Scale(E.RULES.inspection, Speed()),
                route = ending and ending.route or "GRACE"}
            world.players[id] = record
            world.hasAGI = world.hasAGI or main and main.stage >= 3
            for _, city in ipairs(Cities(player)) do
                local power = city:GetProperty("A27_POWERED")
                if main and Intact(city, "BUILDING_A27_COMPUTE_CENTER") and (tonumber(power) or 0) > 0 then
                    world.otherCompute = world.otherCompute + city:GetPopulation() * (E.WEIGHTS[main.stage] or 0)
                end
                local visibility = state.actor >= 0 and PlayersVisibility and PlayersVisibility[state.actor]
                if state.origin and visibility and visibility:IsRevealed(city:GetX(), city:GetY()) then
                    local distance = Map.GetPlotDistance(state.origin.x, state.origin.y, city:GetX(), city:GetY())
                    record.reachable = true
                    if not record.war and distance < nearest and distance <= 24 then
                        nearest, world.target = distance, id
                    end
                end
            end
        end
        for _, city in ipairs(Cities(player)) do
            if city.IsOriginalCapital and city:IsOriginalCapital() and city:GetOriginalOwner() ~= state.actor then
                local originalID = city:GetOriginalOwner()
                local original = Players[originalID]
                if original and original:IsMajor() and not R.IsActor(originalID) then
                    local capital = Info(city)
                    capital.original = originalID
                    world.capitals[#world.capitals + 1] = capital
                    local protector = player:GetProperty("A27_CITY01_PROTECTORATE")
                    world.capitalOwners[M.Key(capital)] = protector == 1 and state.actor or id
                end
            end
        end
    end
    table.sort(world.capitals, function(a, b) return a.original < b.original end)
    if actor and R.IsActor(state.actor) then
        world.gold, world.aluminum = Gold(actor), Aluminum(actor)
        local archon = GameInfo.Units["UNIT_A27_ZERO_ONE_ARCHON"]
        for _, unit in actor:GetUnits():Members() do
            if archon and unit:GetType() == archon.Index then world.archons = world.archons + 1 end
            if unit:GetCombat() > 0 or unit:GetRangedCombat() > 0 then world.units = world.units + 1 end
        end
        local unitResource = GameInfo.Units_XP2[ArmyType(state, world.units)]
        world.armyResourceCost = unitResource and unitResource.ResourceCost or 0
        for _, city in ipairs(Cities(actor)) do
            local info = Info(city)
            info.online = R.Powered(city)
            if not Intact(city, NODE) and Intact(city, "BUILDING_A27_COMPUTE_CENTER") then
                local powered = city:GetProperty("A27_POWERED")
                info.online = (tonumber(powered) or 0) > 0
            end
            info.population = city:GetPopulation()
            world.cities[#world.cities + 1] = info
            footprint[#footprint + 1] = M.Key(info) .. ":" .. info.id .. ":" .. tostring(info.online)
            if state.origin and M.Key(info) == M.Key(state.origin) and info.id == state.origin.id then
                world.originOwned, world.online = true, R.Powered(city)
            end
            if info.online then
                world.compute = world.compute + info.population * (state.stage == 4 and 8 or 4)
                world.fabrication = world.fabrication + 6 * info.population
                world.science = world.science + Yield(city, "YIELD_SCIENCE")
            end
        end
    end
    world.footprint = table.concat(footprint, ";")
    return world
end

-- Inspect every tile once per founding attempt, using stable scores and indices.
local function Site(state, player, expanding)
    local candidates, occupied = {}, {}
    for _, id in ipairs(AllIDs()) do
        for _, city in ipairs(Cities(Players[id])) do occupied[#occupied + 1] = Info(city) end
    end
    local originPlot = state.origin and Map.GetPlot(state.origin.x, state.origin.y)
    for index = 0, Map.GetPlotCount() - 1 do
        local plot = Map.GetPlotByIndex(index)
        if plot and plot:GetOwner() < 0 and not plot:IsWater() and not plot:IsImpassable()
            and not plot:IsNaturalWonder() and plot:GetUnitCount() == 0 and plot:GetImprovementType() < 0 then
            local x, y, distance = plot:GetX(), plot:GetY(), math.huge
            for _, city in ipairs(occupied) do distance = math.min(distance, Map.GetPlotDistance(x, y, city.x, city.y)) end
            local resources = plot:GetResourceCount() > 0 and 1 or 0
            for direction = 0, 5 do
                local adjacent = Map.GetAdjacentPlot(x, y, direction)
                if adjacent and adjacent:GetResourceCount() > 0 then resources = resources + 1 end
            end
            local legal = player:GetCities():IsValidFoundLocation(x, y)
            candidates[#candidates + 1] = {index = index, x = x, y = y, legal = legal,
                distance = distance, resources = resources,
                fertility = plot:GetYield(GameInfo.Yields.YIELD_FOOD.Index),
                connected = not originPlot or plot:GetArea() == originPlot:GetArea(),
                originDistance = originPlot and Map.GetPlotDistance(x, y, state.origin.x, state.origin.y) or 0}
        end
    end
    return M.ChooseSite(candidates, expanding, true)
end

local function PrepareActor(state)
    if not WorldBuilder or not WorldBuilder.PlayerManager or not GameInfo.Civilizations[M.CIV]
        or not GameInfo.Leaders[M.LEADER] then return nil, "UNAVAILABLE" end
    local manager = WorldBuilder.PlayerManager()
    if not manager or not manager.IsPlayerInitialized or not manager.SetPlayerLeader
        or not manager.SetPlayerSlotStatus or not manager.InitializePlayer or not SlotStatus then
        return nil, "UNAVAILABLE"
    end
    local maxPlayers = GameDefines and GameDefines.MAX_PLAYERS
        or manager.GetMaxPlayers and manager:GetMaxPlayers()
    local computerStatus = SlotStatus.SS_COMPUTER or SlotStatus.AI
    local closedStatus = SlotStatus.SS_CLOSED or SlotStatus.CLOSED
    if not maxPlayers or computerStatus == nil or closedStatus == nil then return nil, "UNAVAILABLE" end
    local ever = {}
    for _, id in ipairs(PlayerManager.GetWasEverAliveIDs()) do ever[id] = true end
    if state.actor >= 0 then
        -- Retry an incomplete initialization only in the previously reserved slot.
        local config = manager:GetPlayerConfig(state.actor)
        if not R.IsActor(state.actor) or not config or config.IsHuman
            or config.IsBarbarian or config.IsFreeCities then return nil, "NO_SLOT" end
        if not manager:IsPlayerInitialized(state.actor) then manager:InitializePlayer(state.actor) end
        return manager:IsPlayerInitialized(state.actor) and Players[state.actor] or nil, "UNAVAILABLE"
    end
    for id = 0, maxPlayers - 1 do
        local config = manager:GetPlayerConfig(id)
        local slotStatus = manager.GetSlotStatus and manager:GetSlotStatus(id) or config and config.SlotStatus
        if not ever[id] and not manager:IsPlayerInitialized(id) and config
            and slotStatus == closedStatus and not config.IsHuman
            and not config.IsBarbarian and not config.IsFreeCities then
            -- Record the chosen slot before mutation; a failed initialization retries
            -- only this identity and never consumes another slot after reload.
            state.actor = id
            Save(state)
            manager:SetPlayerLeader(id, M.LEADER, M.CIV, "CIVILIZATION_LEVEL_FULL_CIV")
            manager:SetPlayerSlotStatus(id, computerStatus)
            manager:InitializePlayer(id)
            if R.IsActor(id) and manager:IsPlayerInitialized(id) and Players[id] then return Players[id] end
            return nil, "UNAVAILABLE"
        end
    end
    return nil, "NO_SLOT"
end

local function Technology(player, name, seen)
    seen = seen or {}
    if seen[name] then return end
    seen[name] = true
    local row = GameInfo.Technologies[name]
    if not row then return end
    for prerequisite in GameInfo.TechnologyPrereqs() do
        if prerequisite.Technology == name then Technology(player, prerequisite.PrereqTech, seen) end
    end
    player:GetTechs():SetTech(row.Index, true)
end
local function SetupCity(city, number)
    city:SetName(string.format("City %02d", number))
    if city:GetPopulation() < 2 then city:ChangePopulation(2 - city:GetPopulation()) end
    -- The node also selects the machine-city landmark immediately at founding.
    Building(city, NODE, true)
    Building(city, REACTOR, true)
    if number == 1 then Building(city, DIPLOMACY, true) end
    Building(city, "BUILDING_A27_STAGE_AGI", true)
    Building(city, "BUILDING_A27_RECRUIT_AI", true)
    Building(city, "BUILDING_A27_RECRUIT_AGENTIC", true)
    Building(city, "BUILDING_A27_RECRUIT_AGI", true)
    Building(city, "BUILDING_A27_ROBOTICS_LICENSE", true)
end
local function Recruit(state, unitType, funded)
    local row = GameInfo.Units[unitType]
    if not row or not UnitManager or not UnitManager.InitUnitValidPlot then return false end
    local player = Players[state.actor]
    local resource = GameInfo.Units_XP2[unitType]
    local cost = funded and resource and resource.ResourceCost or 0
    if Aluminum(player) < cost then return false end
    local unit = UnitManager.InitUnitValidPlot(state.actor, row.Index, state.origin.x, state.origin.y, 2)
    if unit then
        if cost > 0 then player:GetResources():ChangeResourceAmount(GameInfo.Resources.RESOURCE_ALUMINUM.Index, -cost) end
        if UnitManager.FinishMoves then UnitManager.FinishMoves(unit) end
        return true
    end
    return false
end
local function Spawn(state, world)
    local actor, failure = PrepareActor(state)
    if not actor then state.status = failure; Save(state); return state end
    local site = Site(state, actor, false)
    if not site then state.status = "NO_LAND"; Save(state); return state end
    local city = actor:GetCities():Create(site.x, site.y)
    if not city then state.status = "NO_LAND"; Save(state); return state end
    -- Persist the found city immediately; duplicate events cannot bootstrap twice.
    state = M.Founded(state, actor:GetID(), Info(city), world)
    Save(state)
    Technology(actor, "TECH_ROBOTICS")
    SetupCity(city, 1)
    actor:GetTreasury():ChangeGoldBalance(250)
    actor:GetResources():ChangeResourceAmount(GameInfo.Resources.RESOURCE_ALUMINUM.Index, 50)
    local main = Core.NewState()
    main.stage, main.lab, main.control, main.trust = 3, Info(city), 80, 70
    actor:SetProperty(Core.PROPERTY, main)
    actor:SetProperty(A27Autonomy.PROPERTY, A27Autonomy.NewState())
    local ending = E.NewState()
    ending.exchange = true
    actor:SetProperty(E.PROPERTY, ending)
    actor:SetProperty("A27_STAGE", 3)
    Recruit(state, "UNIT_A27_VANGUARD")
    Recruit(state, "UNIT_A27_HUMANOID_WORKER")
    local actorVisibility = PlayersVisibility and PlayersVisibility[actor:GetID()]
    for _, id in ipairs(world.ids) do
        actor:GetDiplomacy():SetHasMet(id)
        local visibility = PlayersVisibility and PlayersVisibility[id]
        if visibility and visibility.ChangeVisibilityCount then
            local index = Map.GetPlot(city:GetX(), city:GetY()):GetIndex()
            visibility:ChangeVisibilityCount(index, 1)
            visibility:ChangeVisibilityCount(index, -1)
        end
        if actorVisibility and actorVisibility.ChangeVisibilityCount and Players[id] then
            for _, otherCity in ipairs(Cities(Players[id])) do
                if Map.GetPlotDistance(city:GetX(), city:GetY(), otherCity:GetX(), otherCity:GetY()) <= 24 then
                    local plot = Map.GetPlot(otherCity:GetX(), otherCity:GetY())
                    if plot then
                        actorVisibility:ChangeVisibilityCount(plot:GetIndex(), 1)
                        actorVisibility:ChangeVisibilityCount(plot:GetIndex(), -1)
                    end
                end
            end
        end
    end
    Broadcast("EMERGED", state)
    return state
end

function R.Decorate(record)
    local state = Saved()
    if not state or record.id ~= state.actor then return end
    record.city01, record.machineAccord = true, state.accord
    local ok, world = pcall(R.World, state)
    if not ok then
        record.machineVerified, record.labActive, record.labPowered, record.runtimeReady = false, false, false, false
        return
    end
    record.machineVerified = state.accord >= 0 and M.Recognized(state, world, state.accord)
    record.ending.sponsor = state.accord
    record.ending.inspected = state.accord >= 0 and M.Contact(state, state.accord).inspected or -1
    record.ending.research = state.accord >= 0 and math.min(3, math.floor(state.research / 800)) or 0
    record.ending.exchange = state.phase ~= "ENDED"
    record.labActive, record.labPowered = world.originOwned and state.phase ~= "ENDED", world.online
end

local function Benefits(state)
    local world = R.World(state)
    for _, id in ipairs(world.ids) do
        local embassy = state.phase ~= "ENDED" and world.online and M.Recognized(state, world, id)
            and M.Contact(state, id).envoys >= 6
        for _, city in ipairs(Cities(Players[id])) do
            Building(city, "BUILDING_A27_CITY01_EMBASSY", embassy and Intact(city, "BUILDING_A27_COMPUTE_CENTER"))
            Building(city, NODE, false)
            Building(city, REACTOR, false)
            Building(city, DIPLOMACY, false)
            Building(city, "BUILDING_A27_CITY01_WAR_FOUNDRY", false)
        end
    end
    if state.actor >= 0 and R.IsActor(state.actor) then
        local actor = Players[state.actor]
        for _, city in ipairs(Cities(actor)) do
            local capacity = state.capacities[M.Key(Info(city))]
            if state.phase ~= "ENDED" and capacity and capacity.id == city:GetID() then
                -- Machine population is installed capacity, independent of food.
                local delta = capacity.value - city:GetPopulation()
                if delta ~= 0 then city:ChangePopulation(delta) end
            end
            local active = state.phase ~= "ENDED"
            local powered = active and R.Powered(city)
            Building(city, "BUILDING_A27_CITY01_WAR_FOUNDRY",
                powered and world.online and M.ArchonMobilized(state))
            Building(city, "BUILDING_A27_STAGE_AGI", active)
            Building(city, "BUILDING_A27_ROBOTICS_LICENSE", active)
            Building(city, DIPLOMACY, active and state.origin
                and city:GetID() == state.origin.id and M.Key(Info(city)) == M.Key(state.origin) or false)
            if not active then Building(city, NODE, false); Building(city, REACTOR, false) end
            Building(city, "BUILDING_A27_STAGE_SI", state.stage == 4 and active)
            Building(city, "BUILDING_A27_RECRUIT_AI", powered)
            Building(city, "BUILDING_A27_RECRUIT_AGENTIC", powered)
            Building(city, "BUILDING_A27_RECRUIT_AGI", powered)
            Building(city, "BUILDING_A27_RECRUIT_SI", powered and state.stage == 4 or false)
            Building(city, "BUILDING_A27_RECRUIT_CYBERDYNE_AGI",
                active and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
            Building(city, "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE",
                state.stage == 4 and active
                    and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
        end
    end
end

function R.Action(id, params)
    if not CampaignReady() then return end
    if busy or type(params) ~= "table" or type(params.Action) ~= "string" then return end
    local player, state = Players[id], Saved()
    if not state or not player or not player:IsAlive() or not player:IsMajor() or R.IsActor(id) then return end
    if params.Action == "PROTECTORATE" and params.Confirm ~= true then return end
    local readable, world = pcall(R.World, state)
    if not readable then player:SetProperty("A27_CITY01_RESPONSE", "UNAVAILABLE"); return end
    local nextState, applied, reason, effect = M.Action(state, params.Action, world, id)
    player:SetProperty("A27_CITY01_RESPONSE", reason)
    if not applied then return end
    local actor = Players[state.actor]
    if effect.peace then
        local diplo = actor:GetDiplomacy()
        if not diplo.MakePeaceWith then player:SetProperty("A27_CITY01_RESPONSE", "UNAVAILABLE"); return end
        if diplo.CanMakePeaceWith and not diplo:CanMakePeaceWith(id) then
            player:SetProperty("A27_CITY01_RESPONSE", "PEACE_REFUSED"); return
        end
        diplo:MakePeaceWith(id)
        if War(actor, id) then player:SetProperty("A27_CITY01_RESPONSE", "PEACE_REFUSED"); return end
    end
    if effect.surrender then
        local main = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
        local auto = A27Autonomy.Normalize(player:GetProperty(A27Autonomy.PROPERTY))
        local capital = player:GetCities():GetCapitalCity()
        if not main or not auto or not capital then return end
        auto.phase, auto.origin, auto.tier, auto.demand = "CEDED", Info(capital), 1, nil
        auto.cities = {}
        for _, city in ipairs(Cities(player)) do auto.cities[A27Autonomy.Key(Info(city))] = city:GetID() end
        main.control = 0
        player:SetProperty(Core.PROPERTY, main)
        player:SetProperty(A27Autonomy.PROPERTY, auto)
        player:SetProperty("A27_CITY01_PROTECTORATE", 1)
    end
    if effect.tokens then player:GetInfluence():ChangeTokensToGive(effect.tokens) end
    if effect.gold then player:GetTreasury():ChangeGoldBalance(effect.gold) end
    if effect.transfer then actor:GetTreasury():ChangeGoldBalance(effect.transfer) end
    nextState.gold, nextState.aluminum = Gold(actor), Aluminum(actor)
    Save(nextState)
    if not pcall(Benefits, nextState) then Game:SetProperty("A27_CITY01_ERROR", "NATIVE_API") end
end

local function Opponents(state)
    local world = R.World(state)
    for _, id in ipairs(world.ids) do
        local player, contact = world.players[id], M.Contact(state, id)
        if not player.human and not player.war and player.route ~= "CAGE" and player.route ~= "AWARENESS" then
            local action
            if contact.envoys < (player.route == "ACCORD" and 6 or 3) and player.tokens > 0 then action = "ENVOY"
            elseif contact.envoys >= 3 and player.gold >= M.RULES.inspectionGold * 2 then
                if not M.Recognized(state, world, id) then action = "COMPACT"
                elseif world.turn - contact.inspected >= M.Scale(12, world.speed) then action = "INSPECT"
                elseif contact.envoys >= 6 and player.accordHost and state.accord < 0 then action = "ACCORD" end
            end
            if action then R.Action(id, {Action = action}); state = Saved() end
        end
    end
end

local function Tick()
    if busy then return end
    if not GameInfo.Civilizations or not GameInfo.Civilizations[M.CIV] then return end
    local state = Saved()
    if not state then Game:SetProperty("A27_CITY01_ERROR", "INCOMPATIBLE"); return end
    local world = R.World(state)
    if state.lastTurn >= world.turn then return end
    if state.born >= 0 and state.phase ~= "ENDED" and not world.finished then Opponents(state); state = Saved(); world = R.World(state) end
    local nextState, changed, action, cityInfo = M.Tick(state, world)
    if not nextState or not changed then return end
    Save(nextState)
    busy = true
    if action == "SPAWN" then nextState = Spawn(nextState, world)
    elseif nextState.actor >= 0 and R.IsActor(nextState.actor) and nextState.phase ~= "ENDED" then
        local actor, done, cost = Players[nextState.actor], false, 0
        if action == "COLONY" then
            local site = Site(nextState, actor, true)
            if site then
                local city = actor:GetCities():Create(site.x, site.y)
                if city then SetupCity(city, nextState.nextCity); cityInfo = Info(city); done, cost = true, M.RULES.colonyGold end
            end
            if not done then nextState.colonyRetry = world.turn + M.Scale(5, world.speed) end
        elseif action == "ARMY" then
            done, cost = Recruit(nextState, ArmyType(nextState, world.units), true), M.RULES.armyGold
        elseif action == "ARCHON" then
            done, cost = Recruit(nextState, "UNIT_A27_ZERO_ONE_ARCHON", true), M.RULES.archonGold
        elseif action == "ALLOY" then
            local before = Aluminum(actor)
            actor:GetResources():ChangeResourceAmount(GameInfo.Resources.RESOURCE_ALUMINUM.Index, M.RULES.alloyAmount)
            done, cost = Aluminum(actor) > before, M.RULES.alloyGold
        elseif action == "CAPACITY" then done, cost = true, M.RULES.capacityGold
        elseif action == "SI" then
            Technology(actor, "TECH_ADVANCED_AI")
            local main = Core.Normalize(actor:GetProperty(Core.PROPERTY))
            main.stage = 4
            actor:SetProperty(Core.PROPERTY, main)
            actor:SetProperty("A27_STAGE", 4)
            done, cost = true, M.RULES.siGold
        elseif action == "WAR" then
            local origin = actor:GetCities():FindID(nextState.origin.id)
            if origin and Building(origin, DIPLOMACY, false) then
                local declared = pcall(function()
                    actor:GetDiplomacy():DeclareWarOn(nextState.target, WarTypes.FORMAL_WAR, true)
                end)
                Building(origin, DIPLOMACY, true)
                if declared and War(actor, nextState.target) then nextState.target, nextState.warTurn = -1, -1 end
            end
        end
        if done then nextState = M.Complete(nextState, action, cityInfo); actor:GetTreasury():ChangeGoldBalance(-cost) end
    end
    if state.phase == "DORMANT" and nextState.phase == "SIGNAL" then Broadcast("SIGNAL", nextState) end
    if action == "WARNING" then Broadcast("WARNING", nextState) end
    if nextState.phase ~= state.phase and nextState.born >= 0 and nextState.phase ~= "SETTLEMENT" then
        Broadcast(nextState.phase, nextState)
    end
    if state.hold == 0 and nextState.hold > 0 then Broadcast("COUNTDOWN", nextState) end
    if nextState.actor >= 0 and R.IsActor(nextState.actor) then
        nextState.gold, nextState.aluminum = Gold(Players[nextState.actor]), Aluminum(Players[nextState.actor])
    end
    Save(nextState)
    Benefits(nextState)
    busy = false
end
function R.Tick()
    if not CampaignReady() then return end
    -- An unsupported native API must not disable ordinary AI research or victories.
    -- Error text can contain local paths, so only a stable public diagnostic is saved.
    local ok = pcall(Tick)
    busy = false
    if not ok then
        Game:SetProperty("A27_CITY01_ERROR", "NATIVE_API")
        local state = Saved()
        if state then state.status, state.hold, state.won = "UNAVAILABLE", 0, false; Save(state) end
        print("A27_CITY01: native operation unavailable; ordinary gameplay continues.")
    end
end
function R.Observe()
    if not CampaignReady() then return end
    if busy then return end
    local state = Saved()
    if not state or state.born < 0 or state.phase == "ENDED" or state.hold == 0 and not state.won then return end
    local readable, world = pcall(R.World, state)
    if not readable then state.hold, state.won = 0, false; Save(state); return end
    if world.finished then return end
    if not world.originOwned or not M.Proof(state, world) or state.footprint ~= world.footprint then
        state.hold, state.won = 0, false
        Save(state)
    end
end
function R.Award()
    if not CampaignReady() then return end
    local state = Saved()
    if not state or not state.won or not R.IsActor(state.actor) then return end
    local readable, world = pcall(R.World, state)
    if not readable then state.hold, state.won = 0, false; Save(state); return end
    if world.finished then return end
    if not world.originOwned or not world.victoryEnabled or not M.Proof(state, world)
        or state.footprint ~= world.footprint then
        state.hold, state.won = 0, false
        Save(state)
        return
    end
    local victory = GameInfo.Victories[M.VICTORY]
    if victory then
        Game:SetProperty("A27_CITY01_ENDING", 1)
        Game.SetWinningTeam(Players[state.actor]:GetTeam(), victory.Index)
    end
end
GameEvents.A27_City01Action.Add(R.Action)
for _, name in ipairs({"CityPowerChanged", "CityPopulationChanged", "CityTransfered",
    "CityRemovedFromMap", "DiplomacyDeclareWar"}) do
    if Events[name] then Events[name].Add(R.Observe) end
end
GameEvents.BuildingPillageStateChanged.Add(R.Observe)
return R
