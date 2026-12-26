include("Ai2027ArchonRules")
local Rules = A27ArchonRules
local button = Controls.FieldRepair
local shownWorker, shownTarget

local function Hide()
    shownWorker, shownTarget = nil, nil
    button:SetHide(true)
end

local function SelectedWorker()
    local id = Game.GetLocalPlayer()
    local player = id and id >= 0 and Players[id]
    if not player or not player:IsAlive() or not player:IsTurnActive() then return nil end
    local worker = UI.GetHeadSelectedUnit()
    if Rules.CanWork(id, worker) then return worker end
end

-- Inspect just the seven possible tiles. Prefer the most damaged Archon,
-- breaking ties by unit ID so a refresh cannot silently change the target.
local function NearbyArchon(worker)
    local best
    local x, y = worker:GetX(), worker:GetY()
    local function Inspect(plot)
        if not plot then return end
        for _, unit in ipairs(Units.GetUnitsInPlot(plot) or {}) do
            if Rules.CanReach(worker, unit) and (not best or unit:GetDamage() > best:GetDamage()
                or (unit:GetDamage() == best:GetDamage() and unit:GetID() < best:GetID())) then
                best = unit
            end
        end
    end
    Inspect(Map.GetPlot(x, y))
    for direction = 0, 5 do Inspect(Map.GetAdjacentPlot(x, y, direction)) end
    return best
end

local function Refresh()
    local worker = SelectedWorker()
    local target = worker and NearbyArchon(worker)
    if not target then return Hide() end
    shownWorker, shownTarget = worker:GetID(), target:GetID()
    local maximum, damage = target:GetMaxDamage(), target:GetDamage()
    button:SetToolTipString(Locale.Lookup("LOC_A27_ARCHON_REPAIR_TOOLTIP",
        Locale.Lookup(target:GetName()), maximum - damage, maximum,
        math.min(Rules.HP, damage), worker:GetBuildCharges()))
    button:SetHide(false)
end

local function Repair()
    local worker = SelectedWorker()
    local target = worker and NearbyArchon(worker)
    if not target or worker:GetID() ~= shownWorker or target:GetID() ~= shownTarget then
        return Refresh()
    end
    local params = { OnStart = "A27FieldRepairArchon", WorkerID = shownWorker, TargetID = shownTarget }
    Hide()
    UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, params)
end

local function RefreshLocal(playerID)
    if playerID == Game.GetLocalPlayer() then Refresh() end
end

button:RegisterCallback(Mouse.eLClick, Repair)
Events.UnitSelectionChanged.Add(Refresh)
Events.LocalPlayerTurnBegin.Add(Refresh)
Events.LocalPlayerTurnEnd.Add(Hide)
Events.UnitMoveComplete.Add(RefreshLocal)
Events.UnitDamageChanged.Add(RefreshLocal)
Events.UnitChargesChanged.Add(RefreshLocal)
Events.UnitMovementPointsChanged.Add(RefreshLocal)
Events.UnitMovementPointsCleared.Add(RefreshLocal)
Events.UnitMovementPointsRestored.Add(RefreshLocal)
Events.UnitRemovedFromMap.Add(RefreshLocal)
Events.UnitAddedToMap.Add(RefreshLocal)
