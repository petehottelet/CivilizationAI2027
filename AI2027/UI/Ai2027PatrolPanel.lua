-- Opt-in local-player automation. Requests obey the engine's pathfinding,
-- movement points, combat rules and diplomatic restrictions.
include("Ai2027Patrol")
include("Ai2027PatrolPlanner")
local P, Planner = A27Patrol, A27PatrolPlanner
A27PatrolUI = {turn = -1, elapsed = 0, attempts = {}, visited = {}, blocked = {}, collapsed = false}
local R = A27PatrolUI

local function PlayClick()
    if UI and UI.PlaySound then pcall(UI.PlaySound, "Play_UI_Click") end
end

local function ApplyCollapse()
    if Controls.PatrolBody and Controls.PatrolBody.SetHide then
        Controls.PatrolBody:SetHide(R.collapsed)
    end
    if Controls.PatrolPanel and Controls.PatrolPanel.SetSizeY then
        Controls.PatrolPanel:SetSizeY(R.collapsed and 44 or 132)
    end
end

local function Selected()
    return UI.GetHeadSelectedUnit and UI.GetHeadSelectedUnit() or nil
end

local function Visible(playerID, plot)
    local visibility = PlayersVisibility[playerID]
    return visibility and plot and visibility:IsVisible(plot:GetX(), plot:GetY())
end

local function EnemyAt(player, plot)
    if not Visible(player:GetID(), plot) then return nil end
    local best, strength = nil, -1
    for _, enemy in ipairs(Units.GetUnitsInPlot(plot) or {}) do
        local owner = enemy:GetOwner()
        if owner ~= player:GetID() and player:GetDiplomacy():IsAtWarWith(owner) then
            local combat = enemy:GetCombat() or 0
            if combat > strength then best, strength = enemy, combat end
        end
    end
    return best
end

local function Params(plot, attack)
    local parameters = {[UnitOperationTypes.PARAM_X] = plot:GetX(),
                        [UnitOperationTypes.PARAM_Y] = plot:GetY()}
    if attack then
        parameters[UnitOperationTypes.PARAM_MODIFIERS] = UnitOperationMoveModifiers.ATTACK
    end
    return parameters
end

local function Candidates(player, unit, order)
    local result, id = {}, unit:GetID()
    for direction = 0, 5 do
        local plot = Map.GetAdjacentPlot(unit:GetX(), unit:GetY(), direction)
        if plot and Visible(player:GetID(), plot) and not plot:IsWater()
            and not plot:IsImpassable() then
            local enemy = EnemyAt(player, plot)
            local owner = plot:GetOwner()
            local attack = enemy ~= nil
            local parameters = Params(plot, attack)
            local legal = UnitManager.CanStartOperation(unit, UnitOperationTypes.MOVE_TO,
                                                        nil, parameters)
            if legal then
                local safe = true
                for side = 0, 5 do
                    local adjacent = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), side)
                    local threat = adjacent and EnemyAt(player, adjacent)
                    if threat and threat:GetCombat() > unit:GetCombat() + 3 then safe = false end
                end
                result[#result + 1] = {
                    index = plot:GetIndex(), direction = direction, parameters = parameters,
                    visible = true, attack = attack, enemy = attack, atWar = attack,
                    city = plot:IsCity(), cityEnemy = plot:IsCity() and owner ~= player:GetID(),
                    friendlyLand = owner == player:GetID() or owner == -1,
                    safe = safe, visited = R.visited[id] and R.visited[id][plot:GetIndex()],
                    anchorDistance = Map.GetPlotDistance(plot:GetX(), plot:GetY(), order.x, order.y),
                    margin = enemy and (unit:GetCombat() - unit:GetDamage() * .1
                             - enemy:GetCombat() + enemy:GetDamage() * .1) or 0,
                }
            end
        end
    end
    return result
end

function R.Refresh()
    if ContextPtr and ContextPtr.SetHide then ContextPtr:SetHide(false) end
    local unit = Selected()
    local playerID = Game.GetLocalPlayer()
    local shown = unit and unit:GetOwner() == playerID and P.IsUnit(unit)
    Controls.PatrolPanel:SetHide(not shown)
    if not shown then return end
    local enabled = P.Read(unit) ~= nil
    local pending = R.starting ~= nil and R.starting.id == unit:GetID()
    Controls.PatrolToggle:SetText(Locale.Lookup(enabled and "LOC_A27_PATROL_STOP"
                                                or "LOC_A27_PATROL_START"))
    Controls.PatrolStatus:SetText(Locale.Lookup(R.failed and "LOC_A27_PATROL_FAILED"
        or pending and "LOC_A27_PATROL_PENDING"
        or enabled and "LOC_A27_PATROL_SELECTED" or "LOC_A27_PATROL_MANUAL"))
    Controls.PatrolToggle:SetToolTipString(Locale.Lookup("LOC_A27_PATROL_TOOLTIP"))
    local player = Players[playerID]
    Controls.PatrolToggle:SetDisabled(not player or not player:IsTurnActive()
                                      or pending or R.failed and not enabled)
    ApplyCollapse()
end

function R.Toggle()
    local unit = Selected()
    local playerID = Game.GetLocalPlayer()
    local player = Players[playerID]
    if not unit or unit:GetOwner() ~= playerID or not P.IsUnit(unit)
        or not player or not player:IsTurnActive() then return end
    PlayClick()
    local enabled = P.Read(unit) ~= nil
    -- Suppress another queued order immediately while the gameplay message travels.
    R.blocked[unit:GetID()] = true
    UI.RequestPlayerOperation(playerID, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "A27_UnitPatrol", UnitID = unit:GetID(), Enabled = enabled and 0 or 1,
    })
    R.starting = not enabled and {id = unit:GetID(), playerID = playerID,
                                  started = R.elapsed} or nil
    R.Refresh()
