include("GovernorDetailsPanel")

-- Both branches run just after Firaxis sets the portrait on every Refresh,
-- including promotions, hot reload and switching to a Secret Society.
local createTree = CreatePromotionTree
function CreatePromotionTree(playerID, governor, definition, ...)
    LuaEvents.A27GovernorPortrait(Controls.GovernorPortrait, "Detail",
        definition.GovernorType, false, Controls.GovernorNamePlaque)
    return createTree(playerID, governor, definition, ...)
end

local createSecretTree = CreateSecretPromotionTree
function CreateSecretPromotionTree(...)
    LuaEvents.A27GovernorPortrait(Controls.GovernorPortrait, "Detail")
    return createSecretTree(...)
end
