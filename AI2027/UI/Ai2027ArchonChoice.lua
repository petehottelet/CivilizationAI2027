-- Turn-1 presentation modal letting the City 01: Awakening player choose
-- between Sapien Form (Zero One Archon) and Kaiju Form.
local REVEAL_SECONDS = 1.8
local revealElapsed = nil
local submitted = false
local lastPending = false
local popupQueued = false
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
    if popupQueued and UIManager and UIManager.DequeuePopup then
        UIManager:DequeuePopup(ContextPtr)
    end
    popupQueued = false
    if Controls and Controls.Root then Controls.Root:SetHide(true) end
    if ContextPtr and ContextPtr.SetHide then ContextPtr:SetHide(true) end
end

local function ShowChoice()
    if popupQueued then return end
    popupQueued = true
    if Controls and Controls.Root then Controls.Root:SetHide(false) end
    if not UIManager or not ContextPtr or not UIManager.QueuePopup then return end
    local priority = PopupPriority and (PopupPriority.Current or PopupPriority.High)
    if priority then
        pcall(UIManager.QueuePopup, UIManager, ContextPtr, priority)
    else
        pcall(UIManager.QueuePopup, UIManager, ContextPtr)
    end
end

local function UpdateReveal(deltaTime)
    if revealElapsed == nil then return end
    revealElapsed = revealElapsed + deltaTime
    if revealElapsed < REVEAL_SECONDS then return end
    StopReveal()
    if RevealCapital(PendingPlayer()) then ShowChoice() else HideChoice() end
end

local function Refresh(forceRetry)
    local player = PendingPlayer()
    local cap = RevealCapital(player)
    if lastPending and not player and Game:GetProperty("A27_CITY01_HERO_CHOSEN") == 1 then
        focusID = Game:GetProperty("A27_CITY01_HERO_UNIT_ID")
    end
    lastPending = player ~= nil
    if forceRetry then submitted = false end
    if not cap then
        HideChoice()
    elseif not popupQueued and revealElapsed == nil then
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
    if submitted or not popupQueued or not RevealCapital(PendingPlayer()) then return end
    if UI and UI.RequestPlayerOperation and PlayerOperations and Game and Game.GetLocalPlayer then
        submitted = true
        local ok, accepted = pcall(UI.RequestPlayerOperation, Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, {
            OnStart = "A27ChooseCity01Hero",
            Hero = hero,
        })
        if not ok or accepted == false then submitted = false end
    end
end

local function Initialize()
    PopulateStats(Controls.SapienStats, "UNIT_A27_ZERO_ONE_ARCHON")
    PopulateStats(Controls.KaijuStats, "UNIT_A27_MECHAGODZILLA")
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
