include("EspionageEscape")
include("Ai2027City01Names")

-- The escape dialog passes raw district tags to LocalizeAndSetText.
local event = LuaEvents.NotificationPanel_OpenEspionageEscape
local open = OnOpen
event.Remove(open)
function OnOpen(...)
    local result = open(...)
    if A27City01Names.IsLocalPlayerCity01() then
        for i = 1, 3 do A27City01Names.TranslateControlText(Controls["Label" .. i]) end
    end
    return result
end
event.Add(OnOpen)
