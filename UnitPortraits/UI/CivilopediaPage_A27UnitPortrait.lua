-- CivilopediaScreen includes CivilopediaPage_ extensions before Initialize.
-- The native portrait manager is private. Use its same template and stack,
-- retaining a still for the same page when the screen closes and reopens.
include("A27PortraitPlayer")

local portraits = InstanceManager:new("RightColumnPortrait", "Root", Controls.RightColumnStack)
local originalPortrait, reset, shutdown = AddPortrait, ResetPageContent, Shutdown
local player, playing

local function pause()
    if not playing then return end
    ContextPtr:ClearUpdate()
    player.stop()
    playing = false
end

local function step(dt)
    if not player.step(dt) then pause() end
end

local function resume()
    if not player or playing then return end
    playing = true
    ContextPtr:SetUpdate(step)
    step(0)
end

local function clear()
    pause()
    player = nil
    portraits:ResetInstances()
end

function ResetPageContent(...)
    clear()
    return reset(...)
end

function Shutdown(...)
    clear()
    return shutdown(...)
end

function AddPortrait(icon, color)
    local unitType = type(icon) == "string" and icon:match("^ICON_(UNIT_A27_.+)$")
    if not unitType or not A27PortraitRoster[unitType] or color or player then
        return originalPortrait(icon, color)
    end
    local instance = portraits:GetInstance()
    local image = instance.PortraitIcon
    local still = icon .. "_PORTRAIT"
    if not image:SetIcon(still) then
        portraits:ResetInstances()
        return originalPortrait(icon, color)
    end
    image:SetColor(UI.GetColorValue(1, 1, 1))
    instance.Root:SetHide(false)
    _PageContentLayout = "two-column"
    player = A27PortraitPlayer(image, unitType, 256, still)
    if not ContextPtr:IsHidden() then resume() end
end

ContextPtr:SetShowHandler(resume)
ContextPtr:SetHideHandler(pause)
