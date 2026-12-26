-- Preserve the Gathering Storm tracker and alliance research.
include("WorldTracker_Expansion1")
include("Ai2027TechPages")
include("Ai2027City01Names")
A27City01Names.BindResearchTooltips()

GetResearchData = A27City01Names.WrapResearchData(GetResearchData)
