include("A27Motion")

local endings = {
    INTELLIGENCE = true, AUTOPIA = true, AWARENESS = true,
    ACCORD = true, CURSE = true, ZERO_ONE = true,
}
local teamData, view, hide = TeamVictoryData, View, OnHide
local active, elapsed, last, still
function TeamVictoryData(team, kind)
    local data = teamData(team, kind)
    if data then data.A27Ending = kind end
    return data
end

local function stop(restore)
    if active then
        ContextPtr:ClearUpdate()
        Controls.Background:UnloadTexture()
        if restore and still then Controls.Background:SetTexture(still) end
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
        Controls.Background:SetTexture("A27_Horizon_" .. active .. "_" .. frame .. ".dds")
        last = frame
    end
    if frame == 79 then ContextPtr:ClearUpdate() end
end

function View(data)
    stop()
    local zero = data.RibbonIcon == "ICON_VICTORY_A27_ZERO_ONE"
    local id = zero and "VICTORY_A27_ZERO_ONE" or data.A27Ending
    local ending = id and id:match("^VICTORY_A27_(.+)$")
    if not endings[ending] or not (data.IsWinnerLocalPlayer or zero)
        or not data.RibbonStyle or data.RibbonStyle.Movie then return view(data) end
    -- A nil Movie leaves the previous hotseat player's film in the native
    -- menu. Its function form clears the slot without changing shared styles.
    local style, copy = data.RibbonStyle, {}
    for key, value in pairs(style) do copy[key] = value end
    copy.Movie = function() return nil end
    data.RibbonStyle = copy
    local ok, err = pcall(view, data)
    data.RibbonStyle = style
    if not ok then error(err) end
    if not A27Motion.enabled() then return end
    active, elapsed, last, still = ending, 0, -1, data.RibbonStyle.Background
    A27Motion.play(Controls.VictoryIcon, id, 80)
    A27Motion.play(Controls.RibbonIcon, id, 130, nil, (data.RibbonIcon or id):gsub("^ICON_", ""))
    update(0)
    ContextPtr:SetUpdate(update)
end

function OnHide(...)
    stop()
    return hide(...)
end
