include("Ai2027Glow")
include("Ai2027GlowVisuals")
A27GlowUI = {elapsed = 0, collapsed = false}
local R, G, V = A27GlowUI, A27Glow, A27GlowVisuals

local function PlayClick()
    if UI and UI.PlaySound then pcall(UI.PlaySound, "Play_UI_Click") end
end

local function ApplyCollapse()
    if Controls.GlowScroll and Controls.GlowScroll.SetHide then
        Controls.GlowScroll:SetHide(R.collapsed)
    end
    if Controls.GlowPanel and Controls.GlowPanel.SetSizeY then
        Controls.GlowPanel:SetSizeY(R.collapsed and 44 or 330)
    end
end

local function Selected()
    local unit = UI.GetHeadSelectedUnit and UI.GetHeadSelectedUnit()
    if unit and unit:GetOwner() == Game.GetLocalPlayer() and G.Default(unit) then return unit end
end

local function Name(unit, color)
    local actual = color == "DEFAULT" and G.Default(unit) or color
    local name = Locale.Lookup("LOC_A27_GLOW_COLOR_" .. actual)
    return color == "DEFAULT" and Locale.Lookup("LOC_A27_GLOW_ORIGINAL", name) or name
end

function R.Refresh()
    local unit = Selected()
    ContextPtr:SetHide(not unit)
    Controls.GlowPanel:SetHide(not unit)
    if not unit then return end
    local state, player = G.Read(unit), Players[unit:GetOwner()]
    if R.pending and (R.pending.owner ~= unit:GetOwner() or R.pending.id ~= unit:GetID()) then
        R.pending = nil
    end
    if R.pending and state.revision > R.pending.revision then
        R.pending, R.failed, R.failedColor = nil, nil, nil
    end
    local available = V.Available(unit)
    Controls.GlowPanel:SetHide(not available)
    local rendered = available and V.Matches(unit, state.color)
    if R.failed == "render" and V.Matches(unit, R.failedColor) then
        R.failed, R.failedColor = nil, nil
    end
    local active = player and player:IsTurnActive()
    local gold = player and player:GetTreasury():GetGoldBalance() or 0
    local status = not available and "LOC_A27_GLOW_UNAVAILABLE"
        or R.pending and "LOC_A27_GLOW_PENDING"
        or not active and "LOC_A27_GLOW_WAIT_TURN"
        or (R.failed or not rendered) and "LOC_A27_GLOW_RETRY"
        or "LOC_A27_GLOW_HELP"
    Controls.GlowStatus:SetText(Locale.Lookup(status))
    Controls.GlowCurrent:SetHide(not available)
    Controls.GlowCurrent:SetText(Locale.Lookup(rendered and "LOC_A27_GLOW_CURRENT"
        or "LOC_A27_GLOW_SELECTED", Name(unit, state.color)))
    for _, color in ipairs(G.ORDER) do
        local button = Controls["Glow" .. color]
        local canonical = G.Canonical(unit, color)
        local cost, name = G.Price(unit, state, color), Name(unit, color)
        local equipped = rendered and state.color == canonical
        local text = equipped and Locale.Lookup("LOC_A27_GLOW_EQUIPPED", name)
            or cost == 0 and Locale.Lookup("LOC_A27_GLOW_EQUIP", name)
            or Locale.Lookup("LOC_A27_GLOW_BUY", name, cost)
        button:SetText(text)
        button:SetDisabled(not available or not active or R.pending ~= nil or equipped
            or (cost > 0 and gold < cost))
        local tooltip = not available and Locale.Lookup("LOC_A27_GLOW_UNAVAILABLE")
            or not active and Locale.Lookup("LOC_A27_GLOW_WAIT_TURN")
            or equipped and Locale.Lookup("LOC_A27_GLOW_EQUIPPED", name)
            or cost > 0 and gold < cost and Locale.Lookup("LOC_A27_GLOW_NEED_GOLD", cost)
            or cost == 0 and Locale.Lookup("LOC_A27_GLOW_FREE")
            or Locale.Lookup("LOC_A27_GLOW_PURCHASE_HELP", cost)
        button:SetToolTipString(tooltip)
        local rgb = G.COLORS[color == "DEFAULT" and G.Default(unit) or color]
        Controls["GlowSwatch" .. color]:SetColor(UI.GetColorValue(rgb[1]/255, rgb[2]/255, rgb[3]/255, 1))
    end
    Controls.GlowStack:CalculateSize()
    Controls.GlowStack:ReprocessAnchoring()
    Controls.GlowScroll:CalculateInternalSize()
    ApplyCollapse()
