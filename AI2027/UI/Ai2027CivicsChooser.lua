-- City 01-only CivicsChooser wrapper.
-- Displays Machine Commonwealth civic names and translated tooltips strictly
-- for local CIVILIZATION_A27_CITY01 players; human civs stay 100% vanilla.
include("CivicsChooser")
include("Ai2027City01Names")
A27City01Names.BindResearchTooltips()

local function translateCivicData(kData)
    if type(kData) ~= "table" or not A27City01Names or not A27City01Names.IsActive() then
        return kData
    end
    local copy = {}
    for k, v in pairs(kData) do copy[k] = v end
    if copy.CivicType then
        local renamed = A27City01Names.NameForType(copy.CivicType)
        if renamed then copy.Name = renamed end
    end
    if type(copy.ToolTip) == "string" and copy.ToolTip ~= "" then
        copy.ToolTip = A27City01Names.TranslateText(copy.ToolTip)
    end
    return copy
end

local baseAddAvailableCivic = AddAvailableCivic
if baseAddAvailableCivic then
    function AddAvailableCivic(playerID, kData)
        return baseAddAvailableCivic(playerID, translateCivicData(kData))
    end
end

local baseRealizeCurrentCivic = RealizeCurrentCivic
if baseRealizeCurrentCivic then
    function RealizeCurrentCivic(playerID, kData, ...)
        return baseRealizeCurrentCivic(playerID, translateCivicData(kData), ...)
    end
end
