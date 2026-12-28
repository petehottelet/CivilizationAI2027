include("Ai2027City01Names")
A27City01Names.BindUnitPortraits()

-- The production header includes a full native tooltip. Supply a display
-- copy before the engine binds the icon, even if the icon has no getter.
local productionInfo = GetProductionInfoOfCity
if productionInfo then
    function GetProductionInfoOfCity(city, ...)
        local info = productionInfo(city, ...)
        if not city or not A27City01Names.IsLocalOwner(city:GetOwner()) then return info end
        return A27City01Names.ProductionRow(info, false)
    end
end

local refresh, create = RefreshCurrentProduction, CreateQueueInstance
local function applyArt(row, filled, size)
    if not row or not row.ProductionIcon then return end
    local icon = filled and row[FIELD_ICON_TEXTURE]
    local id = icon and icon:match("^ICON_(.+)$")
    A27Motion.play(row.ProductionIcon, A27City01Names.IconRestoreType(id), size)
end

local function renameRow(row, entry)
    if not row or not A27City01Names or not A27City01Names.IsActive() then return end
    local icon = row[FIELD_ICON_TEXTURE]
    local id = A27City01Names.ProductionType(icon)
    if entry then
        for _, kind in ipairs({"Project", "Building", "District"}) do
            local key = kind .. "Type"
            local defs = GameInfo and GameInfo[kind .. "s"]
            local def = entry[key] and defs and defs[entry[key]]
            if def then id = def[key] break end
        end
    end
    A27City01Names.ApplyIconOverride(row.ProductionIcon, id)
    -- Resolved drone portraits can represent several different units.
    -- Label the queue by its actual training entry without repainting it.
    if entry and entry.UnitType and GameInfo.Units then
        local unit = GameInfo.Units[entry.UnitType]
        if unit then id = unit.UnitType end
    end
    local renamed = id and A27City01Names.NameForType(id)
    for _, key in ipairs({ "CurrentProductionName", "ProductionName", "LabelText", "ItemName" }) do
        local label = row[key]
        if label and label.GetText and label.SetText then
            local ok, current = pcall(label.GetText, label)
            if ok and type(current) == "string" and current ~= "" then
                local nextText = renamed or A27City01Names.TranslateName(current)
                if nextText ~= current then pcall(label.SetText, label, nextText) end
            end
        end
    end
    A27City01Names.TranslateControlTooltip(row.Button)
    A27City01Names.TranslateControlTooltip(row.ProductionButton)
    A27City01Names.TranslateControlTooltip(row.ProductionIcon, id)
    -- Some native image controls have a tooltip setter but no getter.
    if renamed and row.ProductionIcon and row.ProductionIcon.SetToolTipString
        and (entry or (id == "UNIT_SETTLER" and not row.ProductionIcon.GetToolTipString)) then
        row.ProductionIcon:SetToolTipString(renamed)
    end
end

local enableMouseIcon = EnableMouseIcon
if enableMouseIcon then
    function EnableMouseIcon(icon)
        enableMouseIcon(icon)
        A27Motion.play(Controls.MovingIcon, A27City01Names.IconRestoreType(icon), 38)
        A27City01Names.ApplyIconOverride(Controls.MovingIcon, icon, 38)
    end
end

function RefreshCurrentProduction(row, player, city)
    local filled = refresh(row, player, city)
    if player and player ~= Game.GetLocalPlayer() then return filled end
    applyArt(row, filled, 50)
    if filled then renameRow(row) end
    return filled
end

function CreateQueueInstance(manager, parent, player, city, index, entry)
    local row = create(manager, parent, player, city, index, entry)
    if player and player ~= Game.GetLocalPlayer() then return row end
    applyArt(row, entry, 38)
    renameRow(row, entry)
    return row
end
