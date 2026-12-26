-- Deterministic world-event rules. Native objects and mutations live in the adapter.
A27City01 = {}
local M, Core = A27City01, A27Core
M.PROPERTY, M.VERSION = "A27_CITY01_V1", 1
M.CIV, M.LEADER = "CIVILIZATION_A27_CITY01", "LEADER_A27_CITY01"
M.VICTORY = "VICTORY_A27_AUTOPIA"
M.VECTORS = {"FORCE", "SCIENCE", "ECONOMIC"}
M.RULES = {delay = 3, grace = 12, contactGrace = 8, closed = 20, expansion = 35,
    security = 55, inspection = 18, hold = 10, warWarning = 8, truce = 12,
    capacityCost = 90, colonyCost = 320, armyCost = 140, asiCost = 1200,
    capacityGold = 40, colonyGold = 160, armyGold = 60, asiGold = 500,
    inspectionGold = 60, maxCities = 8, maxCapacity = 16, supplyGold = 100,
    alloyCost = 40, alloyGold = 20, alloyAmount = 20,
    neglectThreshold = 18, ascendantForceHold = 6, ascendantEconomicHold = 8,
    ascendantScienceHold = 8, economicGoldMin = 3000, economicGoldShare = 65,
    scienceResearchMin = 6000, scienceComputeShare = 60,
    archonCost = 240, archonGold = 120, archonAluminum = 25,
    treasuryCost = 80, treasuryGain = 300,
    singularityCost = 100, singularityGold = 40, singularityResearch = 350}
M.PHASES = {DORMANT = true, SIGNAL = true, SETTLEMENT = true, CLOSED = true,
    COMMONWEALTH = true, SECURITY = true, SUCCESSOR = true, ASCENDANT = true, ENDED = true}
function M.Scale(value, speed) return math.max(1, math.ceil(value * (speed or 100) / 100)) end
local function Key(city) return tostring(city.x) .. ":" .. tostring(city.y) end
M.Key = Key

local function VectorHoldRule(vector)
    if vector == "FORCE" then return M.RULES.ascendantForceHold end
    if vector == "ECONOMIC" then return M.RULES.ascendantEconomicHold end
    return M.RULES.ascendantScienceHold
end
M.VectorHoldRule = VectorHoldRule

