include("Ai2027ArchonRules")
local Rules = A27ArchonRules
local button = Controls.FieldRepair
local shownWorker, shownTarget, pending
local stack, actions

local function Lookup(path)
    if not ContextPtr.LookUpControl then return end
    local ok, control = pcall(ContextPtr.LookUpControl, ContextPtr, path)
    if ok then return control end
end

local function Resize()
    if stack then stack:CalculateSize() end
    if actions and actions.CalculateSize then actions:CalculateSize() end
end

-- The secondary stack is collapsed by default. Retry the standard row on
-- refresh, keeping the native-sized button in its own dock until it is ready.
local function Dock()
    if not button.ChangeParent then return end
    local row = Lookup("/InGame/UnitPanel/StandardActionsStack")
    if row and (not row.CalculateSize or (row.IsHidden and row:IsHidden())) then row = nil end
    if row == stack then return end
    local parent = row or Controls.RepairDock
    local ok, changed = pcall(button.ChangeParent, button, parent)
    if not ok or changed == false then return end
    local actual = button.GetParent and button:GetParent()
    if actual and actual.GetID and parent.GetID and actual:GetID() ~= parent:GetID() then return end
    Resize()
    stack = row
    actions = row and Lookup("/InGame/UnitPanel/ActionsStack")
end

local function Hide()
    if shownWorker then
        shownWorker, shownTarget = nil, nil
        button:SetHide(true)
        Resize()
    end
    ContextPtr:SetHide(true)
end

local function IsOverseer(kind)
    return kind == Rules.OVERSEER or kind == "UNIT_A27_OVERSEER"
end

local function SelectedWorker()
    local id = Game.GetLocalPlayer()
    local player = id and id >= 0 and Players[id]
    if not player or not player:IsAlive() or not player:IsTurnActive() then return end
    local worker = UI.GetHeadSelectedUnit()
    if not worker or worker:GetOwner() ~= id or not worker.GetBuildCharges then return end
    local kind = Rules.Kind(worker)
    if IsOverseer(kind) then return worker end -- also show the countdown at zero
    if worker:GetBuildCharges() < 1 then return end
    if kind == "UNIT_A27_HUMANOID_WORKER" or kind == "UNIT_A27_BUILDER_ROBOT" then return worker end
    if kind == "UNIT_BUILDER" then
        local cfg = PlayerConfigurations and PlayerConfigurations[id]
        if (cfg and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01")
            or player:GetProperty("A27_CITY01_MODE_PLAYER") == 1 then return worker end
    end
end

-- Inspect just the seven possible tiles. Prefer the most damaged Archon,
-- breaking ties by unit ID so a refresh cannot silently change the target.
local function NearbyArchon(worker)
    local best
    local x, y = worker:GetX(), worker:GetY()
    local function Inspect(plot)
        if not plot then return end
        for _, unit in ipairs(Units.GetUnitsInPlot(plot) or {}) do
            if unit:GetOwner() == worker:GetOwner()
                and (Rules.IsArchon(unit) or Rules.Kind(unit) == "UNIT_A27_ARCHON")
                and unit:GetDamage() > 0 and unit:GetDamage() < unit:GetMaxDamage()
                and (not best or unit:GetDamage() > best:GetDamage()
                    or (unit:GetDamage() == best:GetDamage() and unit:GetID() < best:GetID())) then
                best = unit
            end
        end
    end
    Inspect(Map.GetPlot(x, y))
    for direction = 0, 5 do Inspect(Map.GetAdjacentPlot(x, y, direction)) end
    return best
end

local function Countdown(worker)
    if not worker or not IsOverseer(Rules.Kind(worker)) or worker:GetBuildCharges() >= 4 then return end
    local state = Game:GetProperty("A27_OVERSEER_STATE_" .. worker:GetOwner())
    local due = state and state.unitID == worker:GetID() and state.nextChargeTurn
    local turn = Game.GetCurrentGameTurn()
    local spent = worker.GetProperty and worker:GetProperty("A27_FIELD_REPAIR_TURN")
    if not due then due = (spent or turn) + 3 end
    return Locale.Lookup("LOC_A27_OVERSEER_NEXT_CHARGE", math.max(0, due - turn))
end

-- The portrait also works away from an Archon. Give back its previous tooltip
-- on deselection, without overwriting another panel's more recent change.
local portrait, originalTip, chargeTip
local function PortraitTooltip(countdown)
    if portrait then
        if not portrait.GetToolTipString or portrait:GetToolTipString() == chargeTip then
            portrait:SetToolTipString(originalTip)
        end
        portrait = nil
    end
    if not countdown then return end
    local icon = Lookup("/InGame/UnitPanel/UnitIcon")
    if not icon or not icon.SetToolTipString then return end
    portrait = icon
    originalTip = icon.GetToolTipString and icon:GetToolTipString() or ""
    chargeTip = (originalTip == "" and "" or originalTip .. "[NEWLINE]") .. countdown
    icon:SetToolTipString(chargeTip)
end

local function Refresh()
    pending = false
    local worker = SelectedWorker()
    local countdown = Countdown(worker)
    PortraitTooltip(countdown)
    local target = worker and NearbyArchon(worker)
    if not target then return Hide() end
    shownWorker, shownTarget = worker:GetID(), target:GetID()
    local maximum, damage = target:GetMaxDamage(), target:GetDamage()
    local charges = worker:GetBuildCharges()
    local tip = Locale.Lookup("LOC_A27_ARCHON_REPAIR_TOOLTIP",
        Locale.Lookup(target:GetName()), maximum - damage, maximum,
        math.min(Rules.HP, damage), charges)
    if countdown then tip = tip .. "[NEWLINE]" .. countdown end
    button:SetToolTipString(tip)
    button:SetDisabled(charges < 1)
    ContextPtr:SetHide(false)
    Dock()
    button:SetHide(false)
    Resize()
end

local function Repair()
    local worker = SelectedWorker()
    local target = worker and NearbyArchon(worker)
    if not target or worker:GetID() ~= shownWorker or target:GetID() ~= shownTarget
        or worker:GetBuildCharges() < 1 then return Refresh() end
    local params = { OnStart = "A27FieldRepairArchon", WorkerID = shownWorker, TargetID = shownTarget }
    Hide()
    pending = true
    UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, params)
