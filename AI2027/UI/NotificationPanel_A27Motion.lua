include("A27Motion")
include("Ai2027City01Seat")
include("Ai2027City01Names")

-- Filter before the native panel adds a stack entry or plays its sound.
-- Leave the core notification alive for other listeners and normal expiry.
local baseAdded = OnNotificationAdded
function OnNotificationAdded(playerID, notificationID)
    if playerID == Game.GetLocalPlayer() and A27City01Seat.IsOpeningTurn() then
        local notice = NotificationManager.Find(playerID, notificationID)
        if not notice then return end -- Already dismissed during a refresh.
        if notice:GetEndTurnBlocking() == EndTurnBlockingTypes.NO_ENDTURN_BLOCKING then
            local kind = notice:GetType()
            if kind ~= NotificationTypes.CHOOSE_CITY_PRODUCTION
                and kind ~= NotificationTypes.CHOOSE_TECH
                and kind ~= NotificationTypes.CHOOSE_CIVIC then
                return
            end
        end
    end
    return baseAdded(playerID, notificationID)
end

-- Firaxis measures both strings after this hook, including each page of a stack.
local overrides = ApplyNotificationTextOverrides
if overrides then
    function ApplyNotificationTextOverrides(...)
        local title, summary = overrides(...)
        if A27City01Names.IsLocalPlayerCity01() then
            local entry = ...
            local icon = entry and entry.m_IconName
            return A27City01Names.ProductionTooltip(title, icon),
                A27City01Names.ProductionTooltip(summary, icon)
        end
        return title, summary
    end
end

local realize, release = RealizeStandardNotification, ReleaseNotificationEntry
function RealizeStandardNotification(playerID, notificationID)
    realize(playerID, notificationID)
    if playerID ~= Game.GetLocalPlayer() then return end
    local row = GetNotificationEntry(playerID, notificationID)
    if row and row.m_Instance and A27City01Names.IsLocalPlayerCity01() then
        A27City01Names.TranslateControlTooltip(row.m_Instance.MouseInArea)
    end
    local icon = row and row.m_Instance and row.m_Instance.Icon
    if not icon then return end
    local kind = row.m_TypeName
    A27Motion.play(icon, kind, 40, function()
        local current = GetNotificationEntry(playerID, notificationID)
        return current == row and current.m_TypeName == kind and current.m_Instance
            and current.m_Instance.Icon == icon
    end)
end

function ReleaseNotificationEntry(playerID, notificationID, ...)
    local row = GetNotificationEntry(playerID, notificationID)
    if row and row.m_Instance then A27Motion.cancel(row.m_Instance.Icon, true) end
    return release(playerID, notificationID, ...)
end
