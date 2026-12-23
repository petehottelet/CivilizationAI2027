include("Ai2027Core")
include("Ai2027Text")
include("Ai2027Planner")
include("Ai2027Governor")
include("Ai2027GovernorPlanner")
include("Ai2027GovernorProduction")

local G, Production = A27Governor, A27GovernorProduction
local dock, selected, open, pending
local sent, last, due, cancelled = {}, {}, {}, {}
local owner, turn, all, refresh = nil, nil, true, true

local function Text(key, ...)
    return A27Text.Lookup("LOC_A27_GOV_" .. key, ...)
end

local function Selection()
    local city = UI.GetHeadSelectedCity()
    if city and city:GetOwner() == Game.GetLocalPlayer() then return city end
end

local function Dock(shown)
    if shown and not dock and ContextPtr.LookUpControl then
        dock = ContextPtr:LookUpControl("/InGame/CityPanel/ActionStack")
        if dock then Controls.GovernorRoot:ChangeParent(dock) end
    end
    Controls.GovernorRoot:SetHide(not shown)
    if dock then
        dock:CalculateSize()
        dock:ReprocessAnchoring()
    end
end

local function Detail(city, mode, network)
    if network then return Text("SUSPENDED") end
    if pending and pending.id == city:GetID() then return Text("PENDING") end
    local result = last[city:GetID()]
    if result and result.reason == "TIMEOUT" then return Text("TIMEOUT") end
    if not mode then return Text("EMPTY") end
    if cancelled[city:GetID()] == turn and Production.Empty(city) then return Text("CANCELLED") end
    if result and result.name then
        local name = A27Text.TryLookup("LOC_" .. result.name .. "_NAME")
        if name then return Text("LAST", name) .. "[NEWLINE]" .. Text("REASON_" .. result.reason) end
    end
    if not Production.Empty(city) then return Text("QUEUE") end
    return Text(result and result.reason or "WAIT")
end

local function Refresh()
    local city = Selection()
    local id = city and city:GetID()
    if id ~= selected then open = false; selected = id end
    local player = Players[Game.GetLocalPlayer()]
    local stage = city and G.Stage(player)
    local mode = city and G.Read(city)
    local network = city and G.Network(city)
    if not stage or (network and not mode) then
        open = false
        Controls.GovernorMenu:SetHide(true)
        Dock(false)
        return
    end
    Dock(true)
    local title = network and Text("NETWORK") or (mode and Text("ON", Text(mode)) or Text("OFF"))
    local help = Text("HELP_" .. stage)
    Controls.GovernorActive:SetHide(not mode or network)
    Controls.GovernorButton:SetToolTipString(Text("OPEN") .. "[NEWLINE]" .. title)
    Controls.GovernorMenu:SetHide(not open)
    if not open then return end
    Controls.GovernorStage:SetText(Text("STAGE_" .. stage))
    Controls.GovernorStage:SetToolTipString(help)
    Controls.GovernorState:SetText(title)
    Controls.GovernorDetail:SetText(Detail(city, mode, network))
    Controls.GovernorDetail:SetToolTipString(help .. "[NEWLINE]" .. Text("QUEUE"))
    local disabled = pending ~= nil or not player:IsTurnActive()
    for _, focus in ipairs(G.MODES) do
        Controls["Governor" .. focus]:SetDisabled(disabled or network)
        Controls["Selected" .. focus]:SetHide(mode ~= focus)
    end
    Controls.GovernorManual:SetDisabled(disabled or not mode)
end

local function Change(mode)
    local playerID, city = Game.GetLocalPlayer(), Selection()
    local player = Players[playerID]
    if pending or not city or city:GetID() ~= selected or not G.Stage(player)
        or not player:IsTurnActive() or (G.Network(city) and mode ~= "MANUAL") then return end
    local current = G.Read(city) or "MANUAL"
    if current == mode then return end
    pending = {id = city:GetID(), mode = mode, elapsed = 0}
    UI.RequestPlayerOperation(playerID, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "A27_SetCityGovernor", CityID = city:GetID(), X = city:GetX(), Y = city:GetY(),
        Turn = Game.GetCurrentGameTurn(), Mode = mode,
    })
    Refresh()
end

-- Wait for gameplay confirmation even if the player selects a different city.
-- A pending stop blocks new requests immediately, before the property changes.
local function Confirm(player, delta)
    if not pending then return end
    local id = pending.id
    local city = player:GetCities():FindID(id)
    pending.elapsed = pending.elapsed + delta
    if city and (G.Read(city) or "MANUAL") == pending.mode then
        last[id], cancelled[id] = nil, nil
        due[id] = pending.mode ~= "MANUAL" or nil
    elseif not city or pending.elapsed > 5 then
        last[id] = {reason = "TIMEOUT"}
    else
        return
    end
    pending, refresh = nil, true
