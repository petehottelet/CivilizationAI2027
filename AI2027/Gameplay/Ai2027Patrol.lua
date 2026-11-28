-- Persistent opt-in patrol orders. Movement and combat use normal local-player
-- unit operations in the UI context; this module only validates saved orders.
A27Patrol = {
    UNIT = "UNIT_A27_AUTONOMOUS_INFANTRY", PROPERTY = "A27_PATROL_V1", RADIUS = 5,
}
local P = A27Patrol

function P.IsUnit(unit)
    -- Gameplay and UI expose different unit-type accessors.
    local kind = unit and (unit.GetUnitType and unit:GetUnitType() or unit:GetType())
    local row = kind and GameInfo.Units[kind]
    return row ~= nil and row.UnitType == P.UNIT
end

function P.Order(playerID, parameters)
    if type(parameters) ~= "table" or type(parameters.UnitID) ~= "number"
        or parameters.UnitID % 1 ~= 0 then return false end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsHuman()
        or not player:IsTurnActive() then return false end
    local unit = player:GetUnits():FindID(parameters.UnitID)
    if not P.IsUnit(unit) or unit:GetOwner() ~= playerID then return false end
    if parameters.Enabled == 0 then
        unit:SetProperty(P.PROPERTY, nil)
        return true
    end
    if parameters.Enabled ~= 1 then return false end
    -- Never accept coordinates supplied by another context. The selected unit's
    -- current tile is the patrol center, and ownership is retained in the save.
    unit:SetProperty(P.PROPERTY, {
        version = 1, owner = playerID, enabled = true,
        x = unit:GetX(), y = unit:GetY(),
    })
    return true
end

function P.Read(unit)
    if not P.IsUnit(unit) then return nil end
    local saved = unit:GetProperty(P.PROPERTY)
    if type(saved) ~= "table" or saved.version ~= 1 or saved.enabled ~= true
        or saved.owner ~= unit:GetOwner() or type(saved.x) ~= "number"
        or type(saved.y) ~= "number" or saved.x % 1 ~= 0 or saved.y % 1 ~= 0
        or not Map.GetPlot(saved.x, saved.y) then return nil end
    return saved
end

return P
