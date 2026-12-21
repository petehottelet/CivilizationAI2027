-- Chain the AI 2027 timeline, including its native popup queue and hotseat checks.
include("Ai2027HistoricMoments")
include("A27LiveCatalog")

local baseGame, baseNotifications = Game, NotificationManager
local id, kind = -800, "MOMENT_A27_T800"
local pride = DB.MakeHash("NOTIFICATION_PRIDE_MOMENT_RECORDED")

local function localCard(playerID)
    if playerID ~= baseGame.GetLocalPlayer() then return end
    local player = Players[playerID]
    local card = player and player:GetProperty("A27_T800_CARD_V1")
    if not card then return end
    return {
        ID = id, Type = kind, ActingPlayer = playerID, Turn = card.turn,
        GameEra = card.era, EraScore = card.score, ExtraData = {},
        InstanceDescription = A27Text.Lookup("LOC_A27_T800_CAPTION"),
    }
end

local history = {}
function history:GetMomentData(key)
    if key == id then return localCard(baseGame.GetLocalPlayer()) end
    return baseGame.GetHistoryManager():GetMomentData(key)
end

function history:GetAllMomentsData(playerID, interest)
    local old = baseGame.GetHistoryManager():GetAllMomentsData(playerID, interest)
    local card = localCard(playerID)
    if not card or (interest or 0) > 3 then return old end
    local result, inserted = {}, false
    local start = GameInfo.Eras[GameConfiguration.GetStartEra()]
    local era = start and start.Index or 0
    for _, row in ipairs(old) do
        if not inserted and row.Turn > card.Turn then
            card.GameEra = card.GameEra or era
            result[#result + 1] = card
            inserted = true
        end
        result[#result + 1] = row
        era = row.GameEra
    end
    if not inserted then
        card.GameEra = card.GameEra or era
        result[#result + 1] = card
    end
    return result
end

Game = setmetatable({GetHistoryManager = function() return history end}, {__index = baseGame})
NotificationManager = setmetatable({Find = function(playerID, notificationID)
    local notice = baseNotifications.Find(playerID, notificationID)
    -- AI 2027 can return a pride proxy that has no GetTypeName.
    if not notice or not notice.GetTypeName
        or notice:GetTypeName() ~= "NOTIFICATION_A27_MOMENT_T800" then return notice end
    if not localCard(playerID) then return nil end
    return {
        GetType = function() return pride end,
        GetValue = function(_, field) if field == "MomentID" then return id end end,
    }
end}, {__index = baseNotifications})

-- Only new Historic Moment cards use this rate. 1 is original speed, 0 keeps the print.
local PLAYBACK_RATE = 0.5
local BRUSH_SECONDS = 1.2 -- Hold the first cell while the native brush uncovers the card.
local FRAME_COUNT = 64
local effects = InstanceManager:new("LargeIllustration", "Root")
local image, elapsed, frame, playing, still, width, height
local lastTime, frameSeconds
local function stop()
    if not image then return end
    ContextPtr:ClearUpdate()
    image:SetHide(true)
    image:UnloadTexture()
    image = nil
    effects:ResetInstances()
end

-- The game can dequeue this screen directly when a team wins.
if Events.TeamVictory and Events.TeamVictory.Add then Events.TeamVictory.Add(stop) end

local function update()
    -- Waiting in the popup queue must not consume any of the reveal.
    if not ContextPtr:IsVisible() then
        lastTime = nil
        return
    end
    local now = UI.GetElapsedTime()
    if lastTime then
        -- Discard excess time after a stall instead of racing through missed cells.
        elapsed = elapsed + math.min(math.max(now - lastTime, 0), frameSeconds / 2)
    end
    lastTime = now
    local index = math.floor(math.max(elapsed, 0) / frameSeconds)
    if index >= FRAME_COUNT or Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") == 0 then
        if still then
            ContextPtr:ClearUpdate()
            image:UnloadTexture()
            image:SetTexture(0, 0, still)
        else
            stop()
        end
    elseif index ~= frame then
        image:SetTextureOffsetVal(index % 8 * width, math.floor(index / 8) * height)
        frame = index
    end
end

local drawMoment, drawArt, reset, close = AddMoment, AddIllustration, ResetTimeline, Close
function AddMoment(data, isNew)
    playing = isNew and data.Type
    drawMoment(data, isNew)
    playing = nil
end

function AddIllustration(instance, texture, dataType, momentType)
    local sheet = A27AnimatedInk[momentType]
    if playing ~= momentType or dataType or not instance.Illustrations
        or (not sheet and momentType ~= kind)
        or PLAYBACK_RATE <= 0 or not UI or not UI.GetElapsedTime
        or Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") == 0 then
        return drawArt(instance, texture, dataType, momentType)
    end
    stop()
    if not sheet then drawArt(instance, texture, dataType, momentType) end
    image = effects:GetInstance(instance.Illustrations).Root
    still = sheet and texture
    width, height = sheet and 456 or 256, sheet and 332 or 256
    image:SetSizeVal(width, height)
    image:SetOffsetVal(sheet and 0 or 34, sheet and 12 or 0)
    image:SetTexture(0, 0, sheet or "A27_T800_Activation.dds")
    image:SetHide(false)
    frameSeconds = (sheet and 6 or 4) / (FRAME_COUNT * PLAYBACK_RATE)
    elapsed, frame, lastTime = -BRUSH_SECONDS, 0, nil
    ContextPtr:SetUpdate(update)
end

function ResetTimeline()
    stop()
    reset()
end

function Close()
    stop()
    close()
end