end

local function RefreshLocal(playerID)
    if playerID == Game.GetLocalPlayer() then Refresh() end
end

local function Clear()
    pending = false
    PortraitTooltip(nil)
    Hide()
end

Controls.RepairIcon:SetIcon("ICON_UNITOPERATION_REPAIR")
button:RegisterCallback(Mouse.eLClick, Repair)
Events.UnitSelectionChanged.Add(Refresh)
Events.LocalPlayerTurnBegin.Add(Refresh)
Events.LocalPlayerTurnEnd.Add(Clear)
Events.LoadGameViewStateDone.Add(Refresh)
Events.UnitMoved.Add(RefreshLocal)
Events.UnitMoveComplete.Add(RefreshLocal)
Events.UnitDamageChanged.Add(RefreshLocal)
Events.UnitChargesChanged.Add(RefreshLocal)
if Events.UnitOperationDeactivated then Events.UnitOperationDeactivated.Add(RefreshLocal) end
Events.UnitMovementPointsChanged.Add(RefreshLocal)
Events.UnitMovementPointsCleared.Add(RefreshLocal)
Events.UnitMovementPointsRestored.Add(RefreshLocal)
Events.UnitRemovedFromMap.Add(RefreshLocal)
Events.UnitAddedToMap.Add(RefreshLocal)
if Events.GamePropertyChanged then
    Events.GamePropertyChanged.Add(function(key)
        local id = Game.GetLocalPlayer()
        if id and key == "A27_OVERSEER_STATE_" .. id then Refresh() end
    end)
end
if Events.GameCoreEventPublishComplete then
    -- A rejected or stale command may publish neither damage nor charges.
    Events.GameCoreEventPublishComplete.Add(function() if pending then Refresh() end end)
end
if ContextPtr.SetShutdown then
    ContextPtr:SetShutdown(function()
        Clear()
        if stack then pcall(button.ChangeParent, button, Controls.RepairDock) end
    end)
end
