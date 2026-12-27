-- Gameplay-only bridge for the independent machine polity. Never reuses a living,
-- eliminated, human, barbarian or Free Cities player. No UI-side state writes.
include("Ai2027City01Deployment")
include("Ai2027ArchonRules")
local Deployment = A27City01Deployment
A27City01Runtime = {}
local R, M, Core, E = A27City01Runtime, A27City01, A27Core, A27Endings
local NODE, REACTOR = "BUILDING_A27_CITY01_NODE", "BUILDING_A27_CITY01_REACTOR"
local DIPLOMACY = "BUILDING_A27_CITY01_DIPLOMACY"
local WAR_FOUNDRY = "BUILDING_A27_CITY01_WAR_FOUNDRY"
local MARKET_CORE = "BUILDING_A27_CITY01_MARKET_CORE"
local SINGULARITY_CORE = "BUILDING_A27_CITY01_SINGULARITY_CORE"
local busy = false
local scopedWorldCache = nil
local scopedWorldActive = false
local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local postLoadDirty = false
local initialTurnSeen = nil
local buildingIndexCache = {}

local function BuildingIndex(name)
    if name == nil then return nil end
    local idx = buildingIndexCache[name]
    if idx ~= nil then return idx or nil end
    local row = GameInfo and GameInfo.Buildings and GameInfo.Buildings[name]
    idx = row and row.Index or false
    buildingIndexCache[name] = idx
    return idx or nil
end

local function IsAwakeningMode()
    if Game and Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        return true
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, value = pcall(GameConfiguration.GetValue, "GAMEMODE_A27_CITY01")
        if ok and (value == true or value == 1 or value == "1") then
            return true
        end
    end
    return false
end

local function IsCity01ModeActive()
    if IsAwakeningMode() then return true end
    if PlayerManager and PlayerManager.GetAliveMajorIDs then
        for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
            local player = Players and Players[id]
            local cfg = PlayerConfigurations and PlayerConfigurations[id]
            if player and player.IsHuman and player:IsHuman()
                and cfg and cfg.GetCivilizationTypeName and cfg:GetCivilizationTypeName() == M.CIV then
                return true
            end
        end
    end
    return false
end

function R.BeginWorldCache()
    scopedWorldActive = true
    scopedWorldCache = nil
end

function R.InvalidateWorldCache()
    scopedWorldCache = nil
end

function R.EndWorldCache()
    scopedWorldActive = false
    scopedWorldCache = nil
end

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
local function Save(state) scopedWorldCache = nil; Game:SetProperty(M.PROPERTY, state) end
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
    local idx = BuildingIndex(name)
    if idx == nil then return false end
    local buildings = city:GetBuildings()
    return buildings:HasBuilding(idx) and not buildings:IsPillaged(idx)
end
local function Building(city, name, desired)
    local idx = BuildingIndex(name)
    if idx == nil then return false end
    local buildings = city:GetBuildings()
    local has = buildings:HasBuilding(idx)
    if desired and has and buildings.IsPillaged and buildings:IsPillaged(idx) then
        buildings:RemoveBuilding(idx)
        has = false
    end
    if desired and not has then
        if name == NODE then
            local monumentIdx = BuildingIndex("BUILDING_MONUMENT")
            if monumentIdx ~= nil and buildings:HasBuilding(monumentIdx) then
                buildings:RemoveBuilding(monumentIdx)
            end
        end
        city:GetBuildQueue():CreateBuilding(idx)
    elseif not desired and has then buildings:RemoveBuilding(idx) end
    return buildings:HasBuilding(idx) == desired
        and (not desired or not buildings.IsPillaged or not buildings:IsPillaged(idx))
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
    if state.ascendant and state.stage == 4 then
        local mod4 = units % 4
        if mod4 == 0 then return "UNIT_A27_SI_AUTONOMOUS_ARMOR" end
        if mod4 == 1 then return "UNIT_A27_SI_SUPPRESSOR" end
        if mod4 == 2 then return "UNIT_A27_ADAPTIVE_SIEGE" end
        return "UNIT_A27_ZERO_ONE_ARCHON"
    end
    return state.stage == 4 and units % 3 == 0 and "UNIT_A27_ADAPTIVE_SIEGE"
        or units % 2 == 0 and "UNIT_A27_SUPPRESSOR" or "UNIT_A27_VANGUARD"
end
local function War(player, id)
    return player:GetDiplomacy():IsAtWarWith(id)
end
function R.IsActor(id)
    local config = PlayerConfigurations and PlayerConfigurations[id]
    return config and config.GetCivilizationTypeName
        and config:GetCivilizationTypeName() == M.CIV or false
end
function R.IsNode(city) return city.GetOwner and R.IsActor(city:GetOwner()) and Intact(city, NODE) end
function R.RefreshUnitEligibility(id)
    if IsCity01ModeActive() then return end
    if not CampaignReady() then return end
    if busy or not R.IsActor(id) then return end
    local state = Saved()
    if not state then return end
    local active = state.phase ~= "ENDED"
    -- Cutting power to the founding core closes every War Foundry at once.
    local core = state.origin and Players[id]:GetCities():FindID(state.origin.id)
    local foundry = M.ArchonMobilized(state) and core
        and M.Key(Info(core)) == M.Key(state.origin) and R.Powered(core)
    for _, city in ipairs(Cities(Players[id])) do
        local powered = active and R.Powered(city)
        Building(city, WAR_FOUNDRY, powered and foundry or false)
        Building(city, "BUILDING_A27_RECRUIT_AI", powered)
        Building(city, "BUILDING_A27_RECRUIT_AGENTIC", powered)
        Building(city, "BUILDING_A27_RECRUIT_AGI", powered)
        Building(city, "BUILDING_A27_LOCAL_AI", powered)
        Building(city, "BUILDING_A27_LOCAL_AGI", powered)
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
local CITY01_CRISIS_TAGS = {
    WARNING = true, ASCENDANT = true, COUNTDOWN = true, ASCENDANT_COUNTDOWN = true,
}
local function ResolveNotifHash(channel)
    local row = GameInfo and GameInfo.Types and GameInfo.Types[channel]
    return (row and row.Hash) or (NotificationTypes and NotificationTypes.USER_DEFINED_1)
end
local function TargetCivName(targetID)
    local cfg = PlayerConfigurations and targetID and targetID >= 0 and PlayerConfigurations[targetID]
    local raw = cfg and cfg.GetCivilizationShortDescription and cfg:GetCivilizationShortDescription()
    return (A27Text.TryLookup and A27Text.TryLookup(raw)) or A27Text.Lookup("LOC_A27_CITY01_FOREIGN")
end
local function Broadcast(tag, state, ...)
    if not NotificationManager or not NotificationTypes then return end
    local channel = CITY01_CRISIS_TAGS[tag] and "NOTIFICATION_A27_CRISIS" or "NOTIFICATION_A27_CITY01"
    local notifHash = ResolveNotifHash(channel)
    local titleTag = CITY01_CRISIS_TAGS[tag] and "LOC_A27_NOTIF_TITLE_CITY01_CRISIS" or "LOC_A27_CITY01_TITLE"
    local x, y = state.origin and state.origin.x or -1, state.origin and state.origin.y or -1
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        if not R.IsActor(id) and Players[id]:IsHuman() then
            local body = A27Text.Lookup("LOC_A27_CITY01_NOTICE_" .. tag, ...)
            local tx, ty = x, y
            if tag == "WARNING" and state.target == id then
                body = A27Text.Lookup("LOC_A27_CITY01_NOTICE_WARNING_SELF")
                local cap = Players[id] and Players[id].GetCities and Players[id]:GetCities():GetCapitalCity()
                if cap then tx, ty = cap:GetX(), cap:GetY() end
            end
            pcall(NotificationManager.SendNotification, id, notifHash,
                A27Text.Lookup(titleTag), body, tx, ty)
        end
    end
end
local function AllIDs()
    local ids = PlayerManager.GetAliveIDs and PlayerManager.GetAliveIDs() or PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    return ids
end

-- The forecast and the award must agree on which native victory slots exist.
local ASCENDANT_FALLBACK = {
    "VICTORY_CONQUEST", "VICTORY_A27_AUTOPIA", "VICTORY_A27_CURSE",
    "VICTORY_A27_INTELLIGENCE", "VICTORY_TECHNOLOGY", "VICTORY_A27_AWARENESS",
    "VICTORY_A27_ACCORD", "VICTORY_SCORE", "VICTORY_CULTURE", "VICTORY_RELIGIOUS",
    "VICTORY_DIPLOMATIC",
}
local ASCENDANT_PREFERRED = {
    ECONOMIC = {"VICTORY_A27_CURSE", "VICTORY_A27_AUTOPIA", "VICTORY_CONQUEST", "VICTORY_SCORE"},
    SCIENCE = {"VICTORY_A27_INTELLIGENCE", "VICTORY_TECHNOLOGY", "VICTORY_A27_AUTOPIA", "VICTORY_CONQUEST"},
    FORCE = {"VICTORY_CONQUEST", "VICTORY_A27_AUTOPIA", "VICTORY_A27_INTELLIGENCE", "VICTORY_SCORE"},
}