end

function R.Choose(color)
    local unit = Selected()
    local player = unit and Players[unit:GetOwner()]
    if not unit or not player or not player:IsTurnActive() or R.pending
        or not G.ColorAllowed(color) or not V.Available(unit) then return end
    PlayClick()
    local state = G.Read(unit)
    if state.color == G.Canonical(unit, color) then
        R.failed = not V.Apply(unit) and "render" or nil
        R.failedColor = R.failed and color or nil
        R.Refresh()
        return
    end
    local cost = G.Price(unit, state, color)
    if cost > 0 and player:GetTreasury():GetGoldBalance() < cost then R.Refresh(); return end
    if not V.CanEquip(unit, color) then
        R.failed, R.failedColor = "render", color
        R.Refresh()
        return
    end
    R.pending = {owner = unit:GetOwner(), id = unit:GetID(), revision = state.revision,
                 started = R.elapsed}
    R.failed, R.failedColor = nil, nil
    local ok = pcall(UI.RequestPlayerOperation, unit:GetOwner(), PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "A27_UnitGlow", UnitID = unit:GetID(), UnitType = G.UnitType(unit),
        Color = color, Revision = state.revision,
    })
    if not ok then R.pending = nil; R.failed = "request" end
    -- The request may finish synchronously; otherwise the update loop restores
    -- the choice when its authoritative property arrives.
    V.Apply(unit)
    R.Refresh()
end

function R.Changed()
    R.pending, R.failed, R.failedColor = nil, nil, nil
    R.Refresh()
end

local interval = 0
function R.Update(delta)
    R.elapsed, interval = R.elapsed + delta, interval + delta
    if interval < .5 then return end
    interval = 0
    if R.pending and R.elapsed - R.pending.started >= 5 then
        local player = Players[R.pending.owner]
        local unit = player and player:GetUnits():FindID(R.pending.id)
        R.failed = (not unit or G.Read(unit).revision <= R.pending.revision) and "request" or nil
        R.failedColor = nil
        R.pending = nil
    end
    V.Sync()
    R.Refresh()
end

for _, color in ipairs(G.ORDER) do
    Controls["Glow" .. color]:RegisterCallback(Mouse.eLClick, function() R.Choose(color) end)
end
if Controls.GlowCollapse and Controls.GlowCollapse.RegisterCallback then
    Controls.GlowCollapse:RegisterCallback(Mouse.eLClick, function()
        R.collapsed = not R.collapsed
        PlayClick()
        ApplyCollapse()
    end)
end
Events.UnitSelectionChanged.Add(R.Changed)
Events.LocalPlayerChanged.Add(R.Changed)
Events.LocalPlayerTurnBegin.Add(R.Refresh)
Events.LocalPlayerTurnEnd.Add(R.Refresh)
Events.LoadGameViewStateDone.Add(V.Sync)
local function HasGlowBindings()
    local art = GameInfo and GameInfo.A27_UnitGlowArt
    if not art then return false end
    local mt = getmetatable(art)
    if type(art) == "function" or (type(mt) == "table" and mt.__call) then
        for _ in art() do return true end
        return false
    end
    for _ in pairs(art) do return true end
    return false
end

ContextPtr:SetInitHandler(function()
    R.Refresh()
    if HasGlowBindings() then
        V.Sync()
        ContextPtr:SetUpdate(R.Update)
    end
end)
ContextPtr:SetShutdown(function()
    Events.UnitSelectionChanged.Remove(R.Changed)
    Events.LocalPlayerChanged.Remove(R.Changed)
    Events.LocalPlayerTurnBegin.Remove(R.Refresh)
    Events.LocalPlayerTurnEnd.Remove(R.Refresh)
    Events.LoadGameViewStateDone.Remove(V.Sync)
    ContextPtr:ClearUpdate()
end)
