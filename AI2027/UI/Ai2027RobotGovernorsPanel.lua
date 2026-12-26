-- Thin GovernorPanel wrapper for City 01 bespoke Robot Governors.
-- When playing as City 01 (CIVILIZATION_A27_CITY01), show ONLY the 7 Robot Governors
-- (GOVERNOR_A27_*) and hide the 7 vanilla human governors (preserving Secret Societies).
-- When playing any other civilization, hide GOVERNOR_A27_* (TraitType also enforces this).

if include then
    include("GovernorPanel")
end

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
        LuaEvents.A27GovernorPortrait(instance.GovernorPortrait, "Card", definition.GovernorType)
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

if type(Refresh) == "function" then
    Refresh()
end
