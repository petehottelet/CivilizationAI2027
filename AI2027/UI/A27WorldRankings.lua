include("Ai2027WorldRankings")
include("Ai2027City01Names")
include("Ai2027AdvisorPortrait")

if A27AdvisorPortrait then A27AdvisorPortrait.Bind() end
local resizeHeader = RealizeHeaderSize
if resizeHeader then
    function RealizeHeaderSize(...)
        resizeHeader(...)
        A27AdvisorPortrait.Refresh()
    end
end

local changeHeader = ChangeActiveHeader
function ChangeActiveHeader(...)
    changeHeader(...)
    A27AdvisorPortrait.Apply(g_activeheader.AdvisorIcon, 80)
end

-- Science progress and the next-step caption are assembled separately.
local function localProgress(original)
    return function(player, ...)
        local text = original(player, ...)
        if player and A27City01Names.IsLocalOwner(player:GetID()) then
            return A27City01Names.ProductionText(text)
        end
        return text
    end
end
if GetNextStepForScienceProject then
    GetNextStepForScienceProject = localProgress(GetNextStepForScienceProject)
end
if GetTooltipForScienceProject then
    GetTooltipForScienceProject = localProgress(GetTooltipForScienceProject)
end
