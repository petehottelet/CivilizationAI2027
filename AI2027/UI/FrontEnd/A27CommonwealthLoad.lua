-- Own the painted English City 01 and Rome scenes. LoadScreen still owns speech,
-- keyboard focus, the ready event, and every path that can start a game.
local scene, elapsed, scale = nil, 0, 1
local art = { "Scene", "Shield", "LoadingStrip", "StarSprite", "LeftRibbon", "RightRibbon" }

local function pixels(n)
    return math.floor(n * scale + 0.5)
end

local function place(control, left, top, width, height)
    control:SetSizeVal(pixels(width), pixels(height))
    control:SetOffsetVal(pixels(left), pixels(top))
end

-- The panel, footer and still remain independent of the optional motion atlas.
-- Both films have four replicated pixels around each cell.
local film, lastFrame, sheetWidth, sheetHeight
local fps, totalFrames = 18, 108
local columns, rows = 10, 11
local cellWidth, atlasWidth
local cellHeight, atlasHeight = 728, rows * 728
local function tick(t)
    if not scene.ready then
        local x = scene.motion and 438 + 320 * math.sin(1.1 * t + math.asin(49 / 320)) or 487
        Controls.Star:SetOffsetX(pixels(x - 32))
    end
    if not film then return end

    -- Rome loops the full six seconds. Intercept plays the first two
    -- seconds once, then repeats only the hover, even across ready/resize.
    local introFrames = scene.rome and 0 or 36
    local frame = math.floor(t * fps + 1e-7)
    if frame >= totalFrames then
        frame = introFrames + (frame - introFrames) % (totalFrames - introFrames)
    end
    if frame == lastFrame then return end
    local col, row = frame % columns, math.floor(frame / columns)
    Controls.Film:SetOffsetVal(
        -math.floor((col * cellWidth + 4) * sheetWidth / atlasWidth + 0.5),
        -math.floor((row * cellHeight + 4) * sheetHeight / atlasHeight + 0.5)
    )
    lastFrame = frame
end

local function layoutAction(stageHeight)
    -- The native 91x92 rim stays at sprite size while the ribbon scales.
    local radius = 46
    -- The last medals end at row 877. Divide the remaining space evenly
    -- above and below the globe, rounding only after scaling the bounds.
    local center = pixels(438)
    local mid = math.floor((pixels(877) + stageHeight) / 2 + 0.5)
    local width, height = pixels(832), pixels(96)
    -- The label, stars and gold tips share row 41 of the ribbon.
    local top = mid - math.floor(41 * height / 96 + 0.5)
    -- Keep the outer 320 design pixels on each side, plus a small gap
    -- between the letters and the globe. Clip only the empty middle.
    local half = math.min(math.floor(width / 2), pixels(320 + 7) + radius)
    Controls.Action:SetSizeVal(2 * half, height)
    Controls.Action:SetOffsetVal(center - half, top)
    Controls.LeftHalf:SetSizeVal(half, height)
    Controls.RightHalf:SetSizeVal(half, height)
    Controls.LeftRibbon:SetSizeVal(width, height)
    Controls.RightRibbon:SetSizeVal(width, height)

    -- Center both click targets on the same axis as the painted button.
    local reach = half - pixels(192)
    local hitHalfHeight = pixels(27)
    Controls.Start:SetSizeVal(2 * reach, 2 * hitHalfHeight)
    Controls.Start:SetOffsetVal(center - reach, mid - hitHalfHeight)
    Controls.OrbFrame:SetOffsetVal(center - radius, mid - radius)
end

local function layout()
    local w, h = UIManager:GetScreenSizeVal()
    scale = math.min(w / 1920, h / 1080)
    local stageWidth, stageHeight = pixels(1920), pixels(1080)
    Controls.Stage:SetSizeVal(stageWidth, stageHeight)
    -- The third cell is the translucent text layer for animated Intercept.
    -- Use the two complete paintings for Rome and the static fallback.
    local overlay = film and not scene.rome
    Controls.Scene:SetSizeVal(stageWidth, 3 * stageHeight)
    Controls.Scene:SetOffsetVal(0, scene.rome and -stageHeight or 0)
    Controls.Scene:SetHide(overlay == true)
    Controls.Shield:SetSizeVal(stageWidth, 3 * stageHeight)
    Controls.Shield:SetOffsetVal(0, -2 * stageHeight)
    Controls.Shield:SetHide(not overlay)
    if film then
        -- Both views stay anchored to the original right edge at native scale.
        local frameWidth = scene.rome and 752 or 800
        cellWidth = frameWidth + 8
        atlasWidth = columns * cellWidth
        local left = pixels(scene.rome and 792 or 540)
        local width = stageWidth - left
        Controls.Viewport:SetSizeVal(width, stageHeight)
        Controls.Viewport:SetOffsetVal(left, 0)
        sheetWidth = math.floor(width * atlasWidth / frameWidth + 0.5)
        sheetHeight = math.floor(stageHeight * atlasHeight / 720 + 0.5)
        Controls.Film:SetSizeVal(sheetWidth, sheetHeight)
        lastFrame = nil
    end
    place(Controls.Waiting, 78, 960, 720, 96)
    place(Controls.Star, 455, 983, 64, 64)
    Controls.LoadingStrip:SetSizeVal(pixels(720), pixels(168))
    Controls.StarSprite:SetSizeVal(pixels(720), pixels(168))
    layoutAction(stageHeight)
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
    local name = scene.rome and "Loading" or "Intercept"
    return image:SetTexture("A27_Commonwealth_" .. name .. ".dds") ~= false and image:HasTexture()
end

local function present(request)
    if not request then close(); return end
    if scene and (scene.rome ~= request.rome or scene.saved ~= request.saved) then close() end
    if not scene then
        scene, elapsed = request, 0
        local ribbon = request.saved and "Continue" or "Begin"
        local sources = {
            Scene="Scene", Shield="Scene", LoadingStrip="Star", StarSprite="Star",
            LeftRibbon=ribbon, RightRibbon=ribbon
        }
        for _, id in ipairs(art) do
            local image = Controls[id]
            image:SetTexture("A27_Commonwealth_" .. sources[id] .. ".dds")
            if not image:HasTexture() then close(); return end
        end
        local label = Locale.Lookup(request.saved and "LOC_MULTIPLAYER_PLAY_GAME" or "LOC_BEGIN_GAME")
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
