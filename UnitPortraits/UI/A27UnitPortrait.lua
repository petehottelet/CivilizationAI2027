-- Keep the original UnitPanel, its health ring and input handlers intact.
-- Only the transparent image inside the native portrait moves with it.
include("A27PortraitPlayer")

local image = Controls.AnimatedPortrait
local panel, icon, active, player

local function selected()
    local unit = UI.GetHeadSelectedUnit()
    if not unit or unit:GetOwner() ~= Game.GetLocalPlayer() then return end
    local row = GameInfo.Units[unit:GetUnitType()]
    -- The single Model 800 loop would cover City 01's three-member squad.
    -- Keep animating on older installs without the group portrait.
    if row and row.UnitType == "UNIT_A27_T800" and IconManager and IconManager.FindIconAtlas then
        local cfg = PlayerConfigurations and PlayerConfigurations[unit:GetOwner()]
        if cfg and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01" then
            local _, _, sheet = IconManager:FindIconAtlas("ICON_A27_C01_UNIT_ENDOSKELETON_3", 95)
            if sheet and sheet ~= "" then return end
        end
    end
    if row and A27PortraitRoster[row.UnitType] then return row.UnitType end
end

local function release()
    if player then player.stop() end
    active, player = nil, nil
end

local function stop()
    ContextPtr:ClearUpdate()
    release()
end

local function attach()
    if icon then return true end
    panel = ContextPtr:LookUpControl("/InGame/UnitPanel")
    local target = ContextPtr:LookUpControl("/InGame/UnitPanel/UnitIcon")
    if not panel or not target or not image.ChangeParent then return false end
    if image:ChangeParent(target) == false then return false end
    icon = target
    return true
end

local function update(dt)
    local unitType = selected()
    if unitType ~= active then release() end
    if not unitType then stop(); return end
    if not attach() then stop(); return end
    -- The native panel can switch to city art or hide during cinematics.
    if panel:IsHidden() or icon:IsHidden() then release(); return end
    if not player then
        active = unitType
        player = A27PortraitPlayer(image, active, 95)
    end
    if not player.step(dt) then stop() end
end

local function tick(dt)
    if not pcall(update, dt) then stop() end
end

local function refresh()
    -- UnitPanel may still be processing this event. Read the final selection
    -- on the following frame, never a previously selected player's unit.
    release()
    ContextPtr:SetUpdate(tick)
end

ContextPtr:SetInitHandler(function()
    ContextPtr:SetHide(false)
    Events.UnitSelectionChanged.Add(refresh)
    Events.LocalPlayerChanged.Add(stop)
    Events.LocalPlayerTurnBegin.Add(refresh)
    Events.LocalPlayerTurnEnd.Add(stop)
    refresh()
end)

ContextPtr:SetShutdown(function()
    stop()
    Events.UnitSelectionChanged.Remove(refresh)
    Events.LocalPlayerChanged.Remove(stop)
    Events.LocalPlayerTurnBegin.Remove(refresh)
    Events.LocalPlayerTurnEnd.Remove(stop)
    if icon then image:ChangeParent(Controls.Dock) end
end)
