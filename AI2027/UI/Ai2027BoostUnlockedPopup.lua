-- Suppress Eureka / Inspiration boost popup spam in City 01: Awakening
-- and during Turn 1-2 City 01 bootstrap in Custom Games, while leaving
-- all human civilizations and standard games untouched.
include("BoostUnlockedPopup")
include("Ai2027City01Names")

local function translateBoost(show)
    if not show then return nil end
    return function(...)
        local result = show(...)
        if A27City01Names and A27City01Names.IsLocalPlayerCity01() then
            A27City01Names.TranslateControlText(Controls.BoostCauseString)
        end
        return result
    end
end
ShowTechBoost = translateBoost(ShowTechBoost)
ShowCivicBoost = translateBoost(ShowCivicBoost)

local function IsAwakeningActive()
    if Game and Game.GetProperty and Game:GetProperty("A27_CITY01_MODE_ACTIVE") == 1 then
        return true
    end
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, v = pcall(GameConfiguration.GetValue, "GAMEMODE_A27_CITY01")
        if ok and (v == true or v == 1 or v == "1") then return true end
    end
    return false
end

local function IsLocalCity01()
    local localID = Game and Game.GetLocalPlayer and Game.GetLocalPlayer()
    local cfg = localID ~= nil and PlayerConfigurations and PlayerConfigurations[localID]
    return cfg ~= nil and cfg.GetCivilizationTypeName
        and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local function ShouldSuppressCity01BoostPopup()
    if ExposedMembers and ExposedMembers.A27_BOOTSTRAPPING then return true end
    if Game and Game.GetProperty then
        local b = Game:GetProperty("A27_BOOTSTRAPPING")
        if b == 1 or b == true then return true end
    end
    if IsAwakeningActive() then
        return true
    end
    if IsLocalCity01() and Game and Game.GetCurrentGameTurn then
        local startTurn = (GameConfiguration and GameConfiguration.GetStartTurn
            and GameConfiguration.GetStartTurn()) or 1
        if Game.GetCurrentGameTurn() <= startTurn + 1 then
            return true
        end
    end
    return false
end

local baseDoTechBoost = DoTechBoost
function DoTechBoost(ePlayer, techIndex, iTechProgress, eSource)
    if ShouldSuppressCity01BoostPopup() then return end
    if baseDoTechBoost then
        return baseDoTechBoost(ePlayer, techIndex, iTechProgress, eSource)
    end
end

local baseDoCivicBoost = DoCivicBoost
function DoCivicBoost(ePlayer, civicIndex, iCivicProgress, eSource)
    if ShouldSuppressCity01BoostPopup() then return end
    if baseDoCivicBoost then
        return baseDoCivicBoost(ePlayer, civicIndex, iCivicProgress, eSource)
    end
end

local baseShowNextQueuedPopup = ShowNextQueuedPopup
function ShowNextQueuedPopup()
    if ShouldSuppressCity01BoostPopup() then return end
    if baseShowNextQueuedPopup then
        return baseShowNextQueuedPopup()
    end
end
