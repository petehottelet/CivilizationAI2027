-- The HistoricMoment layout asks for a single shared portrait on every page.
local originalPortrait = AddPortrait
function AddPortrait(icon, color)
    if icon == "ICON_HISTORIC_MOMENT" then
        local section, id = GetCurrentPage()
        if section == "MOMENTS" and id and id:match("^MOMENT_A27_") then
            icon = "ICON_" .. id
        end
    end
    return originalPortrait(icon, color)
end