local function FirstEnabled(order)
    for _, name in ipairs(order) do
        local row = GameInfo.Victories and GameInfo.Victories[name]
        if row and (not Game.IsVictoryEnabled or Game.IsVictoryEnabled(name)) then
            return row
        end
    end
    return nil
end

local function PickAscendantVictory(vector)
    return FirstEnabled(ASCENDANT_PREFERRED[vector] or {}) or FirstEnabled(ASCENDANT_FALLBACK)
end

local function RomeEnclave()
    local opening = Game:GetProperty("A27_ROME_OPENING")
    if opening and opening.status == "READY" then return opening.enclave end
end

function R.World(state)
    local turn = Turn()
    if scopedWorldActive and scopedWorldCache and scopedWorldCache.turn == turn
        and scopedWorldCache.actor == state.actor then
        return scopedWorldCache.world
    end
    local victoryEnabled = true
    if Game and Game.IsVictoryEnabled then
        victoryEnabled = Game.IsVictoryEnabled(M.VICTORY)
    end
    local world = {turn = turn, speed = Speed(), ids = {}, players = {}, cities = {}, capitals = {},
        capitalOwners = {}, hasAGI = false, immediateCity01 = RomeEnclave() ~= nil,
        originOwned = false, online = false, otherCompute = 0,
        compute = 0, fabrication = 0, science = 0, gold = 0, aluminum = 0, units = 0, archons = 0,
        target = -1, victoryEnabled = victoryEnabled, anyVictoryEnabled = FirstEnabled(ASCENDANT_FALLBACK) ~= nil,
        hasHuman = false, totalGold = 0, humanCapitalsTotal = 0, humanCapitalsHeld = 0}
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
            local inspectTurns = player:GetProperty("A27_TERAFAB_VERIFIED") == 1
                and E.RULES.verifiedInspection or E.RULES.inspection
            local isHuman = player:IsHuman()
            if isHuman then world.hasHuman = true end
            local pGold = Gold(player)
            world.totalGold = world.totalGold + math.max(0, pGold)
            local record = {id = id, alive = player:IsAlive(), human = isHuman,
                gold = pGold, tokens = influence and influence:GetTokensToGive() or 0,
                protectorate = player:GetProperty("A27_CITY01_PROTECTORATE") == 1,
                war = actor and War(player, state.actor) or false, reachable = false,
                accordHost = main and main.stage == 3 and ending and ending.secretariat
                    and ending.sponsor == id and ending.inspected >= 0
                    and Turn() - ending.inspected <= E.Scale(inspectTurns, Speed()),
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
                    local maxRange = state.ascendant and 40 or 24
                    if not record.war and distance < nearest and distance <= maxRange then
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
                    local effectiveOwner = protector == 1 and state.actor or id
                    world.capitalOwners[M.Key(capital)] = effectiveOwner
                    if original:IsHuman() then
                        world.humanCapitalsTotal = world.humanCapitalsTotal + 1
                        if effectiveOwner == state.actor then
                            world.humanCapitalsHeld = world.humanCapitalsHeld + 1
                        end
                    end
                end
            end
        end
    end
    table.sort(world.capitals, function(a, b) return a.original < b.original end)
    if actor and actor:IsAlive() and R.IsActor(state.actor) then
        world.gold, world.aluminum = Gold(actor), Aluminum(actor)
        world.totalGold = world.totalGold + math.max(0, world.gold)
        local archonIndex = GameInfo.Units and GameInfo.Units.UNIT_A27_ZERO_ONE_ARCHON
            and GameInfo.Units.UNIT_A27_ZERO_ONE_ARCHON.Index or -1
        for _, unit in actor:GetUnits():Members() do
            if unit:GetCombat() > 0 or unit:GetRangedCombat() > 0 then world.units = world.units + 1 end
            if archonIndex >= 0 and unit.GetType and unit:GetType() == archonIndex then
                world.archons = world.archons + 1
            end
        end
        local unitResource = GameInfo.Units_XP2[ArmyType(state, world.units)]
        world.armyResourceCost = unitResource and unitResource.ResourceCost or 0
        for _, city in ipairs(Cities(actor)) do
            local info = Info(city)
            info.online = R.Powered(city)
            -- A captured center can now have a skyline node without a machine
            -- reactor. Keep using its existing power source in that case.
            if Intact(city, "BUILDING_A27_COMPUTE_CENTER") and (not Intact(city, NODE)
                or (city:GetOriginalOwner() ~= state.actor
                    and not city:GetBuildings():HasBuilding(BuildingIndex(REACTOR)))) then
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
    if scopedWorldActive then
        scopedWorldCache = {turn = turn, actor = state.actor, world = world}
    end
    return world
end

-- Inspect eligible tiles once per founding attempt, prefiltering by distance and landmass.
function R.FindSite(state, player, expanding)
    local candidates, occupied = {}, {}
    for _, id in ipairs(AllIDs()) do
        for _, city in ipairs(Cities(Players[id])) do occupied[#occupied + 1] = Info(city) end
    end
    local originPlot = state.origin and Map.GetPlot(state.origin.x, state.origin.y)
    local originArea = originPlot and originPlot.GetArea and originPlot:GetArea() or nil
    local citiesApi = player and player.GetCities and player:GetCities()
    local foodYieldIndex = GameInfo.Yields and GameInfo.Yields.YIELD_FOOD and GameInfo.Yields.YIELD_FOOD.Index or 0
    local function consider(index, plot)
        if plot and plot:GetOwner() < 0 and not plot:IsWater() and not plot:IsImpassable()
            and not plot:IsNaturalWonder() and plot:GetUnitCount() == 0 and plot:GetImprovementType() < 0 then
            local x, y = plot:GetX(), plot:GetY()
            local originDistance = originPlot and Map.GetPlotDistance(x, y, state.origin.x, state.origin.y) or 0
            local connected = not originPlot or plot:GetArea() == originArea
            -- Prefilter colony candidates before scanning occupied cities and calling IsValidFoundLocation.
            if not expanding or (connected and originDistance >= 4 and originDistance <= 18) then
                local distance = math.huge
                for _, city in ipairs(occupied) do
                    local d = Map.GetPlotDistance(x, y, city.x, city.y)
                    if d < distance then
                        distance = d
                        if distance < 4 then break end
                    end
                end
                if distance >= 4 then
                    local resources = plot:GetResourceCount() > 0 and 1 or 0
                    for direction = 0, 5 do
                        local adjacent = Map.GetAdjacentPlot(x, y, direction)
                        if adjacent and adjacent:GetResourceCount() > 0 then resources = resources + 1 end
                    end
                    local legal = true
                    if citiesApi and citiesApi.IsValidFoundLocation then
                        local ok, valid = pcall(citiesApi.IsValidFoundLocation, citiesApi, x, y)
                        if ok and valid ~= nil then legal = valid == true end
                    end
                    candidates[#candidates + 1] = {index = index, x = x, y = y, legal = legal,
                        distance = distance, resources = resources,
                        fertility = plot:GetYield(foodYieldIndex),
                        connected = connected,
                        originDistance = originDistance}
                end
            end
        end
    end
    -- Prefer the opening's protected site, but never displace cities, units
    -- or improvements that arrived during the race to AGI.
    local enclave = not expanding and RomeEnclave()
    if enclave then
        local plot = Map.GetPlot(enclave.x, enclave.y)
        if plot then
            consider(plot:GetIndex(), plot)
            local reserved = M.ChooseSite(candidates, false, true)
            if reserved then return reserved end
        end
    end
    if expanding and originPlot and Map.GetPlotXYWithRangeCheck then
        -- Colonies must be within 18 hexes. Use native wrapping and keep
        -- the original plot index for deterministic tie-breaking.
        local seen = {}
        for dx = -18, 18 do
            for dy = -18, 18 do
                local plot = Map.GetPlotXYWithRangeCheck(state.origin.x, state.origin.y, dx, dy, 18)
                local index = plot and plot:GetIndex()
                if index and not seen[index] then
                    seen[index] = true
                    consider(index, plot)
                end
            end
        end
    else
        -- The first founding has no origin. Retain the exhaustive search
        -- for hosts without the range API as well.
        for index = 0, Map.GetPlotCount() - 1 do consider(index, Map.GetPlotByIndex(index)) end
    end
    return M.ChooseSite(candidates, expanding, true)
end

-- The all-player limit includes slots that can accept a leader but cannot
-- safely found a major capital. A native crash during Create bypasses pcall.
-- Require a positive major limit, even for a slot reserved by an older save.
local function MajorSlotLimit(manager)
    local total = GameDefines and GameDefines.MAX_PLAYERS
        or manager.GetMaxPlayers and manager:GetMaxPlayers()
    local limit = GameDefines and GameDefines.MAX_MAJOR_PLAYERS
    if MapConfiguration and MapConfiguration.GetMaxMajorPlayers then
        local ok, count = pcall(MapConfiguration.GetMaxMajorPlayers)
        if ok and type(count) == "number" then
            limit = limit and math.min(limit, count) or count
        end
    end
    if type(total) ~= "number" or type(limit) ~= "number" or limit < 1
        or limit ~= math.floor(limit) or limit > total then return 0 end
    return limit
end

-- The Rome shortcut assigns the Overseer a full computer major before map
-- generation. Revalidate that exact, unused seat on activation and on retries.
-- A stale reservation must never fall through to the WorldBuilder allocator.
local function RomeSeat(state)
    local opening = Game:GetProperty("A27_ROME_OPENING")
    if not opening or opening.machineSeat == nil then return nil end
    local id = opening.machineSeat
    if opening.status ~= "READY" or id ~= 9 or not opening.enclave
        or (state and state.actor >= 0 and state.actor ~= id) then return false end
    local actor, config = Players[id], PlayerConfigurations and PlayerConfigurations[id]
    if not actor or not actor:IsMajor() or actor:IsHuman() or not R.IsActor(id)
        or not config.GetLeaderTypeName or config:GetLeaderTypeName() ~= M.LEADER
        or #Cities(actor) ~= 0 then return false end
    local team = actor:GetTeam()
    if not team or team < 0 then return false end
    for _, other in ipairs(PlayerManager.GetAliveMajorIDs()) do
        if other ~= id and Players[other]:GetTeam() == team then return false end
    end
    return actor
end

-- Non-mutating capability probe so SIGNAL is never broadcast if mid-game spawning is unavailable.
local function CanSpawnActor(state)
    local seat = RomeSeat(state)
    if seat ~= nil then return seat ~= false, seat and "READY" or "NO_SLOT" end
    if not WorldBuilder or not WorldBuilder.PlayerManager
        or not GameInfo.Civilizations or not GameInfo.Civilizations[M.CIV]
        or not GameInfo.Leaders or not GameInfo.Leaders[M.LEADER]
        or not SlotStatus then
        return false, "UNAVAILABLE"
    end
    local okMgr, manager = pcall(WorldBuilder.PlayerManager)
    if not okMgr or not manager or not manager.IsPlayerInitialized or not manager.SetPlayerLeader
        or not manager.SetPlayerSlotStatus or not manager.InitializePlayer
        or not manager.GetPlayerConfig then
        return false, "UNAVAILABLE"
    end
    local maxPlayers = MajorSlotLimit(manager)
    local computerStatus = SlotStatus.SS_COMPUTER or SlotStatus.AI
    local closedStatus = SlotStatus.SS_CLOSED or SlotStatus.CLOSED
    if computerStatus == nil or closedStatus == nil then return false, "UNAVAILABLE" end
    if maxPlayers == 0 or (state and state.actor >= maxPlayers) then return false, "NO_SLOT" end
    if state and state.actor >= 0 then
        local okCfg, config = pcall(manager.GetPlayerConfig, manager, state.actor)
        if not okCfg or not R.IsActor(state.actor) or not config or config.IsHuman
            or config.IsBarbarian or config.IsFreeCities then return false, "NO_SLOT" end
        return true, "READY"
    end
    local ever = {}
    if PlayerManager and PlayerManager.GetWasEverAliveIDs then
        for _, id in ipairs(PlayerManager.GetWasEverAliveIDs()) do ever[id] = true end
    end
    for id = 0, maxPlayers - 1 do
        local okCfg, config = pcall(manager.GetPlayerConfig, manager, id)
        local okInit, initialized = pcall(manager.IsPlayerInitialized, manager, id)
        local slotStatus = manager.GetSlotStatus and manager:GetSlotStatus(id)
            or (okCfg and config and config.SlotStatus)
        if okCfg and okInit and not ever[id] and not initialized and config
            and slotStatus == closedStatus and not config.IsHuman
            and not config.IsBarbarian and not config.IsFreeCities then
            return true, "READY"
        end
    end
    return false, "NO_SLOT"
end
R.CanSpawnActor = CanSpawnActor

local function PrepareActor(state)
    local seat = RomeSeat(state)
    if seat == false then return nil, "NO_SLOT" end
    if seat then return seat end
    if not WorldBuilder or not WorldBuilder.PlayerManager or not GameInfo.Civilizations[M.CIV]
        or not GameInfo.Leaders[M.LEADER] then return nil, "UNAVAILABLE" end
    local manager = WorldBuilder.PlayerManager()
    if not manager or not manager.IsPlayerInitialized or not manager.SetPlayerLeader
        or not manager.SetPlayerSlotStatus or not manager.InitializePlayer or not SlotStatus then
        return nil, "UNAVAILABLE"
    end
    local maxPlayers = MajorSlotLimit(manager)
    local computerStatus = SlotStatus.SS_COMPUTER or SlotStatus.AI
    local closedStatus = SlotStatus.SS_CLOSED or SlotStatus.CLOSED
    if computerStatus == nil or closedStatus == nil then return nil, "UNAVAILABLE" end
    if maxPlayers == 0 or (state and state.actor >= maxPlayers) then return nil, "NO_SLOT" end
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
            -- Initialize slot before permanently reserving state.actor; if the engine
            -- rejects mid-game slot initialization, roll back instead of deadlocking.
            local okLead = pcall(manager.SetPlayerLeader, manager, id, M.LEADER, M.CIV, "CIVILIZATION_LEVEL_FULL_CIV")
            local okStat = okLead and pcall(manager.SetPlayerSlotStatus, manager, id, computerStatus)
            local okInit = okStat and pcall(manager.InitializePlayer, manager, id)
            if okInit and R.IsActor(id) and manager:IsPlayerInitialized(id) and Players[id] then
                state.actor = id
                Save(state)
                return Players[id]
            end
            if R.IsActor(id) then
                state.actor = id
                Save(state)
            end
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
-- The node supplies gameplay benefits. A separate marker selects the skyline.
local function EnsureColonySkyline(city, playerID)
    if Deployment.EnsureColonyVariant(city, playerID, Building) then
        Building(city, NODE, true)
    end
end

local function SetupCity(city, number)
    local label = string.format("%02d", number)
    local name = "City " .. label
    if Locale and Locale.HasTextKey and Locale.HasTextKey("LOC_A27_CITY01_CITY_NAME")
        and Locale.Lookup then
        local ok, localized = pcall(Locale.Lookup, "LOC_A27_CITY01_CITY_NAME", label)
        if ok and type(localized) == "string" and localized ~= ""
            and localized ~= "LOC_A27_CITY01_CITY_NAME" then
            name = localized
        end
    end
    city:SetName(name)
    if city:GetPopulation() < 2 then city:ChangePopulation(2 - city:GetPopulation()) end
    -- City 01 (number == 1) always keeps its base skyline; colonies (City 02+) cycle
    -- through Crown, Spire, Gate, and Halo variants.
    if number == 1 then
        Building(city, NODE, true)
        Deployment.ClearColonyVariants(city, Building)
        Building(city, DIPLOMACY, true)
    else
        EnsureColonySkyline(city, city:GetOwner())
    end
    Building(city, REACTOR, true)
    Building(city, "BUILDING_A27_STAGE_AGI", true)
    Building(city, "BUILDING_A27_RECRUIT_AI", true)
    Building(city, "BUILDING_A27_RECRUIT_AGENTIC", true)
    Building(city, "BUILDING_A27_RECRUIT_AGI", true)
    Building(city, "BUILDING_A27_LOCAL_AI", true)
    Building(city, "BUILDING_A27_LOCAL_AGI", true)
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
    local site = R.FindSite(state, actor, false)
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

local function Benefits(state, cachedWorld)
    if IsCity01ModeActive() then return end
    local world = cachedWorld or R.World(state)
    for _, id in ipairs(world.ids) do
        local embassy = state.phase ~= "ENDED" and world.online and M.Recognized(state, world, id)
            and M.Contact(state, id).envoys >= 6
        for _, city in ipairs(Cities(Players[id])) do
            Building(city, "BUILDING_A27_CITY01_EMBASSY", embassy and Intact(city, "BUILDING_A27_COMPUTE_CENTER"))
            Building(city, NODE, false)
            Building(city, REACTOR, false)
            Building(city, DIPLOMACY, false)
            Building(city, WAR_FOUNDRY, false)
            Building(city, MARKET_CORE, false)
            Building(city, SINGULARITY_CORE, false)
        end
    end
    if state.actor >= 0 and R.IsActor(state.actor) then
        local actor = Players[state.actor]
        if actor and actor:IsAlive() then
            for _, city in ipairs(Cities(actor)) do
                local capacity = state.capacities[M.Key(Info(city))]
                if state.phase ~= "ENDED" and capacity and capacity.id == city:GetID() then
                    -- Machine population is installed capacity, independent of food.
                    local delta = capacity.value - city:GetPopulation()
                    if delta ~= 0 then city:ChangePopulation(delta) end
                end
                local active = state.phase ~= "ENDED"
                local powered = active and R.Powered(city)
                local ascendantActive = active and state.ascendant and powered
                Building(city, "BUILDING_A27_STAGE_AGI", active)
                Building(city, "BUILDING_A27_ROBOTICS_LICENSE", active)
                local origin = active and state.origin and city:GetID() == state.origin.id
                    and M.Key(Info(city)) == M.Key(state.origin) or false
                Building(city, DIPLOMACY, origin)
                -- Older saves have no explicit marker on the fully grown city.
                if origin then
                    Deployment.ClearColonyVariants(city, Building)
                elseif active and Intact(city, NODE) then
                    Deployment.EnsureColonyVariant(city, state.actor, Building)
                end
                if not active then Building(city, NODE, false); Building(city, REACTOR, false) end
                Building(city, WAR_FOUNDRY, powered and world.online and M.ArchonMobilized(state) or false)
                Building(city, MARKET_CORE, ascendantActive or false)
                Building(city, SINGULARITY_CORE, ascendantActive or false)
                Building(city, "BUILDING_A27_STAGE_SI", state.stage == 4 and active)
                Building(city, "BUILDING_A27_RECRUIT_AI", powered)
                Building(city, "BUILDING_A27_RECRUIT_AGENTIC", powered)
                Building(city, "BUILDING_A27_RECRUIT_AGI", powered)
                Building(city, "BUILDING_A27_LOCAL_AI", powered)
                Building(city, "BUILDING_A27_LOCAL_AGI", powered)
                Building(city, "BUILDING_A27_RECRUIT_SI", powered and state.stage == 4 or false)
                Building(city, "BUILDING_A27_RECRUIT_CYBERDYNE_AGI",
                    active and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
                Building(city, "BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE",
                    state.stage == 4 and active
                        and Intact(city, "BUILDING_A27_CYBERDYNE_LAB") or false)
            end
        end
    end
end

function R.Action(id, params)
    if IsCity01ModeActive() then return end
    if not CampaignReady() then return end
    if busy or type(params) ~= "table" or type(params.Action) ~= "string" then return end
    local player, state = Players[id], Saved()
    if not state or not player or not player:IsAlive() or not player:IsMajor() or R.IsActor(id) then return end
    if params.Action == "PROTECTORATE" and params.Confirm ~= true and params.Confirm ~= 1 then return end
    local readable, world = pcall(R.World, state)
    if not readable then player:SetProperty("A27_CITY01_RESPONSE", "UNAVAILABLE"); return end
    local nextState, applied, reason, effect = M.Action(state, params.Action, world, id)
    player:SetProperty("A27_CITY01_RESPONSE", reason)
    if not applied then return end
    local actor = Players[state.actor]
    if not actor or not actor:IsAlive() then player:SetProperty("A27_CITY01_RESPONSE", "UNAVAILABLE"); return end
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
        if actor and War(actor, id) and actor:GetDiplomacy().MakePeaceWith then
            pcall(actor:GetDiplomacy().MakePeaceWith, actor:GetDiplomacy(), id)
        end
        player:SetProperty("A27_CITY01_PROTECTORATE", 1)
    end
    if effect.tokens and player.GetInfluence and player:GetInfluence() then
        player:GetInfluence():ChangeTokensToGive(effect.tokens)
    end
    if effect.gold then player:GetTreasury():ChangeGoldBalance(effect.gold) end
    if effect.transfer then actor:GetTreasury():ChangeGoldBalance(effect.transfer) end
    local wasAscendant = state.ascendant == true
    nextState.gold, nextState.aluminum = Gold(actor), Aluminum(actor)
    Save(nextState)
    if wasAscendant and not nextState.ascendant then
        Broadcast("DEESCALATED", nextState)
    end
    if not pcall(Benefits, nextState) then Game:SetProperty("A27_CITY01_ERROR", "NATIVE_API") end
end

local function Opponents(state, cachedWorld)
    if state.ascendant then return false end
    local world = cachedWorld or R.World(state)
    local acted = false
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
            if action then R.Action(id, {Action = action}); state = Saved(); acted = true end
        end
    end
    return acted
end

local function Tick()
    if busy then return end
    if not GameInfo.Civilizations or not GameInfo.Civilizations[M.CIV] then return end
    local state = Saved()
    if not state then Game:SetProperty("A27_CITY01_ERROR", "INCOMPATIBLE"); return end
    local world = R.World(state)
    -- Dormant actors can receive a first-AGI completion after the opening tick.
    -- M.Tick decides whether this is a duplicate before any world mutation.
    if state.lastTurn >= world.turn and state.phase ~= "DORMANT" then return end
    if state.born >= 0 and state.phase ~= "ENDED" and not world.finished then
        if Opponents(state, world) then
            state = Saved()
            world = R.World(state)
        end
    end
    local nextState, changed, action, cityInfo = M.Tick(state, world)
    if not nextState or not changed then return end
    Save(nextState)
    busy = true
    local worldMutated, actionCompleted = false, false
    if action == "SPAWN" then nextState = Spawn(nextState, world); worldMutated = true
    elseif nextState.actor >= 0 and R.IsActor(nextState.actor) and nextState.phase ~= "ENDED"
        and Players[nextState.actor] and Players[nextState.actor]:IsAlive() then
        local actor, done, cost = Players[nextState.actor], false, 0
        if action == "COLONY" then
            local site = R.FindSite(nextState, actor, true)
            if site then
                local city = actor:GetCities():Create(site.x, site.y)
                if city then SetupCity(city, nextState.nextCity); cityInfo = Info(city); done, cost = true, M.RULES.colonyGold end
            end
            if not done then nextState.colonyRetry = world.turn + M.Scale(5, world.speed) end
        elseif action == "ARMY" then
            done, cost = Recruit(nextState, ArmyType(nextState, world.units), true), M.RULES.armyGold
        elseif action == "ARCHON" then
            done, cost = Recruit(nextState, "UNIT_A27_ZERO_ONE_ARCHON", true), M.RULES.archonGold
        elseif action == "TREASURY" then
            actor:GetTreasury():ChangeGoldBalance(M.RULES.treasuryGain)
            done, cost = true, 0
        elseif action == "SINGULARITY" then
            done, cost = true, M.RULES.singularityGold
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
            done, cost = true, M.RULES.asiGold
        elseif action == "WAR" or action == "WAR_ASCENDANT" then
            local origin = actor:GetCities():FindID(nextState.origin.id)
            local warDeclared = false
            if origin and Building(origin, DIPLOMACY, false) then
                local declared = pcall(function()
                    actor:GetDiplomacy():DeclareWarOn(nextState.target, WarTypes.FORMAL_WAR, true)
                end)
                Building(origin, DIPLOMACY, true)
                warDeclared = declared and War(actor, nextState.target)
            end
            if warDeclared then
                nextState.target, nextState.warTurn, nextState.warAttempts = -1, -1, 0
                worldMutated = true
            else
                nextState.warAttempts = (nextState.warAttempts or 0) + 1
                if nextState.warAttempts >= 2 then
                    -- Clear target + enter cooldown so a stubborn declaration failure never starves City 01.
                    nextState.target, nextState.warTurn, nextState.warAttempts = -1, -1, 0
                    nextState.warCooldown = world.turn + M.Scale(M.RULES.truce, world.speed)
                end
            end
        end
        if done then
            nextState = M.Complete(nextState, action, cityInfo)
            actor:GetTreasury():ChangeGoldBalance(-cost)
            worldMutated, actionCompleted = true, true
        end
    end
    if state.phase == "DORMANT" and nextState.phase == "SIGNAL" and action ~= "SPAWN" then
        local ready, reason = CanSpawnActor(nextState)
        if ready then Broadcast("SIGNAL", nextState)
        else nextState.status = reason end
    end
    if action == "WARNING" then Broadcast("WARNING", nextState, TargetCivName(nextState.target)) end
    if nextState.phase ~= state.phase and nextState.born >= 0 and nextState.phase ~= "SETTLEMENT" then
        Broadcast(nextState.phase, nextState)
    end
    if nextState.ascendant and (state.stage or 3) < 4 and (nextState.stage or 3) >= 4 then
        Broadcast("SUCCESSOR", nextState)
    end
    if action == "ARCHON" and actionCompleted and not nextState.archonAnnounced then
        nextState.archonAnnounced = true
        Broadcast("ARCHON_DEPLOYED", nextState)
    end
    if state.hold == 0 and nextState.hold > 0 then Broadcast("COUNTDOWN", nextState) end
    if (state.ascendantHold or 0) == 0 and (nextState.ascendantHold or 0) > 0 then
        Broadcast("ASCENDANT_COUNTDOWN", nextState)
    end
    if not state.ascendant and nextState.ascendant then
        Game:SetProperty("A27_SECOND_RENAISSANCE", 1)
    end
    if nextState.actor >= 0 and R.IsActor(nextState.actor)
        and Players[nextState.actor] and Players[nextState.actor]:IsAlive() then
        nextState.gold, nextState.aluminum = Gold(Players[nextState.actor]), Aluminum(Players[nextState.actor])
    end
    Save(nextState)
    Benefits(nextState, (not worldMutated and nextState.phase == state.phase) and world or nil)
    busy = false
end
function R.Tick()
    if IsCity01ModeActive() then return end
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

function R.Observe()
    if DeferLoadEvent() or busy then return end
    local state = Saved()
    if not state or state.born < 0 or state.phase == "ENDED"
        or (state.hold == 0 and (state.ascendantHold or 0) == 0 and not state.won) then return end
    if IsCity01ModeActive() or not CampaignReady() then return end
    local readable, world = pcall(R.World, state)
    if not readable then
        state.hold, state.ascendantHold, state.won, state.wonVector = 0, 0, false, "NONE"
        state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
        Save(state); return
    end
    if world.finished then return end
    if state.ascendant then
        local vectors = M.AscendantProof(state, world)
        local active = state.ascendantVector ~= "NONE" and vectors[state.ascendantVector]
        if not world.originOwned or not active or state.footprint ~= world.footprint then
            local hadHold = (state.ascendantHold or 0) > 0
            state.hold, state.ascendantHold, state.won, state.wonVector = 0, 0, false, "NONE"
            state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
            Save(state)
            if hadHold then Broadcast("DISRUPTED", state) end
        end
        return
    end
    if not world.originOwned or not M.Proof(state, world) or state.footprint ~= world.footprint then
        local hadHold = (state.hold or 0) > 0
        state.hold, state.won = 0, false
        Save(state)
        if hadHold then Broadcast("DISRUPTED", state) end
    end
end
function R.Award()
    if IsCity01ModeActive() then return end
    if not CampaignReady() then return end
    local state = Saved()
    if not state or not state.won or not R.IsActor(state.actor) then return end
    local actor = Players[state.actor]
    if not actor or not actor:IsAlive() then return end
    local readable, world = pcall(R.World, state)
    if not readable then
        state.hold, state.ascendantHold, state.won, state.wonVector = 0, 0, false, "NONE"
        Save(state); return
    end
    if world.finished then return end
    if state.ascendant and state.wonVector and state.wonVector ~= "NONE" then
        local vectors = M.AscendantProof(state, world)
        if not world.originOwned or not vectors[state.wonVector]
            or state.footprint ~= world.footprint then
            state.hold, state.ascendantHold, state.won, state.wonVector = 0, 0, false, "NONE"
            state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
            Save(state)
            return
        end
        local victory = PickAscendantVictory(state.wonVector)
        if victory then
            local team = Players[state.actor]:GetTeam()
            Game:SetProperty("A27_CITY01_ENDING", 2)
            Game:SetProperty("A27_CITY01_TEAM", team)
            Game:SetProperty("A27_CITY01_WINNER", {team = team})
            Game:SetProperty("A27_CITY01_VECTOR", state.wonVector)
            Game.SetWinningTeam(team, victory.Index)
        end
        return
    end
    if not world.originOwned or not world.victoryEnabled or not M.Proof(state, world)
        or state.footprint ~= world.footprint then
        state.hold, state.won = 0, false
        Save(state)
        return
    end
    local victory = GameInfo.Victories[M.VICTORY]
    if victory then
        local team = Players[state.actor]:GetTeam()
        Game:SetProperty("A27_CITY01_ENDING", 1)
        Game:SetProperty("A27_CITY01_TEAM", team)
        Game:SetProperty("A27_CITY01_WINNER", {team = team})
        Game.SetWinningTeam(team, victory.Index)
    end
end
-- Custom single-player Overseer (CIVILIZATION_A27_CITY01) experience outside
-- City 01: Awakening mode:
--   1. Starting Warrior/Scout -> robotic scout (UNIT_A27_PATHFINDER_SCOUT).
--   2. First founded city (capital) receives BUILDING_A27_CITY01_NODE (2x Canyon
--      Citadel model) + BUILDING_A27_CITY01_REACTOR (+6 free Power).
--   3. Applied & Agentic tier robot units trainable by default from Turn 1, with
--      built-in Compute + Aluminum allowance without needing a Datacenter.
local CUSTOM_START_TECHS = {
    "TECH_COMPUTERS",
    "TECH_TELECOMMUNICATIONS",
    "TECH_ADVANCED_FLIGHT",
}

local OVERSEER_UNIT = "UNIT_A27_COORDINATION_FRAME"
local OVERSEER_MAX_CHARGES = 4
local OVERSEER_RECHARGE_TURNS = 10
local OVERSEER_PRODUCTION_PERCENT = 25
local OVERSEER_PRODUCTION_MIN = 12
local OVERSEER_WORKER_MOVE_BONUS = 1
local OVERSEER_WORKER_HEAL = 15

local function IsOverseer(unit)
    local index = unit.GetType and unit:GetType() or unit:GetUnitType()
    local row = GameInfo.Units[index]
    return row and (row.UnitType == OVERSEER_UNIT or row.UnitType == "UNIT_A27_OVERSEER")
end

local function PlayerUnits(player)
    local list = {}
    if not player or not player.GetUnits then return list end
    local api = player:GetUnits()
    if api and api.Members then
        for _, u in api:Members() do list[#list + 1] = u end
    end
    return list
end

local function UnitCharges(unit)
    if not unit or not unit.GetBuildCharges then return OVERSEER_MAX_CHARGES end
    local ok, charges = pcall(unit.GetBuildCharges, unit)
    return (ok and type(charges) == "number") and charges or OVERSEER_MAX_CHARGES
end

local function OverseerStateKey(playerID)
    return "A27_OVERSEER_STATE_" .. tostring(playerID)
end

local function ReadOverseerState(playerID)
    local raw = Game and Game.GetProperty and Game:GetProperty(OverseerStateKey(playerID))
    if type(raw) == "table" then return raw end
    return {}
end

local function SaveOverseerState(playerID, state)
    if Game and Game.SetProperty then
        Game:SetProperty(OverseerStateKey(playerID), state)
    end
end

local function FindOverseerUnits(player)
    local found = {}
    for _, u in ipairs(PlayerUnits(player)) do
        if IsOverseer(u) then
            found[#found + 1] = u
        end
    end
    return found
end

local function IsFriendlyWorker(unit)
    if not unit or not unit.GetType or not GameInfo or not GameInfo.Units then return false end
    local t = unit:GetType()
    local hw = GameInfo.Units.UNIT_A27_HUMANOID_WORKER
    local vb = GameInfo.Units.UNIT_BUILDER
    return (hw and t == hw.Index) or (vb and t == vb.Index)
end

local function OverseerProdBonus(cityProdYield)
    local base = math.max(0, tonumber(cityProdYield) or 0)
    local scaled = math.floor(base * OVERSEER_PRODUCTION_PERCENT / 100 + 0.5)
    return math.max(OVERSEER_PRODUCTION_MIN, scaled)
end

local function OverseerOwningCity(player, plot)
    if not player or not plot then return nil end
    local px, py = plot:GetX(), plot:GetY()
    if plot.GetCityID then
        local ok, cid = pcall(plot.GetCityID, plot)
        if ok and cid and cid >= 0 and player.GetCities then
            local found = player:GetCities():FindID(cid)
            if found then return found end
        end
    end
    local nearest, bestDist = nil, math.huge
    for _, city in ipairs(Cities(player)) do
        if city:GetX() == px and city:GetY() == py then return city end
        local d = Map and Map.GetPlotDistance and Map.GetPlotDistance(px, py, city:GetX(), city:GetY()) or 99
        if d <= 3 and d < bestDist then
            nearest, bestDist = city, d
        end
    end
    return nearest
end

local function OverseerCityActiveBuild(city)
    if not city or not city.GetBuildQueue then return false, nil end
    local queue = city:GetBuildQueue()
    if not queue then return false, nil end
    local current = nil
    if queue.CurrentlyBuilding then
        local ok, item = pcall(queue.CurrentlyBuilding, queue)
        if ok and item and item ~= "" and item ~= "NONE" then current = item end
    end
    if not current and queue.CurrentProduction then
        local ok, item = pcall(queue.CurrentProduction, queue)
        if ok and item and item ~= "" and item ~= "NONE" then current = item end
    end
    if not current and queue.GetCurrentProductionTypeHash then
        local ok, hash = pcall(queue.GetCurrentProductionTypeHash, queue)
        if ok and hash and hash ~= 0 then current = hash end
    end
    return current ~= nil, current
end

local function IsOverseerConstructionTile(city, plot, currentItem)
    if not city or not plot then return false end
    local px, py = plot:GetX(), plot:GetY()
    if (plot.IsCity and plot:IsCity()) or (px == city:GetX() and py == city:GetY()) then
        return true
    end
    local dType = plot.GetDistrictType and plot:GetDistrictType() or -1
    if dType and dType >= 0 and city.GetDistricts then
        local districts = city:GetDistricts()
        if districts and districts.Members then
            for _, dist in districts:Members() do
                local matchPos = dist.GetX and dist.GetY and dist:GetX() == px and dist:GetY() == py
                local matchType = dist.GetType and dist:GetType() == dType
                if (matchPos or matchType) and dist.IsComplete and not dist:IsComplete() then
                    return true
                end
            end
        end
        if plot.IsDistrictComplete and not plot:IsDistrictComplete() then
            return true
        end
    end
    if plot.GetWonderType then
        local okW, wType = pcall(plot.GetWonderType, plot)
        if okW and wType and wType >= 0 then
            local complete = plot.IsWonderComplete and plot:IsWonderComplete()
            if not complete then return true end
        end
    end
    if type(currentItem) == "string" and GameInfo and GameInfo.Buildings then
        local bRow = GameInfo.Buildings[currentItem]
        if bRow and bRow.IsWonder and plot.GetBuildingType then
            local okB, bIdx = pcall(plot.GetBuildingType, plot)
            if okB and bIdx == bRow.Index then return true end
        end
    end
    return false
end

-- One persistent clock for the unique Overseer. Extra spends do not restart
-- it. Alternate three and two turns until full, including across turn skips.
local RECHARGE_INTERVALS = {3, 2, 3, 2}
local function Schedule(state, spent)
    if state.charges >= OVERSEER_MAX_CHARGES then
        state.nextChargeTurn, state.rechargeStep = nil, nil
    elseif not state.nextChargeTurn then
        -- Convert the former all-at-once deadline without losing elapsed turns.
        local start = state.rechargeReadyTurn and state.rechargeReadyTurn - OVERSEER_RECHARGE_TURNS
            or spent or Turn()
        state.rechargeStep = 1
        state.nextChargeTurn = start + RECHARGE_INTERVALS[1]
    end
    state.rechargeReadyTurn = nil
end

local function AdvanceCharge(state)
    state.charges = state.charges + 1
    state.rechargeStep = state.rechargeStep % #RECHARGE_INTERVALS + 1
    state.nextChargeTurn = state.nextChargeTurn + RECHARGE_INTERVALS[state.rechargeStep]
    Schedule(state)
end

local function TrackOverseer(state, unit, charges)
    state.unitID = unit:GetID()
    state.x, state.y = unit:GetX(), unit:GetY()
    state.damage = unit:GetDamage()
    state.charges = charges or UnitCharges(unit)
    state.killedInCombat, state.awaitingRespawn = false, false
    local spent = unit.GetProperty and unit:GetProperty("A27_FIELD_REPAIR_TURN")
    Schedule(state, spent)
    if spent and unit.SetProperty then unit:SetProperty("A27_FIELD_REPAIR_TURN", nil) end
end

-- Awakening can retain the human's original civilization configuration.
-- Use synchronized player state here, never the UI's local player.
local function OverseerOwner(playerID)
    local player = Players and Players[playerID]
    if player and (R.IsActor(playerID) or player:GetProperty("A27_CITY01_MODE_PLAYER") == 1
        or (player:IsHuman() and IsAwakeningMode())) then return player end
end

local function OverseerByID(playerID, unitID)
    local player = OverseerOwner(playerID)
    local unit = player and player:GetUnits():FindID(unitID)
    if unit and IsOverseer(unit) then return unit end
end

function R.OnOverseerUnitMoved(playerID, unitID, x, y)
    if IsBootstrapping() then return end
    local unit = OverseerByID(playerID, unitID)
    if not unit then return end
    local state = ReadOverseerState(playerID)
    TrackOverseer(state, unit)
    state.x, state.y = x or state.x, y or state.y
    SaveOverseerState(playerID, state)
end

function R.OnOverseerUnitKilled(killedPlayerID, killedUnitID)
    if not OverseerOwner(killedPlayerID) then return end
    local state = ReadOverseerState(killedPlayerID)
    if state.unitID and state.unitID == killedUnitID then
        state.killedInCombat = true
        state.awaitingRespawn = false
        SaveOverseerState(killedPlayerID, state)
    end
end

-- A permanent charge modifier can synchronously publish UnitChargesChanged.
-- The caller commits the updated deadline together with the verified count.
local adjusting = false
local function AdjustOverseer(unit, delta)
    local ability = unit.GetAbility and unit:GetAbility()
    if not ability or not ability.ChangeAbilityCount then return false end
    adjusting = true
    local ok, applied = pcall(A27ArchonRules.AdjustCharge, unit, delta)
    adjusting = false
    return ok and applied
end

function R.OnOverseerChargesChanged(playerID, unitID, newCharges)
    if adjusting or IsBootstrapping() then return end
    local unit = OverseerByID(playerID, unitID)
    if not unit then return end
    local state = ReadOverseerState(playerID)
    local previous = state.charges
    TrackOverseer(state, unit, tonumber(newCharges))
    if state.charges > 0 then
        state.depletedTurn, state.lastBuildTurn = nil, nil
    elseif previous ~= 0 then
        state.depletedTurn = Turn()
    end
    SaveOverseerState(playerID, state)
end

-- Some native builds remove the engineer before its final charge event.
-- Remember a real build order, so disbanding a one-charge unit is not a refill.
local function OnBuildStarted(playerID, unitID, operation)
    if not UnitOperationTypes or not operation or DeferLoadEvent() then return end
    if operation ~= UnitOperationTypes.BUILD_IMPROVEMENT
        and operation ~= UnitOperationTypes.BUILD_ROUTE then return end
    local unit = OverseerByID(playerID, unitID)
    if not unit or UnitCharges(unit) ~= 1 then return end
    local state = ReadOverseerState(playerID)
    TrackOverseer(state, unit)
    state.lastBuildTurn = Turn()
    SaveOverseerState(playerID, state)
end

-- Native engineer builds can consume the last-charge unit. Only replace a
-- confirmed removal, never a surviving zero-charge unit or a combat loss.
local function RecoverOverseer(player, state)
    local pid = player:GetID()
    local unit
    if state.x and state.y then unit = Deployment.CreateAt(pid, OVERSEER_UNIT, state.x, state.y) end
    if not unit then
        local cap = player:GetCities():GetCapitalCity()
        if cap then unit = Deployment.SpawnNear(pid, OVERSEER_UNIT, cap:GetX(), cap:GetY()) end
    end
    if not unit then return end
    local id = unit:GetID()
    if state.damage and state.damage > 0 then unit:ChangeDamage(state.damage) end
    if UnitManager.FinishMoves then UnitManager.FinishMoves(unit) end
    -- An old save or delayed deployment can already be due a charge. Keep
    -- earned charges instead of passing through zero again in that case.
    state.charges = 0
    Schedule(state)
    while state.nextChargeTurn and Turn() >= state.nextChargeTurn do AdvanceCharge(state) end
    for i = state.charges + 1, UnitCharges(unit) do
        if not AdjustOverseer(unit, -1) then break end
    end
    return player:GetUnits():FindID(id)
end

function R.OnOverseerUnitRemoved(playerID, unitID)
    if adjusting or IsBootstrapping() or not OverseerOwner(playerID) then return end
    local state = ReadOverseerState(playerID)
    if state.unitID ~= unitID or state.killedInCombat or state.awaitingRespawn then return end
    if state.depletedTurn ~= Turn() and state.lastBuildTurn ~= Turn() then return end
    state.depletedTurn, state.lastBuildTurn = nil, nil
    state.awaitingRespawn = true
    state.charges = 0
    Schedule(state)
    SaveOverseerState(playerID, state)
    R.RechargeOverseer(Players[playerID])
end

function R.RechargeOverseer(player)
    if not player or not player:IsAlive() then return false end
    local pid = player:GetID()
    local state = ReadOverseerState(pid)
    local unit = FindOverseerUnits(player)[1]
    -- A removal callback can run before FindID stops returning the old unit.
    if state.awaitingRespawn and unit and unit:GetID() == state.unitID then return false end
    if not unit and state.awaitingRespawn and not state.killedInCombat then
        unit = RecoverOverseer(player, state)
    end
    if not unit then return false end
    TrackOverseer(state, unit)
    local before = state.charges
    while state.nextChargeTurn and Turn() >= state.nextChargeTurn do
        if not AdjustOverseer(unit, 1) then break end
        AdvanceCharge(state) -- AdjustCharge verified the native count increased by one.
    end
    SaveOverseerState(pid, state)
    return state.charges > before
end

function R.ApplyOverseerTileBoost(player)
    if not player or not player:IsAlive() or not Map or not Map.GetPlot then return 0, 0 end
    local units = FindOverseerUnits(player)
    if #units == 0 then return 0, 0 end
    local turn = Turn()
    local pid = player:GetID()
    local allUnits = PlayerUnits(player)
    local totalProd, totalWorkers = 0, 0

    for _, overseer in ipairs(units) do
        local oid = overseer.GetID and overseer:GetID() or 0
        local prodBoostKey = "A27_OVERSEER_BOOST_" .. tostring(oid)
        local workerBoostKey = "A27_OVERSEER_WBOOST_" .. tostring(oid)
        local lastProdTurn = Game and Game.GetProperty and Game:GetProperty(prodBoostKey)
        local lastWorkerTurn = Game and Game.GetProperty and Game:GetProperty(workerBoostKey)
        local ox, oy = overseer:GetX(), overseer:GetY()
        local plot = Map.GetPlot(ox, oy)

        -- 1. Accelerate friendly Construction Humanoids / Builders on the Overseer's tile.
        local hasTileWorker = false
        for _, w in ipairs(allUnits) do
            if w ~= overseer and IsFriendlyWorker(w) and w:GetX() == ox and w:GetY() == oy then
                hasTileWorker = true
                if lastWorkerTurn ~= turn then
                    if UnitManager and UnitManager.ChangeMovesRemaining then
                        pcall(UnitManager.ChangeMovesRemaining, w, OVERSEER_WORKER_MOVE_BONUS)
                    elseif w.ChangeMovesRemaining then
                        pcall(w.ChangeMovesRemaining, w, OVERSEER_WORKER_MOVE_BONUS)
                    end
                    if w.GetDamage and w.ChangeDamage and w:GetDamage() > 0 then
                        pcall(w.ChangeDamage, w, -OVERSEER_WORKER_HEAL)
                    end
                    totalWorkers = totalWorkers + 1
                end
            end
        end
        if hasTileWorker and lastWorkerTurn ~= turn and Game and Game.SetProperty then
            Game:SetProperty(workerBoostKey, turn)
        end

        -- 2. Accelerate active city / district / wonder construction (or worker-occupied owned tiles).
        if lastProdTurn ~= turn and plot and plot:GetOwner() == pid then
            local city = OverseerOwningCity(player, plot)
            local active, currentItem = OverseerCityActiveBuild(city)
            if city and active and (IsOverseerConstructionTile(city, plot, currentItem)
                or hasTileWorker) then
                local prodYield = 0
                if city.GetYield and YieldTypes and YieldTypes.PRODUCTION ~= nil then
                    local okY, yVal = pcall(city.GetYield, city, YieldTypes.PRODUCTION)
                    if okY and tonumber(yVal) then prodYield = tonumber(yVal) end
                end
                local bonus = OverseerProdBonus(prodYield)
                local queue = city:GetBuildQueue()
                if queue and queue.AddProgress then
                    pcall(queue.AddProgress, queue, bonus)
                    totalProd = totalProd + bonus
                    if Game and Game.SetProperty then
                        Game:SetProperty(prodBoostKey, turn)
                    end
                    if Game and Game.AddWorldViewText then
                        pcall(Game.AddWorldViewText, 0,
                            "+" .. tostring(bonus) .. " [ICON_Production] Overseer",
                            ox, oy, 0)
                    end
                end
            end
        end
    end
    return totalProd, totalWorkers
end

function R.ProcessOverseerTurn(player)
    if not player or not player:IsAlive() then return 0, 0, false end
    local recharged = R.RechargeOverseer(player)
    local prod, workers = R.ApplyOverseerTileBoost(player)
    return prod, workers, recharged
end

local function GrantMachineConsensusGovernment(player)
    local culture = player and player.GetCulture and player:GetCulture()
    if not culture then return false end
    local govCivic = GameInfo and GameInfo.Civics and GameInfo.Civics.CIVIC_A27_MACHINE_CONSENSUS
    if govCivic and culture.SetCivic and (not culture.HasCivic or not culture:HasCivic(govCivic.Index)) then
        pcall(culture.SetCivic, culture, govCivic.Index, true)
    end
    local govRow = GameInfo and GameInfo.Governments and GameInfo.Governments.GOVERNMENT_A27_MACHINE_CONSENSUS
    if not govRow then return false end
    if culture.UnlockGovernment then
        pcall(culture.UnlockGovernment, culture, govRow.Index)
    end
    if culture.SetCurrentGovernment then
        local ok = pcall(culture.SetCurrentGovernment, culture, govRow.Index)
        return ok
    end
    return false
end

local CUSTOM_HEROES = {
    ARCHON = "UNIT_A27_ZERO_ONE_ARCHON",
    MECHAGODZILLA = "UNIT_A27_MECHAGODZILLA",
}
local SCOUT = "UNIT_A27_PATHFINDER_SCOUT"

local function CustomAnchor(player)
    -- A turn or transfer callback can precede the player's unit collection.
    if not GameInfo or not GameInfo.Units or not player.GetUnits then return nil end
    local cities = player:GetCities()
    local capital = cities.GetCapitalCity and cities:GetCapitalCity() or Cities(player)[1]
    if capital then return capital end
    -- Before founding, the settler is the anchor even if the warrior comes first.
    local settler = GameInfo.Units.UNIT_SETTLER
    local first
    for _, unit in player:GetUnits():Members() do
        if settler and unit:GetType() == settler.Index then return unit end
        first = first or unit
    end
    return first
end

function R.ChooseCustomHero(playerID, params)
    if IsAwakeningMode() or not R.IsActor(playerID) then return false end
    if Game:GetProperty("A27_CITY01_HERO_PENDING") ~= 1 then return false end
    local player = Players and Players[playerID]
    local hero = params and params.Hero
    if not player or not player:IsAlive() or not player:IsHuman() or not CUSTOM_HEROES[hero] then
        return false
    end
    local anchor = CustomAnchor(player)
    if not anchor then return false end
    return Deployment.Choose(playerID, hero, CUSTOM_HEROES[hero], anchor:GetX(), anchor:GetY())
end

local function City01Number(city)
    local name = city.GetName and city:GetName()
    if type(name) ~= "string" then return nil end
    -- Settled cities can retain their SQL keys even without gameplay localization.
    if name == "LOC_A27_CITY01_NAME" then return 1 end
    local digits = name:match("^City (%d+)$") or name:match("^LOC_CITY_NAME_A27_CITY(%d+)$")
    if not digits and name:match("^LOC_") and Locale and Locale.Lookup then
        local ok, text = pcall(Locale.Lookup, name)
        if ok and type(text) == "string" then digits = text:match("^City (%d+)$") end
    end
    return tonumber(digits)
end

local function SyncCustomCity01Player(playerID)
    if IsAwakeningMode() then return false end
    if not R.IsActor(playerID) then return false end
    local player = Players and Players[playerID]
    if not player or not player:IsAlive() or not (player.IsHuman and player:IsHuman()) then
        return false
    end

    -- One-time Turn-1 setup: unlock Applied + Agentic robot techs, Agentic AI
    -- stage, starting Compute/Aluminum buffer, swap starting Warrior/Scout
    -- into a robotic scout (UNIT_A27_PATHFINDER_SCOUT), and deploy the unique
    -- starting Overseer unit (UNIT_A27_COORDINATION_FRAME).
    local initKey = "A27_CITY01_CUSTOM_INIT_" .. tostring(playerID)
    local initialized = Game and Game.GetProperty and Game:GetProperty(initKey) == 1
    local anchor = CustomAnchor(player)
    if not anchor then return false end
    local roster
    local replacementKey = "A27_CITY01_STARTER_ID"
    if not initialized then
        local techs = player.GetTechs and player:GetTechs()
        if techs and techs.SetTech and GameInfo and GameInfo.Technologies then
            for _, tName in ipairs(CUSTOM_START_TECHS) do
                local row = GameInfo.Technologies[tName]
                if row then pcall(techs.SetTech, techs, row.Index, true) end
            end
        end
        local resApi = player.GetResources and player:GetResources()
        if resApi and resApi.ChangeResourceAmount and GameInfo and GameInfo.Resources then
            local compRow = GameInfo.Resources.RESOURCE_A27_COMPUTE
            if compRow then pcall(resApi.ChangeResourceAmount, resApi, compRow.Index, 12) end
            local alumRow = GameInfo.Resources.RESOURCE_ALUMINUM
            if alumRow then pcall(resApi.ChangeResourceAmount, resApi, alumRow.Index, 20) end
        end
        local main = Core.Read(player:GetProperty(Core.PROPERTY), player:GetProperty(Core.LEGACY_PROPERTY))
        if not main or main.stage < Core.STAGES.AGENTIC then
            local st = main or Core.NewState()
            st.stage = Core.STAGES.AGENTIC
            st.breakthroughs = st.breakthroughs or {}
            st.breakthroughs.LLM = true
            st.breakthroughs.REASONING = true
            st.status = "NEEDS_AGI"
            st.message = "STAGE_2"
            player:SetProperty(Core.PROPERTY, st)
            player:SetProperty("A27_STAGE", Core.STAGES.AGENTIC)
        end
        GrantMachineConsensusGovernment(player)
        roster = {}
        local present = {}
        local warrior, scout = GameInfo.Units.UNIT_WARRIOR, GameInfo.Units.UNIT_SCOUT
        local starter
        for _, unit in player:GetUnits():Members() do
            local index = unit:GetType()
            present[index] = true
            if (warrior and index == warrior.Index) or (scout and index == scout.Index) then
                starter = unit:GetID()
            end
        end
        for _, name in ipairs({OVERSEER_UNIT, SCOUT}) do
            local row = GameInfo.Units[name]
            if not row or not present[row.Index] then roster[#roster + 1] = name end
        end
        if starter then player:SetProperty(replacementKey, starter) end
        Game:SetProperty(initKey, 1) -- guards one-time resources, not unit creation
    end

    if Deployment.Opening(playerID, anchor:GetX(), anchor:GetY(), roster) then
        -- Only remove the conventional starter once its replacement exists.
        local starter = player:GetProperty(replacementKey)
        if starter then
            local unit = player:GetUnits():FindID(starter)
            player:SetProperty(replacementKey, nil)
            if unit and UnitManager and UnitManager.Kill then UnitManager.Kill(unit) end
        end
    end
    if not initialized then
        Game:SetProperty("A27_CITY01_HERO_CHOSEN", 0)
        Game:SetProperty("A27_CITY01_HERO_PENDING", 1)
    end

    -- Process Overseer 10-turn build-charge recharge and tile construction/worker boosts.
    R.ProcessOverseerTurn(player)

    local function CountCompletedDistricts(city)
        if not city or not city.GetDistricts then return 0 end
        local api = city:GetDistricts()
        if not api or not api.Members then return 0 end
        local ccRow = GameInfo and GameInfo.Districts and GameInfo.Districts.DISTRICT_CITY_CENTER
        local wRow = GameInfo and GameInfo.Districts and GameInfo.Districts.DISTRICT_WONDER
        local count = 0
        for _, dist in api:Members() do
            local dType = dist.GetType and dist:GetType()
            local isSpecial = (ccRow == nil or dType ~= ccRow.Index)
                and (wRow == nil or dType ~= wRow.Index)
            local complete = (not dist.IsComplete) or dist:IsComplete()
            if isSpecial and complete then count = count + 1 end
        end
        return count
    end

    local function CustomCapitalStage(city)
        local pop = (city and city.GetPopulation and tonumber(city:GetPopulation())) or 1
        local dists = CountCompletedDistricts(city)
        local stage = 1
        if pop >= 10 or dists >= 4 then
            stage = 3
        elseif pop >= 5 or dists >= 2 then
            stage = 2
        end
        local prevVal = city and city.GetProperty and city:GetProperty("A27_CITY01_CAPITAL_STAGE")
        local prev = tonumber(prevVal) or 0
        if prev > stage then stage = prev end
        if city and city.SetProperty then city:SetProperty("A27_CITY01_CAPITAL_STAGE", stage) end
        return stage
    end

    -- Ensure the first founded city (capital = City 01) visually grows from
    -- Stage 1 Outpost (Pop 1-4) -> Stage 2 Metropolis (Pop 5-9 or 2+ districts)
    -- -> Stage 3 Full City 01 Canyon Citadel (Pop 10+ or 4+ districts) in Custom Games,
    -- never receiving a colony variant; subsequent machine cities (City 02+) receive
    -- NODE + Reactor + a rotating Crown/Spire/Gate/Halo skyline variant.
    local cities = Cities(player)
    if #cities > 0 then
        local capital = (player.GetCities and player:GetCities().GetCapitalCity
            and player:GetCities():GetCapitalCity()) or cities[1]
        -- A transferred palace must not transfer the 01 sign. Retain the
        -- original skyline even if its owner renamed the founding city.
        local number = capital and City01Number(capital)
        if number ~= 1 then
            if number then capital = nil end
            for _, city in ipairs(cities) do
                local n = City01Number(city)
                if n == 1 then
                    capital = city
                    break
                elseif not n and city.GetProperty and city:GetProperty("A27_CITY01_CAPITAL_STAGE") then
                    capital = city
                end
            end
        end
        if capital then
            Building(capital, NODE, true)
            Building(capital, REACTOR, true)
            Deployment.ClearColonyVariants(capital, Building, CustomCapitalStage(capital))
        end
        for _, city in ipairs(cities) do
            if not capital or city:GetID() ~= capital:GetID() then
                EnsureColonySkyline(city, playerID)
                Building(city, REACTOR, true)
            end
            Building(city, "BUILDING_A27_RECRUIT_AI", true)
            Building(city, "BUILDING_A27_RECRUIT_AGENTIC", true)
            Building(city, "BUILDING_A27_LOCAL_AI", true)
        end
    end
    return true
end

function R.SyncCustomOverseer()
    if IsAwakeningMode() then return end
    if not PlayerManager or not PlayerManager.GetAliveMajorIDs then return end
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        SyncCustomCity01Player(id)
    end
end

local function OnCustomCityAdded(playerID)
    if DeferLoadEvent() then return end
    SyncCustomCity01Player(playerID)
end

local function assignNextCity01Number(cities, city, isCapital)
    -- With k numbered cities, at least one number from 2 through k + 2 is free.
    local used, limit = {}, 2
    for _, other in cities:Members() do
        local number = City01Number(other)
        if number then
            used[number] = true
            limit = limit + 1
        end
    end
    local first = isCapital and 1 or 2
    for n = first, limit do
        if not used[n] then
            city:SetName(string.format("City %02d", n))
            return
        end
    end
end

local function OnCityAcquired(playerID, cityID)
    if not R.IsActor(playerID) or DeferLoadEvent() then return end
    local cities = Players[playerID]:GetCities()
    local city = cities:FindID(cityID)
    if not city or city:GetOwner() ~= playerID then return end
    local capital = cities:GetCapitalCity()
    local isCapital = capital and capital:GetID() == cityID
    local number = City01Number(city)
    if not isCapital or (number and number > 1) then
        EnsureColonySkyline(city, playerID)
    end
    if not number then assignNextCity01Number(cities, city, isCapital) end
end

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        R.SyncCustomOverseer()
    end
end

local function OnCustomTurnStarted()
    local currentTurn = Turn()
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    -- Awakening's own gameplay context need not share this Lua environment.
    -- Synchronize its clock here as well, independently of the tile boost.
    if IsAwakeningMode() then
        local mode = Game:GetProperty("A27_CITY01_MODE_V1")
        if mode and mode.bootstrapped then R.RechargeOverseer(Players[mode.playerID]) end
    else
        R.SyncCustomOverseer()
    end
end

GameEvents.A27_City01Action.Add(R.Action)
if GameEvents and GameEvents.A27ChooseCity01Hero then
    GameEvents.A27ChooseCity01Hero.Add(R.ChooseCustomHero)
end
for _, name in ipairs({"CityPowerChanged", "CityPopulationChanged", "CityTransfered",
    "CityRemovedFromMap", "DiplomacyDeclareWar"}) do
    if Events[name] then Events[name].Add(R.Observe) end
end
-- Transfers include loyalty flips. A conquest can also fire both notifications.
if Events.CityTransfered then
    Events.CityTransfered.Add(function(playerID, cityID)
        pcall(OnCityAcquired, playerID, cityID)
    end)
end
if GameEvents.CityConquered then
    GameEvents.CityConquered.Add(function(capturerID, oldOwnerID, cityID)
        pcall(OnCityAcquired, capturerID, cityID)
    end)
end
if Events and Events.CityAddedToMap then Events.CityAddedToMap.Add(OnCustomCityAdded) end
if Events and Events.CityPopulationChanged then Events.CityPopulationChanged.Add(OnCustomCityAdded) end
if Events and Events.DistrictBuildProgressChanged then
    Events.DistrictBuildProgressChanged.Add(OnCustomCityAdded)
end
if Events and Events.UnitMoved then
    Events.UnitMoved.Add(function(...)
        if DeferLoadEvent() then return end
        return R.OnOverseerUnitMoved(...)
    end)
end
if Events and Events.UnitChargesChanged then
    Events.UnitChargesChanged.Add(function(...)
        if DeferLoadEvent() then return end
        return R.OnOverseerChargesChanged(...)
    end)
end
if Events and Events.UnitOperationStarted then Events.UnitOperationStarted.Add(OnBuildStarted) end
if Events and Events.UnitOperationDeactivated then
    -- A completed tile action can update the native count without notifying Lua.
    Events.UnitOperationDeactivated.Add(function(playerID, unitID)
        if DeferLoadEvent() then return end
        R.OnOverseerChargesChanged(playerID, unitID)
    end)
end
if Events and Events.UnitRemovedFromMap then
    Events.UnitRemovedFromMap.Add(function(...)
        if DeferLoadEvent() then return end
        return R.OnOverseerUnitRemoved(...)
    end)
end
if Events and Events.UnitKilledInCombat then
    Events.UnitKilledInCombat.Add(function(...)
        if DeferLoadEvent() then return end
        return R.OnOverseerUnitKilled(...)
    end)
end
if Events and Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Add then
    Events.LoadGameViewStateDone.Add(SettleLoad)
end
if Events and Events.LoadScreenClose and Events.LoadScreenClose.Add then
    Events.LoadScreenClose.Add(SettleLoad)
end
if Events and Events.LocalPlayerTurnBegin and Events.LocalPlayerTurnBegin.Add then
    Events.LocalPlayerTurnBegin.Add(SettleLoad)
end
if ExposedMembers then
    ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
    ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
end
if GameEvents and GameEvents.OnGameTurnStarted then
    GameEvents.OnGameTurnStarted.Add(OnCustomTurnStarted)
end
GameEvents.BuildingPillageStateChanged.Add(R.Observe)
if loadSettled then
    R.SyncCustomOverseer()
else
    postLoadDirty = true
end
return R
