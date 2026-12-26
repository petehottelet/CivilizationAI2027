-- Shared by the InGame panel, the synchronized operation and Overseer recharge.
A27ArchonRules = { HP = 45, OVERSEER = "UNIT_A27_COORDINATION_FRAME" }
local R = A27ArchonRules

function R.Kind(unit)
    if not unit then return nil end
    local index = unit.GetUnitType and unit:GetUnitType() or unit:GetType()
    local row = GameInfo.Units[index]
    return row and row.UnitType
end

function R.IsArchon(unit)
    local kind = R.Kind(unit)
    return kind == "UNIT_A27_ZERO_ONE_ARCHON" or kind == "UNIT_A27_MECHAGODZILLA"
end

function R.CanWork(playerID, worker)
    local kind = R.Kind(worker)
    return (kind == "UNIT_A27_HUMANOID_WORKER" or kind == R.OVERSEER)
        and worker:GetOwner() == playerID and worker:GetBuildCharges() >= 1
        and worker:GetMovesRemaining() > 0
end

function R.CanReach(worker, target)
    return R.IsArchon(target) and target:GetOwner() == worker:GetOwner()
        and target:GetDamage() > 0 and target:GetDamage() < target:GetMaxDamage()
        and Map.GetPlotDistance(worker:GetX(), worker:GetY(), target:GetX(), target:GetY()) <= 1
end

-- Gameplay only. Remove the temporary ability after its permanent adjustment
-- so another charge can be spent or restored on this very same unit.
function R.AdjustCharge(unit, delta)
    local ability = unit:GetAbility()
    if not ability then return false end
    local name = delta == -1 and "ABILITY_A27_SPEND_REPAIR_CHARGE"
        or "ABILITY_A27_RESTORE_OVERSEER_CHARGE"
    local charges = unit:GetBuildCharges()
    local id, units = unit:GetID(), Players[unit:GetOwner()]:GetUnits()
    local retiring = charges == 1 and delta == -1 and R.Kind(unit) ~= R.OVERSEER
    ability:ChangeAbilityCount(name, 1)
    -- Never dereference a builder that the engine has already consumed.
    unit = units:FindID(id)
    if not unit then return retiring end
    unit:GetAbility():ChangeAbilityCount(name, -1)
    return unit:GetBuildCharges() == charges + delta
end
