-- Extra governors share existing streams with independent portraits and phases.
local extra = {
    GRID = {texture="A27_Grid_Panels.dds", phase=13},
    HIIV = {texture="A27_Hiiv_Panels.dds", phase=5},
}
local columns = {AEGIS=0, NEXUS=1, HEURIST=2, FORGE=3, TERRA=4, LEDGER=5, SYNTH=6, GRID=2, HIIV=1}
local layers = {}
local elapsed, tick = 0, 0
local clock, running = Controls.RainClock, false

local function isCity01()
    local player = Game.GetLocalPlayer()
    local config = player and player >= 0 and PlayerConfigurations[player]
    return config and config:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local function draw(layer)
    local frame = (tick + layer.phase) % 48
    -- Hold three isolated ticks, recovering the lost step on the next tick.
    if frame == 4 or frame == 19 or frame == 39 then frame = frame - 1 end
    if layer.kind == "Badge" then
        layer.Stream:SetTextureOffsetVal(layer.column * 28, frame * 28)
    else
        local state = math.floor(frame / 6) % 2
        if frame == 3 or frame == 15 or frame == 43 then state = 2 end
        local w, h = 188, 192
        if layer.kind == "Detail" then w, h = 324, 336 end
        local y = state * 2 * h + (h - math.floor(frame * h / 48)) % h
        layer.Stream:SetTextureOffsetVal(layer.column * w, y)
    end
end

-- Firaxis uses a 1x1 AlphaAnim for timers that must keep ticking behind
-- popups. Its callback arguments are the control and progress, not seconds.
local function update()
    elapsed = elapsed + UIManager:GetLastTimeDelta() * 12
    if elapsed < 1 then return end
    tick = (tick + math.floor(elapsed)) % 48
    elapsed = elapsed % 1
    for _, layer in pairs(layers) do
        -- The instance belongs to this context but renders in a different
        -- control tree. Check the actual screen that owns the portrait.
        if layer.column and not layer.panel:IsHidden() then draw(layer) end
    end
end

local function hide(host, layer)
    if layer.kind == "Card" and layer.column then
        -- Restore the native portrait only when leaving City 01. Firaxis sets
        -- the incoming texture itself when reusing a card for another governor.
        if layer.original then host:SetTexture(layer.original) end
    end
    layer.column = nil
    layer.Rain:SetHide(true)
end

local function showRain(panel, host, kind, governorType, established, plaque)
    local layer = layers[host]
    local robot = governorType and governorType:match("^GOVERNOR_A27_(.+)$")
    local stream = isCity01() and columns[robot]
    if not stream then
        if layer then
            layer.original = nil
            hide(host, layer)
        end
        return
    end

    if not layer then
        layer = {kind=kind, panel=panel}
        -- Keep the neutralization indicator on top of the card. The detail
        -- plaque must stay above both images, outside the moving texture.
        local parent = kind == "Card" and host:GetParent() or host
        ContextPtr:BuildInstanceForControl("Governor" .. kind .. "Rain", layer, parent)
        if kind == "Card" then
            host:ChangeParent(parent)
        elseif kind == "Detail" then
            plaque:ChangeParent(host)
        end
        layers[host] = layer
    end
    layer.column = stream
    local profile = extra[robot]
    layer.phase = profile and profile.phase or stream * 7
    local foreground = profile and profile.texture or "A27_NoumenonRain_Vignette.dds"
    local column = profile and 0 or stream
    if kind == "Card" then
        layer.original = GameInfo.Governors[governorType].PortraitImage
        host:SetTexture(0, column * 340, foreground)
    elseif kind == "Detail" then
        layer.Bust:SetTexture(216, column * 340, foreground)
    else
        layer.Bust:SetIcon("ICON_" .. governorType .. (established and "_FILL" or "_SLOT"))
    end
    draw(layer)
    layer.Rain:SetHide(false)
    if not running then
        clock:RegisterAnimCallback(update)
        running = true
    end
end

local function hideAll()
    clock:ClearAnimCallback()
    running = false
    for host, layer in pairs(layers) do hide(host, layer) end
end

ContextPtr:SetInitHandler(function()
    ContextPtr:SetHide(false)
end)
LuaEvents.A27GovernorPortrait.Add(showRain)
Events.LocalPlayerChanged.Add(hideAll)
ContextPtr:SetShutdown(function()
    clock:ClearAnimCallback()
    LuaEvents.A27GovernorPortrait.Remove(showRain)
    Events.LocalPlayerChanged.Remove(hideAll)
end)
