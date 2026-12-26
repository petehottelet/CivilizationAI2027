-- City 01-only UnitPanel wrapper chaining Expansion 2.
-- Translates tile improvement action names and yield tooltips (Farm -> Raw
-- Material Extractor, Food -> Raw Materials, etc.) strictly for City 01.
include("UnitPanel_Expansion2")
include("Ai2027City01Names")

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
