-- City 01-only CityPanel wrapper.
-- Replaces Food yield icon & tooltip with [ICON_A27_RAW_MATERIALS] Raw Materials
-- and renames current production labels strictly for local City 01 players.
include("CityPanel_Expansion2")
include("Ai2027City01Names")

local baseViewMain = ViewMain
function ViewMain(data)
    if not data or not A27City01Names or not A27City01Names.IsLocalPlayerCity01()
        or (data.Owner and data.Owner ~= Game.GetLocalPlayer()) then
        return baseViewMain(data)
    end
    baseViewMain(A27City01Names.ProductionView(data))

    -- Native ViewMain rebinds ProductionIcon on every city refresh, even
    -- when the production hash hasn't changed or animations are disabled.
    local portrait = Controls and (Controls.ProductionIcon or Controls.CurrentProductionIcon)
    if portrait and data.CurrentProductionIcons then
        for _, icon in ipairs(data.CurrentProductionIcons) do
            if A27City01Names.ApplyIconOverride(portrait, icon, 80) then
                if portrait.SetHide then portrait:SetHide(false) end
                break
            end
        end
        A27City01Names.TranslateControlTooltip(portrait)
    end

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
        A27City01Names.TranslateControlText(Controls.CurrentProductionName)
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
