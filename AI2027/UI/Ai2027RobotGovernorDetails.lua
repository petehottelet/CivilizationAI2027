include("GovernorDetailsPanel")
if include then include("Ai2027City01Names") end
if A27City01Names then A27City01Names.BindLabelLocale("^LOC_GOVERNOR_.*_DESCRIPTION$") end

-- The tree is an InstanceManager pool, not a set of global Controls.
-- The centered 428px banner starts its label at x=44. Keep 24px on the
-- right for robots and restore Firaxis's width on reuse by a human.
local function fitBaseAbility(definition)
    local robot = definition.GovernorType:match("^GOVERNOR_A27_")
    for _, tree in ipairs(Controls.PromotionAnchor:GetChildren()) do
        -- Open() refreshes before showing the panel.
        if tree:GetID() == "TopGrid" then
            for _, group in ipairs(tree:GetChildren()) do
                for _, label in ipairs(group:GetChildren()) do
                    if label:GetID() == "BaseAbilityLabel" then
                        label:SetWrapWidth(robot and 360 or 310)
                        return
                    end
                end
            end
        end
    end
end

-- Both branches run just after Firaxis sets the portrait on every Refresh,
-- including promotions, hot reload and switching to a Secret Society.
local createTree = CreatePromotionTree
function CreatePromotionTree(playerID, governor, definition, ...)
    LuaEvents.A27GovernorPortrait(ContextPtr, Controls.GovernorPortrait, "Detail",
        definition.GovernorType, false, Controls.GovernorNamePlaque)
    local result = createTree(playerID, governor, definition, ...)
    fitBaseAbility(definition)
    return result
end

local createSecretTree = CreateSecretPromotionTree
function CreateSecretPromotionTree(...)
    LuaEvents.A27GovernorPortrait(ContextPtr, Controls.GovernorPortrait, "Detail")
    return createSecretTree(...)
end
