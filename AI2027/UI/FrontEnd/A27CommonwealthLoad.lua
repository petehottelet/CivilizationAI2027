-- Own only the painted English City 01 layer. LoadScreen still owns speech,
-- keyboard focus, the ready event, and every path that can start a game.
local scene, elapsed, scale = nil, 0, 1
local art = { "Scene", "Waiting", "Star", "Action" }

local function pixels(n)
    return math.floor(n * scale + 0.5)
end

local function place(control, left, top, width, height)
    control:SetSizeVal(pixels(width), pixels(height))
    control:SetOffsetVal(pixels(left), pixels(top))
end

-- The panel, footer and still remain independent of the optional motion atlas.
-- The child Group clips one 752x720 cell, with 4 replicated pixels on all edges.
local film, lastFrame, sheetWidth, sheetHeight
local fps, introFrames, idleFrames = 18, 36, 72
local columns, rows = 10, 11
local cellWidth, cellHeight = 760, 728
local atlasWidth, atlasHeight = columns * cellWidth, rows * cellHeight
local function tick(t)
    if not scene.ready then
        local x = scene.motion and 438 + 320 * math.sin(1.1 * t + math.asin(49 / 320)) or 487
        Controls.Star:SetOffsetX(pixels(x - 32))
    end
    if not film then return end

    -- Break the missiles apart once per load. Stay in the hover as the
    -- button appears, even if a slow update crosses the loop boundary.
    local frame = math.floor(t * fps + 1e-7)
    if frame >= introFrames then
        frame = introFrames + (frame - introFrames) % idleFrames
    end
    if frame == lastFrame then return end
    local col, row = frame % columns, math.floor(frame / columns)
    Controls.Film:SetOffsetVal(
        -math.floor((col * cellWidth + 4) * sheetWidth / atlasWidth + 0.5),
        -math.floor((row * cellHeight + 4) * sheetHeight / atlasHeight + 0.5)
    )
    lastFrame = frame
end

local function layout()
    local w, h = UIManager:GetScreenSizeVal()
    scale = math.min(w / 1920, h / 1080)
    local stageWidth, stageHeight = pixels(1920), pixels(1080)
    Controls.Stage:SetSizeVal(stageWidth, stageHeight)
    if film then
        local left = pixels(792)
        local width = stageWidth - left
        Controls.Viewport:SetSizeVal(width, stageHeight)
        Controls.Viewport:SetOffsetVal(left, 0)
        sheetWidth = math.floor(width * atlasWidth / 752 + 0.5)
        sheetHeight = math.floor(stageHeight * atlasHeight / 720 + 0.5)
        Controls.Film:SetSizeVal(sheetWidth, sheetHeight)
        lastFrame = nil
    end
    place(Controls.Waiting, 78, 960, 720, 96)
    place(Controls.Action, 78, 960, 720, 96)
    place(Controls.Start, 270, 968, 336, 66)
    place(Controls.Star, 455, 983, 64, 64)
    -- Keep the stock button at its native sprite size. Nest its rim into the
    -- left point of the banner, clear of the first star and the last medal.
    local right = pixels(288)
    local top = math.min(stageHeight - 92, math.max(pixels(935), pixels(1001) - 46))
    Controls.OrbFrame:SetOffsetVal(right - 91, top)
    tick(elapsed)
    Controls.Stage:ReprocessAnchoring()
end

local function update(dt)
    if not scene then return end
    elapsed = elapsed + dt
    tick(elapsed)
end

local function close()
    if not scene then return end
    ContextPtr:ClearUpdate()
    Controls.Curtain:SetHide(true)
    Controls.Viewport:SetHide(true)
    Controls.Film:UnloadTexture()
    scene, film, lastFrame = nil, nil, nil
    for _, id in ipairs(art) do Controls[id]:UnloadTexture() end
end

local function bindFilm()
    local image = Controls.Film
    return image:SetTexture("A27_Commonwealth_Intercept.dds") ~= false and image:HasTexture()
end

local function present(request)
    if not request then close(); return end
    if not scene then
        scene, elapsed = request, 0
        local sources = {
            Scene="Scene", Waiting="Loading",
            Star="Star", Action=request.saved and "Continue" or "Begin"
        }
        for _, id in ipairs(art) do
            local image = Controls[id]
            image:SetTexture("A27_Commonwealth_" .. sources[id] .. ".dds")
            if not image:HasTexture() then close(); return end
        end
        local label = Locale.Lookup(request.saved and "LOC_CONTINUE_GAME" or "LOC_BEGIN_GAME")
        Controls.Start:SetToolTipString(label)
        Controls.Orb:SetToolTipString(label)
        if request.motion then
            local ok, available = pcall(bindFilm)
            film = ok and available
            ContextPtr:SetUpdate(update)
        end
        Controls.Viewport:SetHide(not film)
    end
    scene = request
    layout()
    Controls.Waiting:SetHide(request.ready)
    Controls.Star:SetHide(request.ready)
    Controls.Action:SetHide(not request.ready)
    Controls.Action:SetAlpha(0.92)
    Controls.Start:SetHide(not request.ready)
    Controls.OrbFrame:SetHide(not request.ready)
    Controls.Curtain:SetHide(false)
    request.visible = true
end

local function resize(kind)
    if scene and kind == SystemUpdateUI.ScreenResize then layout() end
end

local function bindStart(button)
    button:RegisterCallback(Mouse.eMouseEnter, function()
        Controls.Action:SetAlpha(1)
        UI.PlaySound("Main_Menu_Mouse_Over")
    end)
    button:RegisterCallback(Mouse.eMouseExit, function() Controls.Action:SetAlpha(0.92) end)
    button:RegisterCallback(Mouse.eLClick, function()
        if scene and scene.ready then scene.activate() end
    end)
end
bindStart(Controls.Start)
bindStart(Controls.Orb)
LuaEvents.A27CommonwealthScene.Add(present)
Events.SystemUpdateUI.Add(resize)
ContextPtr:SetHideHandler(close)
ContextPtr:SetShutdown(function()
    close()
    LuaEvents.A27CommonwealthScene.Remove(present)
    Events.SystemUpdateUI.Remove(resize)
end)
