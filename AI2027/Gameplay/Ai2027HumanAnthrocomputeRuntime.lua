-- Native GameplayScript adapter for the Anthrocompute Commons.
-- Supplies and withdraws the participation tiers decided by Ai2027HumanAnthrocompute and
-- credits the empire's Trust once per turn. Nothing runs until the load has settled.
include("Ai2027Core")
include("Ai2027Autonomy")
include("Ai2027Text")
include("Ai2027HumanAnthrocompute")
local C = A27Commons
local Core = A27Core
local syncing = false
local hasLoadLifecycle = ExposedMembers ~= nil and Events ~= nil
    and Events.A27_NONEXISTENT_PROBE == nil and (
    Events.LoadGameViewStateDone ~= nil
    or Events.LoadScreenClose ~= nil
    or Events.LocalPlayerTurnBegin ~= nil
)
local loadSettled = not hasLoadLifecycle
local postLoadDirty = false
local pendingTurn = false
local initialTurnSeen = nil
local machineCivs = {}
local mood = nil

local function IsBootstrapping()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local v = Game:GetProperty("A27_BOOTSTRAPPING")
        return v == 1 or v == true
    end
    return false
end

local function DeferLoadEvent()
    if not loadSettled then
        postLoadDirty = true
        return true
    end
    return IsBootstrapping()
end

-- City 01 never fields volunteers, whether it built the district or captured it.
local function MachineOwned(playerID)
    local config = PlayerConfigurations and PlayerConfigurations[playerID]
    local civ = config and config.GetCivilizationTypeName and config:GetCivilizationTypeName()
    if not civ then return false end
    if civ == "CIVILIZATION_A27_CITY01" then return true end
    if machineCivs[civ] == nil then
        local found = false
        if GameInfo.CivilizationTraits then
            for row in GameInfo.CivilizationTraits() do
                if row.CivilizationType == civ and row.TraitType == C.MACHINE_TRAIT then
                    found = true
                    break
                end
            end
        end
        machineCivs[civ] = found
    end
    return machineCivs[civ]
end

local function MoodThresholds()
    if not mood then
        mood = {happy = C.DEFAULT_MOOD.happy, ecstatic = C.DEFAULT_MOOD.ecstatic}
        local rows = GameInfo.Happinesses
        local happy = rows and rows.HAPPINESS_HAPPY
        local ecstatic = rows and rows.HAPPINESS_ECSTATIC
        if happy and tonumber(happy.MinimumAmenityScore) then
            mood.happy = tonumber(happy.MinimumAmenityScore)
        end
        if ecstatic and tonumber(ecstatic.MinimumAmenityScore) then
            mood.ecstatic = tonumber(ecstatic.MinimumAmenityScore)
        end
    end
    return mood
end

local function Speed()
    local kind = GameConfiguration and GameConfiguration.GetGameSpeedType
        and GameConfiguration.GetGameSpeedType()
    local row = GameInfo.GameSpeeds and kind ~= nil and GameInfo.GameSpeeds[kind]
    return row and row.CostMultiplier or 100
end

-- Empire-wide facts every Commons of one player shares.
local function ReadEmpire(playerID, player)
    local state = Core.Read(player:GetProperty(Core.PROPERTY),
        player:GetProperty(Core.LEGACY_PROPERTY))
    local autonomy = player:GetProperty(A27Autonomy.PROPERTY)
    local thresholds = MoodThresholds()
    local rights = player:GetProperty("A27_MACHINE_RIGHTS_V1")
    local untilTurn = type(rights) == "table" and tonumber(rights.suppressedUntil) or -1
    return {
        program = state, suppressed = untilTurn > Game.GetCurrentGameTurn(),
        humanOwner = player:IsMajor() == true and not MachineOwned(playerID),
        stage = state and state.stage or 0,
        trust = state and state.trust or 0,
        crisis = state and state.crisis or "NONE",
        mode = state and state.mode or "SUPERVISED",
        exposure = state and state.exposure or 0,
        ceded = type(autonomy) == "table" and autonomy.phase == "CEDED",
        happyAt = thresholds.happy, ecstaticAt = thresholds.ecstatic,
    }
