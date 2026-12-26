local heroes = GameConfiguration.GetValue("GAMEMODE_HEROES")
if heroes == true or heroes == 1 then
    include("ProductionPanel_Babylon_Heroes")
else
    include("ProductionPanel")
end
include("A27Motion")
include("Ai2027City01Names")

include("A27QueueMotion")
local populate = PopulateGenericItemData
function PopulateGenericItemData(instance, item)
    local result = populate(instance, item)
    if instance and item then
        if instance.Icon then A27Motion.play(instance.Icon, item.Type, instance.Icon:GetSizeX()) end
        if A27City01Names and A27City01Names.IsActive() then
            -- Hide human advisor recommendation portraits on City 01 production rows.
            for _, advisorKey in ipairs({
                "RecommendedIcon",
                "CorpsRecommendedIcon",
                "ArmyRecommendedIcon",
            }) do
                local badge = instance[advisorKey]
                if badge and badge.SetHide then badge:SetHide(true) end
            end
            local renamed = A27City01Names.NameForType(item.Type)
            if renamed and instance.LabelText and instance.LabelText.SetText then
                local label = renamed
                if item.Repair and TXT_PRODUCTION_ITEM_REPAIR then
                    label = label .. "[NEWLINE]" .. TXT_PRODUCTION_ITEM_REPAIR
                end
                instance.LabelText:SetText(label)
            end
            if type(item.ToolTip) == "string" and item.ToolTip ~= "" then
                local tip = A27City01Names.TranslateText(item.ToolTip)
                if instance.Button and instance.Button.SetToolTipString then
                    instance.Button:SetToolTipString(tip)
                end
                if instance.Disabled and instance.Disabled.SetToolTipString then
                    instance.Disabled:SetToolTipString(tip)
                end
            end
        end
    end
    return result
end
