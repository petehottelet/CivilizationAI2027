-- The stock Farms renderer places a second farmyard over a Landmark.
-- Builders still create a normal Farm. Only completed Machine farms need
-- the alternate type, which references the same Raw Material Extractor.
local stock = GameInfo.Improvements.IMPROVEMENT_FARM
local alternate = GameInfo.Improvements.IMPROVEMENT_A27_MACHINE_FARM
local consensus = GameInfo.Civics.CIVIC_A27_MACHINE_CONSENSUS
if not stock or not alternate or not consensus then return end

local farm, machine = stock.Index, alternate.Index
local known, pending = {}, {}
local initialized, dirty = false, false

local function machineOwner(id)
    if not id or id < 0 then return false end
    local config = PlayerConfigurations[id]
    if not config or config:GetCivilizationTypeName() ~= "CIVILIZATION_A27_CITY01" then
        return false
    end
    local culture = Players[id] and Players[id]:GetCulture()
    return culture and culture:HasCivic(consensus.Index)
end

local function reconcile(plot)
    if not plot then return end
    local index, current = plot:GetIndex(), plot:GetImprovementType()
    if pending[index] then return end
    if current ~= farm and current ~= machine then
        known[index] = nil
        return
    end
    known[index] = true
    local owner = plot:GetOwner()
    local target = machineOwner(owner) and machine or farm
    if current == target then return end
    local damaged = plot:IsImprovementPillaged()
    if damaged and not ImprovementBuilder.SetImprovementPillaged then return end
    pending[index] = true
    ImprovementBuilder.SetImprovementType(plot, target, owner)
    if damaged and plot:GetImprovementType() == target and not plot:IsImprovementPillaged() then
        ImprovementBuilder.SetImprovementPillaged(plot, true)
    end
    pending[index] = nil
    known[index] = true
end

local function changed(x, y, kind)
    if kind == farm or kind == machine then reconcile(Map.GetPlot(x, y)) end
end

-- Scan once on loading an existing world. A conquest may transfer an
-- entire city at once, so defer rechecking the known farm plots until
-- ownership has settled. Use map order on every client.
local function refresh()
    if not initialized then
        initialized = true
        for i = 0, Map.GetPlotCount() - 1 do
            local plot = Map.GetPlotByIndex(i)
            local kind = plot:GetImprovementType()
            if kind == farm or kind == machine then reconcile(plot) end
        end
    elseif dirty then
        dirty = false
        local indices = {}
        for index in pairs(known) do indices[#indices + 1] = index end
        table.sort(indices)
        for _, index in ipairs(indices) do reconcile(Map.GetPlotByIndex(index)) end
    end
end

local function ownershipChanged() dirty = true end
Events.ImprovementAddedToMap.Add(changed)
if Events.CityTileOwnershipChanged then Events.CityTileOwnershipChanged.Add(ownershipChanged) end
if Events.CityTransfered then Events.CityTransfered.Add(ownershipChanged) end
if Events.CivicCompleted then
    Events.CivicCompleted.Add(function(_, civic)
        if civic == consensus.Index then
            ownershipChanged()
            refresh()
        end
    end)
end
-- A single turn boundary coalesces tile transfers from the same conquest.
if GameEvents.OnGameTurnStarted then
    GameEvents.OnGameTurnStarted.Add(refresh)
elseif Events.TurnBegin then
    Events.TurnBegin.Add(refresh)
end
if Events.LoadGameViewStateDone then Events.LoadGameViewStateDone.Add(refresh) end
