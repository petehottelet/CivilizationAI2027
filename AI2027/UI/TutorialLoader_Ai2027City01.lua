-- TutorialUIRoot loads TutorialLoader_* before defining IsAppropriate, then
-- initializes each loader once its eligibility and queue functions exist.
include("Ai2027City01Seat")

local loader = {}
table.insert(g_TutorialLoaders, loader)

function loader:CreateTutorialItems()
    -- This loader filters existing tutorials only.
end

function loader:Initialize()
    local baseIsAppropriate = IsAppropriate
    function IsAppropriate(item)
        -- Veto before ActivateItem or AddItemToQueue. Hiding AdvisorPopup
        -- after activation would leave the tutorial waiting for a response.
        if A27City01Seat.IsOpeningTurn() then
            return false
        end
        return baseIsAppropriate(item)
    end
end
