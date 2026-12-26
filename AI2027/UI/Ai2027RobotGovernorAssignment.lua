include("GovernorAssignmentChooser")

-- Both the old/new governor pair and each city row use this function.
local updateIcon = UpdateGovernorIcon
function UpdateGovernorIcon(instance, governor)
    updateIcon(instance, governor)
    local definition = GameInfo.Governors[governor:GetType()]
    LuaEvents.A27GovernorPortrait(ContextPtr, instance.GovernorIcon, "Badge",
        definition.GovernorType, governor:IsEstablished())
end
