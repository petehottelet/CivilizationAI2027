-- Vietnam overrides plot selection, but uses the same adjacency helper.
if GameInfo.Districts["DISTRICT_THANH"] then
    include("DistrictPlotIconManager_KublaiKhan_Vietnam")
else
    include("DistrictPlotIconManager")
end
include("Ai2027City01Names")

local adjacent = GetAdjacentYieldBonusString
function GetAdjacentYieldBonusString(district, city, ...)
    if not city or not A27City01Names.IsLocalOwner(city:GetOwner()) then
        return adjacent(district, city, ...)
    end
    local icons, bonus, requirement = adjacent(district, city, ...)
    return icons, A27City01Names.TranslateText(bonus), A27City01Names.TranslateText(requirement)
end
