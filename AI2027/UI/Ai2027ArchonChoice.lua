-- Turn-1 presentation modal letting the City 01: Awakening player choose
-- between Sapien Form (Zero One Archon) and Kaiju Form.
local REVEAL_SECONDS = 1.8
local revealElapsed = nil
local submitted = false
local lastPending = false
local loadScreenClosed = false
local focusID = nil

-- Keep the two ribbons in the same order and use the active ruleset's values.
local stats = {
    {"MELEE", "Combat"}, {"RANGED", "RangedCombat"}, {"BOMBARD", "Bombard"},
    {"RANGE", "Range"}, {"MOVE", "BaseMoves"}, {"AIR", "AntiAirCombat"},
}

local function PopulateStats(parent, unitType)
    if not parent then return end
    local unit = GameInfo.Units[unitType]
    if not unit then return end
    for i, stat in ipairs(stats) do
        local cell = {}
        ContextPtr:BuildInstanceForControl("ArchonStat", cell, parent)
        cell.Top:SetOffsetX((i - 1) * cell.Top:GetSizeX())
        local key = "LOC_A27_CITY01_STAT_" .. stat[1]
        cell.Value:LocalizeAndSetText(key, unit[stat[2]])
        cell.Caption:LocalizeAndSetText(key .. "_LABEL")
    end
end

local function PendingPlayer()
    if not Game or not Game.GetProperty then return end
    if Game:GetProperty("A27_CITY01_HERO_PENDING") ~= 1 then return end
    local localID = Game.GetLocalPlayer and Game.GetLocalPlayer()
    if localID == nil or localID < 0 then return end
    local player = Players and Players[localID]
    if player and player:IsAlive() and player:IsHuman() then return player end
end

local function RevealCapital(player)
    local cities = loadScreenClosed and player and player:GetCities()
    return cities and cities:GetCapitalCity()
end

local function FocusChosenHero()
    if not focusID or not UI or not UI.SelectUnit or not UI.LookAtPlot then return end
    local player = Players[Game.GetLocalPlayer()]
    local unit = player and player:GetUnits():FindID(focusID)
    if not unit then return end -- unit replication can trail the property change
    focusID = nil
    UI.SelectUnit(unit)
    UI.LookAtPlot(unit:GetX(), unit:GetY())
end

local function StopReveal()
    if revealElapsed == nil then return end
    revealElapsed = nil
    if ContextPtr and ContextPtr.ClearUpdate then ContextPtr:ClearUpdate() end
end

local function HideChoice()
    StopReveal()
    submitted = false
    Controls.Root:SetHide(true)
    if UIManager:IsInPopupQueue(ContextPtr) then
        UIManager:DequeuePopup(ContextPtr)
    end
    ContextPtr:SetHide(true)
end

local function UpdateReveal(deltaTime)
    if revealElapsed == nil then return end
    revealElapsed = revealElapsed + deltaTime
    if revealElapsed < REVEAL_SECONDS then return end
    if UIManager:IsPopupQueueDisabled() then return end
    if not RevealCapital(PendingPlayer()) then return HideChoice() end

    -- End the camera-only update before handing visibility over to the queue.
    -- Current would inherit the pause menu's priority if it opened mid-reveal.
    StopReveal()
    ContextPtr:SetHide(true)
    UIManager:QueuePopup(ContextPtr, PopupPriority.High)
end

local function Refresh(forceRetry)
    local player = PendingPlayer()
    if not player and not lastPending and not focusID then return end
    local cap = RevealCapital(player)
    if lastPending and not player and Game:GetProperty("A27_CITY01_HERO_CHOSEN") == 1 then
        focusID = Game:GetProperty("A27_CITY01_HERO_UNIT_ID")
    end
    lastPending = player ~= nil
    if forceRetry then submitted = false end
    if not cap then
        HideChoice()
    elseif revealElapsed == nil and not UIManager:IsInPopupQueue(ContextPtr) then
        revealElapsed = 0
        -- Let the context tick while the modal itself stays hidden.
        if ContextPtr and ContextPtr.SetHide then ContextPtr:SetHide(false) end
        if UI and UI.LookAtPlot then UI.LookAtPlot(cap:GetX(), cap:GetY()) end
        if ContextPtr and ContextPtr.SetUpdate then
            ContextPtr:SetUpdate(UpdateReveal)
        else
            UpdateReveal(REVEAL_SECONDS)
        end
    end
    FocusChosenHero()
end

local function SelectHero(hero)
    if submitted or Controls.Root:IsHidden() or not UIManager:IsInPopupQueue(ContextPtr)
        or not RevealCapital(PendingPlayer()) then return end
    if UI and UI.RequestPlayerOperation and PlayerOperations and Game and Game.GetLocalPlayer then
        submitted = true
        local ok, accepted = pcall(UI.RequestPlayerOperation, Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, {
            OnStart = "A27ChooseCity01Hero",
            Hero = hero,
        })
        if not ok or accepted == false then submitted = false end
    end
end

-- This scenario context stays loaded after the hero choice closes. Use the
-- live playback preferences only. Never commit these overrides to Options.
local quickSettings = {
    QuickMovement = "A27_CITY01_QUICK_MOVEMENT",
    QuickCombat = "A27_CITY01_QUICK_COMBAT",
}
local previous = {}

local function Enabled(value)
    return value == true or value == 1 or value == "1"
end

