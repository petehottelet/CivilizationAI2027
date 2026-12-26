-- Turn-1 presentation modal letting the City 01: Awakening player choose
-- between Sapien Form (Zero One Archon) and Kaiju Form (Mechagodzilla).
local submitted = false

local function IsPending()
    if not Game or not Game.GetProperty then return false end
    local pending = Game:GetProperty("A27_CITY01_HERO_PENDING")
    if pending ~= 1 then return false end
    local localID = Game.GetLocalPlayer and Game.GetLocalPlayer()
    if localID == nil or localID < 0 then return false end
    local player = Players and Players[localID]
    return player and player:IsAlive() and player:IsHuman()
end

local function Refresh()
    local pending = IsPending()
    if not pending then submitted = false end
    if Controls and Controls.Root then
        Controls.Root:SetHide(not pending or submitted)
    end
end

local function SelectHero(hero)
    if submitted then return end
    submitted = true
    if Controls and Controls.Root then
        Controls.Root:SetHide(true)
    end
    if UI and UI.RequestPlayerOperation and PlayerOperations and Game and Game.GetLocalPlayer then
        UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, {
            OnStart = "A27ChooseCity01Hero",
            Hero = hero,
        })
    end
end

local function Initialize()
    if Controls.ChooseSapienButton then
        Controls.ChooseSapienButton:RegisterCallback(Mouse.eLClick, function()
            SelectHero("ARCHON")
        end)
    end
    if Controls.ChooseKaijuButton then
        Controls.ChooseKaijuButton:RegisterCallback(Mouse.eLClick, function()
            SelectHero("MECHAGODZILLA")
        end)
    end
    if Events then
        if Events.LoadGameViewStateDone then Events.LoadGameViewStateDone.Add(Refresh) end
        if Events.LoadScreenClose then Events.LoadScreenClose.Add(Refresh) end
        if Events.LocalPlayerTurnBegin then Events.LocalPlayerTurnBegin.Add(Refresh) end
        if Events.TurnBegin then Events.TurnBegin.Add(Refresh) end
        if Events.GameCoreEventPublishComplete then
            Events.GameCoreEventPublishComplete.Add(Refresh)
        end
    end
    if GameEvents and GameEvents.OnGameTurnStarted then
        GameEvents.OnGameTurnStarted.Add(Refresh)
    end
    Refresh()
end

Initialize()
