-- Suppress Turn-1 era-transition banner spam during City 01 / Overseer
-- bootstrap while preserving normal Turn 2+ era announcements.
include("EraCompletePopup")

local function ShouldSuppressCity01Turn1Era()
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

local baseCheckEra = OnCheckGameEraChanged
if baseCheckEra then
    function OnCheckGameEraChanged(...)
        if ShouldSuppressCity01Turn1Era() then return end
        return baseCheckEra(...)
    end
end

local baseEraComplete = OnEraComplete
if baseEraComplete then
    function OnEraComplete(...)
        if ShouldSuppressCity01Turn1Era() then return end
        return baseEraComplete(...)
    end
end