end

local function RunUnit(player, unit)
    local id, order = unit:GetID(), P.Read(unit)
    if not order or R.blocked[id] or (R.attempts[id] or 0) >= 12
        or unit:GetMovesRemaining() <= 0 or unit:IsEmbarked() then return false end
    local selected = Selected()
    if selected and selected:GetOwner() == unit:GetOwner() and selected:GetID() == id then
        return false
    end
    local current = Map.GetPlot(unit:GetX(), unit:GetY())
    R.visited[id] = R.visited[id] or {}
    R.visited[id][current:GetIndex()] = true
    local distance = Map.GetPlotDistance(unit:GetX(), unit:GetY(), order.x, order.y)
    local choice = Planner.Choose({id = id, damage = unit:GetDamage()},
                                  Candidates(player, unit, order), distance, R.turn)
    if not choice then
        R.blocked[id] = true
        if UnitOperationTypes.FORTIFY and UnitManager.CanStartOperation(
            unit, UnitOperationTypes.FORTIFY, nil, {}) then
            UnitManager.RequestOperation(unit, UnitOperationTypes.FORTIFY, {})
            return true
        end
        if UnitOperationTypes.SKIP_TURN and UnitManager.CanStartOperation(
            unit, UnitOperationTypes.SKIP_TURN, nil, {}) then
            UnitManager.RequestOperation(unit, UnitOperationTypes.SKIP_TURN, {})
            return true
        end
        return false
    end
    -- Recheck the operation at the point of dispatch; the board may have changed
    -- while another unit or combat animation was completing.
    if not UnitManager.CanStartOperation(unit, UnitOperationTypes.MOVE_TO, nil,
                                         choice.parameters) then
        R.blocked[id] = true
        return false
    end
    R.attempts[id] = (R.attempts[id] or 0) + 1
    R.pending = {id = id, x = unit:GetX(), y = unit:GetY(),
                 moves = unit:GetMovesRemaining(), started = R.elapsed}
    UnitManager.RequestOperation(unit, UnitOperationTypes.MOVE_TO, choice.parameters)
    return true
end

function R.Run(delta)
    R.elapsed = R.elapsed + (delta or 0)
    local playerID = Game.GetLocalPlayer()
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsHuman()
        or not player:IsTurnActive() then R.pending = nil; return end
    local turn = Game.GetCurrentGameTurn()
    if R.turn ~= turn or R.playerID ~= playerID then
        R.turn, R.playerID = turn, playerID
        R.attempts, R.visited, R.blocked, R.pending = {}, {}, {}, nil
    end
    if R.starting then
        local starting = R.starting
        local unit = starting.playerID == playerID and player:GetUnits():FindID(starting.id)
        if unit and P.Read(unit) then
            R.blocked[starting.id] = nil
            if UI.DeselectUnit then UI.DeselectUnit(unit) end
            R.starting = nil
            R.Refresh()
        elseif not unit or R.elapsed - starting.started >= 5 then R.starting = nil end
    end
    if UI.IsGameCoreBusy and UI.IsGameCoreBusy() then return end
    if R.pending then
        local pending = R.pending
        local unit = player:GetUnits():FindID(pending.id)
        if not unit or not P.Read(unit) then R.pending = nil
        elseif unit:GetX() ~= pending.x or unit:GetY() ~= pending.y
            or unit:GetMovesRemaining() < pending.moves then R.pending = nil
        elseif R.elapsed - pending.started >= 5 then
            R.blocked[pending.id], R.pending = true, nil
        else return end
    end
    local units = {}
    for _, unit in player:GetUnits():Members() do
        if P.IsUnit(unit) then units[#units + 1] = unit end
    end
    table.sort(units, function(a, b) return a:GetID() < b:GetID() end)
    for _, unit in ipairs(units) do if RunUnit(player, unit) then return end end
end

local interval = 0
function R.Update(delta)
    interval = interval + delta
    if interval < .25 then return end
    local elapsed = interval
    interval = 0
    local ok = pcall(R.Run, elapsed)
    if not ok then
        R.pending = nil
        -- Stable diagnostics only; native failures can include local filesystem paths.
        if not R.failed then print("A27_PATROL: automatic orders unavailable.") end
        R.failed = true
        ContextPtr:ClearUpdate()
        R.Refresh()
    end
end

Controls.PatrolToggle:RegisterCallback(Mouse.eLClick, R.Toggle)
if Controls.PatrolCollapse and Controls.PatrolCollapse.RegisterCallback then
    Controls.PatrolCollapse:RegisterCallback(Mouse.eLClick, function()
        R.collapsed = not R.collapsed
        PlayClick()
        ApplyCollapse()
    end)
end
Events.UnitSelectionChanged.Add(R.Refresh)
Events.LocalPlayerTurnBegin.Add(R.Refresh)
Events.LocalPlayerTurnEnd.Add(R.Refresh)
if Events.LocalPlayerChanged then Events.LocalPlayerChanged.Add(R.Refresh) end
ContextPtr:SetInitHandler(function() R.Refresh(); ContextPtr:SetUpdate(R.Update) end)
ContextPtr:SetShutdown(function()
    Events.UnitSelectionChanged.Remove(R.Refresh)
    Events.LocalPlayerTurnBegin.Remove(R.Refresh)
    Events.LocalPlayerTurnEnd.Remove(R.Refresh)
    if Events.LocalPlayerChanged then Events.LocalPlayerChanged.Remove(R.Refresh) end
    ContextPtr:ClearUpdate()
end)
