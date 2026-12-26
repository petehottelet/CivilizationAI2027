-- City 01-only CityPanelOverview wrapper chaining Expansion 2.
-- Translates district & building breakdown names and Food surplus/deficit
-- labels & icons to Machine Commonwealth Raw Materials strictly for City 01.
include("CityPanelOverview_Expansion2")
include("Ai2027City01Names")

local baseViewPanelBreakdown = ViewPanelBreakdown
function ViewPanelBreakdown(data)
    if not data or not A27City01Names or not A27City01Names.IsActive()
        or type(data.BuildingsAndDistricts) ~= "table" then
        return baseViewPanelBreakdown(data)
    end
    local mapped = {}
    for i, district in ipairs(data.BuildingsAndDistricts) do
        local dCopy = {}
        for k, v in pairs(district) do dCopy[k] = v end
        if type(dCopy.Name) == "string" then
            dCopy.Name = A27City01Names.TranslateName(dCopy.Name)
        end
        if type(dCopy.YieldBonus) == "string" then
            dCopy.YieldBonus = A27City01Names.TranslateText(dCopy.YieldBonus)
        end
        if type(district.Buildings) == "table" then
            local bList = {}
            for j, b in ipairs(district.Buildings) do
                local bCopy = {}
                for k, v in pairs(b) do bCopy[k] = v end
                if type(bCopy.Name) == "string" then
                    bCopy.Name = A27City01Names.TranslateName(bCopy.Name)
                end
                if type(bCopy.Yields) == "table" then
                    local yList = {}
                    for m, y in ipairs(bCopy.Yields) do
                        local yCopy = {}
                        for k, v in pairs(y) do yCopy[k] = v end
                        if type(yCopy.YieldName) == "string" then
                            yCopy.YieldName = A27City01Names.TranslateYieldText(yCopy.YieldName)
                        end
                        yList[m] = yCopy
                    end
                    bCopy.Yields = yList
                end
                bList[j] = bCopy
            end
            dCopy.Buildings = bList
        end
        mapped[i] = dCopy
    end
    local copy = {}
    for k, v in pairs(data) do copy[k] = v end
    copy.BuildingsAndDistricts = mapped
    return baseViewPanelBreakdown(copy)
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