end

local function FindDistrict(city, index)
    local districts = city.GetDistricts and city:GetDistricts()
    if not districts then return nil, false, false, false end
    if districts.Members then
        local ok, iter, state, init = pcall(districts.Members, districts)
        if ok and iter then
            for _, district in iter, state, init do
                if district and district.GetType and district:GetType() == index then
                    local complete, pillaged = true, false
                    if district.IsComplete then
                        local okC, value = pcall(district.IsComplete, district)
                        if okC and value ~= nil then complete = value == true end
                    end
                    if district.IsPillaged then
                        local okP, value = pcall(district.IsPillaged, district)
                        if okP and value ~= nil then pillaged = value == true end
                    end
                    return district, true, complete, pillaged
                end
            end
        end
    end
    if not districts.HasDistrict then return nil, false, false, false end
    -- Match Ai2027Gameplay's include-under-construction and exclude-pillaged flags.
    local present = districts:HasDistrict(index, true, false)
    if not present then return nil, false, false, false end
    local complete = districts:HasDistrict(index, false, false)
    local intact = districts:HasDistrict(index, false, true)
    return nil, true, complete, complete and not intact
end

local function Intact(buildings, name)
    local row = GameInfo.Buildings[name]
    return row ~= nil and buildings:HasBuilding(row.Index) == true
        and buildings:IsPillaged(row.Index) ~= true
end

local function ReadCity(city, empire, districtIndex)
    local district, hasDistrict, complete, pillaged = FindDistrict(city, districtIndex)
    local buildings = city:GetBuildings()
    local tierDamaged = false
    for _, tier in ipairs(C.TIERS) do
        local row = GameInfo.Buildings[tier]
        if row and buildings:HasBuilding(row.Index) == true
            and buildings:IsPillaged(row.Index) == true then
            tierDamaged = true
        end
    end
    local hasService = false
    for _, service in ipairs(C.SERVICES) do
        if Intact(buildings, service) then hasService = true end
    end
    local growth = city.GetGrowth and city:GetGrowth()
    local amenities = growth and growth.GetAmenities and growth:GetAmenities()
    local needed = growth and growth.GetAmenitiesNeeded and growth:GetAmenitiesNeeded()
    return {
        hasDistrict = hasDistrict, districtComplete = complete,
        districtPillaged = pillaged or (hasDistrict and tierDamaged),
        humanOwner = empire.humanOwner, stage = empire.stage, trust = empire.trust,
        crisis = empire.crisis, mode = empire.mode, exposure = empire.exposure,
        ceded = empire.ceded, suppressed = empire.suppressed,
        happyAt = empire.happyAt, ecstaticAt = empire.ecstaticAt,
        population = city.GetPopulation and city:GetPopulation() or 0,
        amenitySurplus = (tonumber(amenities) or 0) - (tonumber(needed) or 0),
        hasService = hasService,
    }, district, tierDamaged and not pillaged
end

local function OwnedCity(playerID, cityID)
    local player = Players and Players[playerID]
    if not player or not player:IsAlive() then return nil end
    local cities = player.GetCities and player:GetCities()
    local city = cities and cities:FindID(cityID)
    if not city or (city.GetOwner and city:GetOwner() ~= playerID) then return nil end
    return city
end

local function Announce(playerID, city, previous, decision)
    if previous == decision.state then return end
    local body
    if decision.state == "dormant" and (previous == "active" or previous == "construction") then
        body = "LOC_A27_COMMONS_NOTICE_" .. decision.reason
    elseif decision.state == "active" and previous == "dormant" then
        body = "LOC_A27_COMMONS_NOTICE_RETURNED"
    end
    local player = Players[playerID]
    if not body or not player or not player.IsHuman or not player:IsHuman()
        or not NotificationManager or not NotificationTypes then
        return
    end
    local channel = GameInfo.Types and GameInfo.Types.NOTIFICATION_A27_MILESTONE
    pcall(NotificationManager.SendNotification, playerID,
        channel and channel.Hash or NotificationTypes.USER_DEFINED_1,
        A27Text.Lookup("LOC_A27_COMMONS_NOTICE_TITLE"),
        A27Text.Lookup(body, city:GetName()), city:GetX(), city:GetY())
