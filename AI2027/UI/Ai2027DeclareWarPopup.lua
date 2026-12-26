include("DeclareWarPopup_Expansion2")
include("Ai2027AdvisorPortrait")

A27AdvisorPortrait.Bind64(function()
    -- The unnamed circle backing is the first sibling of the speech bubble.
    local bubble = Controls.AdvisorWordBubble
    local child = A27AdvisorPortrait.FirstChild
    return bubble and child(child(bubble:GetParent()))
end)
