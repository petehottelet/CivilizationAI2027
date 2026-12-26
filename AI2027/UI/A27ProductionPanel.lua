local heroes = GameConfiguration.GetValue("GAMEMODE_HEROES")
if heroes == true or heroes == 1 then
    include("ProductionPanel_Babylon_Heroes")
else
    include("ProductionPanel")
end
include("A27Motion")
include("Ai2027City01Names")

include("A27QueueMotion")
A27City01Names.BindProductionLocale({
    LOC_HUD_PROJECTS = "HUD_PROJECTS",
    LOC_HUD_DISTRICTS_BUILDINGS = "HUD_DISTRICTS_BUILDINGS",
    LOC_HUD_DISTRICTS = "HUD_DISTRICTS",
    LOC_HUD_BUILDINGS = "HUD_BUILDINGS",
    LOC_HUD_CITY_WONDERS = "HUD_CITY_WONDERS",
})

-- PopulateUnits tints every flag *after* PopulateGenericItemData. Restore
-- full color only for the portrait rows allocated during this list build.
local portraits
local populateUnits = PopulateUnits
function PopulateUnits(data, ...)
    if not A27City01Names.IsLocalPlayerCity01() then return populateUnits(data, ...) end
    local previous = portraits
    -- A foreign list must go through the original item renderer unchanged.
    portraits = (not data.Owner or data.Owner == Game.GetLocalPlayer()) and {}
    local display = data
    if portraits and (data.UnitItems or data.UnitPurchases) then
        display = setmetatable({}, { __index = data })
        for _, key in ipairs({"UnitItems", "UnitPurchases"}) do
            if data[key] then
                display[key] = {}
                for i, item in ipairs(data[key]) do
                    local row = setmetatable({}, { __index = item })
                    row.CorpsTooltip = A27City01Names.TranslateText(item.CorpsTooltip)
                    row.ArmyTooltip = A27City01Names.TranslateText(item.ArmyTooltip)
                    display[key][i] = row
                end
            end
        end
    end
    local result = populateUnits(display, ...)
    if portraits then
        for _, icon in ipairs(portraits) do icon:SetColor(UI.GetColorValue("COLOR_WHITE")) end
    end
    portraits = previous
    return result
end

local populate = PopulateGenericItemData
function PopulateGenericItemData(instance, item)
    if portraits == false or (item and item.Owner and item.Owner ~= Game.GetLocalPlayer()) then
        return populate(instance, item)
    end
    -- Let the native renderer append its private repair string and measure
    -- the final label. Keep callbacks and production hashes on the source row.
    if item and A27City01Names.IsLocalPlayerCity01() then
        local display = setmetatable({}, { __index = item })
        display.Name = A27City01Names.NameForType(item.Type) or item.Name
        display.ToolTip = A27City01Names.ProductionTooltip(item.ToolTip, item.Type)
        item = display
    end
    local result = populate(instance, item)
    if instance and item then
        if instance.Icon then
            -- Use the displayed subject for playback too. A machine medal
            -- must never be overwritten by frames of its human counterpart.
            A27Motion.play(instance.Icon, A27City01Names.IconRestoreType(item.Type),
                instance.Icon:GetSizeX())
        end
        if A27City01Names and A27City01Names.IsActive() then
            local applied = A27City01Names.ApplyIconOverride(instance.Icon, item.Type)
            if applied and portraits and item.Type == "UNIT_SETTLER" then
                portraits[#portraits + 1] = instance.Icon
            end
            -- Hide human advisor recommendation portraits on City 01 production rows.
            for _, advisorKey in ipairs({
                "RecommendedIcon",
                "CorpsRecommendedIcon",
                "ArmyRecommendedIcon",
            }) do
                local badge = instance[advisorKey]
                if badge and badge.SetHide then badge:SetHide(true) end
            end
            -- The unit renderer may replace the label with a portrait caption.
            if item.Type == "UNIT_SETTLER" and instance.LabelText then
                instance.LabelText:SetText(item.Name)
            end
        end
    end
    return result
end