end

-- Idempotent per-city reconciliation. Returns the participation level now held.
local function SyncCity(playerID, cityID, empire, districtIndex)
    local city = OwnedCity(playerID, cityID)
    if not city then return 0 end
    local snapshot, district, damaged = ReadCity(city, empire, districtIndex)
    -- A raid on any tier closes the whole Commons until the district is repaired.
    if damaged and district and district.SetPillaged then
        pcall(district.SetPillaged, district, true)
    end
    local decision = C.Resolve(snapshot)
    city = OwnedCity(playerID, cityID)
    if not city then return 0 end
    local buildings = city:GetBuildings()
    for level, tier in ipairs(C.TIERS) do
        local row = GameInfo.Buildings[tier]
        if row then
            local has = buildings:HasBuilding(row.Index) == true
            local want = decision.level >= level
            if has and not want then
                buildings:RemoveBuilding(row.Index)
            elseif want and not has then
                city:GetBuildQueue():CreateBuilding(row.Index)
            end
        end
    end
    local previous = city:GetProperty(C.STATE_PROPERTY)
    if decision.state == "none" then
        if previous ~= nil then
            city:SetProperty(C.STATE_PROPERTY, nil)
            city:SetProperty(C.REASON_PROPERTY, nil)
            city:SetProperty(C.LEVEL_PROPERTY, nil)
        end
        return 0
    end
    if previous ~= decision.state
        or city:GetProperty(C.REASON_PROPERTY) ~= (decision.reason or "")
        or city:GetProperty(C.LEVEL_PROPERTY) ~= decision.level then
        city:SetProperty(C.STATE_PROPERTY, decision.state)
        city:SetProperty(C.REASON_PROPERTY, decision.reason or "")
        city:SetProperty(C.LEVEL_PROPERTY, decision.level)
    end
    Announce(playerID, city, previous, decision)
    return decision.level
end

