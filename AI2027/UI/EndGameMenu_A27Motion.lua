include("A27Motion")

local view, hide, resize = View, OnHide, Resize
local show, replay, finished = OnShow, OnReplayMovie, OnMovieExitOrFinished
local film, portrait, opening
local active, elapsed, last, still

-- Only the separate Zero One takeover uses the animated horizon sequence.
local function stop(restore)
    if active then
        ContextPtr:ClearUpdate()
        Controls.Background:UnloadTexture()
        if restore then Controls.Background:SetTexture(still) end
        active = nil
    end
    A27Motion.clear()
end

local function update(dt)
    if not A27Motion.enabled() then stop(true); return end
    if not ContextPtr:IsVisible() then return end
    elapsed = elapsed + dt
    local frame = math.min(79, math.floor(elapsed * 8))
    if frame ~= last then
        Controls.Background:UnloadTexture()
        Controls.Background:SetTexture("A27_Horizon_ZERO_ONE_" .. frame .. ".dds")
        last = frame
    end
    if frame == 79 then ContextPtr:ClearUpdate() end
end

-- Native Background uses Fill and a centered anchor. Size the canvas to cover
-- the window without stretching it, including after a resolution change.
function Resize()
    local wasNarrow = g_HideLeaderPortrait
    resize()
    if not film then return end
    -- The native menu unloads the portrait on a narrow first open. Put it
    -- back when there is space again, without drawing over Graphs or Chat.
    if wasNarrow ~= g_HideLeaderPortrait and portrait then
        if not g_HideLeaderPortrait then
            Controls.PlayerPortrait:SetTexture(portrait)
            Controls.PortraitFade:SetToEnd(false)
        end
        if g_HideLeaderPortrait or not Controls.InfoPanel:IsHidden() then
            Controls.PlayerPortrait:SetHide(g_HideLeaderPortrait)
        end
    end
    local w, h = UIManager:GetScreenSizeVal()
    local aspect = film == "REPUBLIC" and 2752 / 1536 or 3 / 2
    Controls.Background:SetSizeVal(math.max(w, math.ceil(h * aspect)),
                                   math.max(h, math.ceil(w / aspect)))
end

-- A direct View (for example, previewing another ending in an open menu)
-- skips the native fade callback. Finish the two stopped animations without
-- invoking ShowComplete, which would start the movie a second time.
local function results()
    Controls.BackgroundFade:SetToEnd(false)
    Controls.MainBacking:SetHide(false)
    Controls.ButtonStack:SetHide(false)
    Controls.AllContentPanels:SetHide(false)
    Controls.AllContentPanels:SetToEnd(false)
    OnInfoTab()
    if not g_HideLeaderPortrait then Controls.PortraitFade:SetToEnd(false) end
    local id = "VICTORY_A27_" .. film
    A27Motion.play(Controls.VictoryIcon, id, 80)
    A27Motion.play(Controls.RibbonIcon, id, 130, nil, "VICTORY_UNIVERSAL")
end

function OnShow(...)
    opening = true
    show(...)
    opening = false
end

function OnReplayMovie(...)
    if film and opening then
        -- Normal victories start playback later, at the end of the fade.
        -- A pre-victory preview opens on Results with Replay still available.
        results()
        local winner = Game.GetWinningTeam()
        if not winner or winner < 0 then return end
    end
    return replay(...)
end

function OnMovieExitOrFinished(...)
    finished(...)
    if film then results() end
end

function View(data)
    stop()
    local style = data.RibbonStyle
    local previous = film
    if previous and not Controls.MovieFill:IsHidden() then finished() end
    film = data.IsWinnerLocalPlayer and style and style.A27Film or nil
    portrait = film and data.PlayerPortrait
    if film or previous then
        -- Tint only the painting, never the portrait, movie or labels.
        local level = film and 0.64 or 1
        Controls.Background:SetColor(UI.GetColorValue(level, level, level, 1))
    end
    if film then
        local alreadyOpen = not ContextPtr:IsHidden()
        view(data)
        if alreadyOpen then results() end
        return
    end
    if data.RibbonIcon ~= "ICON_VICTORY_A27_ZERO_ONE" or not style or style.Movie then
        return view(data)
    end
    -- A nil Movie leaves the previous hotseat player's film in the native
    -- menu. Its function form clears the slot without changing shared styles.
    local copy = {}
    for key, value in pairs(style) do copy[key] = value end
    copy.Movie = function() return nil end
    data.RibbonStyle = copy
    local ok, err = pcall(view, data)
    data.RibbonStyle = style
    if not ok then error(err) end
    if not A27Motion.enabled() then return end
    active, elapsed, last, still = true, 0, -1, style.Background
    A27Motion.play(Controls.VictoryIcon, "VICTORY_A27_ZERO_ONE", 80)
    A27Motion.play(Controls.RibbonIcon, "VICTORY_A27_ZERO_ONE", 130)
    update(0)
    ContextPtr:SetUpdate(update)
end

function OnHide(...)
    stop()
    if film then
        if not Controls.MovieFill:IsHidden() then finished() end
        Controls.Background:SetColor(UI.GetColorValue(1, 1, 1, 1))
        film, portrait = nil, nil
    end
    return hide(...)
end
