-- City 01-only CityPanelOverview wrapper chaining Expansion 2.
-- Translates district & building breakdown names and Food surplus/deficit
-- labels & icons to Machine Commonwealth Raw Materials strictly for City 01.
include("CityPanelOverview_Expansion2")
include("Ai2027City01Names")
A27City01Names.BindUnitPortraits()
include("Ai2027AdvisorPortrait")

-- The overview slides offscreen without hiding its child contexts.
if A27AdvisorPortrait then A27AdvisorPortrait.Bind() end
local baseClose, baseView = Close, View
if baseClose and baseView then
    function Close(...)
        A27AdvisorPortrait.Suspend(true)
        LuaEvents.A27AdvisorCityClosed(true)
        return baseClose(...)
    end
    function View(...)
        A27AdvisorPortrait.Suspend(false)
        LuaEvents.A27AdvisorCityClosed(false)
        return baseView(...)
    end
end

local selectHealth = OnSelectHealthTab
if selectHealth then
    function OnSelectHealthTab(...)
        selectHealth(...)
        A27AdvisorPortrait.Refresh()
    end
end

local labels = A27City01Names.StaticLabels()
local localCity = false
A27City01Names.BindLabelLocale("^LOC_HUD_CITY_", function() return localCity end)
local function selectCity(data)
    localCity = data and A27City01Names.IsLocalOwner(data.Owner) or false
    -- Most overview headings have no control ID and are set only once by XML.
    labels(localCity, {}, {"HealthButton"},
        {"PanelCitizensGrowth", "PanelHousing", "PanelAmenities", "PanelQueue", "PanelReligion"})
end

-- The native breakdown builds hover text from GameInfo, independently of
-- the row's display name. These helpers belong to this UI context only.
local function localTooltip(original, isProject)
    return function(...)
        if not localCity or not A27City01Names.IsLocalPlayerCity01() then return original(...) end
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
        selectCity(data)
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
    selectCity(data)
    return baseViewPanelBreakdown(A27City01Names.CityView(data))
end

local baseViewPanelCitizensGrowth = ViewPanelCitizensGrowth
function ViewPanelCitizensGrowth(data)
    selectCity(data)
    baseViewPanelCitizensGrowth(data)
    if not localCity or not Controls then return end
    if Controls.FoodSurplusDeficitLabel and Controls.FoodSurplusDeficitLabel.LocalizeAndSetText then
        local tag = (data.FoodSurplus or 0) >= 0 and "LOC_A27_C01_TOTAL_RAW_SURPLUS"
            or "LOC_A27_C01_TOTAL_RAW_DEFICIT"
        Controls.FoodSurplusDeficitLabel:LocalizeAndSetText(tag)
    end
    A27City01Names.TranslateControlText(Controls.TotalFoodSurplus)
    A27City01Names.TranslateControlText(Controls.TurnsUntilBornLost)
end

local baseViewPanelAmenities = ViewPanelAmenities
local function updateAdvisor(bubble)
    if not bubble then return end
    if localCity and bubble.SetHide then bubble:SetHide(true) end
    A27AdvisorPortrait.Apply(A27AdvisorPortrait.FirstChild(bubble), 64, bubble)
end

if baseViewPanelAmenities then
    function ViewPanelAmenities(data)
        selectCity(data)
        baseViewPanelAmenities(data)
        updateAdvisor(Controls and Controls.AmenitiesAdvisorBubble)
        if not localCity or not Controls then return end
        for _, key in ipairs({
            "AmenitiesConstructedLabel",
            "Mood",
            "CitizenGrowth",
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
        selectCity(data)
        baseViewPanelHousing(data)
        updateAdvisor(Controls and Controls.HousingAdvisorBubble)
        if not localCity or not Controls then return end
        for _, key in ipairs({
            "HousingPopulationStatus",
            "HousingTotalNumLabel",
            "CitizensName",
            "HousingTotalLabel",
            "HousingRequiredLabel",
        }) do
            A27City01Names.TranslateControlText(Controls[key])
            A27City01Names.TranslateControlTooltip(Controls[key])
        end
    end
end
