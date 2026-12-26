-- Extend the stock screen's two read interfaces in this UI context. The engine
-- history is read-only from Lua. Score and ownership stay in the gameplay ledger.
include("Ai2027Core")
include("Ai2027Moments")
include("Ai2027Text")

local engineGame = Game
local engineNotifications = NotificationManager
local ids, notices = {}, {}
for i, definition in ipairs(A27Moments.CATALOG) do
    -- Native history IDs are nonnegative and the timeline reserves -1 for browsing.
    ids[definition.id] = -1 - i
    notices["NOTIFICATION_A27_MOMENT_" .. definition.id] = definition.id
end

local function awardedCards(playerID)
    local player = Players[playerID]
    local record = player and A27Moments.Summary(player:GetProperty(A27Moments.PROPERTY))
    local cards = {}
    for _, entry in ipairs(record and record.entries or {}) do
        if entry.awarded then
            local name = A27Text.Lookup("LOC_A27_MOMENT_" .. entry.id)
            local status = A27Text.Lookup(entry.first and "LOC_A27_MOMENT_WORLD_FIRST"
                or "LOC_A27_MOMENT_CIV_FIRST")
            cards[#cards + 1] = {
                ID = ids[entry.id], Type = "MOMENT_A27_" .. entry.id,
                ActingPlayer = playerID, Turn = entry.turn, GameEra = entry.era,
                EraScore = entry.score, ExtraData = {},
                InstanceDescription = A27Text.Lookup("LOC_A27_CARD_TITLE", name, status),
            }
        end
    end
    return cards
end

