-- City 01-only PlotToolTip wrapper chaining Expansion 2.
-- Translates Food -> Raw Materials ([ICON_A27_RAW_MATERIALS]) and standard
-- district/building names strictly when the local player is City 01.
include("PlotTooltip_Expansion2")
include("Ai2027City01Names")

local baseGetDetails = GetDetails
function GetDetails(data)
    local details = baseGetDetails(data)
    if not details or not A27City01Names or not A27City01Names.IsActive() then
        return details
    end
    for i = 1, #details do
        if type(details[i]) == "string" then
            details[i] = A27City01Names.TranslateText(details[i])
        end
    end
    return details
end
