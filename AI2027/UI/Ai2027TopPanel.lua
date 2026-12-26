-- The native top bar requests these strings on yield refresh and seat changes.
-- No update handler, control traversal or additional refresh is needed.
include("TopPanel_Expansion2")
include("Ai2027City01Names")

local function yieldTooltip(original)
    return function(...)
        return A27City01Names.TranslateText(original(...))
    end
end

GetScienceTooltip = yieldTooltip(GetScienceTooltip)
GetCultureTooltip = yieldTooltip(GetCultureTooltip)
GetFaithTooltip = yieldTooltip(GetFaithTooltip)
GetGoldTooltip = yieldTooltip(GetGoldTooltip)
GetExtendedGoldTooltip = yieldTooltip(GetExtendedGoldTooltip)
