-- City 01-only CityPanelOverview wrapper chaining Expansion 2.
-- Translates district & building breakdown names and Food surplus/deficit
-- labels & icons to Machine Commonwealth Raw Materials strictly for City 01.
include("CityPanelOverview_Expansion2")
include("Ai2027City01Names")

-- The native breakdown builds hover text from GameInfo, independently of
-- the row's display name. These helpers belong to this UI context only.
local function localTooltip(original, isProject)
    return function(...)
        if not A27City01Names.IsLocalPlayerCity01() then return original(...) end
        local id = ...
        local project = isProject and type(id) == "number" and GameInfo.Projects[id]
        return A27City01Names.ProductionTooltip(original(...), project and project.ProjectType or id)
    end
end
if ToolTipHelper then
    for _, method in ipairs({"GetToolTip", "GetBuildingToolTip", "GetDistrictToolTip", "GetProjectToolTip"}) do
        if ToolTipHelper[method] then
            ToolTipHelper[method] = localTooltip(ToolTipHelper[method], method == "GetProjectToolTip")
        end
    end
end

local baseProductionNow = ViewPanelProductionNow
if baseProductionNow then
    function ViewPanelProductionNow(data)
        return baseProductionNow(A27City01Names.ProductionView(data))
    end
end

local baseQueueItem = CreateQueueItem
if baseQueueItem then
    function CreateQueueItem(index, info)
        return baseQueueItem(index, A27City01Names.ProductionRow(info, true))
    end
end

local baseViewPanelBreakdown = ViewPanelBreakdown
function ViewPanelBreakdown(data)
    return baseViewPanelBreakdown(A27City01Names.CityView(data))
end

local baseViewPanelCitizensGrowth = ViewPanelCitizensGrowth
function ViewPanelCitizensGrowth(data)
    baseViewPanelCitizensGrowth(data)
    if not data or not A27City01Names or not A27City01Names.IsActive() or not Controls then return end
    if Controls.FoodSurplusDeficitLabel and Controls.FoodSurplusDeficitLabel.LocalizeAndSetText then
        local tag = (data.FoodSurplus or 0) >= 0 and "LOC_A27_C01_TOTAL_RAW_SURPLUS"
            or "LOC_A27_C01_TOTAL_RAW_DEFICIT"
        Controls.FoodSurplusDeficitLabel:LocalizeAndSetText(tag)
    end
    if Controls.TotalFoodSurplus and Controls.TotalFoodSurplus.GetText
        and Controls.TotalFoodSurplus.SetText then
        local ok, txt = pcall(Controls.TotalFoodSurplus.GetText, Controls.TotalFoodSurplus)
        if ok and type(txt) == "string" then
            local nextTxt = A27City01Names.TranslateYieldText(txt)
            if nextTxt ~= txt then Controls.TotalFoodSurplus:SetText(nextTxt) end
        end
    end
end

local baseViewPanelAmenities = ViewPanelAmenities
if baseViewPanelAmenities then
    function ViewPanelAmenities(data)
        baseViewPanelAmenities(data)
        if not A27City01Names or not A27City01Names.IsActive() or not Controls then return end
        if Controls.AmenitiesAdvisorBubble and Controls.AmenitiesAdvisorBubble.SetHide then
            Controls.AmenitiesAdvisorBubble:SetHide(true)
        end
        for _, key in ipairs({
            "AmenitiesConstructedLabel",
            "CitizenGrowthStatus",
            "CitizenGrowthStatus2",
            "HappinessStatus",
        }) do
            A27City01Names.TranslateControlText(Controls[key])
            A27City01Names.TranslateControlTooltip(Controls[key])
        end
    end
end

local baseViewPanelHousing = ViewPanelHousing
if baseViewPanelHousing then
    function ViewPanelHousing(data)
        baseViewPanelHousing(data)
        if not A27City01Names or not A27City01Names.IsActive() or not Controls then return end
        if Controls.HousingAdvisorBubble and Controls.HousingAdvisorBubble.SetHide then
            Controls.HousingAdvisorBubble:SetHide(true)
        end
        for _, key in ipairs({
            "HousingPopulationStatus",
            "HousingTotalLabel",
            "HousingRequiredLabel",
        }) do
            A27City01Names.TranslateControlText(Controls[key])
            A27City01Names.TranslateControlTooltip(Controls[key])
        end
    end
end
