include("Ai2027ArchonRules")
local Rules = A27ArchonRules

local function ValidID(id)
    return type(id) == "number" and id >= 0 and id <= 2147483647 and id % 1 == 0
end

local function FieldRepair(playerID, params)
    if type(params) ~= "table" or not ValidID(params.WorkerID)
        or not ValidID(params.TargetID) then return false end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsTurnActive() then return false end
    local units = player:GetUnits()
    local worker, target = units:FindID(params.WorkerID), units:FindID(params.TargetID)
    if not Rules.CanWork(playerID, worker) or not Rules.CanReach(worker, target) then
        return false
    end

    local amount = math.min(Rules.HP, target:GetDamage())
    local overseer = Rules.Kind(worker) == Rules.OVERSEER
    if not Rules.AdjustCharge(worker, -1) then return false end
    worker = units:FindID(params.WorkerID)
    if worker then
        UnitManager.FinishMoves(worker)
        if overseer then
            -- Preserve the spend turn across saves even if the modifier
            -- doesn't publish UnitChargesChanged.
            worker:SetProperty("A27_FIELD_REPAIR_TURN", Game.GetCurrentGameTurn())
        elseif worker:GetBuildCharges() == 0 then
            UnitManager.Kill(worker)
        end
    end
    target:ChangeDamage(-amount)
    Game.AddWorldViewText(0, Locale.Lookup("LOC_A27_ARCHON_REPAIRED", amount),
        target:GetX(), target:GetY())
    return true
end

-- The SQL rate covers rest, fortify and auras. Catch any additional healing
-- during interturn processing at its source, without scanning armies or
-- rolling back repairs, promotions or pillaging during the player's turn.
local function GuardPassiveHealing(playerID, unitID, damage, oldDamage)
    if not oldDamage or damage >= oldDamage then return end
    local player = Players[playerID]
    if not player or player:IsTurnActive() then return end
    local unit = player:GetUnits():FindID(unitID)
    if not Rules.IsArchon(unit) or unit:GetDamage() ~= damage
        or oldDamage >= unit:GetMaxDamage() then return end
    local plot = Map.GetPlot(unit:GetX(), unit:GetY())
    if plot and plot:GetOwner() ~= unit:GetOwner() then
        unit:ChangeDamage(oldDamage - damage)
    end
end

GameEvents.A27FieldRepairArchon.Add(FieldRepair)
Events.UnitDamageChanged.Add(GuardPassiveHealing)
