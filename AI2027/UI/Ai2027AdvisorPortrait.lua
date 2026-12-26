-- One local clock per visible context. Never install an update on the map
-- or replace a global atlas. Some contexts cache several different headers.
A27AdvisorPortrait = {}
local slots = {}
local running, interturn, suspended = false, false, false
local boundContext = false
local elapsed, frame = 0, 0
-- Both portraits share the same timing and native control sizes.
-- See build_city01_advisor.GRIDS for the small sheet offsets.
local function portraitSet(base)
    local atlas, small = base .. "_Anim.dds", base .. "_AnimSmall.dds"
    return {
        [128] = {base .. ".dds", atlas, 0, 0, 6},
        [80] = {base .. "_Rankings.dds", small, 0, 0, 6},
        [64] = {base .. "64.dds", small, 0, 960, 6},
        [32] = {base .. "32.dds", small, 384, 960, 3},
    }
end
local machine = portraitSet("A27_City01_Advisor")
local human = portraitSet("A27_Human_Advisor")
local layouts

-- Choose by the local civilization even when inspecting another player's city.
local function localPortrait()
    local id = Game and Game.GetLocalPlayer and Game.GetLocalPlayer()
    if not id or id < 0 then return end
    local cfg = PlayerConfigurations and PlayerConfigurations[id]
    local civ = cfg and cfg.GetCivilizationTypeName and cfg:GetCivilizationTypeName()
    local player = Players and Players[id]
    if not civ or civ == "" or not player or not player:IsMajor() or not player:IsAlive() then
        return
    end
    return civ == "CIVILIZATION_A27_CITY01" and machine or human, player
end

local function visible(control)
    return control and (not control.IsHidden or not control:IsHidden())
        and (not control.IsVisible or control:IsVisible())
end

local function showing(face, slot)
    return visible(face) and (not slot.parent or visible(slot.parent))
end

local function stock(face, slot)
    if not slot.texture then return end
    if slot.size == 32 then
        face:SetTexture(IconManager:FindIconAtlas("ADVISOR_GENERIC", 32))
    else
        -- World Rankings uses column seven and FlipX.
        face:SetTexture(slot.size == 80 and 560 or 0, 0, "Advisors" .. slot.size)
    end
    slot.texture, slot.frame = nil, nil
end

local function still(face, slot)
    local texture = layouts[slot.size][1]
    if slot.texture ~= texture then
        face:SetTexture(0, 0, texture)
        slot.texture, slot.frame = texture, nil
    end
end

local function draw(face, slot)
    local size = slot.size
    local layout = layouts[size]
    if slot.texture == layout[2] and slot.frame == frame then return true end
    local x = layout[3] + frame % layout[5] * size
    local y = layout[4] + math.floor(frame / layout[5]) * size
    if slot.texture ~= layout[2] then
        face:SetTexture(x, y, layout[2])
        slot.texture = layout[2]
        if face.HasTexture and not face:HasTexture() then return false end
    end
    if face:SetTextureOffsetVal(x, y) == false then return false end
    slot.frame = frame
    return true
end

local function stop()
    if running then ContextPtr:ClearUpdate() end
    running, elapsed, frame = false, 0, 0
end

local function hide()
    stop()
    for face, slot in pairs(slots) do stock(face, slot) end
end