local function SavedOption(key)
    if Options and Options.GetUserOption then return Options.GetUserOption("Gameplay", key) end
end

local function BeginComputerTurns()
    if next(previous) or not GameConfiguration or not GameConfiguration.GetValue
        or not GameConfiguration.IsAnyMultiplayer or GameConfiguration.IsAnyMultiplayer()
        or (GameConfiguration.IsHotseat and GameConfiguration.IsHotseat())
        or (GameConfiguration.IsWorldBuilderEditor and GameConfiguration.IsWorldBuilderEditor())
        or not Enabled(GameConfiguration.GetValue("GAMEMODE_A27_CITY01")) then return end

    local id = Game.GetLocalPlayer()
    local player = id and id >= 0 and Players[id]
    if not player or not player:IsAlive() or not player:IsHuman() then return end

    for key, flag in pairs(quickSettings) do
        if Enabled(GameConfiguration.GetValue(flag)) and not UserConfiguration.IsValueLocked(key) then
            local current = UserConfiguration.GetValue(key)
            if current == 0 or current == false then
                previous[key] = {value = current, option = SavedOption(key)}
                UserConfiguration.SetValue(key, 1)
            end
        end
    end
end

local function RestorePlayback()
    for key, old in pairs(previous) do
        previous[key] = nil
        -- Respect a change made in Game Options while the computer was playing.
        if not UserConfiguration.IsValueLocked(key) and Enabled(UserConfiguration.GetValue(key))
            and SavedOption(key) == old.option then
            UserConfiguration.SetValue(key, old.value)
        end
    end
end

local playbackHooks = {}
local function RegisterPlayback()
    if not UserConfiguration or not UserConfiguration.GetValue or not UserConfiguration.SetValue
        or not UserConfiguration.IsValueLocked or not Events.LocalPlayerTurnBegin
        or not Events.LocalPlayerTurnEnd or not ContextPtr.SetShutdown then return end
    playbackHooks = {
        {Events.LocalPlayerTurnEnd, BeginComputerTurns},
        {Events.LocalPlayerTurnBegin, RestorePlayback},
        {Events.LocalPlayerTurnUnready, RestorePlayback},
        {Events.LocalPlayerChanged, RestorePlayback},
        {Events.ExitToMainMenu, RestorePlayback},
    }
    for _, hook in ipairs(playbackHooks) do
        if hook[1] then hook[1].Add(hook[2]) end
    end
end

local function Initialize()
    PopulateStats(Controls.SapienStats, "UNIT_A27_ZERO_ONE_ARCHON")
    PopulateStats(Controls.KaijuStats, "UNIT_A27_MECHAGODZILLA")
    -- The root owns the mouse only while the queue actually shows the choice.
    -- Firaxis hides this context when the menu or one of its children takes over.
    if ContextPtr.SetShowHandler then
        ContextPtr:SetShowHandler(function()
            if revealElapsed ~= nil then return end
            if not RevealCapital(PendingPlayer()) then return HideChoice() end
            Controls.Root:SetHide(false)
        end)
        ContextPtr:SetHideHandler(function() Controls.Root:SetHide(true) end)
    end
    if Controls and Controls.ChooseSapienButton then
        Controls.ChooseSapienButton:RegisterCallback(Mouse.eLClick, function()
            SelectHero("ARCHON")
        end)
    end
    if Controls and Controls.ChooseKaijuButton then
        Controls.ChooseKaijuButton:RegisterCallback(Mouse.eLClick, function()
            SelectHero("MECHAGODZILLA")
        end)
    end
    if Events then
        RegisterPlayback()
        if Events.LoadGameViewStateDone then Events.LoadGameViewStateDone.Add(function() Refresh(true) end) end
        if Events.LoadScreenClose then
            Events.LoadScreenClose.Add(function()
                loadScreenClosed = true
                Refresh(true)
            end)
        end
        if Events.LocalPlayerTurnBegin then Events.LocalPlayerTurnBegin.Add(function() Refresh(true) end) end
        if Events.CityAddedToMap then Events.CityAddedToMap.Add(function() Refresh(false) end) end
        if Events.CityInitialized then Events.CityInitialized.Add(function() Refresh(false) end) end
        if Events.TurnBegin then Events.TurnBegin.Add(function() Refresh(true) end) end
        if Events.GamePropertyChanged then Events.GamePropertyChanged.Add(function() Refresh(false) end) end
        if Events.GameCoreEventPublishComplete then
            Events.GameCoreEventPublishComplete.Add(function() Refresh(true) end)
        end
    end
    if GameEvents and GameEvents.OnGameTurnStarted then
        GameEvents.OnGameTurnStarted.Add(function() Refresh(true) end)
    end
    if ContextPtr and ContextPtr.SetInitHandler then
        ContextPtr:SetInitHandler(function() Refresh(true) end)
    end
    if ContextPtr and ContextPtr.SetShutdown then
        ContextPtr:SetShutdown(function()
            for _, hook in ipairs(playbackHooks) do
                if hook[1] then hook[1].Remove(hook[2]) end
            end
            RestorePlayback()
            loadScreenClosed = false
            lastPending = false
            focusID = nil
            HideChoice()
        end)
    end
    -- Keep hidden until LoadScreenClose fires so the modal never appears over
    -- the pre-game black backdrop or blocks BEGIN GAME.
    Refresh(true)
end

Initialize()
