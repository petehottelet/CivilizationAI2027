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

local showNativeMoment = ShowNewTimelineMoment
function ShowNewTimelineMoment(popup)
    -- A hotseat turn may change while the stock screen is waiting in the queue.
    if popup and popup.momentID and popup.momentID < -1 and popup.playerID ~= engineGame.GetLocalPlayer() then return end
    showNativeMoment(popup)
end
