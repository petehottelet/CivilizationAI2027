-- Deterministic world-event rules. Native objects and mutations live in the adapter.
A27City01 = {}
local M, Core = A27City01, A27Core
M.PROPERTY, M.VERSION = "A27_CITY01_V1", 1
M.CIV, M.LEADER = "CIVILIZATION_A27_CITY01", "LEADER_A27_CITY01"
M.VICTORY = "VICTORY_A27_AUTOPIA"
M.RULES = {delay = 3, grace = 12, contactGrace = 8, closed = 20, expansion = 35,
    security = 55, inspection = 18, hold = 10, warWarning = 8, truce = 12,
    capacityCost = 90, colonyCost = 320, armyCost = 140, siCost = 1200,
    capacityGold = 40, colonyGold = 160, armyGold = 60, siGold = 500,
    inspectionGold = 60, maxCities = 8, maxCapacity = 16, supplyGold = 100,
    neglectThreshold = 18, archonCost = 240, archonGold = 120, archonAluminum = 25,
    alloyCost = 40, alloyGold = 20, alloyAmount = 20}
M.PHASES = {DORMANT = true, SIGNAL = true, SETTLEMENT = true, CLOSED = true,
    COMMONWEALTH = true, SECURITY = true, SUCCESSOR = true, ENDED = true}
function M.Scale(value, speed) return math.max(1, math.ceil(value * (speed or 100) / 100)) end
local function Key(city) return tostring(city.x) .. ":" .. tostring(city.y) end
M.Key = Key

function M.NewState()
    return {version = M.VERSION, lastTurn = -1, trigger = -1, actor = -1, phase = "DORMANT",
        origin = nil, born = -1, isolation = 0, graceUntil = -1, stage = 3, industry = 0,
        research = 0, capacities = {}, contacts = {}, capitals = {}, nextCity = 1,
        hold = 0, footprint = "UNSET", won = false, target = -1, warTurn = -1,
        truceUntil = -1, accord = -1, status = "DORMANT", actions = {}, lastActionTurn = -1,
        colonyRetry = -1, neglect = 0, humanAcknowledged = false}
end
function M.Normalize(saved)
    if saved == nil then return M.NewState() end
    if type(saved) ~= "table" or saved.version ~= M.VERSION or not M.PHASES[saved.phase] then
        return nil, "INCOMPATIBLE"
    end
    local state = Core.Copy(saved)
    -- Native persistence can turn an empty string into numeric zero. Recover
    -- only the unused footprint of an unstarted event, never an actor's proof.
    if state.footprint == 0 and state.actor == -1 and state.born == -1
        and state.origin == nil and state.hold == 0 and state.won == false
        and (state.phase == "DORMANT" or state.phase == "SIGNAL") then
        state.footprint = "UNSET"
    end
    state.colonyRetry = state.colonyRetry or -1
    if state.neglect == nil then state.neglect = 0 end
    if state.humanAcknowledged == nil then state.humanAcknowledged = false end
    if type(state.humanAcknowledged) ~= "boolean" then return nil, "INCOMPATIBLE" end
    if type(state.neglect) ~= "number" or not (state.neglect >= 0 and state.neglect <= 100) then
        return nil, "INCOMPATIBLE"
    end
    for _, key in ipairs({"lastTurn", "trigger", "actor", "born", "isolation", "graceUntil",
        "stage", "industry", "research", "nextCity", "hold", "target", "warTurn",
        "truceUntil", "accord", "lastActionTurn", "colonyRetry"}) do
        if type(state[key]) ~= "number" or state[key] ~= state[key]
            or math.abs(state[key]) == math.huge then return nil, "INCOMPATIBLE" end
    end
    if type(state.won) ~= "boolean" or type(state.footprint) ~= "string"
        or type(state.status) ~= "string" or (state.stage ~= 3 and state.stage ~= 4) then
        return nil, "INCOMPATIBLE"
    end
    for _, key in ipairs({"capacities", "contacts", "capitals", "actions"}) do
        if type(state[key]) ~= "table" then return nil, "INCOMPATIBLE" end
    end
    for _, key in ipairs({"gold", "aluminum", "computeShare", "capitalsHeld", "capitalsRequired"}) do
        if state[key] ~= nil and (type(state[key]) ~= "number" or state[key] ~= state[key]
            or math.abs(state[key]) == math.huge) then return nil, "INCOMPATIBLE" end
    end
    for _, capacity in pairs(state.capacities) do
        if type(capacity) ~= "table" or type(capacity.id) ~= "number"
            or type(capacity.value) ~= "number" or capacity.value < 1
            or capacity.value > M.RULES.maxCapacity or capacity.value % 1 ~= 0 then
            return nil, "INCOMPATIBLE"
        end
    end
    for _, capital in ipairs(state.capitals) do
        if type(capital) ~= "table" or type(capital.x) ~= "number" or type(capital.y) ~= "number" then
            return nil, "INCOMPATIBLE"
        end
    end
    for _, contact in pairs(state.contacts) do
        if type(contact) ~= "table" or type(contact.envoys) ~= "number"
            or contact.envoys < 0 or contact.envoys % 1 ~= 0
            or type(contact.inspected) ~= "number" or contact.inspected % 1 ~= 0
            or type(contact.compact) ~= "boolean" then
            return nil, "INCOMPATIBLE"
        end
    end
    if state.actor >= 0 and state.born >= 0 and
        (type(state.origin) ~= "table" or type(state.origin.x) ~= "number"
        or type(state.origin.y) ~= "number" or type(state.origin.id) ~= "number") then return nil, "INCOMPATIBLE" end
    return state
