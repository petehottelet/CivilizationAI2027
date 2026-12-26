-- Spend Rome's five starting titles through the normal single-player operations.
-- Appointment and assignment are separate asynchronous actions in Gathering Storm.
local roster = {
    "GOVERNOR_THE_EDUCATOR", "GOVERNOR_THE_RESOURCE_MANAGER", "GOVERNOR_THE_MERCHANT",
    "GOVERNOR_THE_BUILDER", "GOVERNOR_THE_DEFENDER",
}
local running, finished = false, false
local pending = {}

local function Advance()
    if not running or finished then return end
    local opening = Game:GetProperty("A27_ROME_OPENING")
    if not opening or opening.status ~= "READY" or Game.GetLocalPlayer() ~= 0 then return end
    if opening.turn ~= Game.GetCurrentGameTurn() then finished = true; return end
    local player = Players[0]
    if not player or not player:IsHuman() or not player:IsTurnActive() then return end
    local governors, cities = player:GetGovernors(), player:GetCities()
    if not governors or not cities then return end

    for rank, name in ipairs(roster) do
        local city = cities:FindID(opening.cities[rank])
        local def = GameInfo.Governors[name]
        if not city or not def then return end
        local governor = governors:GetGovernor(def.Hash)
        if not city:GetAssignedGovernor() and not (governor and governor:GetAssignedCity()) then
            local operation = governor and PlayerOperations.ASSIGN_GOVERNOR or PlayerOperations.APPOINT_GOVERNOR
            if pending[rank] == operation then return end
            local params = {[PlayerOperations.PARAM_GOVERNOR_TYPE] = def.Index}
            if governor then
                params[PlayerOperations.PARAM_PLAYER_ONE] = 0
                params[PlayerOperations.PARAM_CITY_DEST] = city:GetID()
            elseif governors:GetGovernorPointsSpent() >= governors:GetGovernorPoints() then
                return
            end
            pending[rank] = operation
            -- A rejected request has no matching event. Retry it when the game
            -- next publishes state, without repeating an accepted request.
            if UI.RequestPlayerOperation(0, operation, params) == false then pending[rank] = nil end
            return
        end
    end
    -- All five native assignments may complete while the opening is loading.
    -- Keep listening until the Modern titles and treasury changes have BOTH
    -- reached the game state, in either order. Never use assignment as a clock.
    if opening.pendingUpkeep ~= 1 then finished = true; return end
    if pending.upkeep or governors:GetGovernorPoints() < #roster + 3 then return end
    local gold = player:GetTreasury():GetGoldBalance()
    if gold == 5000 then return end
    pending.upkeep = true
    if UI.RequestPlayerOperation(0, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "A27SettleRomeOpening", Turn = opening.turn,
    }) == false then pending.upkeep = nil end
end

local function Begin()
    running = true
    Advance()
end

Events.LoadScreenClose.Add(Begin)
Events.LocalPlayerTurnBegin.Add(Begin)
Events.GameCoreEventPublishComplete.Add(Advance)
