-- Keep the native wonder title, quote, controls and completion queue.
local films = {
    BUILDING_A27_COLOSSUS = 1,
    BUILDING_A27_HELIOS_FUSION = 2,
    BUILDING_A27_SPACE_ELEVATOR = 3,
    BUILDING_A27_GENEVA_INSTITUTE = 4,
    BUILDING_A27_LUMINOUS_SPHERE = 5,
    BUILDING_A27_SVALBARD_VAULT = 6,
    BUILDING_A27_NEO_ARCOLOGY = 7,
    BUILDING_A27_EDEN_BIOSPHERE = 8,
    BUILDING_A27_ACADEMY_OF_THE_GOOD = 9,
}

-- Each four-column sheet contains one second of the corresponding film.
local COLUMNS = 4
local ACADEMY = films.BUILDING_A27_ACADEMY_OF_THE_GOOD
local pending, active, title = {}, nil, nil
local elapsed, last, screenW, screenH = 0, -1, nil, nil

local function stopAudio()
    if active and active ~= ACADEMY then UI.PlaySound("Stop_A27_Wonder") end
end

local function release()
    stopAudio()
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
    local fps, seconds = 24, 14
    if active == ACADEMY then fps, seconds = 20, 8 end
    local frame = math.min(fps * seconds - 1, math.floor(elapsed * fps + 0.000001))
    -- Hold the final image until the native popup is dismissed or replayed.
    elapsed = math.min(seconds, elapsed + dt)
    -- Scale the full sheet uniformly, then position the current cell over
    -- the viewport. Round outwards so neighbouring cells never show at an edge.
    local width, height = UIManager:GetScreenSizeVal()
    if last == frame and screenW == width and screenH == height then return end
    screenW, screenH = width, height
    local w = math.max(width, math.ceil(height * 16 / 9))
    local h = math.max(height, math.ceil(width * 9 / 16))
    local page = math.floor(frame / fps)
    local cell = frame % fps
    if last < 0 or math.floor(last / fps) ~= page then
        if last >= 0 then Controls.Scene:UnloadTexture() end
        Controls.Scene:SetTexture(0, 0, "A27_Reveal_" .. active .. "_" .. page .. ".dds")
    end
    if last == -1 and active ~= ACADEMY then UI.PlaySound("Play_A27_Wonder_" .. active) end
    Controls.Scene:SetSizeVal(w * COLUMNS, h * (fps / COLUMNS))
    Controls.Scene:SetOffsetVal(math.floor((width - w) / 2) - cell % COLUMNS * w,
                                math.floor((height - h) / 2) - math.floor(cell / COLUMNS) * h)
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
    release()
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
