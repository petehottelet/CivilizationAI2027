include("Ai2027City01Names")

local refresh, create = RefreshCurrentProduction, CreateQueueInstance
local function animate(row, filled, size)
    if not row or not row.ProductionIcon then return end
    local icon = filled and row[FIELD_ICON_TEXTURE]
    local id = icon and icon:match("^ICON_(.+)$")
    A27Motion.play(row.ProductionIcon, id, size, function()
        return row[FIELD_ICON_TEXTURE] == icon
    end)
end

local function renameRow(row)
    if not row or not A27City01Names or not A27City01Names.IsActive() then return end
    local icon = row[FIELD_ICON_TEXTURE]
    local id = icon and icon:match("^ICON_(.+)$")
    local renamed = id and A27City01Names.NameForType(id)
    for _, key in ipairs({ "ProductionName", "LabelText", "ItemName" }) do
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
end

function RefreshCurrentProduction(row, player, city)
    local filled = refresh(row, player, city)
    animate(row, filled, 50)
    if filled then renameRow(row) end
    return filled
end

function CreateQueueInstance(manager, parent, player, city, index, entry)
    local row = create(manager, parent, player, city, index, entry)
    animate(row, entry, 38)
    renameRow(row)
    return row
end
