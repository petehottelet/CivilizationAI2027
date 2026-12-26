include("Ai2027WorldRankings")
include("A27Motion")

-- Read the medallion the parent chose for its aggregated victory card. The
-- leader can differ from the card's primary victory. Never query unseen rivals.
local populate = PopulateOverallInstance
function PopulateOverallInstance(instance, victory, title)
    local icon = instance and instance.VictoryIcon
    A27Motion.cancel(icon, true)
    if not icon or not A27AnimatedIcons[victory] or not A27Motion.enabled() then
        return populate(instance, victory, title)
    end
    local native, selected = IconManager, nil
    local lookup = {}
    function lookup:FindIconAtlas(name, size)
        local x, y, sheet = native:FindIconAtlas(name, size)
        if size == 64 and sheet and sheet ~= "" and name then
            selected = name:match("^ICON_(VICTORY_A27_.+)$") or selected
        end
        return x, y, sheet
    end
    IconManager = setmetatable(lookup, {__index = function(_, key)
        local value = native[key]
        if type(value) ~= "function" then return value end
        return function(_, ...) return value(native, ...) end
    end})
    local ok, result = pcall(populate, instance, victory, title)
    IconManager = native
    if not ok then error(result) end
    if selected then A27Motion.play(icon, selected, 64) end
    return result
end
