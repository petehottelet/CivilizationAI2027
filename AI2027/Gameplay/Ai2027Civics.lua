-- Policy effects that depend on program state, production queues or settled contracts.
-- Ordinary project, power, trade and Congress modifiers live in SQL.
A27Civics = {}
local C = A27Civics
local prefix = "BUILDING_A27_POLICY_"
local markers = {"PUBLIC_COMPUTE", "FIFTEEN_HOUR_WEEK", "COMPETITIVE_RESEARCH",
    "CONSENT_BY_DESIGN", "UNMANNED_WARFARE", "STANDING"}
local cards = {"PUBLIC_COMPUTE", "FIFTEEN_HOUR_WEEK", "COMPETITIVE_RESEARCH",
    "CONSENT_BY_DESIGN", "UNMANNED_WARFARE", "PAPERCLIP_ECONOMY",
    "COMMERCIAL_CLOUD", "RIGHTS_OF_MINDS", "SIGNAL_JAMMING"}

function C.Policies(player)
    local active = {}
    local culture = player and player.GetCulture and player:GetCulture()
    if not culture or not GameInfo.Policies then return active end
    for _, key in ipairs(cards) do
        local row = GameInfo.Policies["POLICY_A27_" .. key]
        if row then
            if culture.IsPolicyActive then
                active[key] = culture:IsPolicyActive(row.Index)
            elseif culture.GetNumPolicySlots and culture.GetSlotPolicy then
                for slot = 0, culture:GetNumPolicySlots() - 1 do
                    if culture:GetSlotPolicy(slot) == row.Index then active[key] = true; break end
                end
            end
        end
    end
    return active
end

-- Retry delayed triggers after load. The native boost ledger is authoritative.
-- Factory conversions use BOOST_TRIGGER_HAVE_X_BUILDINGS directly.
function C.Inspire(player, state, rights)
    local culture = player.GetCulture and player:GetCulture()
    if not culture or not culture.TriggerBoost or not culture.HasBoostBeenTriggered then return end
    local function Inspire(key)
        local row = GameInfo.Civics and GameInfo.Civics["CIVIC_A27_" .. key]
        if not row or culture:HasCivic(row.Index) or culture:HasBoostBeenTriggered(row.Index) then return end
        if culture.CanTriggerBoost and not culture:CanTriggerBoost(row.Index) then return end
        culture:TriggerBoost(row.Index, 1)
    end
    if state.boostedStages and state.boostedStages[A27Core.STAGES.AGENTIC] then
        Inspire("ALGORITHMIC_SOCIETY")
    end
    local ruling = rights and rights.petition and rights.petition.ruling
    if rights and (rights.standing or (ruling and ruling ~= "NONE")) then Inspire("MACHINE_PERSONHOOD") end
end

-- The combat class also includes ability tags. Only unit rows are eligible.
local robots
local function Robot(row)
    if not row then return false end
    if not robots then
        robots = {}
        for tag in GameInfo.TypeTags() do
            if tag.Tag == "CLASS_A27_ROBOT" then robots[tag.Type] = true end
        end
    end
    return robots[row.UnitType] == true
end

local function TrainingRobot(city)
    local queue = city and city.GetBuildQueue and city:GetBuildQueue()
    local current = queue and (queue.GetCurrentProductionTypeHash or queue.CurrentProductionHash)
    if not current then return false end
    local ok, hash = pcall(current, queue)
    return ok and hash and hash ~= 0 and GameInfo.Units and Robot(GameInfo.Units[hash]) or false
end

-- A government swap publishes one event per slot, often with the same
-- final deck. Only the cards read by Lua can change this snapshot.
function C.NeedsRefresh(player, previous, production, cityID)
    local current = C.Policies(player)
    if production and not current.UNMANNED_WARFARE then return false end
    if not previous then return true end
    for _, key in ipairs(cards) do
        if current[key] ~= previous[key] then return true end
    end
    -- The training bonus also depends on the current order. A policy
    -- notification can arrive without a separate production notification.
    if not current.UNMANNED_WARFARE then return false end
    local row = GameInfo.Buildings[prefix .. "UNMANNED_WARFARE"]
    if not row then return false end
    local function changed(city)
        local buildings = city:GetBuildings()
        local present = buildings:HasBuilding(row.Index)
        return present ~= TrainingRobot(city) or (present and buildings:IsPillaged(row.Index))
    end
    local cities = player:GetCities()
    local city = cityID ~= nil and cities:FindID(cityID)
    if city then return changed(city) end
    for _, other in cities:Members() do
        if changed(other) then return true end
    end
    return false
