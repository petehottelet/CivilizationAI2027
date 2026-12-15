-- The native cinematic owns the camera, queue, quote, input and sound.
-- Present an original 3D construction sequence inside that popup's safe area.
local films = {
    BUILDING_A27_COLOSSUS = 1,
    BUILDING_A27_HELIOS_FUSION = 2,
    BUILDING_A27_SPACE_ELEVATOR = 3,
    BUILDING_A27_GENEVA_INSTITUTE = 4,
    BUILDING_A27_LUMINOUS_SPHERE = 5,
    BUILDING_A27_SVALBARD_VAULT = 6,
    BUILDING_A27_NEO_ARCOLOGY = 7,
    BUILDING_A27_EDEN_BIOSPHERE = 8,
}

local pending, active, title = {}, nil, nil
local elapsed, last = 0, -1

local function release()
    Controls.Theater:SetHide(true)
    if active then Controls.Scene:UnloadTexture() end
    active, elapsed, last = nil, 0, -1
end

local function close()
    ContextPtr:ClearUpdate()
    pending, title = {}, nil
    release()
end

local function update(dt)
    if UI.GetInterfaceMode() ~= InterfaceModeTypes.CINEMATIC
        or UI.GetWorldRenderView() ~= WorldRenderView.VIEW_3D then
        close()
        return
    end
    -- Queued wonders change title without emitting another Shown event.
    title = title or ContextPtr:LookUpControl("/InGame/WonderBuiltPopup/WonderName")
    local film = title and pending[title:GetText()]
    if film ~= active then
        release()
        active = film
    end
    if not active then return end
    local frame = math.min(159, math.floor(elapsed * 20))
    elapsed = math.min(8, elapsed + dt)
    if last == frame then return end
    local page = math.floor(frame / 20)
    local x, y = frame % 4 * 832, math.floor(frame % 20 / 4) * 468
    if last < 0 or math.floor(last / 20) ~= page then
        if last >= 0 then Controls.Scene:UnloadTexture() end
        local texture = "A27_Reveal_" .. active .. "_" .. page .. ".dds"
        Controls.Scene:SetTexture(x, y, texture)
    else
        Controls.Scene:SetTextureOffsetVal(x, y)
    end
    last = frame
    Controls.Theater:SetHide(false)
end

local function animate(dt)
    if not pcall(update, dt) then close() end
end

local function completed(_, _, index, owner, _, percent, pillaged)
    if percent ~= 100 or pillaged == true or pillaged == 1
        or owner < 0 or owner ~= Game.GetLocalPlayer()
        or GameConfiguration.IsAnyMultiplayer()
        or UI.GetWorldRenderView() ~= WorldRenderView.VIEW_3D then return end
    local building = GameInfo.Buildings[index]
    local film = building and films[building.BuildingType]
    if not film or not building.RequiresPlacement then return end
    local menu = ContextPtr:LookUpControl("/InGame/TopOptionsMenu")
    if menu and not menu:IsHidden() then return end
    pending[Locale.ToUpper(Locale.Lookup(building.Name))] = film
    ContextPtr:SetUpdate(animate)
end

local function replay()
    elapsed = 0
end

Events.WonderCompleted.Add(completed)
LuaEvents.WonderBuiltPopup_Closed.Add(close)
Events.WorldRenderViewChanged.Add(close)
Events.LocalPlayerChanged.Add(close)
local restart = Events.RestartWonderMovie
local canReplay = restart and type(restart) ~= "function" and restart.Add and restart.Remove
if canReplay then restart.Add(replay) end
ContextPtr:SetInitHandler(function() ContextPtr:SetHide(false) end)
ContextPtr:SetShutdown(function()
    close()
    Events.WonderCompleted.Remove(completed)
    LuaEvents.WonderBuiltPopup_Closed.Remove(close)
    Events.WorldRenderViewChanged.Remove(close)
    Events.LocalPlayerChanged.Remove(close)
    if canReplay then restart.Remove(replay) end
end)
