-- TutorialUIRoot loads TutorialLoader_* before defining IsAppropriate, then
-- initializes each loader once its eligibility and queue functions exist.
include("Ai2027City01Seat")

local loader = {}
table.insert(g_TutorialLoaders, loader)

function loader:CreateTutorialItems()
    -- This loader filters existing tutorials only.
end

local function Enabled(key)
    local value = GameConfiguration.GetValue(key)
    return value == true or value == 1 or value == "1"
end

local function IsScenarioPlayer()
    if A27City01Seat.IsLocalPlayer() then return true end
    -- Both shortcuts use single-player slot zero. The setup flags are
    -- available before the starting empires finish generating.
    if not Game.GetLocalPlayer or Game.GetLocalPlayer() ~= 0
        or not GameConfiguration or not GameConfiguration.GetValue then return false end
    if GameConfiguration.IsAnyMultiplayer and GameConfiguration.IsAnyMultiplayer() then
        return false
    end
    return Enabled("A27_ROME_START") or Enabled("GAMEMODE_A27_CITY01")
end

function loader:Initialize()
    local baseIsAppropriate = IsAppropriate
    function IsAppropriate(item)
        -- Veto before ActivateItem or AddItemToQueue. Hiding AdvisorPopup
        -- after activation would leave the tutorial waiting for a response.
        if A27City01Seat.IsFirstGameTurn() and IsScenarioPlayer() then
            return false
        end
        return baseIsAppropriate(item)
    end
end