local update
function A27AdvisorPortrait.Refresh()
    if not next(slots) then return end
    local selected, player = localPortrait()
    if selected ~= layouts then
        layouts, elapsed, frame = selected, 0, 0
        for _, slot in pairs(slots) do slot.failed = nil end
    end
    if not layouts or suspended
        or (boundContext and ContextPtr and not visible(ContextPtr)) then
        hide()
        return
    end
    local animate = boundContext and ContextPtr and ContextPtr.SetUpdate and ContextPtr.ClearUpdate
        and not interturn and player:IsTurnActive()
        and (not Options or Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") ~= 0)
    local active = false
    for face, slot in pairs(slots) do
        if not boundContext then
            -- The settler tooltip belongs to TTManager. Its map context
            -- receives recommendation data, not tooltip show/hide events.
            still(face, slot)
        elseif not showing(face, slot) then
            stock(face, slot)
        elseif animate and not slot.failed and face.SetTextureOffsetVal
            and (not face.GetSizeX or face:GetSizeX() == slot.size)
            and (not face.GetSizeY or face:GetSizeY() == slot.size) then
            local ok, bound = pcall(draw, face, slot)
            if ok and bound then
                active = true
            else
                slot.failed = true
                still(face, slot)
            end
        else
            still(face, slot)
        end
    end
    if not active then
        stop()
    elseif not running then
        running = true
        ContextPtr:SetUpdate(update)
    end
end

-- Same elapsed-time accumulator as the load screen. Skip missed frames
-- without replaying them or rebinding a texture on every tick.
update = function(dt)
    elapsed = elapsed + dt * 12
    if elapsed < 1 then
        if not visible(ContextPtr) or localPortrait() ~= layouts then
            A27AdvisorPortrait.Refresh()
            return
        end
        for face, slot in pairs(slots) do
            if slot.texture and not showing(face, slot) then
                A27AdvisorPortrait.Refresh()
                break
            end
        end
        return
    end
    frame = (frame + math.floor(elapsed)) % 72
    elapsed = elapsed % 1
    A27AdvisorPortrait.Refresh()
end

function A27AdvisorPortrait.Apply(face, size, parent)
    if not face or not face.SetTexture then return end
    -- Diplomacy reassigns its native icon each time it builds a tab.
    if size == 32 or not slots[face] then
        slots[face] = {size=size, parent=parent}
    end
    A27AdvisorPortrait.Refresh()
end

function A27AdvisorPortrait.FirstChild(parent)
    return parent and parent.GetChildren and parent:GetChildren()[1]
end

function A27AdvisorPortrait.Suspend(value)
    suspended = value
    A27AdvisorPortrait.Refresh()
end

if Events and Events.LocalPlayerChanged then
    Events.LocalPlayerChanged.Add(A27AdvisorPortrait.Refresh)
end

-- Keep Firaxis's popup speech, tutorial and diplomacy handlers intact.
function A27AdvisorPortrait.Bind(onShow, onHide)
    boundContext = true
    if ContextPtr and ContextPtr.SetShowHandler then
        ContextPtr:SetShowHandler(function(...)
            if onShow then onShow(...) end
            A27AdvisorPortrait.Refresh()
        end)
        ContextPtr:SetHideHandler(function(...)
            hide()
            if onHide then onHide(...) end
        end)
    end
    if Events and Events.LocalPlayerTurnEnd then
        Events.LocalPlayerTurnEnd.Add(function()
            interturn = true
            A27AdvisorPortrait.Refresh()
        end)
        Events.LocalPlayerTurnBegin.Add(function()
            interturn = false
            A27AdvisorPortrait.Refresh()
        end)
    end
end

function A27AdvisorPortrait.Popup(show, onShow, onHide)
    A27AdvisorPortrait.Bind(onShow, onHide)
    local function after(...)
        A27AdvisorPortrait.Refresh()
        return ...
    end
    return function(data)
        suspended = not (data and data.ShowPortrait)
        if suspended then
            hide()
        else
            local child = A27AdvisorPortrait.FirstChild
            A27AdvisorPortrait.Apply(child(child(Controls.AdvisorPortrait)), 128, Controls.AdvisorPortrait)
        end
        return after(show(data))
    end
end

function A27AdvisorPortrait.Bind64(findFace, cityTab)
    local function refresh()
        local face = findFace()
        A27AdvisorPortrait.Apply(face, 64, face and face.GetParent and face:GetParent())
    end
    A27AdvisorPortrait.Bind()
    if cityTab and LuaEvents then
        LuaEvents.A27AdvisorCityClosed.Add(A27AdvisorPortrait.Suspend)
        LuaEvents.CityPanelTabRefresh.Add(refresh)
        Events.CitySelectionChanged.Add(refresh)
    end
    Events.LoadScreenClose.Add(refresh)
    refresh()
end
