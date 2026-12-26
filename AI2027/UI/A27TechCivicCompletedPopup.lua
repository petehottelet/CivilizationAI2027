include("Ai2027TechCivicCompletedPopup")
include("A27ResearchMotion")

-- Civic and tech popups draw from the same unlock pool.
local civic = PopulateUnlockablesForCivic
function PopulateUnlockablesForCivic(...)
    A27Motion.clear()
    return civic(...)
end
