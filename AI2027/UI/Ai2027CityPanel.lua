-- City 01-only CityPanel wrapper.
-- Displays Food as Biomass with the existing City 01 yield icon
-- and renames current production labels strictly for local City 01 players.
include("CityPanel_Expansion2")
include("Ai2027City01Names")
include("A27Motion")
A27City01Names.BindUnitPortraits()

local labels = A27City01Names.StaticLabels()
local localCity = false
A27City01Names.BindLabelLocale("^LOC_HUD_CITY_YIELD_", function() return localCity end)

local baseViewMain = ViewMain
function ViewMain(data)
    localCity = data and A27City01Names.IsLocalOwner(data.Owner) or false
    labels(localCity, {"AmenitiesLabel", "HousingLabel", "ReligionLabel"},
        {"ManageCitizensCheck", "ProduceWithGoldCheck", "ProduceWithFaithCheck", "ChangeProductionCheck"})
    -- All six breakdowns are translated before the native yield grids draw.
    local result = baseViewMain(localCity and A27City01Names.ProductionView(data) or data)

    -- Native ViewMain rebinds ProductionIcon on every city refresh, even
    -- when the production hash hasn't changed or animations are disabled.
    local portrait = Controls and (Controls.ProductionIcon or Controls.CurrentProductionIcon)
    local current = data and data.CurrentProductionIcons and data.CurrentProductionIcons[1]
    if current == "ICON_PROJECT_A27_DEVELOP_LLM" then
        A27Motion.play(portrait, "PROJECT_A27_DEVELOP_LLM", 80)
    end
    if not localCity then return result end
    if portrait and data.CurrentProductionIcons then
        for _, icon in ipairs(data.CurrentProductionIcons) do
            -- A resolved formation takes precedence over its stock fallbacks.
            if icon:match("^ICON_A27_C01_UNIT_") then break end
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

    if Controls then
        A27City01Names.TranslateControlText(Controls.CurrentProductionName)
        A27City01Names.TranslateControlText(Controls.ProductionLabel)
        A27City01Names.TranslateControlText(Controls.GrowthLabel)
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
