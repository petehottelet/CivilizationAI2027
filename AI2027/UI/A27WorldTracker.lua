include("Ai2027WorldTracker")
include("A27ResearchMotion")
include("Ai2027City01Names")

local baseRealizeCurrentCivic = RealizeCurrentCivic
if baseRealizeCurrentCivic then
    function RealizeCurrentCivic(playerID, kCivicData, ...)
        if type(kCivicData) == "table" and A27City01Names and A27City01Names.IsActive() then
            local copy = {}
            for k, v in pairs(kCivicData) do copy[k] = v end
            if copy.CivicType then
                local renamed = A27City01Names.NameForType(copy.CivicType)
                if renamed then copy.Name = renamed end
            end
            if type(copy.ToolTip) == "string" and copy.ToolTip ~= "" then
                copy.ToolTip = A27City01Names.TranslateText(copy.ToolTip)
            end
            return baseRealizeCurrentCivic(playerID, copy, ...)
        end
        return baseRealizeCurrentCivic(playerID, kCivicData, ...)
    end
end
