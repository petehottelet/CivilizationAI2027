-- City 01-only UnitPanel wrapper chaining Expansion 2.
-- Translates tile improvement action names and yield tooltips (Farm -> Raw
-- Material Extractor, Food -> Raw Materials, etc.) strictly for City 01.
include("UnitPanel_Expansion2")
include("Ai2027City01Names")
-- ReadDistrictData and both combat targets look up the district tag directly.
A27City01Names.BindProductionLocale()

local function settlerTitle(owner, unitType, name)
    if not A27City01Names.IsLocalPlayerCity01() or owner ~= Game.GetLocalPlayer() then return end
    local info = GameInfo.Units[unitType]
    if not info or info.UnitType ~= "UNIT_SETTLER" then return end
    local title = A27City01Names.NameForType(info.UnitType)
    local default = name == info.Name or name == "LOC_UNIT_SETTLER_NAME"
        or Locale.ToUpper(Locale.Lookup(name)) == Locale.ToUpper(Locale.Lookup(info.Name))
    return title, default
end

-- Supply the native View with a display copy. It uppercases both headers,
-- formats the type suffix for renamed units and tries IconName first.
local baseView = View
function View(data)
    local title, default = settlerTitle(data.Owner, data.UnitType, data.Name)
    if not title then return baseView(data) end
    local display = {}
    for key, value in pairs(data) do display[key] = value end
    if default then display.Name = title end
    display.UnitTypeName = title
    display.IconName = A27City01Names.IconForType("UNIT_SETTLER")
    return baseView(display)
end

-- The selection dropdown builds its own 22px rows independently of View.
local baseUpdateUnitIcon = UpdateUnitIcon
function UpdateUnitIcon(unit, row)
    local title, default = settlerTitle(unit:GetOwner(), unit:GetUnitType(), unit:GetName())
    if not title then return baseUpdateUnitIcon(unit, row) end
    if default then
        row.Button:SetText(Locale.ToUpper(title))
        row.Button:SetToolTipString(title)
    else
        row.Button:SetToolTipString(Locale.Lookup(unit:GetName()) .. " "
            .. Locale.Lookup("LOC_UNIT_UNIT_TYPE_NAME_SUFFIX", title))
    end
    if not A27City01Names.ApplyIconOverride(row.UnitTypeIcon, "UNIT_SETTLER", 22) then
        return baseUpdateUnitIcon(unit, row)
    end
end

local baseAddActionButton = AddActionButton
if baseAddActionButton then
    function AddActionButton(instance, action)
        local result = baseAddActionButton(instance, action)
        if not instance or not A27City01Names or not A27City01Names.IsActive() then
            return result
        end
        if instance.UnitActionButton then
            A27City01Names.TranslateControlTooltip(instance.UnitActionButton)
        end
        return result
    end
end
