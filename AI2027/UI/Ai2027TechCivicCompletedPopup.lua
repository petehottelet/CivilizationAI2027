-- Suppress Turn-1 tech/civic completion popup spam when playing as City 01
-- (Overseer) or in City 01: Awakening mode. Turn 2+ and all other civilizations
-- retain normal popup behavior.
include("TechCivicCompletedPopup")

local function ShouldSuppressCity01Turn1Popup()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local b = Game:GetProperty("A27_BOOTSTRAPPING")
        if b == 1 or b == true then return true end
    end
    if not Game or not Game.GetCurrentGameTurn then return false end
    local startTurn = (GameConfiguration and GameConfiguration.GetStartTurn
        and GameConfiguration.GetStartTurn()) or 1
    if Game.GetCurrentGameTurn() > startTurn then return false end
    if Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        return true
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, v = pcall(GameConfiguration.GetValue, "GAMEMODE_A27_CITY01")
        if ok and (v == true or v == 1 or v == "1") then return true end
    end
    local localID = Game.GetLocalPlayer and Game.GetLocalPlayer()
    local cfg = localID ~= nil and PlayerConfigurations and PlayerConfigurations[localID]
    return cfg ~= nil and cfg.GetCivilizationTypeName
        and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local baseAddCompletedPopup = AddCompletedPopup
function AddCompletedPopup(player, civic, tech, isByUser)
    if ShouldSuppressCity01Turn1Popup() then
        return
    end
    if baseAddCompletedPopup then
        return baseAddCompletedPopup(player, civic, tech, isByUser)
    end
end
