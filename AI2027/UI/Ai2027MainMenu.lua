-- Adds a direct "City 01: Awakening" launch option to the Civ VI Main Menu,
-- preconfiguring Gathering Storm, City 01: Awakening mode, and Overseer (City 01).
include("MainMenu")

local baseBuildMenu = BuildMenu
local baseOnStateTransition = OnStateTransition
local launchCity01 = false

function OnPlayCity01Awakening()
    if _ClickedPlayNow then return end
    _ClickedPlayNow = true
    launchCity01 = true
    LuaEvents.Raise_State_Transition("MainMenu")
end

function BuildMenu(menuOptions)
    local augmented = {}
    if type(menuOptions) == "table" then
        for i, entry in ipairs(menuOptions) do
            augmented[i] = entry
        end
    end
    local insertAt = math.min(2, #augmented + 1)
    table.insert(augmented, insertAt, {
        label = "LOC_A27_MAIN_MENU_CITY01",
        callback = OnPlayCity01Awakening,
        tooltip = "LOC_A27_MAIN_MENU_CITY01_TT",
    })
    return baseBuildMenu(augmented)
end

local function ApplyCity01Player()
    local p0 = PlayerConfigurations and PlayerConfigurations[0]
    if p0 then
        if p0.SetLeaderTypeName then p0:SetLeaderTypeName("LEADER_A27_CITY01") end
        if p0.SetCivilizationTypeName then p0:SetCivilizationTypeName("CIVILIZATION_A27_CITY01") end
    end
end

function OnStateTransition(who)
    if who == "MainMenu" and launchCity01 then
        launchCity01 = false
        _ClickedPlayNow = nil
        GameConfiguration.SetToDefaults()
        GameConfiguration.SetValue("RULESET", "RULESET_EXPANSION_2")
        GameConfiguration.SetValue("GAMEMODE_A27_CITY01", 1)
        GameConfiguration.SetValue("A27_CITY01_HERO_PROMPT", 1)
        GameConfiguration.SetValue("A27_RACE_PRESET", 1)
        GameConfiguration.SetValue("GAME_TURN_LIMIT", "TURNLIMIT_NONE")
        GameConfiguration.SetValue("VICTORY_SCORE", 0)
        if Events and Events.SetGameEntryMethod then
            Events.SetGameEntryMethod("City 01: Awakening")
        end
        BuildHeadlessGameSetup()
        RebuildPlayerParameters(true)
        ApplyCity01Player()
        GameSetup_RefreshParameters()
        ApplyCity01Player()
        ReleasePlayerParameters()
        HideGameSetup()
        Network.HostGame(ServerType.SERVER_TYPE_NONE)
        return
    end
    return baseOnStateTransition(who)
end

if LuaEvents and LuaEvents.StateTransition_SignalRaised then
    LuaEvents.StateTransition_SignalRaised.Remove(baseOnStateTransition)
    LuaEvents.StateTransition_SignalRaised.Add(OnStateTransition)
end
