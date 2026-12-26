include("Ai2027WorldRankings")
include("A27Motion")
include("Ai2027City01Names")
include("Ai2027AdvisorPortrait")

if A27AdvisorPortrait then A27AdvisorPortrait.Bind() end
local resizeHeader = RealizeHeaderSize
if resizeHeader then
    function RealizeHeaderSize(...)
        resizeHeader(...)
        A27AdvisorPortrait.Refresh()
    end
end

local changeHeader = ChangeActiveHeader
function ChangeActiveHeader(...)
    changeHeader(...)
    A27AdvisorPortrait.Apply(g_activeheader.AdvisorIcon, 80)
end

-- Science progress and the next-step caption are assembled separately.
local function localProgress(original)
    return function(player, ...)
        local text = original(player, ...)
        if player and A27City01Names.IsLocalOwner(player:GetID()) then
            return A27City01Names.ProductionText(text)
        end
        return text
    end
end
if GetNextStepForScienceProject then
    GetNextStepForScienceProject = localProgress(GetNextStepForScienceProject)
end
if GetTooltipForScienceProject then
    GetTooltipForScienceProject = localProgress(GetTooltipForScienceProject)
end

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
