include("A27Motion")

local realize, release = RealizeStandardNotification, ReleaseNotificationEntry
function RealizeStandardNotification(playerID, notificationID)
    realize(playerID, notificationID)
    if playerID ~= Game.GetLocalPlayer() then return end
    local row = GetNotificationEntry(playerID, notificationID)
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
