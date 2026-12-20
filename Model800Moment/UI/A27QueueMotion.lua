local refresh, create = RefreshCurrentProduction, CreateQueueInstance
local function animate(row, filled, size)
    if not row or not row.ProductionIcon then return end
    local icon = filled and row[FIELD_ICON_TEXTURE]
    local id = icon and icon:match("^ICON_(.+)$")
    A27Motion.play(row.ProductionIcon, id, size, function()
        return row[FIELD_ICON_TEXTURE] == icon
    end)
end

function RefreshCurrentProduction(row, player, city)
    local filled = refresh(row, player, city)
    animate(row, filled, 50)
    return filled
end

function CreateQueueInstance(manager, parent, player, city, index, entry)
    local row = create(manager, parent, player, city, index, entry)
    animate(row, entry, 38)
    return row
end
