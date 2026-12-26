include("WonderBuiltPopup")
include("Ai2027City01Names")
A27City01Names.BindProductionLocale()

local show = ShowPopup
function ShowPopup(...)
    local result = show(...)
    A27City01Names.TranslateControlTooltip(Controls.WonderIcon)
    return result
end
