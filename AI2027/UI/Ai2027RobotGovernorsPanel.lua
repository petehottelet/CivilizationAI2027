-- Thin GovernorPanel wrapper for City 01 bespoke Robot Governors.
-- When playing as City 01 (CIVILIZATION_A27_CITY01), show only Robot Governors
-- (GOVERNOR_A27_*) and hide the 7 vanilla human governors (preserving Secret Societies).
-- When playing any other civilization, hide GOVERNOR_A27_* (TraitType also enforces this).

if include then
    include("GovernorPanel")
end
if include then include("Ai2027City01Names") end
if A27City01Names then A27City01Names.BindLabelLocale("^LOC_GOVERNOR_.*_DESCRIPTION$") end

local A27_CITY01_CIV = "CIVILIZATION_A27_CITY01"
local A27_ROBOT_GOV_PREFIX = "GOVERNOR_A27_"

local function A27_IsLocalPlayerCity01()
    if not Game or not Game.GetLocalPlayer or not PlayerConfigurations then
        return false
    end
    local localPlayerID = Game.GetLocalPlayer()
    if localPlayerID == nil or localPlayerID < 0 then
        return false
    end
    local config = PlayerConfigurations[localPlayerID]
    if not config or not config.GetCivilizationTypeName then
        return false
    end
    return config:GetCivilizationTypeName() == A27_CITY01_CIV
end

function A27_ShouldDisplayGovernor(governorDef)
    if not governorDef or not governorDef.GovernorType then
        return false
    end
    -- Older saves can still contain an appointment for an inactive governor.
    if governorDef.TraitType == "TRAIT_A27_GOVERNOR_INACTIVE" then
        return false
    end
    if type(IsCannotAssign) == "function" and IsCannotAssign(governorDef) then
        return true
    end
    local isRobot = string.sub(governorDef.GovernorType, 1, #A27_ROBOT_GOV_PREFIX) == A27_ROBOT_GOV_PREFIX
    if A27_IsLocalPlayerCity01() then
        return isRobot
    end
    return not isRobot
end

-- Firaxis shares this path for candidates and appointed governors.
local addShared = AddGovernorShared
if addShared then
    function AddGovernorShared(definition)
        local instance = addShared(definition)
        LuaEvents.A27GovernorPortrait(ContextPtr, instance.GovernorPortrait, "Card",
            definition.GovernorType)
        return instance
    end
end

local A27_OriginalAddGovernorCandidate = AddGovernorCandidate
if type(A27_OriginalAddGovernorCandidate) == "function" then
    function AddGovernorCandidate(governorDef, canAppoint)
        if not A27_ShouldDisplayGovernor(governorDef) then
            return nil
        end
        return A27_OriginalAddGovernorCandidate(governorDef, canAppoint)
    end
end

local A27_OriginalAddGovernorAppointed = AddGovernorAppointed
if type(A27_OriginalAddGovernorAppointed) == "function" then
    function AddGovernorAppointed(playerGovernors, appointedGovernor, governorDef, canPromoteGovernor)
        if not A27_ShouldDisplayGovernor(governorDef) then
            return nil
        end
        return A27_OriginalAddGovernorAppointed(playerGovernors, appointedGovernor, governorDef, canPromoteGovernor)
    end
end

-- Both expansions put the title in an unnamed grid directly under this panel.
-- Only change that label. Other screens also use LOC_GOVERNORS_TITLE.
local function findPanelTitle()
    local panel = Controls and Controls.GovernorPanelContainer
    if not panel then return end
    local title = Locale.ToUpper(Locale.Lookup("LOC_GOVERNORS_TITLE"))
    for _, group in ipairs(panel:GetChildren()) do
        local children = group.GetChildren and group:GetChildren() or {}
        for _, label in ipairs(children) do
            local text = label.GetText and label:GetText()
            if text and label.SetText and Locale.ToUpper(text) == title then
                return label, text
            end
        end
    end
end

local baseRefresh = Refresh
local panelTitle, originalTitle
if type(baseRefresh) == "function" then
    function Refresh(...)
        local machine = A27_IsLocalPlayerCity01()
        if machine and not panelTitle then
            panelTitle, originalTitle = findPanelTitle()
            if panelTitle then
                panelTitle:SetText(Locale.Lookup("LOC_A27_CITY01_GOVERNORS_TITLE"))
            end
        elseif not machine and panelTitle then
            -- The panel survives hotseat changes.
            panelTitle:SetText(originalTitle)
            panelTitle, originalTitle = nil, nil
        end
        return baseRefresh(...)
    end
    Refresh()
end
