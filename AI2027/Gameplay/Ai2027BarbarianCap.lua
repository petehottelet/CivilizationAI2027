-- Catch scripted spawns, upgrades and units already present in older saves.
local lateEra = { ERA_ATOMIC = true, ERA_INFORMATION = true, ERA_FUTURE = true }
local function barred(row)
    if string.sub(row.UnitType, 1, 9) == "UNIT_A27_" then return true end
    local tech = row.PrereqTech and GameInfo.Technologies[row.PrereqTech]
    local civic = row.PrereqCivic and GameInfo.Civics[row.PrereqCivic]
    return (tech and lateEra[tech.EraType]) or (civic and lateEra[civic.EraType])
end

-- Machine Guns (Advanced Ballistics) and Destroyers (Combined Arms)
-- are Atomic in Gathering Storm. Use their last eligible predecessors.
local byClass = {
    PROMOTION_CLASS_MELEE = "UNIT_INFANTRY",
    PROMOTION_CLASS_HEAVY_CAVALRY = "UNIT_TANK",
    PROMOTION_CLASS_LIGHT_CAVALRY = "UNIT_CAVALRY",
    PROMOTION_CLASS_ANTI_CAVALRY = "UNIT_AT_CREW",
    PROMOTION_CLASS_RANGED = "UNIT_FIELD_CANNON",
    PROMOTION_CLASS_SIEGE = "UNIT_ARTILLERY",
    PROMOTION_CLASS_RECON = "UNIT_RANGER",
    PROMOTION_CLASS_NAVAL_MELEE = "UNIT_IRONCLAD",
    PROMOTION_CLASS_NAVAL_RANGED = "UNIT_BATTLESHIP",
    PROMOTION_CLASS_NAVAL_RAIDER = "UNIT_SUBMARINE",
}

local function replacement(row, water)
    local name = byClass[row.PromotionClass]
    local target = name and GameInfo.Units[name]
    if row.Domain ~= "DOMAIN_AIR" and target and not barred(target)
        and (target.Domain == "DOMAIN_SEA") == water then
        return target
    end
    -- Air units, unknown classes and embarked troops need a legal tile.
    local fallback = GameInfo.Units[water and "UNIT_IRONCLAD" or "UNIT_INFANTRY"]
    if fallback and not barred(fallback) then return fallback end
end

local replacing = false
local function replace(playerID, units, unitID, unit, target, plot, x, y)
    if not (UnitManager and UnitManager.InitUnit) and not units.Create then return false end
    local ok, result
    if UnitManager and UnitManager.Kill then
        ok, result = pcall(UnitManager.Kill, unit)
    end
    if (not ok or result == false) and units:FindID(unitID) then
        if not units.Destroy then return false end
        ok, result = pcall(units.Destroy, units, unit)
        if not ok or result == false then return false end
    end
    -- InitUnit takes the type name, PlayerUnits:Create takes the index.
    -- A void return or a callback error can follow a successful creation.
    -- Check only this plot before trying the alternate API.
    if UnitManager and UnitManager.InitUnit then
        local before = plot.GetUnitCount and plot:GetUnitCount()
        ok, result = pcall(UnitManager.InitUnit, playerID, target.UnitType, x, y)
        if ok and result then return true end
        if before and plot:GetUnitCount() > before then return true end
        if not before and ok and result == nil then return true end
    end
    if units.Create then
        ok, result = pcall(units.Create, units, target.Index, x, y)
        return ok and result ~= false
    end
    return false
end

local function checkUnit(playerID, unitID)
    local pPlayer = Players[playerID]
    if not pPlayer or not pPlayer:IsBarbarian() then return end
    if replacing then return end
    local units = pPlayer:GetUnits()
    local unit = units and units:FindID(unitID)
    if not unit then return end
    local row = GameInfo.Units[unit:GetType()]
    if not row or not barred(row) then return end
    local x, y = unit:GetX(), unit:GetY()
    local plot = Map.GetPlot(x, y)
    if not plot then return end
    local target = replacement(row, plot:IsWater())
    if not target then return end
    replacing = true
    local ok, replaced = pcall(replace, playerID, units, unitID, unit, target, plot, x, y)
    replacing = false
    if not ok or not replaced then print("A27: Barbarian unit replacement failed") end
end

local swept = false
local function sweep()
    if swept then return end
    local playerID = PlayerTypes.BARBARIAN
    local player = Players[playerID]
    if not player or not player:IsBarbarian() then return end
    local units = player:GetUnits()
    if not units then return end
    swept = true
    -- Snapshot IDs before modifying the native collection.
    local ids = {}
    for _, unit in units:Members() do ids[#ids + 1] = unit:GetID() end
    for _, id in ipairs(ids) do checkUnit(playerID, id) end
    if Events.TurnBegin and Events.TurnBegin.Remove then Events.TurnBegin.Remove(sweep) end
    if Events.LoadGameViewStateDone and Events.LoadGameViewStateDone.Remove then
        Events.LoadGameViewStateDone.Remove(sweep)
    end
end

Events.UnitAddedToMap.Add(checkUnit)
if Events.UnitUpgraded then Events.UnitUpgraded.Add(checkUnit) end
if Events.LoadGameViewStateDone then Events.LoadGameViewStateDone.Add(sweep) end
if Events.TurnBegin then Events.TurnBegin.Add(sweep) end
-- The existing single-player load bridge also handles view events delivered
-- only to the UI, including saves resumed partway through a turn.
if ExposedMembers then
    ExposedMembers.A27_SETTLE_LOAD = ExposedMembers.A27_SETTLE_LOAD or {}
    table.insert(ExposedMembers.A27_SETTLE_LOAD, sweep)
end
