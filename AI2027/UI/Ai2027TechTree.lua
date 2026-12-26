include("TechTree_Expansion2")
include("Ai2027TechPages")
include("Ai2027City01Names")
A27City01Names.BindResearchTooltips()
Ai2027UseTreePages()

local basePopulateNode = PopulateNode
function PopulateNode(node, playerData)
    local result = basePopulateNode(node, playerData)
    local title = A27City01Names.NameForType(node.Type)
    if not title then
        -- Mod technologies can still have native improvement and yield text.
        A27City01Names.TranslateControlTooltip(node.NodeButton)
        return result
    end

    -- Locked nodes can be visible, but hidden Future Era nodes must stay hidden.
    local live = playerData[DATA_FIELD_LIVEDATA][node.Type]
    if live.IsRevealed and live.Status ~= ITEM_STATUS.UNREVEALED then
        node.NodeName:SetText(Locale.ToUpper(title))
        local button = node.NodeButton
        if button.GetToolTipString then
            local tip = button:GetToolTipString()
            if tip then button:SetToolTipString(A27City01Names.ResearchTooltip(tip, title)) end
        end
    end
    return result
end