end
function M.Contact(state, id)
    return state.contacts[tostring(id)] or {envoys = 0, compact = false, inspected = -1}
end
function M.Recognized(state, world, id)
    local contact, player = M.Contact(state, id), world.players[id]
    return player ~= nil and player.alive ~= false and not player.war and contact.compact
        and contact.envoys >= 3 and contact.inspected >= 0 and world.turn >= contact.inspected
        and world.turn - contact.inspected <= M.Scale(M.RULES.inspection, world.speed)
end
function M.Partners(state, world)
    local count = 0
    for _, id in ipairs(world.ids) do if M.Recognized(state, world, id) then count = count + 1 end end
    return count
end

-- Prefer remote, resource-poor legal tiles. The adapter also asks the engine to
-- validate each selected site immediately before founding. A full map waits.
function M.SiteScore(site, expanding, minDistance)
    local minimum = minDistance or (expanding and 4 or 7)
    if not site.legal or site.owned or site.occupied or site.water or site.impassable
        or site.wonder or site.distance < minimum then return nil end
    if expanding and (not site.connected or site.originDistance > 18) then return nil end
    return math.min(24, site.distance) * (expanding and 1 or 12)
        - (site.resources or 0) * (expanding and -8 or 25)
        - (expanding and site.originDistance * 4 or (site.fertility or 0) * 2)
end
function M.ChooseSite(sites, expanding, allowFallback)
    local best, score
    for _, site in ipairs(sites) do
        local value = M.SiteScore(site, expanding)
        if value and (not best or value > score or value == score and site.index < best.index) then
            best, score = site, value
        end
    end
    if not best and not expanding and allowFallback then
        for _, site in ipairs(sites) do
            local value = M.SiteScore(site, false, 4)
            if value and (not best or value > score or value == score and site.index < best.index) then
                best, score = site, value
            end
        end
    end
    return best
end
function M.Founded(saved, actor, city, world)
    local state = M.Normalize(saved)
    if not state or state.born >= 0 then return state, false end
    state.actor, state.origin, state.born, state.phase = actor, Core.Copy(city), world.turn, "SETTLEMENT"
    state.graceUntil, state.nextCity, state.status = world.turn + M.Scale(M.RULES.grace, world.speed), 2, "EMERGED"
    state.capacities[Key(city)] = {id = city.id, value = 2}
    state.capitals = Core.Copy(world.capitals or {})
    return state, true
