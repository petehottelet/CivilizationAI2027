include("Ai2027ArchonRules")
local Rules = A27ArchonRules

local function ValidID(id)
    return type(id) == "number" and id >= 0 and id <= 2147483647 and id % 1 == 0
end

local function IsOverseer(kind)
    return kind == Rules.OVERSEER or kind == "UNIT_A27_OVERSEER"
end

local function IsWorker(playerID, worker)
    if not worker or worker:GetOwner() ~= playerID or not worker.GetBuildCharges
        or worker:GetBuildCharges() < 1 then return false end
    local kind = Rules.Kind(worker)
    if kind == "UNIT_BUILDER" then
        local cfg = PlayerConfigurations and PlayerConfigurations[playerID]
        return (cfg and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01")
            or Players[playerID]:GetProperty("A27_CITY01_MODE_PLAYER") == 1
    end
    return IsOverseer(kind) or kind == "UNIT_A27_HUMANOID_WORKER" or kind == "UNIT_A27_BUILDER_ROBOT"
end

local function IsArchon(unit)
    return Rules.IsArchon(unit) or Rules.Kind(unit) == "UNIT_A27_ARCHON"
end

local function FieldRepair(playerID, params)
    if type(params) ~= "table" or not ValidID(params.WorkerID)
        or not ValidID(params.TargetID) then return false end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsTurnActive() then return false end
    local units = player:GetUnits()
    local worker, target = units:FindID(params.WorkerID), units:FindID(params.TargetID)
    if not IsWorker(playerID, worker) or not IsArchon(target) or target:GetOwner() ~= playerID
        or target:GetDamage() <= 0 or target:GetDamage() >= target:GetMaxDamage()
        or Map.GetPlotDistance(worker:GetX(), worker:GetY(), target:GetX(), target:GetY()) > 1 then
        return false
    end

    local amount = math.min(Rules.HP, target:GetDamage())
    local overseer = IsOverseer(Rules.Kind(worker))
    local ability = worker.GetAbility and worker:GetAbility()
    if not ability or not ability.ChangeAbilityCount then return false end
    local lastCharge = overseer and worker:GetBuildCharges() == 1
    local applied = Rules.AdjustCharge(worker, -1)
    worker = units:FindID(params.WorkerID)
    -- A last-charge removal can fire synchronously. The replacement has a
    -- different ID, so verify the recorded depletion before crediting the heal.
    if not applied then
        if not lastCharge or worker then return false end
        local state = Game:GetProperty("A27_OVERSEER_STATE_" .. playerID)
        if not state or state.killedInCombat or state.charges ~= 0 then return false end
    end
    if worker then
        if overseer then
            -- Separate gameplay contexts need a persistent fallback when a
            -- modifier doesn't publish UnitChargesChanged. Keep the first spend.
            local spent = worker.GetProperty and worker:GetProperty("A27_FIELD_REPAIR_TURN")
            if worker.SetProperty and not spent then
                worker:SetProperty("A27_FIELD_REPAIR_TURN", Game.GetCurrentGameTurn())
            end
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
    if not IsArchon(unit) or unit:GetDamage() ~= damage
        or oldDamage >= unit:GetMaxDamage() then return end
    local plot = Map.GetPlot(unit:GetX(), unit:GetY())
    if plot and plot:GetOwner() ~= unit:GetOwner() then
        unit:ChangeDamage(oldDamage - damage)
    end
end

GameEvents.A27FieldRepairArchon.Add(FieldRepair)
Events.UnitDamageChanged.Add(GuardPassiveHealing)