local timeline = {}
function timeline:GetAllMomentsData(playerID, interest)
    local native = engineGame.GetHistoryManager():GetAllMomentsData(playerID, interest)
    if playerID ~= engineGame.GetLocalPlayer() or (interest or 0) > 3 then return native end
    local cards = awardedCards(playerID)
    if #cards == 0 then return native end

    -- Preserve the order of native moments, including ties. Older saves have no
    -- recorded game era; carry forward the last known era as the timeline advances.
    local start = GameInfo.Eras[GameConfiguration.GetStartEra()]
    local era, nextCard, merged = start and start.Index or 0, 1, {}
    local function appendCardsBefore(turn)
        while cards[nextCard] and cards[nextCard].Turn < turn do
            local card = cards[nextCard]
            era = card.GameEra or era
            card.GameEra = era
            merged[#merged + 1] = card
            nextCard = nextCard + 1
        end
    end
    for _, item in ipairs(native) do
        appendCardsBefore(item.Turn)
        merged[#merged + 1] = item
        era = item.GameEra
    end
    appendCardsBefore(math.huge)
    return merged
end

function timeline:GetMomentData(id)
    if id >= -1 then return engineGame.GetHistoryManager():GetMomentData(id) end
    for _, card in ipairs(awardedCards(engineGame.GetLocalPlayer())) do
        if card.ID == id then return card end
    end
end

-- Bind new tables only in HistoricMoments' Lua state. The stock screen retains
-- its animation setting, popup queue, era separators, scrolling and endgame view.
Game = setmetatable({GetHistoryManager = function() return timeline end}, {__index = engineGame})
local prideType = DB.MakeHash("NOTIFICATION_PRIDE_MOMENT_RECORDED")
NotificationManager = setmetatable({Find = function(playerID, notificationID)
    local notice = engineNotifications.Find(playerID, notificationID)
    local key = notice and notices[notice:GetTypeName()]
    if not key then return notice end
    local cardID = ids[key]
    if playerID ~= engineGame.GetLocalPlayer() or not timeline:GetMomentData(cardID) then
        return nil
    end
    -- Only the stock screen consumes this view of the notification. The normal
    -- notification panel sees the dedicated type and its painted color icon.
    return {
        GetType = function() return prideType end,
        GetValue = function(_, field) if field == "MomentID" then return cardID end end,
    }
end}, {__index = engineNotifications})

include("HistoricMoments")

-- The first ship and flight use an era layer. Other large cards that name the
-- unit use a background. Leave the frame, overlays, caption and award alone.
local domainFirst = {
    MOMENT_UNIT_CREATED_FIRST_DOMAIN_SEA = "DOMAIN_SEA",
    MOMENT_UNIT_CREATED_FIRST_DOMAIN_SEA_IN_WORLD = "DOMAIN_SEA",
    MOMENT_UNIT_CREATED_FIRST_DOMAIN_AIR = "DOMAIN_AIR",
    MOMENT_UNIT_CREATED_FIRST_DOMAIN_AIR_IN_WORLD = "DOMAIN_AIR",
}
local unitBackground = {
    MOMENT_UNIT_CREATED_FIRST_REQUIRING_STRATEGIC_IN_WORLD = true,
    MOMENT_UNIT_HIGH_LEVEL_FIRST = true,
    MOMENT_FORMATION_ARMY_FIRST_IN_WORLD = true,
    MOMENT_UNIT_KILLED_UNDERDOG_MILITARY_FORMATION = true,
    MOMENT_UNIT_KILLED_UNDERDOG_PROMOTIONS = true,
}
local drawings = {}
for _, key in ipairs({
    "SERVICE_HUMANOID", "HUMANOID_WORKER", "GUARDIAN",
    "AUTONOMOUS_INFANTRY", "REMOTE_ARMOR", "SENTINEL_DRONE",
    "ADVANCED_FRAME", "ADVANCED_ARMOR", "PRECISION_DRONE",
    "PATHFINDER_SCOUT", "AGENTIC_SUBMARINE", "ADVANCED_LOGISTICS_DRONE",
    "HYPEBOT", "VANGUARD", "SUPPRESSOR",
    "AUTONOMOUS_ARMOR", "HUNTER_INTERCEPTOR", "T800",
    "AERIAL_HUNTER_KILLER", "HUNTER_KILLER_TANK", "AGI_SUBMARINE",
    "COORDINATION_FRAME", "ADAPTIVE_SIEGE", "SI_DRAGON",
    "SI_SUPPRESSOR", "SI_AUTONOMOUS_ARMOR", "SI_HUNTER_INTERCEPTOR",
    "SI_AERIAL_HUNTER_KILLER", "SI_HUNTER_KILLER_TANK", "SI_SUBMARINE",
}) do
    drawings["UNIT_A27_" .. key] = "A27_First_" .. key .. ".dds"
end

local drawMoment, drawIllustration = AddMoment, AddIllustration
local currentMoment
function AddMoment(data, isNew)
    local previous = currentMoment
    currentMoment = data
    drawMoment(data, isNew)
    currentMoment = previous
end

local function unitDrawing(data, domain)
    for _, entry in ipairs(data.ExtraData or {}) do
        if entry.DataType == MomentDataTypes.MOMENT_DATA_UNIT and entry.DataValue then
            local unit = GameInfo.Units[entry.DataValue]
            if unit and (not domain or unit.Domain == domain) then
                return drawings[unit.UnitType]
            end
        end
    end
end

function AddIllustration(instance, texture, dataType, momentType)
    local domain = domainFirst[momentType]
    if currentMoment and ((domain and dataType == MomentDataTypes.MOMENT_DATA_PLAYER_ERA)
        or (not dataType and unitBackground[momentType])) then
        texture = unitDrawing(currentMoment, domain) or texture
    end
    return drawIllustration(instance, texture, dataType, momentType)
end

local function isCity01OrAwakening()
    if engineGame and engineGame.GetProperty
        and engineGame:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        return true
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, v = pcall(GameConfiguration.GetValue, "GAMEMODE_A27_CITY01")
        if ok and (v == true or v == 1 or v == "1") then return true end
    end
    local localID = engineGame and engineGame.GetLocalPlayer and engineGame.GetLocalPlayer()
    local cfg = localID ~= nil and PlayerConfigurations and PlayerConfigurations[localID]
    return cfg ~= nil and cfg.GetCivilizationTypeName
        and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local function shouldSuppressCity01Turn1Moment(popup)
    -- Never block manual clicks on the Timeline button or a notification card.
    if popup and popup.activatedByUser then return false end
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if engineGame and engineGame.GetProperty then
        local b = engineGame:GetProperty("A27_BOOTSTRAPPING")
        if b == 1 or b == true then return true end
    end
    if not isCity01OrAwakening() then return false end
    local startTurn = (GameConfiguration and GameConfiguration.GetStartTurn
        and GameConfiguration.GetStartTurn()) or 1
    if engineGame and engineGame.GetCurrentGameTurn
        and engineGame.GetCurrentGameTurn() <= startTurn then
        return true
    end
    -- Also suppress Turn-1 bootstrap moments that queued during Turn 1 and
    -- attempt to auto-open on Turn 2+ once the Archon choice modal closes.
    if popup and popup.momentID ~= nil then
        local ok, data = pcall(timeline.GetMomentData, timeline, popup.momentID)
        if ok and type(data) == "table" and tonumber(data.Turn) ~= nil
            and tonumber(data.Turn) <= startTurn then
            return true
        end
    end
    return false
end

local baseProcessNotification = OnProcessNotification
if baseProcessNotification then
    function OnProcessNotification(playerID, notificationID, activatedByUser)
        if not activatedByUser and shouldSuppressCity01Turn1Moment(nil) then
            return
        end
        return baseProcessNotification(playerID, notificationID, activatedByUser)
    end
end

local showNativeMoment = ShowNewTimelineMoment
function ShowNewTimelineMoment(popup)
    -- Suppress Turn-1 era/bootstrap modal spam for City 01 / Overseer (moments
    -- still record silently in HistoryManager without blocking Turn 1).
    if shouldSuppressCity01Turn1Moment(popup) then return end
    -- A hotseat turn may change while the stock screen is waiting in the queue.
    if popup and popup.momentID and popup.momentID < -1 and popup.playerID ~= engineGame.GetLocalPlayer() then return end
    showNativeMoment(popup)
end
