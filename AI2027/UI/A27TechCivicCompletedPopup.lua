include("Ai2027TechCivicCompletedPopup")
include("A27ResearchMotion")
include("Ai2027City01Names")

-- Civic and tech popups draw from the same unlock pool.
local civic = PopulateUnlockablesForCivic
function PopulateUnlockablesForCivic(...)
    A27Motion.clear()
    return civic(...)
end

local baseShowCivicCompletedPopup = ShowCivicCompletedPopup
if baseShowCivicCompletedPopup then
    function ShowCivicCompletedPopup(player, civicID, quote, audio)
        local result = baseShowCivicCompletedPopup(player, civicID, quote, audio)
        if not A27City01Names or not A27City01Names.IsActive() or not Controls then
            return result
        end
        local info = GameInfo and GameInfo.Civics and GameInfo.Civics[civicID]
        local renamed = info and A27City01Names.NameForType(info.CivicType)
        if renamed and Controls.ResearchName and Controls.ResearchName.SetText then
            local upper = (Locale and Locale.ToUpper) and Locale.ToUpper(renamed)
                or string.upper(renamed)
            Controls.ResearchName:SetText(upper)
        end
        A27City01Names.TranslateControlText(Controls.CivicMsgLabel)
        return result
    end
end