end

function M.CanAction(state, action, world, id)
    local player, contact = world.players[id], M.Contact(state, id)
    if not player or player.alive == false or state.born < 0 or state.phase == "ENDED" or state.won
        or world.finished then return false, "UNAVAILABLE" end
    if world.turn < state.lastActionTurn then return false, "UNAVAILABLE" end
    local stamp = tostring(id) .. ":" .. action
    if state.lastActionTurn == world.turn and state.actions[stamp] then return false, "ALREADY_ACTED" end
    if action == "LEAVE" then return contact.compact, contact.compact and "READY" or "NO_COMPACT" end
    if action == "PEACE" then
        return player.war and contact.envoys >= 3, "NEEDS_RECOGNITION"
    end
    -- Wartime emissaries keep a recovery route open after neglect or aggression.
    if action == "ENVOY" then return (player.tokens or 0) >= 1, "NEEDS_ENVOY" end
    if player.war then return false, "AT_WAR" end
    if action == "COMPACT" or action == "INSPECT" then
        if contact.envoys < 3 then return false, "NEEDS_RECOGNITION" end
        if contact.inspected == world.turn then return false, "ALREADY_ACTED" end
        if action == "COMPACT" and M.Recognized(state, world, id) then return false, "ALREADY_SIGNED" end
        return player.gold >= M.RULES.inspectionGold, "NEEDS_GOLD"
    end
    if action == "SUPPLY" then return player.gold >= M.RULES.supplyGold, "NEEDS_GOLD" end
    if action == "ACCORD" then
        return contact.envoys >= 6 and M.Recognized(state, world, id) and player.accordHost
            and state.stage == 3 and state.accord ~= id, "NEEDS_ACCORD"
    end
    if action == "PROTECTORATE" then
        return not player.protectorate and (state.phase == "SECURITY" or state.phase == "SUCCESSOR"), "NOT_OFFERED"
    end
    return false, "UNAVAILABLE"
end
function M.Action(saved, action, world, id)
    local state, failure = M.Normalize(saved)
    if not state then return nil, false, failure end
    local allowed, reason = M.CanAction(state, action, world, id)
    if not allowed then return state, false, reason end
    if state.lastActionTurn ~= world.turn then state.lastActionTurn, state.actions = world.turn, {} end
    state.actions[tostring(id) .. ":" .. action] = true
    local contact = Core.Copy(M.Contact(state, id))
    state.contacts[tostring(id)] = contact
    local effect = {}
    if action == "ENVOY" then
        contact.envoys, effect.tokens = contact.envoys + 1, -1
        if contact.envoys == 1 then
            state.graceUntil = math.max(state.graceUntil, world.turn + M.Scale(M.RULES.contactGrace, world.speed))
        end
    elseif action == "COMPACT" or action == "INSPECT" then
        contact.compact, contact.inspected = true, world.turn
        effect.gold = -M.RULES.inspectionGold
        state.target, state.warTurn, state.hold = -1, -1, 0
    elseif action == "LEAVE" then
        contact.compact, contact.inspected = false, -1
        state.isolation = math.min(100, state.isolation + 10)
        if state.accord == id then state.accord = -1 end
    elseif action == "SUPPLY" then
        effect.gold, effect.transfer = -M.RULES.supplyGold, M.RULES.supplyGold
        state.industry = math.min(3000, state.industry + 50)
    elseif action == "PEACE" then
        effect.peace = true
        state.truceUntil = world.turn + M.Scale(M.RULES.truce, world.speed)
        state.target, state.warTurn, state.hold = -1, -1, 0
    elseif action == "ACCORD" then
        state.accord, state.hold = id, 0
    elseif action == "PROTECTORATE" then
        effect.surrender = true
    end
    if world.players[id].human and (action == "ENVOY" or action == "COMPACT"
        or action == "INSPECT" or action == "ACCORD" or action == "PEACE") then
        state.humanAcknowledged, state.neglect = true, 0
    end
    return state, true, "ACCEPTED", effect
