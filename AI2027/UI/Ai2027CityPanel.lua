-- City 01-only CityPanel wrapper.
-- Replaces Food yield icon & tooltip with [ICON_A27_RAW_MATERIALS] Raw Materials
-- and renames current production labels strictly for local City 01 players.
include("CityPanel")
include("Ai2027City01Names")

local baseViewMain = ViewMain
function ViewMain(data)
    baseViewMain(data)
    if not data or not A27City01Names or not A27City01Names.IsActive() then return end

    if Controls and Controls.FoodCheck and Controls.FoodCheck.GetTextButton then
        local btn = Controls.FoodCheck:GetTextButton()
        if btn and btn.SetText and toPlusMinusString and data.FoodPerTurn ~= nil then
            btn:SetText(A27City01Names.RAW_ICON .. toPlusMinusString(data.FoodPerTurn))
        end
    end

    if RealizeYield3WayCheck and YieldTypes and YieldTypes.FOOD ~= nil
        and data.YieldFilters and data.FoodPerTurnToolTip then
        RealizeYield3WayCheck(
            data.YieldFilters[YieldTypes.FOOD],
            YieldTypes.FOOD,
            A27City01Names.TranslateText(data.FoodPerTurnToolTip)
        )
    elseif Controls and Controls.FoodCheck then
        A27City01Names.TranslateControlTooltip(Controls.FoodCheck)
    end

    if RealizeYield3WayCheck and YieldTypes and YieldTypes.FAITH ~= nil
        and data.YieldFilters and data.FaithPerTurnToolTip then
        RealizeYield3WayCheck(
            data.YieldFilters[YieldTypes.FAITH],
            YieldTypes.FAITH,
            A27City01Names.TranslateText(data.FaithPerTurnToolTip)
        )
    elseif Controls and Controls.FaithCheck then
        A27City01Names.TranslateControlTooltip(Controls.FaithCheck)
    end

    if Controls then
        for _, key in ipairs({ "CurrentProductionName", "ProductionNowLabel" }) do
            local label = Controls[key]
            if label and label.GetText and label.SetText then
                local ok, current = pcall(label.GetText, label)
                if ok and type(current) == "string" and current ~= "" then
                    local renamed = A27City01Names.TranslateName(current)
                    if renamed ~= current then pcall(label.SetText, label, renamed) end
                end
            end
        end
        for _, key in ipairs({
            "GrowthTurnsBar",
            "GrowthTurnsBarSmall",
            "AmenitiesButton",
            "AmenitiesNum",
            "HousingButton",
            "HousingNum",
            "CitizensButton",
            "PopulationNumber",
        }) do
            A27City01Names.TranslateControlTooltip(Controls[key])
        end
    end
end