end

local function Run(player, city, stage)
    local id = city:GetID()
    if sent[id] or cancelled[id] == turn or (pending and pending.id == id) or city:GetOwner() ~= owner
        or G.Network(city) then return end
    local mode = G.Read(city)
    if not mode or not Production.Empty(city) then return end
    -- Reserve before dispatch. Completion and queue events can be synchronous,
    -- and a second notification need not mean the first request has settled.
    sent[id] = true
    local ok, name, reason = pcall(Production.Submit, player, city, mode, stage, last)
    if not ok then
        last[id] = {reason = "ERROR"}
        print("A27_GOVERNOR: production request unavailable.")
    else
        last[id] = {name = name, reason = reason}
        if not name then sent[id] = nil end
    end
    refresh = true
end

local function Reset()
    owner, turn, pending, selected, open = nil, nil, nil, nil, false
    sent, last, due, cancelled, all, refresh = {}, {}, {}, {}, true, true
    Controls.GovernorMenu:SetHide(true)
    Dock(false)
end

-- Batch production events until the simulation has published the new queue.
-- Do not watch for empty queues every frame. Manually cancelling a build must
-- give the player time to pick a replacement.
local function Update(delta)
    if not (all or refresh or pending or next(due)) then return end
    if UI.IsGameCoreBusy and UI.IsGameCoreBusy() then return end
    local playerID = Game.GetLocalPlayer()
    if playerID ~= owner then Reset(); owner = playerID end
    local player = Players[owner]
    if not player or not player:IsAlive() or not player:IsHuman() then
        all, refresh, due = false, false, {}
        return
    end
    if Game.GetCurrentGameTurn() ~= turn then
        turn, sent, last = Game.GetCurrentGameTurn(), {}, {}
    end
    Confirm(player, delta or 0)
    if (all or next(due)) and player:IsTurnActive() then
        local batch, every = due, all
        due, all = {}, false
        local stage = G.Stage(player)
        if stage and G.Ready() then
            for _, city in player:GetCities():Members() do
                if every or batch[city:GetID()] then Run(player, city, stage) end
            end
        end
    end
    if refresh then refresh = false; Refresh() end
end

local function SelectionChanged()
    open, refresh = false, true
    Controls.GovernorMenu:SetHide(true)
end
local function Begin() all, refresh = true, true end
local function EndTurn()
    all, due = false, {}
    SelectionChanged()
end
local function Completed(id, cityID, orderType, typeID, canceled)
    if id ~= Game.GetLocalPlayer() or cityID == nil then return end
    if canceled == true or canceled == 1 then
        cancelled[cityID] = Game.GetCurrentGameTurn()
        due[cityID], last[cityID] = nil, nil
    else
        due[cityID] = true
    end
    refresh = true
end
local function QueueChanged(id, cityID)
    if id == Game.GetLocalPlayer() and cityID == selected then refresh = true end
end
local function Toggle()
    open = not open
    Refresh()
end

Controls.GovernorButton:RegisterCallback(Mouse.eLClick, Toggle)
Controls.GovernorClose:RegisterCallback(Mouse.eLClick, Toggle)
Controls.GovernorManual:RegisterCallback(Mouse.eLClick, function() Change("MANUAL") end)
for _, focus in ipairs(G.MODES) do
    local mode = focus
    Controls["Governor" .. mode]:SetToolTipString(Text("TIP_" .. mode))
    Controls["Governor" .. mode]:RegisterCallback(Mouse.eLClick, function() Change(mode) end)
end

local function EventsForPanel(add)
    local function Bind(event, callback)
        if not event then return end
        if add then event.Add(callback) else event.Remove(callback) end
    end
    Bind(Events.CitySelectionChanged, SelectionChanged)
    Bind(Events.LocalPlayerTurnBegin, Begin)
    Bind(Events.LocalPlayerTurnEnd, EndTurn)
    Bind(Events.LocalPlayerChanged, Reset)
    Bind(Events.CityProductionCompleted, Completed)
    Bind(Events.CityProductionQueueChanged, QueueChanged)
end
ContextPtr:SetInitHandler(function()
    EventsForPanel(true)
    ContextPtr:SetUpdate(Update)
end)
ContextPtr:SetShutdown(function()
    EventsForPanel(false)
    ContextPtr:ClearUpdate()
    if dock then
        Controls.GovernorRoot:ChangeParent(Controls.GovernorDock)
        dock:CalculateSize()
        dock:ReprocessAnchoring()
    end
end)
