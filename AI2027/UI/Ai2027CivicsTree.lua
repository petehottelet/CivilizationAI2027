-- City 01-only CivicsTree wrapper chaining Expansion 2.
-- Displays Machine Commonwealth civic titles and translated tooltips strictly
-- for local CIVILIZATION_A27_CITY01 players; human civs stay 100% vanilla.
include("CivicsTree_Expansion2")
include("Ai2027City01Names")
A27City01Names.BindResearchTooltips()

local basePopulateNode = PopulateNode
function PopulateNode(uiNode, playerTechData)
    local result = basePopulateNode(uiNode, playerTechData)
    if not uiNode or not A27City01Names or not A27City01Names.IsActive() then
        return result
    end
    local renamed = uiNode.Type and A27City01Names.NameForType(uiNode.Type)
    if renamed and uiNode.NodeName and uiNode.NodeName.SetText then
        local upper = (Locale and Locale.ToUpper) and Locale.ToUpper(renamed) or string.upper(renamed)
        uiNode.NodeName:SetText(upper)
    end
    A27City01Names.TranslateControlTooltip(uiNode.NodeButton)
    return result
end