-- Cities that hold a Commons, or still carry its state after losing one.
local function CommonsCities(player, districtIndex)
    local found = {}
    if not player.GetCities then return found end
    for _, city in player:GetCities():Members() do
        local districts = city.GetDistricts and city:GetDistricts()
        local has = districts and districts.HasDistrict
            and districts:HasDistrict(districtIndex, true, false) == true
        if has or city:GetProperty(C.STATE_PROPERTY) ~= nil then
            found[#found + 1] = city:GetID()
        end
    end
    table.sort(found)
    return found
end

local function CreditTrust(player, empire, total)
    local saved = player:GetProperty(C.LEDGER_PROPERTY)
    if total < 1 and saved == nil then return end
    local turn = Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    local ledger, earned = C.AdvanceLedger(saved, turn, Speed(), total)
    player:SetProperty(C.LEDGER_PROPERTY, ledger)
    if earned < 1 or not empire.program then return end
    local adjusted = Core.AdjustMeters(empire.program, {trust = earned})
    if adjusted then
        player:SetProperty(Core.PROPERTY, Core.Copy(adjusted))
        player:SetProperty("A27_TRUST", adjusted.trust)
    end
end

local function RefreshPlayer(playerID, newTurn)
    if IsBootstrapping() or syncing or playerID == nil then return end
    local player = Players and Players[playerID]
    local row = GameInfo.Districts[C.DISTRICT]
    if not player or not row or not player:IsAlive() then return end
    syncing = true
    local ok = pcall(function()
        local cities = CommonsCities(player, row.Index)
        if #cities == 0 and (not newTurn or player:GetProperty(C.LEDGER_PROPERTY) == nil) then
            return
        end
        local empire = ReadEmpire(playerID, player)
        if not empire.program then return end
        local total = 0
        for _, cityID in ipairs(cities) do
            total = total + SyncCity(playerID, cityID, empire, row.Index)
        end
        if newTurn and player:IsMajor() then CreditTrust(player, empire, total) end
    end)
    syncing = false
    if not ok then print("A27_COMMONS: player sync error") end
end

local function RefreshAll(newTurn)
    if IsBootstrapping() or syncing then return end
    local ids = PlayerManager.GetAliveMajorIDs()
    table.sort(ids)
    for _, id in ipairs(ids) do RefreshPlayer(id, newTurn) end
end

local function SettleLoad()
    if loadSettled then return end
    loadSettled = true
    if postLoadDirty then
        postLoadDirty = false
        RefreshAll(pendingTurn)
        pendingTurn = false
    end
end

local function OnTurnStarted()
    local currentTurn = Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() or 0
    if initialTurnSeen == nil then
        initialTurnSeen = currentTurn
    elseif not loadSettled and currentTurn > initialTurnSeen then
        loadSettled = true
        postLoadDirty = false
    end
    if not loadSettled then
        postLoadDirty, pendingTurn = true, true
        return
    end
    RefreshAll(true)
end

local function OnOwnerChanged(playerID)
    if syncing or DeferLoadEvent() then return end
    if playerID ~= nil then RefreshPlayer(playerID, false) else RefreshAll(false) end
end

local function OnDistrictBuildProgressChanged(playerID, _, _, _, _, _, _, arg8, arg9)
    if DeferLoadEvent() then return end
    local percent = arg9 ~= nil and arg9 or arg8
    if percent ~= nil and tonumber(percent) and tonumber(percent) < 100 then return end
    OnOwnerChanged(playerID)
end

local function OnCityConquered(newPlayerID, oldPlayerID)
    if DeferLoadEvent() then return end
    if oldPlayerID ~= nil then RefreshPlayer(oldPlayerID, false) end
    if newPlayerID ~= nil then RefreshPlayer(newPlayerID, false) end
end

if GameInfo.Districts and GameInfo.Districts[C.DISTRICT] then
    GameEvents.OnGameTurnStarted.Add(OnTurnStarted)
    for _, name in ipairs({"CityPopulationChanged", "CityHappinessChanged", "CityAmenitiesChanged"}) do
        if Events[name] and Events[name].Add then Events[name].Add(OnOwnerChanged) end
    end
    if Events.DistrictAddedToMap then Events.DistrictAddedToMap.Add(OnOwnerChanged) end
    if Events.DistrictRemovedFromMap then Events.DistrictRemovedFromMap.Add(OnOwnerChanged) end
    if Events.DistrictBuildProgressChanged then
        Events.DistrictBuildProgressChanged.Add(OnDistrictBuildProgressChanged)
    end
    if GameEvents.DistrictPillageStateChanged then
        GameEvents.DistrictPillageStateChanged.Add(OnOwnerChanged)
    end
    if Events.DistrictPillaged then Events.DistrictPillaged.Add(OnOwnerChanged) end
    if Events.CityTransfered then
        Events.CityTransfered.Add(function() OnOwnerChanged(nil) end)
    end
    if GameEvents.CityConquered then GameEvents.CityConquered.Add(OnCityConquered) end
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
        ExposedMembers.A27_POST_BOOTSTRAP = ExposedMembers.A27_POST_BOOTSTRAP or {}
        ExposedMembers.A27_POST_BOOTSTRAP[#ExposedMembers.A27_POST_BOOTSTRAP + 1] = function()
            if DeferLoadEvent() then return end
            RefreshAll(false)
        end
        ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
        ExposedMembers.A27_SETTLE_LOAD[#ExposedMembers.A27_SETTLE_LOAD + 1] = SettleLoad
    end
    if loadSettled then RefreshAll(false) else postLoadDirty = true end
end
