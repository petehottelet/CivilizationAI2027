include("ProjectBuiltPopup")
include("Ai2027City01Names")

-- ShowPopup also handles completions queued behind another cinematic.
local show = ShowPopup
function ShowPopup(data)
    if not data or not A27City01Names.IsLocalPlayerCity01() then return show(data) end
    return show(A27City01Names.ProductionRow(data, false))
end