end

function C.Clear(city, apply)
    for _, key in ipairs(markers) do
        if GameInfo.Buildings[prefix .. key] then apply(city, prefix .. key, false) end
    end
end

function C.SyncCity(city, info, active, lead, policies, rights, apply)
    local powered = info.center and info.powered
    local classification = rights and rights.classification
    local wanted = {
        PUBLIC_COMPUTE = policies.PUBLIC_COMPUTE and powered,
        FIFTEEN_HOUR_WEEK = policies.FIFTEEN_HOUR_WEEK and active,
        COMPETITIVE_RESEARCH = policies.COMPETITIVE_RESEARCH and powered and not lead,
        CONSENT_BY_DESIGN = policies.CONSENT_BY_DESIGN and powered and info.hasWetware,
        UNMANNED_WARFARE = policies.UNMANNED_WARFARE and TrainingRobot(city),
        STANDING = classification == "LEGAL_PERSON" or classification == "CITIZEN",
    }
    for _, key in ipairs(markers) do
        if GameInfo.Buildings[prefix .. key] then apply(city, prefix .. key, wanted[key] == true) end
    end
end

local function RobotRebate(player)
    local treasury = player:GetTreasury()
    local discount = treasury.GetMaintDiscountPerUnit and treasury:GetMaintDiscountPerUnit() or 0
    local rebate = 0
    for _, unit in player:GetUnits():Members() do
        local row = GameInfo.Units[unit.GetUnitType and unit:GetUnitType() or unit:GetType()]
        if Robot(row) then
            rebate = rebate + math.min(2, math.max(0, (row.Maintenance or 0) - discount))
        end
    end
    return rebate
end

-- Ordinary +3 is in the native trade-route yield. Only a real payment this turn
-- earns the second +3. Never reward domestic, incoming, cancelled or unpaid routes.
local function ClientPremium(player, world)
    local id, paid = player:GetID(), {}
    for _, other in ipairs(world.ids) do
        local ending = world.players[other].ending
        if other ~= id and ending and ending.provider == id and ending.paidTurn == world.turn then
            paid[other] = true
        end
    end
    if not next(paid) then return 0 end
    local amount = 0
    for _, city in player:GetCities():Members() do
        local buildings, core = city:GetBuildings(), GameInfo.Buildings.BUILDING_A27_COMPUTE_CENTER
        local power = city:GetProperty("A27_POWERED")
        if core and (tonumber(power) or 0) > 0 and buildings:HasBuilding(core.Index)
            and (not buildings.IsPillaged or not buildings:IsPillaged(core.Index)) then
            local trade = city.GetTrade and city:GetTrade()
            local routes = trade and trade.GetOutgoingRoutes and trade:GetOutgoingRoutes() or {}
            for _, route in ipairs(routes) do
                if paid[route.DestinationCityPlayer] then amount = amount + 3 end
            end
        end
    end
    return amount
end

function C.Settle(player, world)
    if player:GetProperty("A27_POLICY_SETTLED") == world.turn then return end
    local policies = C.Policies(player)
    local gold, favor = 0, 0
    if policies.COMMERCIAL_CLOUD then gold = ClientPremium(player, world) end
    if policies.UNMANNED_WARFARE then gold = gold + RobotRebate(player) end
    if policies.RIGHTS_OF_MINDS then
        for _, city in player:GetCities():Members() do
            if city:GetProperty("A27_MR_CONTRACT") == 1 then favor = math.min(5, favor + 1) end
        end
    end
    player:SetProperty("A27_POLICY_SETTLED", world.turn)
    if gold > 0 then player:GetTreasury():ChangeGoldBalance(gold) end
    if favor > 0 and player.ChangeFavor then player:ChangeFavor(favor) end
end

return C
