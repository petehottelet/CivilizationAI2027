include("A27Motion")
include("Ai2027City01Names")

-- Follow the parent's actual allocations. Extra description and page controls
-- do not have a corresponding unlock and must retain their own textures.
local populate = PopulateUnlockablesForTech
function PopulateUnlockablesForTech(player, tech, manager, callback)
    local rows = {}
    local pool = setmetatable({}, { __index = manager })
    function pool:GetInstance(...)
        local row = manager:GetInstance(...)
        rows[#rows + 1] = row
        return row
    end
    local count = populate(player, tech, pool, callback)
    -- Description icons have no item in GetUnlockablesForTech_Cached.
    if A27City01Names and A27City01Names.IsLocalPlayerCity01() then
        for _, row in ipairs(rows) do
            A27City01Names.TranslateControlTooltip(row.UnlockIcon)
            A27City01Names.TranslateControlTooltip(row.Icon)
            A27City01Names.TranslateControlTooltip(row.Button)
            A27City01Names.TranslateControlTooltip(row.Background)
        end
    end
    if count and count > 0 then
        local info = GameInfo.Technologies[tech]
        local items = info and GetUnlockablesForTech_Cached(info.TechnologyType, player)
        for i, item in ipairs(items or {}) do
            local row = rows[i]
            local icon = row and row.Icon
            if icon and not icon:IsHidden() and A27AnimatedIcons[item[1]] then
                A27Motion.play(icon, item[1], 38)
            end
        end
    end
    return count
end

if A27OnTree then
    -- Gathering Storm rebuilds the tree before later player-change listeners run.
    -- Discard old controls while they are still alive, before the pool is destroyed.
    local allocate = AllocateUI
    function AllocateUI(...)
        A27Motion.clear()
        return allocate(...)
    end
end

local realize = RealizeIcon
if realize then
    function RealizeIcon(image, id, size)
        local result = realize(image, id, size)
        A27Motion.play(image, id, size)
        return result
    end
end
