-- The stock technology counter counts a whole unlock list as one icon.
-- Keep the native tooltips, research callbacks and Civilopedia links.
local tree = false
function Ai2027UseTreePages()
    tree = true
end

local function paginate(items, count, size, stack, button, arrow)
    -- Reused stacks may contain hidden controls before the active ones.
    local offset = math.max(0, #items - count)
    local pages = math.ceil(count / size)
    local page = 0
    local width = tree and button:GetSizeX()
    local function display()
        if width then
            -- The tree stack collapses hidden items. Reserve the empty slots
            -- inside the transparent button so the arrow never jumps left.
            local gap = math.max(0, (page + 1) * size - count) * width
            button:SetSizeX(width + gap)
            arrow:SetOffsetX(gap / 2)
        end
        for i = offset + 1, #items do
            items[i]:SetHide(math.floor((i - offset - 1) / size) ~= page)
        end
        arrow:FlipX(page == pages - 1)
        stack:ReprocessAnchoring()
    end
    button:SetHide(false)
    button:RegisterCallback(Mouse.eLClick, function()
        page = (page + 1) % pages
        display()
    end)
    display()
end

local populate = PopulateUnlockablesForTech
function PopulateUnlockablesForTech(playerID, techID, manager, callback)
    local items = {}
    local pool = setmetatable({}, { __index = manager })
    function pool:GetInstance()
        local instance = manager:GetInstance()
        items[#items + 1] = instance.UnlockIcon
        return instance
    end
    if populate(playerID, techID, pool, callback) == nil then return end

    -- Tree nodes have 298 pixels for seven 38px buttons and no page control.
    -- The node owns the extra button through its normal instance manager.
    if tree and #items > 7 then
        local page = manager:GetInstance()
        page.UnlockIcon:SetTexture("Controls_Blank")
        page.Icon:SetTexture("Controls_ArrowButtonRight")
        page.Icon:SetSizeVal(19, 23)
        paginate(items, #items, 6, page.UnlockIcon:GetParent(), page.UnlockIcon, page.Icon)
    end
    return #items
end

-- Both research panels already have a two-page toggle. Longer lists need
-- more pages to keep the last group of icons inside the panel.
local overflow = HandleOverflow
function HandleOverflow(count, panel, capacity, perPage)
    if not panel or count <= capacity or count <= perPage * 2 then
        return overflow(count, panel, capacity, perPage)
    end
    local stack = panel.UnlockStack
    paginate(stack:GetChildren(), count, perPage, stack, panel.UnlockPageTurner, panel.PageTurnerImage)
end
