include("WorldViewIconsManager")
include("Ai2027AdvisorPortrait")

-- Wait until the tooltip system has initialized and a settler needs it.
local addRecommendations = AddSettlementRecommendations
function AddSettlementRecommendations()
    local tooltip = {}
    TTManager:GetTypeControlTable("SettlerRecommendationTooltip", tooltip)
    A27AdvisorPortrait.Apply(tooltip.LeaderIcon, 64)
    return addRecommendations()
end
