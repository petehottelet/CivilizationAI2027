include("DiplomacyActionView_Expansion2")
include("Ai2027AdvisorPortrait")

-- Gathering Storm replaces OnShow during LateInitialize.
local initialize = LateInitialize
if initialize then
    function LateInitialize(...)
        initialize(...)
        A27AdvisorPortrait.Bind(OnShow, OnHide)
    end
else
    A27AdvisorPortrait.Bind(OnShow, OnHide)
end

-- Both tabs are built before the player chooses one.
local showPanel = ShowPanel
function ShowPanel(...)
    showPanel(...)
    A27AdvisorPortrait.Refresh()
end

-- Both intel panels set the stock atlas on activation, even for reused rows.
local function withAdvisor(activate)
    return function(panel)
        activate(panel)
        A27AdvisorPortrait.Apply(panel.AdvisorIcon, 32)
    end
end

OnActivateIntelRelationshipPanel = withAdvisor(OnActivateIntelRelationshipPanel)
OnActivateIntelAccessLevelPanel = withAdvisor(OnActivateIntelAccessLevelPanel)
