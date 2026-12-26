-- City 01-only UnitPanel wrapper chaining Expansion 2.
-- Translates tile improvement action names and yield tooltips (Farm -> Raw
-- Material Extractor, Food -> Raw Materials, etc.) strictly for City 01.
include("UnitPanel_Expansion2")
include("Ai2027City01Names")
-- ReadDistrictData and both combat targets look up the district tag directly.
A27City01Names.BindProductionLocale()

local function localMachineUnit(owner, unitType)
    if not A27City01Names.IsLocalPlayerCity01() or owner ~= Game.GetLocalPlayer() then return end
    return GameInfo.Units[unitType]
end

local function settlerTitle(info, name)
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
    local info = localMachineUnit(data.Owner, data.UnitType)
    local title, default = settlerTitle(info, data.Name)
    local portrait = info and A27City01Names.UnitPortrait(data.Owner, info.UnitType, data.IconName)
    if not portrait then return baseView(data) end
    local display = {}
    for key, value in pairs(data) do display[key] = value end
    display.IconName = portrait
    if title then
        if default then display.Name = title end
        display.UnitTypeName = title
    end
    return baseView(display)
end

-- The selection dropdown builds its own 22px rows independently of View.
local baseUpdateUnitIcon = UpdateUnitIcon
function UpdateUnitIcon(unit, row)
    local info = localMachineUnit(unit:GetOwner(), unit:GetUnitType())
    local title, default = settlerTitle(info, unit:GetName())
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

-- Both the grid and Recommended use IconId on these freshly built display
-- rows. Leave shared improvement definitions and other action groups alone.
local builderIcons = {
    ICON_IMPROVEMENT_BEACH_RESORT = "ICON_A27_C01_IMPROVEMENT_BEACH_RESORT",
    ICON_IMPROVEMENT_CAMP = "ICON_A27_C01_IMPROVEMENT_CAMP",
    ICON_IMPROVEMENT_PASTURE = "ICON_A27_C01_IMPROVEMENT_PASTURE",
    ICON_IMPROVEMENT_FISHING_BOATS = "ICON_A27_C01_IMPROVEMENT_FISHING_BOATS",
    ICON_IMPROVEMENT_PLANTATION = "ICON_A27_C01_IMPROVEMENT_PLANTATION",
    ICON_IMPROVEMENT_MINE = "ICON_A27_C01_IMPROVEMENT_MINE",
    ICON_IMPROVEMENT_LUMBER_MILL = "ICON_A27_C01_IMPROVEMENT_LUMBER_MILL",
    ICON_IMPROVEMENT_QUARRY = "ICON_A27_C01_IMPROVEMENT_QUARRY",
    ICON_IMPROVEMENT_FARM = "ICON_A27_C01_IMPROVEMENT_FARM",
    ICON_IMPROVEMENT_SKI_RESORT = "ICON_A27_C01_IMPROVEMENT_SKI_RESORT",
    ICON_IMPROVEMENT_FISHERY = "ICON_A27_C01_IMPROVEMENT_FISHERY",
    ICON_IMPROVEMENT_SEASTEAD = "ICON_A27_C01_IMPROVEMENT_SEASTEAD",
}

local baseActions = GetUnitActionsTable
function GetUnitActionsTable(unit)
    local actions = baseActions(unit)
    if not actions or not actions.BUILD or #actions.BUILD == 0 then return actions end
    if A27City01Names.IsLocalOwner(unit:GetOwner()) then
        for _, action in ipairs(actions.BUILD) do
            action.IconId = builderIcons[action.IconId] or action.IconId
        end
    end
    return actions
end

-- BUILD and Recommended read helpString directly, bypassing AddActionButton.
-- Translate the final string (including disabled reasons) before the native
-- code stores it. Keep hashes, callbacks, hotkeys and GameInfo rows intact.
local addAction = AddActionToTable
if addAction then
    function AddActionToTable(actions, action, disabled, tooltip, ...)
        return addAction(actions, action, disabled, A27City01Names.TranslateText(tooltip), ...)
    end
elseif AddActionButton then
    -- Some panels supply their own action rows without the native table builder.
    local addButton = AddActionButton
    function AddActionButton(instance, action)
        if action and A27City01Names.IsActive() then
            action = setmetatable({ helpString = A27City01Names.TranslateText(action.helpString) },
                { __index = action })
        end
        return addButton(instance, action)
    end
end
