-- City 01-only PlotToolTip wrapper chaining Expansion 2.
-- Keep foreign titles intact. Yield labels describe the local player's map.
include("PlotTooltip_Expansion2")
include("Ai2027City01Names")

local baseGetDetails = GetDetails
function GetDetails(data)
    local details = baseGetDetails(data)
    if not details or not A27City01Names or not A27City01Names.IsLocalPlayerCity01() then
        return details
    end
    -- Expansion 2 appends the construction or pillage label to the localized
    -- name. Resolve the district by type while retaining that exact suffix.
    local localPlot = data and data.Owner == -1 or A27City01Names.IsLocalOwner(data and data.Owner)
    local id = localPlot and data and data.DistrictType
    local title = id and A27City01Names.NameForType(id)
    local district = title and GameInfo and GameInfo.Districts and GameInfo.Districts[id]
    local name = district and Locale.Lookup(district.Name)
    local translated = {}
    for i = 1, #details do
        local line = details[i]
        if type(line) == "string" and name and (line == name or line:find(name .. " ", 1, true) == 1) then
            line = title .. line:sub(#name + 1)
        end
        if localPlot then
            line = A27City01Names.TranslateText(line)
        elseif type(line) == "string" and line:find("[ICON_", 1, true) then
            line = A27City01Names.TranslateYieldText(line)
        end
        translated[i] = line
    end
    -- PlotDetails is a text label. Add an inline portrait only on the
    -- selected local Settler's tile or a local city center training one.
    if data and data.X and data.Y then
        local unit = UI.GetHeadSelectedUnit()
        local selected = unit and unit:GetOwner() == Game.GetLocalPlayer()
            and unit:GetX() == data.X and unit:GetY() == data.Y
            and GameInfo.Units[unit:GetUnitType()].UnitType == "UNIT_SETTLER"
        local training = data.IsCity and A27City01Names.IsTrainingSettler(data.OwnerCity)
        if selected or training then
            local name = A27City01Names.NameForType("UNIT_SETTLER")
            local icon = A27City01Names.IconForType("UNIT_SETTLER")
            local label = selected and name or Locale.Lookup("LOC_CITY_BANNER_PRODUCING", name)
            translated[#translated + 1] = "[" .. icon .. "] " .. label
        end
    end
    return translated
end

-- The Academy's PlotInfo and WorldInput replacements are optional. This
-- context also precedes InGamePopup when Machine Rights is switched off.
local rights = GameConfiguration and GameConfiguration.GetValue and GameConfiguration.GetValue("A27_MACHINE_RIGHTS")
if rights ~= 1 and rights ~= true then A27City01Names.BindDistrictLens(true) end