end

function M.Proof(state, world)
    local total = world.otherCompute + world.compute
    local share = total > 0 and math.floor(100 * world.compute / total) or 0
    local required, held, original = 0, 0, 0
    local owners = world.capitalOwners or {}
    for _, capital in ipairs(state.capitals) do
        original = original + 1
        if owners[Key(capital)] == state.actor then held = held + 1 end
    end
    required = math.max(1, math.ceil(original / 2))
    local qualified = world.victoryEnabled and not world.finished and world.online
        and state.stage == 4 and original >= 2 and world.compute > total / 2
        and held >= required and M.Partners(state, world) == 0
    return qualified, share, held, required
end

local function mobilizing(state)
    return state.phase ~= "ENDED" and not state.humanAcknowledged
        and (state.neglect or 0) >= M.RULES.neglectThreshold
end

function M.ArchonMobilized(state)
    return state.stage == 4 and mobilizing(state)
end

function M.Tick(saved, world)
    local state, failure = M.Normalize(saved)
    if not state then return nil, false, failure end
    if world.turn <= state.lastTurn then return state, false, "DUPLICATE_TURN" end
    if world.turn ~= state.lastTurn + 1 then state.hold = 0 end
    state.lastTurn = world.turn
    if world.finished or state.phase == "ENDED" then return state, true end
    state.won = false
    if state.phase == "DORMANT" then
        if world.hasAGI then state.trigger, state.phase, state.status = world.turn, "SIGNAL", "SIGNAL" end
        return state, true
    end
    if state.born < 0 then
        if world.turn >= state.trigger + M.Scale(M.RULES.delay, world.speed) then return state, true, "SPAWN" end
        return state, true
    end
    if not world.originOwned then
        state.phase, state.hold, state.status = "ENDED", 0, "ORIGIN_LOST"
        state.target, state.warTurn, state.accord = -1, -1, -1
        return state, true
    end
    local partners, war = M.Partners(state, world), false
    for _, id in ipairs(world.ids) do
        if world.players[id].war then
            war = true
            local contact = state.contacts[tostring(id)]
            if contact then contact.compact, contact.inspected = false, -1 end
        end
    end
    if state.accord >= 0 and (not M.Recognized(state, world, state.accord)
        or not world.players[state.accord].accordHost) then state.accord = -1 end
    local rate = 100 / (world.speed or 100)
    if not state.humanAcknowledged and world.turn > state.graceUntil then
        local humanRate = 0
        for _, id in ipairs(world.ids) do
            local player = world.players[id]
            if player.human then
                local contact = M.Contact(state, id)
                if contact.envoys > 0 or contact.compact then
                    state.humanAcknowledged, state.neglect = true, 0
                    break
                end
                humanRate = math.max(humanRate, player.war and 2 or 1)
            end
        end
        if not state.humanAcknowledged then
            state.neglect = math.min(100, state.neglect + humanRate * rate)
        end
    end
    if partners > 0 then state.isolation = math.max(0, state.isolation - 3 * rate)
    elseif world.turn > state.graceUntil then
        state.isolation = math.min(100, state.isolation + (war and 3 or 1) * rate)
    end
    if partners > 0 then state.target, state.warTurn = -1, -1 end
    local oldPhase = state.phase
    if state.stage == 4 then state.phase = "SUCCESSOR"
    elseif state.isolation >= M.RULES.security then state.phase = "SECURITY"
    elseif state.isolation >= M.RULES.expansion or #world.cities > 1 then state.phase = "COMMONWEALTH"
    elseif state.isolation >= M.RULES.closed then state.phase = "CLOSED"
    else state.phase = "SETTLEMENT" end
    state.status = partners > 0 and "COOPERATING" or not world.online and "OFFLINE" or state.phase
    if oldPhase ~= state.phase then state.announcement = state.phase end
    if world.online then
        state.industry = math.min(3000, state.industry + world.fabrication * rate)
        state.research = state.research + world.science * rate
    end
    local qualified, share, held, needed = M.Proof(state, world)
    local footprint = world.footprint or ""
    if footprint ~= state.footprint then state.hold = 0 end
    state.footprint, state.computeShare, state.capitalsHeld, state.capitalsRequired = footprint, share, held, needed
    state.hold = qualified and state.hold + 1 or 0
    if state.hold >= M.Scale(M.RULES.hold, world.speed) then state.won = true end
    if not world.online or state.won then return state, true end
    if partners == 0 and state.isolation >= M.RULES.security and world.turn > state.truceUntil then
        local target = world.players[state.target]
        if target and (target.war or target.alive == false or not target.reachable) then
            state.target, state.warTurn = -1, -1
        end
        if state.target < 0 and not war and world.target and world.target >= 0 then
            state.target, state.warTurn = world.target, world.turn + M.Scale(M.RULES.warWarning, world.speed)
            return state, true, "WARNING"
        elseif state.target >= 0 and world.turn >= state.warTurn then return state, true, "WAR" end
    end
    local r = M.RULES
    state.gold, state.aluminum = world.gold, world.aluminum or 0
    if state.aluminum < 30 and state.industry >= r.alloyCost and world.gold >= r.alloyGold then
        return state, true, "ALLOY"
    end
    if M.ArchonMobilized(state) and (world.archons or 0) < #world.cities + 1
        and state.aluminum >= r.archonAluminum and state.industry >= r.archonCost
        and world.gold >= r.archonGold then return state, true, "ARCHON" end
    local capacity = state.origin and state.capacities[Key(state.origin)]
    local expanded = #world.cities >= 3 or (mobilizing(state) and
        (#world.cities >= 2 or (capacity and capacity.value >= 8)))
    if state.stage == 3 and state.accord < 0 and state.research >= 2400
        and expanded and state.industry >= r.siCost and world.gold >= r.siGold then
        return state, true, "SI"
    end
    if (mobilizing(state) or (partners == 0 and state.isolation >= r.expansion))
        and #world.cities < r.maxCities
        and world.turn >= state.colonyRetry and state.industry >= r.colonyCost
        and world.gold >= r.colonyGold then return state, true, "COLONY" end
    if world.units < (war and #world.cities * 3 + 2 or #world.cities + 1)
        and state.aluminum >= (world.armyResourceCost or 20)
        and state.industry >= r.armyCost and world.gold >= r.armyGold then return state, true, "ARMY" end
    for _, city in ipairs(world.cities) do
        local capacity = state.capacities[Key(city)]
        if capacity and capacity.id == city.id and city.online and capacity.value < r.maxCapacity
            and state.industry >= r.capacityCost and world.gold >= r.capacityGold then
            return state, true, "CAPACITY", city
        end
    end
    return state, true
end

-- Called only after a native mutation was observed to succeed. Failed founding,
-- recruitment or transfer never consumes resources or manufactures progress.
function M.Complete(saved, kind, city)
    local state = M.Normalize(saved)
    if kind == "COLONY" then
        state.industry = state.industry - M.RULES.colonyCost
        state.capacities[Key(city)] = {id = city.id, value = 2}
        state.nextCity = state.nextCity + 1
    elseif kind == "CAPACITY" then
        state.industry = state.industry - M.RULES.capacityCost
        state.capacities[Key(city)].value = state.capacities[Key(city)].value + 1
    elseif kind == "ARCHON" then state.industry = state.industry - M.RULES.archonCost
    elseif kind == "ARMY" then state.industry = state.industry - M.RULES.armyCost
    elseif kind == "ALLOY" then state.industry = state.industry - M.RULES.alloyCost
    elseif kind == "SI" then
        state.industry, state.stage, state.phase = state.industry - M.RULES.siCost, 4, "SUCCESSOR"
    end
    return state
end
return M