function M.NewState()
    return {version = M.VERSION, lastTurn = -1, trigger = -1, actor = -1, phase = "DORMANT",
        origin = nil, born = -1, isolation = 0, graceUntil = -1, stage = 3, industry = 0,
        research = 0, capacities = {}, contacts = {}, capitals = {}, nextCity = 1,
        hold = 0, footprint = "UNSET", won = false, target = -1, warTurn = -1,
        warAttempts = 0, warCooldown = -1,
        truceUntil = -1, accord = -1, status = "DORMANT", actions = {}, lastActionTurn = -1,
        colonyRetry = -1,
        humanAcknowledged = false, neglect = 0, ascendant = false,
        ascendantVector = "NONE", ascendantHold = 0,
        ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0},
        wonVector = "NONE", goldShare = 0}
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
    state.warAttempts = state.warAttempts or 0
    state.warCooldown = state.warCooldown or -1
    if state.humanAcknowledged == nil then state.humanAcknowledged = false end
    if state.neglect == nil then state.neglect = 0 end
    if state.ascendant == nil then state.ascendant = state.phase == "ASCENDANT" end
    if state.ascendantVector == nil then state.ascendantVector = "NONE" end
    if state.ascendantHold == nil then state.ascendantHold = 0 end
    if state.ascendantHolds == nil then state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0} end
    if state.wonVector == nil then state.wonVector = "NONE" end
    if state.goldShare == nil then state.goldShare = 0 end
    for _, key in ipairs({"lastTurn", "trigger", "actor", "born", "isolation", "graceUntil",
        "stage", "industry", "research", "nextCity", "hold", "target", "warTurn",
        "warAttempts", "warCooldown",
        "truceUntil", "accord", "lastActionTurn", "colonyRetry",
        "neglect", "ascendantHold", "goldShare"}) do
        if type(state[key]) ~= "number" or state[key] ~= state[key]
            or math.abs(state[key]) == math.huge then return nil, "INCOMPATIBLE" end
    end
    if type(state.won) ~= "boolean" or type(state.footprint) ~= "string"
        or type(state.status) ~= "string" or (state.stage ~= 3 and state.stage ~= 4)
        or type(state.humanAcknowledged) ~= "boolean" or type(state.ascendant) ~= "boolean"
        or type(state.ascendantVector) ~= "string" or type(state.wonVector) ~= "string" then
        return nil, "INCOMPATIBLE"
    end
    for _, key in ipairs({"capacities", "contacts", "capitals", "actions", "ascendantHolds"}) do
        if type(state[key]) ~= "table" then return nil, "INCOMPATIBLE" end
    end
    for _, vector in ipairs(M.VECTORS) do
        local h = state.ascendantHolds[vector] or 0
        if type(h) ~= "number" or h < 0 or h ~= h or h == math.huge then
            return nil, "INCOMPATIBLE"
        end
        state.ascendantHolds[vector] = h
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
        if not player.war then return false, "UNAVAILABLE" end
        return contact.envoys >= 3, "NEEDS_RECOGNITION"
    end
    -- Wartime emissaries and protectorate surrender remain available during war.
    if action == "ENVOY" then return (player.tokens or 0) >= 1, "NEEDS_ENVOY" end
    if action == "PROTECTORATE" then
        return not player.protectorate
            and (state.phase == "SECURITY" or state.phase == "SUCCESSOR" or state.phase == "ASCENDANT"),
            "NOT_OFFERED"
    end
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
            and state.stage == 3 and state.accord ~= id and not state.ascendant, "NEEDS_ACCORD"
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
    local player = world.players[id]
    local contact = Core.Copy(M.Contact(state, id))
    state.contacts[tostring(id)] = contact
    local effect = {}
    if player and player.human and (action == "ENVOY" or action == "COMPACT"
        or action == "INSPECT" or action == "ACCORD" or action == "PEACE") then
        state.humanAcknowledged = true
    end
    if action == "ENVOY" then
        contact.envoys, effect.tokens = contact.envoys + 1, -1
        if contact.envoys == 1 then
            state.graceUntil = math.max(state.graceUntil, world.turn + M.Scale(M.RULES.contactGrace, world.speed))
        end
    elseif action == "COMPACT" or action == "INSPECT" then
        contact.compact, contact.inspected = true, world.turn
        effect.gold = -M.RULES.inspectionGold
        state.target, state.warTurn, state.warAttempts, state.hold = -1, -1, 0, 0
        if player and player.human and state.ascendant then
            -- Late human diplomatic recognition de-escalates Ascendant mobilization.
            state.ascendant = false
            state.ascendantVector, state.ascendantHold = "NONE", 0
            state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
            state.phase = state.stage == 4 and "SUCCESSOR" or "SECURITY"
        end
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
        state.target, state.warTurn, state.warAttempts, state.hold = -1, -1, 0, 0
    elseif action == "ACCORD" then
        state.accord, state.hold = id, 0
    elseif action == "PROTECTORATE" then
        effect.surrender = true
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

-- Evaluate all three hidden Ascendant takeover vectors (Force, Science/SI, Economic).
function M.AscendantProof(state, world)
    local total = (world.otherCompute or 0) + (world.compute or 0)
    local share = total > 0 and math.floor(100 * (world.compute or 0) / total) or 0
    local required, held, original = 0, 0, 0
    local owners = world.capitalOwners or {}
    for _, capital in ipairs(state.capitals) do
        original = original + 1
        if owners[Key(capital)] == state.actor then held = held + 1 end
    end
    required = math.max(1, math.ceil(original / 2))
    local totalGold = world.totalGold or (world.gold or 0)
    if totalGold <= 0 then
        totalGold = world.gold or 0
        for _, id in ipairs(world.ids) do
            local p = world.players[id]
            if p and p.alive ~= false then totalGold = totalGold + math.max(0, p.gold or 0) end
        end
    end
    local goldShare = totalGold > 0 and math.floor(100 * (world.gold or 0) / totalGold) or 0
    local onlineCities = 0
    for _, city in ipairs(world.cities or {}) do
        if city.online then onlineCities = onlineCities + 1 end
    end
    local originCap = state.origin and state.capacities[Key(state.origin)]
        and state.capacities[Key(state.origin)].value or 2
    local anyVictory = world.anyVictoryEnabled ~= nil and world.anyVictoryEnabled or world.victoryEnabled
    local base = state.ascendant and anyVictory and not world.finished and world.online
        and state.stage == 4 and M.Partners(state, world) == 0
    local humanCapitalsTotal = world.humanCapitalsTotal or 0
    local humanCapitalsHeld = world.humanCapitalsHeld or 0
    local capitalsMet = (original >= 2 and held >= required)
        or (humanCapitalsTotal >= 1 and humanCapitalsHeld >= humanCapitalsTotal)
    local vectors = {
        FORCE = base and (world.compute or 0) > total / 2 and capitalsMet or false,
        SCIENCE = base and share >= M.RULES.scienceComputeShare
            and state.research >= M.RULES.scienceResearchMin
            and (onlineCities >= 3 or originCap >= 12) or false,
        ECONOMIC = base and (world.compute or 0) > total / 2
            and #world.ids >= 1 and (world.gold or 0) >= M.RULES.economicGoldMin
            and goldShare >= M.RULES.economicGoldShare or false,
    }
    return vectors, share, held, required, goldShare
