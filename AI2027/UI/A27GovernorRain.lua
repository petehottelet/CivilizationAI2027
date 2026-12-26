-- One native animation per pooled portrait. No frame callbacks or texture swaps.
local layers = {}

local function isCity01()
    local player = Game.GetLocalPlayer()
    local config = player and player >= 0 and PlayerConfigurations[player]
    return config and config:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01"
end

local function showRain(host, kind, governorType, established, plaque)
    local layer = layers[host]
    local robot = isCity01() and governorType and governorType:match("^GOVERNOR_A27_")
    local governor = robot and GameInfo.Governors[governorType]
    if not governor then
        if layer then layer.Rain:SetHide(true) end
        return
    end

    if not layer then
        layer = {}
        -- The card's only sibling is the native portrait, including its neutralized
        -- marker. Raise it as in GovernmentScreen.EnsureRowContentsOverlapProperly.
        -- Details live in a Stack and the chooser hides empty icons individually.
        -- Nest those two layers so their layout and visibility follow the host.
        local parent = kind == "Card" and host:GetParent() or host
        ContextPtr:BuildInstanceForControl("Governor" .. kind .. "Rain", layer, parent)
        if kind == "Card" then
            host:ChangeParent(parent)
        elseif kind == "Detail" then
            plaque:ChangeParent(host)
        end
        layers[host] = layer
    end
    if kind == "Detail" then
        layer.Bust:SetTexture(governor.PortraitImageSelected)
    elseif kind == "Badge" then
        layer.Bust:SetIcon("ICON_" .. governorType .. (established and "_FILL" or "_SLOT"))
    end
    layer.Rain:SetHide(false)
end

local function hideAll()
    for _, layer in pairs(layers) do layer.Rain:SetHide(true) end
end

LuaEvents.A27GovernorPortrait.Add(showRain)
Events.LocalPlayerChanged.Add(hideAll)
ContextPtr:SetShutdown(function()
    LuaEvents.A27GovernorPortrait.Remove(showRain)
    Events.LocalPlayerChanged.Remove(hideAll)
end)