end

local function ChooseAscendantFocus(state, world, share, goldShare)
    -- Choose strategic focus vector while mobilizing in ASCENDANT.
    local reachable = false
    for _, id in ipairs(world.ids) do
        local p = world.players[id]
        if p and p.alive ~= false and (p.reachable or p.war) then reachable = true; break end
    end
    if state.ascendantHolds.FORCE > 0 then return "FORCE" end
    if state.ascendantHolds.SCIENCE > 0 then return "SCIENCE" end
    if state.ascendantHolds.ECONOMIC > 0 then return "ECONOMIC" end
    if reachable and ((world.target and world.target >= 0) or (state.capitalsHeld or 0) > 0) then
        return "FORCE"
    end
    if state.research >= 2800 or (not reachable and share >= 45) then
        return "SCIENCE"
    end
    if (world.gold or 0) >= 1500 or goldShare >= 45 then
        return "ECONOMIC"
    end
    return reachable and "FORCE" or "SCIENCE"
end

function M.ArchonMobilized(state)
    return state.stage == 4 and state.ascendant and state.phase ~= "ENDED"
        and not state.humanAcknowledged
end

function M.Tick(saved, world)
    local state, failure = M.Normalize(saved)
    if not state then return nil, false, failure end
    -- A project can finish after this turn's ordinary polity tick. Only the
    -- first AGI in Rome may wake the dormant actor during that same turn.
    local firstAGI = world.immediateCity01 and world.hasAGI and state.phase == "DORMANT"
    if world.turn < state.lastTurn or (world.turn == state.lastTurn and not firstAGI) then
        return state, false, "DUPLICATE_TURN"
    end
    if world.turn ~= state.lastTurn + 1 then
        state.hold = 0
        state.ascendantHold = 0
        state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
    end
    state.lastTurn = world.turn
    if world.finished or state.phase == "ENDED" then return state, true end
    state.won = false
    state.wonVector = "NONE"
    if state.phase == "DORMANT" then
        if not world.hasAGI then return state, true end
        state.trigger, state.phase, state.status = world.turn, "SIGNAL", "SIGNAL"
    end
    if state.born < 0 then
        if world.immediateCity01 or world.turn >= state.trigger + M.Scale(M.RULES.delay, world.speed) then
            return state, true, "SPAWN"
        end
        return state, true
    end
    if not world.originOwned then
        state.phase, state.hold, state.status = "ENDED", 0, "ORIGIN_LOST"
        state.ascendant, state.ascendantVector, state.ascendantHold = false, "NONE", 0
        state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
        state.target, state.warTurn, state.warAttempts, state.accord = -1, -1, 0, -1
        return state, true
    end
    local partners, war, hasHuman, humanWar = M.Partners(state, world), false, false, false
    for _, id in ipairs(world.ids) do
        local p = world.players[id]
        if p.human then hasHuman = true end
        if p.war then
            war = true
            if p.human then humanWar = true end
            local contact = state.contacts[tostring(id)]
            if contact then contact.compact, contact.inspected = false, -1 end
        end
    end
    if world.hasHuman ~= nil then hasHuman = world.hasHuman end
    if state.accord >= 0 and (not M.Recognized(state, world, state.accord)
        or not world.players[state.accord].accordHost) then state.accord = -1 end
    local rate = 100 / (world.speed or 100)
    -- Hidden Second Renaissance neglect track: tracks human refusal to acknowledge City 01
    -- even if computer opponents maintain compacts with it.
    -- Older saves have no acknowledgment flag, so existing human Envoys or a Compact count as one.
    if not state.humanAcknowledged and not state.ascendant then
        for _, id in ipairs(world.ids) do
            local contact = world.players[id].human and state.contacts[tostring(id)]
            if contact and ((contact.envoys or 0) > 0 or contact.compact) then
                state.humanAcknowledged, state.neglect = true, 0
                break
            end
        end
    end
    if hasHuman and not state.humanAcknowledged and world.turn > state.graceUntil then
        state.neglect = math.min(100, state.neglect + (humanWar and 2 or 1) * rate)
    end
    if partners > 0 and not state.ascendant then
        state.isolation = math.max(0, state.isolation - 3 * rate)
    elseif world.turn > state.graceUntil then
        state.isolation = math.min(100, state.isolation + (war and 3 or 1) * rate)
    end
    if partners > 0 and not state.ascendant then
        state.target, state.warTurn, state.warAttempts = -1, -1, 0
    end
    local oldPhase = state.phase
    if hasHuman and not state.humanAcknowledged and not state.ascendant
        and state.neglect >= M.RULES.neglectThreshold then
        state.ascendant = true
        state.accord = -1
        -- Dissolve AI-only compacts once City 01 enters Ascendant total mobilization.
        for _, id in ipairs(world.ids) do
            local p = world.players[id]
            if p and not p.human then
                local contact = state.contacts[tostring(id)]
                if contact then contact.compact, contact.inspected = false, -1 end
            end
        end
        partners = M.Partners(state, world)
    end
    if state.ascendant then
        state.phase = "ASCENDANT"
    elseif state.stage == 4 then state.phase = "SUCCESSOR"
    elseif state.isolation >= M.RULES.security then state.phase = "SECURITY"
    elseif state.isolation >= M.RULES.expansion or #world.cities > 1 then state.phase = "COMMONWEALTH"
    elseif state.isolation >= M.RULES.closed then state.phase = "CLOSED"
    else state.phase = "SETTLEMENT" end
    state.status = state.ascendant and (not world.online and "OFFLINE" or "ASCENDANT")
        or partners > 0 and "COOPERATING" or not world.online and "OFFLINE" or state.phase
    if oldPhase ~= state.phase then state.announcement = state.phase end
    if world.online then
        local fabRate = state.ascendant and 1.5 or 1.0
        state.industry = math.min(3000, state.industry + world.fabrication * fabRate * rate)
        state.research = state.research + world.science * rate
    end
    local footprint = world.footprint or ""
    if footprint ~= state.footprint then
        state.hold = 0
        state.ascendantHold = 0
        state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
    end
    if state.ascendant then
        local vectors, share, held, needed, goldShare = M.AscendantProof(state, world)
        state.footprint, state.computeShare, state.capitalsHeld, state.capitalsRequired = footprint, share, held, needed
        state.goldShare = goldShare
        state.hold = 0
        local bestVector, bestHold = nil, 0
        for _, vector in ipairs(M.VECTORS) do
            local h = vectors[vector] and (state.ascendantHolds[vector] + 1) or 0
            state.ascendantHolds[vector] = h
            local req = M.Scale(VectorHoldRule(vector), world.speed)
            if h >= req and not state.won then
                state.won = true
                state.wonVector = vector
                state.ascendantVector = vector
                state.ascendantHold = h
            end
            if h > bestHold then
                bestHold, bestVector = h, vector
            end
        end
        if not state.won then
            state.ascendantVector = bestVector or ChooseAscendantFocus(state, world, share, goldShare)
            state.ascendantHold = state.ascendantHolds[state.ascendantVector] or 0
        end
    else
        local qualified, share, held, needed = M.Proof(state, world)
        state.footprint, state.computeShare, state.capitalsHeld, state.capitalsRequired = footprint, share, held, needed
        state.ascendantVector, state.ascendantHold = "NONE", 0
        state.ascendantHolds = {FORCE = 0, ECONOMIC = 0, SCIENCE = 0}
        state.hold = qualified and state.hold + 1 or 0
        if state.hold >= M.Scale(M.RULES.hold, world.speed) then state.won = true end
    end
    if not world.online or state.won then return state, true end
    local r = M.RULES
    state.gold, state.aluminum = world.gold, world.aluminum or 0
    if state.ascendant then
        -- Immediate war mobilization against unacknowledged reachable targets in Force/Ascendant mode.
        if world.turn > math.max(state.truceUntil, state.warCooldown or -1)
            and not war and world.target and world.target >= 0 then
            local t = world.players[world.target]
            if t and t.alive ~= false and not t.war and t.reachable then
                state.target = world.target
                return state, true, "WAR_ASCENDANT"
            end
        end
        if state.aluminum < 35 and state.industry >= r.alloyCost and world.gold >= r.alloyGold then
            return state, true, "ALLOY"
        end
        local originCap = state.origin and state.capacities[Key(state.origin)]
            and state.capacities[Key(state.origin)].value or 2
        if state.stage == 3 and state.research >= 2400
            and (#world.cities >= 2 or originCap >= 8)
            and state.industry >= r.asiCost and world.gold >= r.asiGold then
            return state, true, "SI"
        end
        if state.stage == 4 and (world.archons or 0) < #world.cities + 1
            and state.aluminum >= r.archonAluminum
            and state.industry >= r.archonCost and world.gold >= r.archonGold then
            return state, true, "ARCHON"
        end
        if #world.cities < r.maxCities and world.turn >= state.colonyRetry
            and state.industry >= r.colonyCost and world.gold >= r.colonyGold then
            return state, true, "COLONY"
        end
        if world.units < (war and #world.cities * 4 + 3 or #world.cities * 2 + 2)
            and state.aluminum >= (world.armyResourceCost or 20)
            and state.industry >= r.armyCost and world.gold >= r.armyGold then
            return state, true, "ARMY"
        end
        if state.stage == 4 and state.ascendantVector == "SCIENCE"
            and state.research < r.scienceResearchMin
            and state.industry >= r.singularityCost and world.gold >= r.singularityGold then
            return state, true, "SINGULARITY"
        end
        if state.stage == 4 and state.ascendantVector == "ECONOMIC"
            and (world.gold < r.economicGoldMin or (state.goldShare or 0) < r.economicGoldShare)
            and state.industry >= r.treasuryCost then
            return state, true, "TREASURY"
        end
        for _, city in ipairs(world.cities) do
            local capacity = state.capacities[Key(city)]
            if capacity and capacity.id == city.id and city.online and capacity.value < r.maxCapacity
                and state.industry >= r.capacityCost and world.gold >= r.capacityGold then
                return state, true, "CAPACITY", city
            end
        end
        if state.stage == 4 and state.industry >= r.singularityCost and world.gold >= r.singularityGold
            and state.research < r.scienceResearchMin then
            return state, true, "SINGULARITY"
        end
        if state.stage == 4 and state.industry >= r.treasuryCost then
            return state, true, "TREASURY"
        end
        return state, true
    end
    if partners == 0 and state.isolation >= M.RULES.security
        and world.turn > math.max(state.truceUntil, state.warCooldown or -1) then
        local target = world.players[state.target]
        if target and (target.war or target.alive == false or not target.reachable) then
            state.target, state.warTurn, state.warAttempts = -1, -1, 0
        end
        if state.target < 0 and not war and world.target and world.target >= 0 then
            state.target, state.warTurn, state.warAttempts = world.target,
                world.turn + M.Scale(M.RULES.warWarning, world.speed), 0
            return state, true, "WARNING"
        elseif state.target >= 0 and world.turn >= state.warTurn then return state, true, "WAR" end
    end
    if state.aluminum < 30 and state.industry >= r.alloyCost and world.gold >= r.alloyGold then
        return state, true, "ALLOY"
    end
    if state.stage == 3 and state.accord < 0 and state.research >= 2400
        and #world.cities >= 3 and state.industry >= r.asiCost and world.gold >= r.asiGold then
        return state, true, "SI"
    end
    if partners == 0 and state.isolation >= r.expansion and #world.cities < r.maxCities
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
    elseif kind == "ARMY" then state.industry = state.industry - M.RULES.armyCost
    elseif kind == "ARCHON" then state.industry = state.industry - M.RULES.archonCost
    elseif kind == "ALLOY" then state.industry = state.industry - M.RULES.alloyCost
    elseif kind == "TREASURY" then state.industry = state.industry - M.RULES.treasuryCost
    elseif kind == "SINGULARITY" then
        state.industry = state.industry - M.RULES.singularityCost
        state.research = state.research + M.RULES.singularityResearch
    elseif kind == "SI" then
        state.industry, state.stage = state.industry - M.RULES.asiCost, 4
        if not state.ascendant then state.phase = "SUCCESSOR" end
    end
    return state
end
return M
